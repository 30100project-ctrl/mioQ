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
  bool isError = false; // エラー表示用フラグ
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
    isError = false;
    startLoading(); // ここでisLoading = true
    try {
      // 10秒でタイムアウト設定
      await fetchUser().timeout(const Duration(seconds: 10));
      await fetchRoomList().timeout(const Duration(seconds: 10));
    } catch (e) {
      print('Error initializing data: $e');
      isError = true; // エラーダイアログのトリガー
    } finally {
      endingLoading(); // isLoading = false
    }
  }




  void startLoading(){ isLoading = true; safeNotifyListeners(); }
  void endingLoading() { isLoading = false; safeNotifyListeners(); }


  // --- メソッド ---

  Future<void> fetchUser() async {
    // Functionsで最新値を集計

    final doc = await FirebaseFirestore.instance.collection('users').doc(id).get();
    final data = doc.data();

    if (data == null) {
      deleteAcount = true;
      safeNotifyListeners();
      return;
    }

    this.name = data['name'];
    this.username = data['username'];
    this.checkNumber = (data['checkNumber'] as num? ?? 0).toInt();
    this.checkerNumber = (data['checkerNumber'] as num? ?? 0).toInt();
    this.sub = data['sub'];
    this.url1 = data['url1'];
    this.url2 = data['url2'];
    this.icon = data['icon'];
    this.private = data['private'];

    // フォロー状態の初期判定
    await checkuser(private);

    // リアルタイム監視の設定
    setupSubscriptions();
  }

  void setupSubscriptions() {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    // フォロー状態の監視
    _checkSubscription?.cancel();
    _checkSubscription = FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('check').where('id', arrayContains: id)
        .snapshots().listen((snapshot) {
      this.checkbool = snapshot.docs.isNotEmpty;
      _updateLockState();
    });

    // 鍵垢の承認状態の監視
    if (this.private == true) {
      _allowMemberSubscription?.cancel();
      _allowMemberSubscription = FirebaseFirestore.instance
          .collection('users').doc(id)
          .collection('allowMember').doc(uid)
          .snapshots().listen((snapshot) {
        if (!snapshot.exists) {
          requestUserBool = null;
        } else {
          requestUserBool = snapshot.data()?['allowinfo']?['bool'];
        }
        _updateLockState();
      });
    }
  }

  void _updateLockState() {
    if (checkbool == true || requestUserBool == true) {
      lock = false;
    } else {
      lock = (private == true);
    }
    safeNotifyListeners();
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

    startLoading();
    try {
      // セキュリティ向上のため Cloud Functions を呼び出し
      // 引数は targetId だけでOK（自分の情報はサーバー側で取得する）
      await functions.httpsCallable('requestFollowApproval').call({
        'targetId': targetId,
      });

      print("addAllowRequestUser (Functions) succeeded.");
      // requestUserBool は監視（Stream）によって自動的に false（承認待ち）に更新されます
    } catch (e) {
      print("addAllowRequestUser failed: $e");
      rethrow;
    } finally {
      endingLoading();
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
    this.checkNumber = total;
    endingLoading();
    notifyListeners();
  }

  void fetchCheckerNumber() async{
    startLoading();
    int total = 0;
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

  Future<void> fetchRoomList() async {
    startLimitCount = 4;

    final snapshots = await FirebaseFirestore.instance
        .collection('users').doc(id)
        .collection('hostRoom')
        .orderBy('date', descending: true)
        .where('delete', isEqualTo: false)
        .limit(startLimitCount!).get();

    list.clear();
    for (var doc in snapshots.docs) {
      final data = doc.data();
      final makeroom = data['makeroom'] as Map<String, dynamic>;

      // 承認が必要なルームかチェック
      final reqStatus = await determineallowRoomRequestFetch(makeroom['openlimit'], id, makeroom['id']);

      list.add({
        ...makeroom,
        'date': data['date'],
        'requestRoomBool': reqStatus,
      });
    }

    if (snapshots.docs.isNotEmpty) lastDoc = snapshots.docs.last;

    final countResult = await FirebaseFirestore.instance
        .collection('users').doc(id)
        .collection('hostRoom')
        .where('delete', isEqualTo: false).count().get();

    dataCount = countResult.count;
    roomListNullCheck = list.isEmpty;
    safeNotifyListeners();
  }

  // --- 追加読み込み ---
  Future<void> fetchReRoomList() async {
    if (lastDoc == null || isLoading) return;

    final snapshots = await FirebaseFirestore.instance
        .collection('users').doc(id)
        .collection('hostRoom')
        .orderBy('date', descending: true)
        .where('delete', isEqualTo: false)
        .startAfterDocument(lastDoc).limit(limitCount).get();

    for (var doc in snapshots.docs) {
      final data = doc.data();
      final makeroom = data['makeroom'] as Map<String, dynamic>;
      list.add({
        ...makeroom,
        'date': data['date'],
      });
    }

    if (snapshots.docs.isNotEmpty) lastDoc = snapshots.docs.last;
    safeNotifyListeners();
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

  void refreshUserStats() async {
    startLoading();
    try {
      await fetchUser();
    } catch (e) {
      isError = true;
    } finally {
      endingLoading();
    }
  }

  final myuid = FirebaseAuth.instance.currentUser!.uid;

// --- フェーズ3: 状態管理の隠蔽化ロジック ---

  Future<void> handleCheckAction(List idList) async {
    if (isLoading) return;

    // 最新の状態を判定
    bool isCurrentlyChecked = this.checkbool == true;
    bool isApproved = this.requestUserBool == true;
    bool isRequesting = this.requestUserBool == false;

    if (!isCurrentlyChecked && !isApproved && !isRequesting) {
      // 【未チェック・未申請状態からのアクション】
      await checkUser(this.id);
      if (this.requestUserBool == true) return;

      if (this.checkUserBool == false) {
        startLoading();
        try {
          if (this.private == true && this.requestUserBool == null) {
            await addAllowRequestUser(this.id);
            // requestUserBool は監視（Stream）によって自動的に false に更新される
          } else if (this.private == false) {
            await addcheckuser();
            // UI側のリスト操作をModelに隠蔽
            if (!idList.contains(this.id)) {
              idList.add(this.id);
            }
            this.checkerNumber++;
            this.checkbool = true;
          }
        } finally {
          endingLoading();
        }
      }
    } else if (isRequesting || (isApproved && !isCurrentlyChecked)) {
      // 【申請中（未承認）または承認済み未フォローからの解除】
      startLoading();
      try {
        await deleteBool(this.id);
        if (isApproved) {
          await deletecheckuser();
        }
        this.requestUserBool = null;
      } catch (e) {
        print("申請解除エラー: $e");
      } finally {
        endingLoading();
      }
    } else {
      // 【チェック済み(isCurrentlyChecked) からの解除】
      startLoading();
      try {
        await deletecheckuser();
        if (this.private == true) {
          await deleteBool(this.id);
        }

        // UI側のリスト操作をModelに隠蔽
        idList.remove(this.id);

        // Functionsの反映ラグを考慮
        await Future.delayed(const Duration(milliseconds: 500));
        await fetchUser();
      } catch (e) {
        print("解除エラー: $e");
      } finally {
        endingLoading();
      }
    }
  }
}