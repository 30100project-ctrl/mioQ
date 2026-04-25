// player_home_model.dart (完全復元版)

// player_home_model.dart (完全復元・修正版)

import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/followerinfo.dart';
import 'package:qganizer/domain/followinfo.dart';
import 'package:qganizer/domain/pre.dart';
import 'package:qganizer/domain/preroominfo.dart';
import 'package:qganizer/domain/roominfo.dart';
import 'package:qganizer/domain/startinfo.dart';
import 'package:qganizer/notification_helper.dart';

class PlayerHomeModel extends ChangeNotifier{

  PlayerHomeModel ({ required this.id });
  final String? id;

  @override
  void dispose() {
    _isDisposed = true;
    _userSubscription?.cancel();
    _allowMemberSubscription?.cancel();
    _checkSubscription?.cancel();
    super.dispose();
  }


  // --- プロパティ ---
  bool isLoading = true;
  String? myname;
  String? name;
  String? inname;
  String? myusername;
  String? username;
  String? inusername;
  int? myCheckNumber;
  int checkNumber = 0;
  int checkerNumber = 0;
  int fetchNumber = 0;
  int? startLimitCount;
  int limitCount = 4;
  int? dataCount;
  int? followDataCount;
  int? followNumber;
  int? followerDataCount;
  int? followerNumber;
  String? sub;
  String? url1;
  String? url2;
  String? icon;
  String? inicon;
  bool? requestUserBool;
  bool? requestRoomBool;
  bool? roomListNullCheck;
  String? requestId;
  String? roomid;
  String? checkname;
  bool? checkbool;
  bool? checkerChangeBool;
  String? idPath;
  bool? requestMember;
  bool? private;
  bool lock = false;
  var stopWatch = Stopwatch();
  bool reFetchListBool = false;
  bool? checkUserBool;
  List<RoomInfo>? roominfo;
  List<PreRoomInfo>? preroominfo;
  List<StartInfo>? startinfo;
  List<Followinfo>? followinfo;
  List<prewwww>? Prewwww;
  List<Follower>? follower;
  var lastDoc;
  var list = [];
  var prelist = [];
  var followList = [];
  List infoList = [];
  List followInfoList = [];
  bool? deleteAcount;
  final functions = FirebaseFunctions.instanceFor(region: "asia-northeast1");

  bool _isDisposed = false;
  StreamSubscription? _allowMemberSubscription;
  StreamSubscription? _checkSubscription;
  StreamSubscription? _userSubscription;

  void safeNotifyListeners() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  Future<void> initializeData() async {
    isLoading = true;
    notifyListeners();
    try {
      await fetchUser();
      await fetchRoomList();
    } catch (e) {
      print('Error initializing data: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }




  void startLoading(){ isLoading = true; safeNotifyListeners(); }
  void endingLoading() { isLoading = false; safeNotifyListeners(); }


  // --- メソッド ---

  Future fetchUser() async {
    print('fetchUser called');

    // ★追加：既存の監視を一旦確実に止める（画面遷移後の重複防止）
    await _allowMemberSubscription?.cancel();
    _allowMemberSubscription = null;

    startLoading();
    final DocumentSnapshot<Map<String, dynamic>> snapshots =
    await FirebaseFirestore.instance.collection('users').doc(id).get();
    final data = snapshots.data();
    if(data != null){
      this.name = data['name'];
      this.username = data['username'];
      int totalCheck = 0;
      int totalChecker = 0;
      final shardSnapshots = await FirebaseFirestore.instance
          .collection('users')
          .doc(id)
          .collection('shards')
          .get();

      for (var doc in shardSnapshots.docs) {
        totalCheck += (doc.data()['checkNumber'] as num? ?? 0).toInt();
        totalChecker += (doc.data()['checkerNumber'] as num? ?? 0).toInt();
      }
      this.checkNumber = totalCheck;
      this.checkerNumber = totalChecker;
      this.sub = data['sub'];
      this.url1 = data['url1'];
      this.url2 = data['url2'];
      this.icon = data['icon'];
      this.private = data['private'];

      // ★重要：先に checkuser を完了させて followInfoList などを確定させる
      await checkuser(private);

      // ★監視：private の有無に関わらず、監視設定をここで行う
      final uid = FirebaseAuth.instance.currentUser!.uid;
      _allowMemberSubscription?.cancel(); // 重複防止
      _checkSubscription?.cancel();
      _checkSubscription = FirebaseFirestore.instance
          .collection('users').doc(uid)
          .collection('check')
          .where('id', arrayContains: id) // 表示中の相手(id)が含まれているか監視
          .snapshots().listen((snapshot) {
        if(_isDisposed) return;

        // snapshotが空ならフォローしていない(false)、空でなければフォロー中(true)
        this.checkbool = snapshot.docs.isNotEmpty;

        // lock状態も再計算
        if (checkbool == true || requestUserBool == true) {
          lock = false;
        } else {
          lock = true;
        }
        safeNotifyListeners();
      });

      if(this.private == true){
        final uid = FirebaseAuth.instance.currentUser!.uid;

        // 1. 監視を開始する前に、現在の最新状態を「直接」取得する（ここが重要）
        final initialDoc = await FirebaseFirestore.instance
            .collection('users').doc(id)
            .collection('allowMember').doc(uid).get();

        if (initialDoc.exists) {
          requestUserBool = initialDoc.data()?['allowinfo']?['bool'];
        } else {
          requestUserBool = null;
        }

        // 2. その後、監視を開始する（重複防止のため以前の監視はキャンセル済み）
        _allowMemberSubscription = FirebaseFirestore.instance
            .collection('users').doc(id)
            .collection('allowMember').doc(uid).snapshots().listen((snapshot) {
          if(_isDisposed) return;

          if (!snapshot.exists) {
            requestUserBool = null;
          } else {
            final data = snapshot.data();
            requestUserBool = data?['allowinfo']?['bool'];
          }

          // 監視の中で lock 状態を再計算
          if (checkbool == true || requestUserBool == true) {
            lock = false;
          } else {
            lock = true;
          }
          safeNotifyListeners();
        });

        // 3. 初回ロード用の lock 判定
        // (直前の get() で取得した requestUserBool を使って即座に判定)
        final QuerySnapshot<Map<String, dynamic>> checkSnapshots =
        await FirebaseFirestore.instance.collection('users').doc(uid)
            .collection('check').where('id',arrayContains: id).get();

        followInfoList.clear();
        for (var document in checkSnapshots.docs) {
          Map<String, dynamic> data = document.data();
          followInfoList.add({
            'full': data['full'],
            'id': data['id'],
            'number':data['number'],
          });
        }

        // ここで requestUserBool が既に確定しているため、ブレークポイントなしでも正しく判定される
        if(followInfoList.isEmpty && requestUserBool != true){
          lock = true;
        } else {
          lock = false;
        }
      }
    } else if(data == null){
      deleteAcount = true;
    }
    endingLoading();
  }

  Future checkUser(String? targetId) async {
    // 公開アカウントならチェックせずに戻る
    if (targetId == null || this.private == false) {
      checkUserBool = false;
      return;
    }

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(id)
          .collection('allowMember')
          .doc(uid)
          .get();

      checkUserBool = doc.exists;
      notifyListeners(); // 画面に反映
    } catch (e) {
      print('checkUser error: $e');
      checkUserBool = false;
    }
  }

  Future<void> addcheckuser() async {
    try {
      await functions.httpsCallable('addcheckuser').call({'followedId': this.id});
      print('addcheckuser is successfully!');
    } catch (e) {
      print("addcheckuser call failed: $e");
    } finally {
      endingLoading();
    }
  }

  Future<void> deletecheckuser() async {
    try {
      // Cloud Functions 呼び出し
      await functions.httpsCallable('deletecheckuser').call({'followedId': this.id});
      print('deletecheckuser is successfully!');

      // ★ 非常に重要：ここですべてのフラグを初期状態（未フォロー・未申請）に戻す
      this.checkbool = false;
      this.requestUserBool = null;
      this.checkUserBool = false;  // これを false にしないと再申請ロジックが走りません
      this.followNumber = null;
      this.lock = (this.private == true); // 鍵垢なら再びロック状態に見せる

      notifyListeners(); // 状態変更を通知
    } catch (e) {
      print("delelecheckuser call failed: $e");
      rethrow;
    } finally {
      endingLoading();
    }
  }

  Future<void> addAllowRequestUser(String? targetId) async {
    if (targetId == null) return;
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final snapshot = await FirebaseFirestore.instance
          .collection('users').doc(uid).get();
      final inusername = snapshot.data()?['username'];
      final doc = FirebaseFirestore.instance.collection('users').doc(targetId).collection('allowMember').doc(uid);
      await doc.set({'allowinfo': {
        'username': inusername,
        'id': uid,
        'bool': false}
      });
    } catch (e) {
      print("addAllowRequestUser failed: $e");
    }
  }

  Future<void> deleteBool(String? targetId) async {
    if (targetId == null) return;
    try {
      final myId = FirebaseAuth.instance.currentUser!.uid;
      await FirebaseFirestore.instance
          .collection('users')
          .doc(targetId)
          .collection('allowMember')
          .doc(myId)
          .delete();
    } catch (e) {
      print("deleteBool failed: $e");
    }
  }

  void fetchCheckNumber() async{
    startLoading();
    int total = 0;
    final shardSnapshots = await FirebaseFirestore.instance
        .collection('users').doc(id).collection('shards').get();
    for (var doc in shardSnapshots.docs) {
      total += (doc.data()['checkNumber'] as num? ?? 0).toInt();
    }
    this.checkNumber = total;
    endingLoading();
    notifyListeners();
  }

  void fetchCheckerNumber() async{
    startLoading();
    int total = 0;
    final shardSnapshots = await FirebaseFirestore.instance
        .collection('users').doc(id).collection('shards').get();
    for (var doc in shardSnapshots.docs) {
      total += (doc.data()['checkerNumber'] as num? ?? 0).toInt();
    }
    this.checkerNumber = total;
    endingLoading();
    notifyListeners();
  }

  void fetchReUser() async{
    _userSubscription?.cancel();
    _userSubscription =
        FirebaseFirestore.instance.collection('users').doc(id).snapshots().listen((snapshot) async {
          if(_isDisposed) return;
          final data = snapshot.data();
          this.name = data?['name'];
          this.username = data?['username'];
          int totalCheck = 0;
          int totalChecker = 0;
          final shardSnapshots = await FirebaseFirestore.instance
              .collection('users').doc(id).collection('shards').get();
          for (var doc in shardSnapshots.docs) {
            totalCheck += (doc.data()['checkNumber'] as num? ?? 0).toInt();
            totalChecker += (doc.data()['checkerNumber'] as num? ?? 0).toInt();
          }
          this.checkNumber = totalCheck;
          this.checkerNumber = totalChecker;
          this.sub = data?['sub'];
          this.url1 = data?['url1'];
          this.url2 = data?['url2'];
          this.icon = data?['icon'];
          this.private = data?['private'];
          notifyListeners();
        });
  }

  Future<bool?> determineallowRoomRequestFetch(openlimit,userid,roomid) async{
    final uid = FirebaseAuth.instance.currentUser!.uid;
    try{
      if(openlimit == ''){
        return null;
      }else{
        final datas = await FirebaseFirestore.instance
            .collection('users')
            .doc(userid)
            .collection('hostRoom')
            .doc(roomid)
            .collection('allowMember')
            .doc(uid)
            .get();
        // ★ ドキュメントが存在するか確認してからデータを取得する
        if (datas.exists) {
          final data = datas.data();
          if (data != null && data.containsKey('allowinfo')) {
            return data['allowinfo']['bool'];
          }
          return null;
        }
      }
    }catch (e) {
      print(e);
      print('Error in determineallowRoomRequestFetch');
      return null;
    }
  }

  Future fetchRoomList() async{
    if(reFetchListBool == true){
      reFetchListBool = false;
    }else{
      startLimitCount = 4;
    }
    if (startLimitCount == null) return;

    if (startLimitCount! <= 0) {
      print("fetchRoomList: startLimitCountが0以下($startLimitCount)のため、処理を中断します。");
      list.clear();
      roomListNullCheck = true;
      notifyListeners();
      return;
    }

    final QuerySnapshot<Map<String, dynamic>> snapshots =
    await FirebaseFirestore.instance
        .collection('users').doc(id)
        .collection('hostRoom')
        .orderBy('date', descending: true)
        .where('delete',isEqualTo: false)
        .limit(startLimitCount!).get();
    list.clear();

    final List<Future<Map<String, dynamic>>> futureListItems = snapshots.docs.map((doc) async {
      final data = doc.data();
      final makeroom = data['makeroom'] as Map<String, dynamic>;

      final requestStatus = await determineallowRoomRequestFetch(makeroom['openlimit'], id, makeroom['id']);

      return {
        'delete': data['delete'],
        'date': data['date'],
        'id': makeroom['id'],
        'roomname': makeroom['roomname'],
        'roomsub': makeroom['roomsub'],
        'roompassword': makeroom['roompassword'],
        'openmode': makeroom['openmode'],
        'openlimit': makeroom['openlimit'],
        'plan': makeroom['plan'],
        'queCount': makeroom['queCount'],
        'peopleCount': makeroom['peopleCount'],
        'cap': makeroom['cap'],
        'requestRoomBool': requestStatus,
      };
    }).toList();

    final resolvedListItems = await Future.wait(futureListItems);
    list.addAll(resolvedListItems);
    if(snapshots.docs.isNotEmpty){
      lastDoc = snapshots.docs.last;
    }
    final countResult = await FirebaseFirestore.instance
        .collection('users').doc(id)
        .collection('hostRoom')
        .where('delete',isEqualTo: false)
        .count().get();
    dataCount = countResult.count;
    if(list.isEmpty){
      roomListNullCheck = true;
    }
    notifyListeners();
  }

  Future fetchReRoomList() async{
    if (lastDoc == null) return;
    final QuerySnapshot<Map<String, dynamic>> snapshots =
    await FirebaseFirestore.instance
        .collection('users').doc(id)
        .collection('hostRoom')
        .orderBy('date', descending: true)
        .where('delete',isEqualTo: false)
        .startAfterDocument(lastDoc).limit(limitCount).get();
    List<RoomInfo>? roominfo = snapshots.docs.map((DocumentSnapshot document) {
      Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
      final Map<String, dynamic> makeroom =  data['makeroom'];
      final Timestamp date = data['date'];
      this.roomid = makeroom['id'];
      list.add({
        'delete':data['delete'], 'date': date, 'id': makeroom['id'], 'roomname': makeroom['roomname'], 'roomsub': makeroom['roomsub'],
        'roompassword': makeroom['roompassword'], 'openmode': makeroom['openmode'], 'openlimit': makeroom['openlimit'], 'plan':makeroom['plan'],
        'queCount': makeroom['queCount'], 'peopleCount': makeroom['peopleCount'], 'cap':makeroom['cap'],
      });
      return RoomInfo(
        data['delete'], date, makeroom['id'], makeroom['roomname'], makeroom['roomsub'], makeroom['roompassword'], makeroom['openmode'],
        makeroom['openlimit'], makeroom['plan'], makeroom['queCount'], makeroom['peopleCount'], makeroom['cap'],
      );
    }).toList();
    this.roominfo = roominfo;
    if(snapshots.docs.isNotEmpty) {
      lastDoc = snapshots.docs.last;
    }
    notifyListeners();
  }

  Future addAllowQueRequestUser(myid,roomid,queid) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snapshot = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final data = snapshot.data();
    final username = data?['username'];
    final doc = FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid)
        .collection('allowMember').doc(uid);
    await doc.set({
      'allowinfo': { 'username': username, 'id': doc.id, 'bool': false, }
    });
  }

  Future checkuser(private) async{
    final DocumentSnapshot<Map<String, dynamic>> mySnapshots =
    await FirebaseFirestore.instance.collection('users').doc(id).get();
    final mydata = mySnapshots.data();
    this.followNumber = null;
    this.myCheckNumber = mydata?['checkNumber'] == null ? 0 : mydata?['checkNumber'];
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final QuerySnapshot<Map<String, dynamic>> snapshots =
    await FirebaseFirestore.instance
        .collection('users').doc(uid).collection('check').where('id',arrayContains: id).get();
    List<prewwww>? Prewwww = snapshots.docs.map((DocumentSnapshot document) {
      Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
      final List id = data['id'];
      final number = data['number'];
      followDataCount = id.length;
      followNumber = number;
      return prewwww(id);
    }).toList();
    this.Prewwww = Prewwww;
    if(followNumber == null){
      this.checkbool = false;
    }else{
      this.checkbool = true;
    }
  }

  Future addAllowRoomRequestUser(String? myid, String? roomid, String? id) async {
    if(myid == null || roomid == null || id == null) return;
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final snapshot = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      final data = snapshot.data();
      final username = data?['username'];
      final doc = FirebaseFirestore.instance.collection('users').doc(id).collection('hostRoom').doc(roomid).collection('allowMember').doc(myid);
      await doc.set({
        'allowinfo': { 'username': username, 'id': myid, 'bool': false, }
      });
    } catch (e) {
      print("addAllowRoomRequestUser failed: $e");
    }
  }

  Future allowRoomRequestFetch(roomid) async{
    startLoading();
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snapshot = await FirebaseFirestore.instance
        .collection('users').doc(id)
        .collection('hostRoom').doc(roomid)
        .collection('allowMember').doc(uid).get();
    final data = snapshot.data();
    if(data == null){
      requestRoomBool = null;
    }else{
      requestRoomBool = data['allowinfo']['bool'];
    }
    endingLoading();
    notifyListeners();
  }

  Future allowQueRequestFetch(roomid, queid) async{
    startLoading();
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snapshot = await FirebaseFirestore.instance
        .collection('users').doc(id)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid)
        .collection('allowMember').doc(uid).get();
    final data = snapshot.data();
    if(data == null){
      requestRoomBool = null;
    }else{
      requestRoomBool = data['allowinfo']['bool'];
    }
    endingLoading();
    notifyListeners();
  }
}