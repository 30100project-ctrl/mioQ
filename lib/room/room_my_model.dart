import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/queinfo.dart';
import 'package:qganizer/domain/quelistinfo.dart';
import 'package:qganizer/domain/rankinfo.dart';
import 'package:qganizer/domain/yourrankinfo.dart';

class RoomMyModel extends ChangeNotifier{

  RoomMyModel({
    required this.id,
  });
  final String id;

  List? makeroom;

  String? roomname;
  String? roomsub;
  String? roompassword;
  bool? delete;

  String? openmode;
  String? openlimit;
  String? playerPoint;
  String? playerRank;
  String? newOrNow;

  String? plan;
  int? queCount;
  int? queLimit;
  int? peopleCount;
  int? peopleLimit;
  int? cap;
  int? startLimitCount;
  int limitCount = 4;
  int? dataCount;
  String? rankid;
  String? rankplan;
  Timestamp? ranknow;
  String? rankname;

  Timestamp? now;

  List<RankInfo>? rankinfo;
  List<QuesInfo>? queinfo;
  List<YourRankInfo>? yourrankinfo;
  List<QueListInfo>? quelistinfo;
  List list = [];
  List rankInfoList = [];
  Map quelist = {};
  List rankList = [];

  int rank = 0;
  DateTime nowtime = DateTime.now(); //引数に現在日時

  bool disposeBool = false;
  bool isLoading = false;
  bool reFetchListBool = false;
  bool? queListNullCheck;
  bool? requestBool;
  bool? myNowBool;

  bool isLoadingMore = false;
  bool hasMore = true;

  var lastDoc;
  String? lastId;
  void startLoading(){
    isLoading = true;
  }

  void endingLoading(){
    isLoading = false;
  }

  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true; // モデルが破棄される際にフラグを立てる
    super.dispose();
  }

  // ★★★★★【修正点 2】★★★★★
  // 安全に `notifyListeners` を呼び出すためのヘルパーメソッドを作成します。
  void _safeNotifyListeners() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }


  Future<void> initializeData() async {
    isLoading = true;
    _safeNotifyListeners();

    try {
      await getNowTime();
      // ★★★★★【最終・完全・決定版修正】★★★★★
      // 各非同期処理の後に、モデルが破棄されていないかチェックします。
      // もし破棄されていれば、後続の処理を中断してメソッドを抜けます。
      if (_isDisposed) return;

      await fetchUser();
      if (_isDisposed) return;
      await fetchQueList(id);

    } catch (e) {
      if (!_isDisposed) {
        print('Error initializing data: $e');
      }
    } finally {
      if (!_isDisposed) {
        isLoading = false;
        _safeNotifyListeners();
      }
    }
  }

  Future getNowTime() async{
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = FirebaseFirestore.instance.collection('users').doc(uid);
    await doc.set({
      'now':FieldValue.serverTimestamp(),
    },
      SetOptions(merge: true),);

    final DocumentSnapshot<Map<String, dynamic>> snapshotNowTimes =
    await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final data = snapshotNowTimes.data();
    this.now = data?['now'];
    notifyListeners();
  }

  Future NowCheck(queid) async{
    final uid = FirebaseAuth.instance.currentUser!.uid;
    startLoading();
    final snapshots =
    await FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('hostRoom').doc(id)
        .collection('que').doc(queid)
        .collection('answeredUsers').doc(uid).snapshots();
    snapshots.listen((snapshot){
      final data = snapshot.data();
      if(data == null){
        myNowBool = false;
      }else{
        myNowBool = true;
      }
    });
    notifyListeners();
  }

  Future<String> determineNewOrNowStatus(String queId, String? openLimit) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return 'new'; // ユーザーがいない場合はデフォルトで 'new' (またはエラー処理)
    }

    try {
      final docSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid) // 主催者のUID
          .collection('hostRoom')
          .doc(id) // ルームID
          .collection('que')
          .doc(queId)
          .collection('answeredUsers')
          .doc(uid)
          .get();

      if (docSnapshot.exists) {
        return 'now'; // answeredUsers にドキュメントが存在すれば 'now'
      } else {
        return 'new'; // 存在しなければ 'new'
      }
    } catch (e) {
      print('Error in determineNewOrNowStatus for queId $queId: $e');
      return 'new';
    }
  }

  // ★ 修正：分散カウンターから合計人数を算出する内部メソッド
  Future<int> _getShardCount(String queId) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    int total = 0;
    final shardSnapshots = await FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('hostRoom').doc(id)
        .collection('que').doc(queId)
        .collection('shards').get();
    for (var doc in shardSnapshots.docs) {
      total += (doc.data()['peopleCount'] as num? ?? 0).toInt();
    }
    return total;
  }

  Future fetchUser() async{
    startLoading();
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snapshots =
    await FirebaseFirestore.instance.collection('users').doc(uid)
        .collection('hostRoom').doc(id).snapshots();
    snapshots.listen((snapshot) {
      final data = snapshot.data();
      delete = data?['delete'];
      roomname = data?['makeroom']['roomname'];
      roomsub = data?['makeroom']['roomsub'];
      roompassword = data?['makeroom']['roompassword'];
      openmode = data?['makeroom']['openmode'];
      openlimit = data?['makeroom']['openlimit'];
      playerPoint = data?['makeroom']['playerPoint'];
      playerRank = data?['makeroom']['playerRank'];
      plan = data?['makeroom']['plan'];
      queCount = data?['makeroom']['queCount'];
      queLimit = data?['makeroom']['queLimit'];
      peopleCount = data?['makeroom']['peopleCount'];
      peopleLimit = data?['makeroom']['peopleLimit'];
      cap = data?['cap'];
    });

    final rankSnapshots =
    await FirebaseFirestore.instance.collection('users').doc(uid)
        .collection('hostRoom').doc(id).collection('rank')
        .orderBy('now',descending: true).limit(1).get();
    List<RankInfo>? rankinfo = rankSnapshots.docs.map((DocumentSnapshot document) {

      Map<String, dynamic> data = document.data() as Map<String, dynamic>;
      final Map<String, dynamic> makerank =  data['makerank'];
      rankid = makerank['id'];
      rankplan = makerank['plan'];
      ranknow = makerank['now'];
      rankname = makerank['rankname'];
      rankInfoList.add({
        'id': makerank['id'],
        'openmode': makerank['openmode'],
        'openlimit': makerank['openlimit'],
        'plan':makerank['plan'],
        'rankPassword': makerank['rankPaasword'],
        'rankname':makerank['rankname'],
        'now':makerank['now'],
      });
      return RankInfo(
        makerank['id'],
        makerank['openmode'],
        makerank['openlimit'],
        makerank['plan'],
        makerank['rankPaasword'],
        makerank['rankname'],
        makerank['now'],
      );
    }).toList();
    this.rankinfo = rankinfo;
    endingLoading();

  }

  Future fetchQueList(id) async{

    if (reFetchListBool == true) {
      reFetchListBool = false;
      // startLimitCount は既に設定されているはず
    } else {
      list.clear(); // 新規取得時はリストをクリア
      queinfo?.clear(); // quesinfo もクリア
      startLimitCount = 4; // 初回読み込みのアイテム数
      lastDoc = null; // lastDoc もリセット
    }

    final uid2 = FirebaseAuth.instance.currentUser!.uid;
    final QuerySnapshot<Map<String, dynamic>> snapshot2 =
    await FirebaseFirestore.instance
        .collection('users').doc(uid2)
        .collection('hostRoom').doc(id)
        .collection('que')
        .orderBy('date', descending: true)
        .where('delete',isEqualTo: false)
        .limit(startLimitCount!)
        .get();


    final List<Future<Map<String, dynamic>>> futureListItems = snapshot2.docs.map((DocumentSnapshot document) async {
      Map<String, dynamic> data = document.data() as Map<String, dynamic>;
      final Map<String, dynamic> makeque = data['makeque'];
      final Timestamp date = data['date'];
      final String id = data['id'];
      final String? openLimit = makeque['openlimit']; // openlimit を取得

      // ★ 修正：分散カウンターから最新の参加人数を取得
      final int latestPeopleCount = await _getShardCount(id);
      // 各アイテムの new/now ステータスを決定
      final String newOrNowStatus = await determineNewOrNowStatus(id, openLimit);

      return { // Map形式で返す
        'icon': makeque['icon'],
        'date': date,
        'startTime': makeque['starttime'],
        'endTime': makeque['endtime'],
        'title': makeque['title'],
        'sub': makeque['sub'],
        'id': id,
        'quepassword': makeque['quepassword'],
        'openmode': makeque['openmode'],
        'openlimit': openLimit,
        'plan': '',
        'queCount': makeque['queCount'],
        'peopleCount': latestPeopleCount, // ★ 修正
        'peopleLimit': makeque['peopleLimit'], // ★ 修正
        'cap': makeque['cap'],
        'fin': data['fin'],
        'finhand': makeque['finhand'],
        'timeset': data['timeset'],
        'cancel': data['cancel'],
        'delete': data['delete'],
        'newOrNow': newOrNowStatus, // ★ newOrNow の結果を追加
      };
    }).toList();

    // 全ての new/now ステータス取得処理が終わるのを待つ
    final List<Map<String, dynamic>> resolvedListItems = await Future.wait(futureListItems);
    list.addAll(resolvedListItems); // 結果をリストに追加

    // QuesInfo にも同様に newOrNow を含める場合
    this.queinfo = resolvedListItems.map((itemData) {
      return QuesInfo(
        itemData['icon'],
        itemData['date'],
        itemData['startTime'],
        itemData['endTime'],
        itemData['title'],
        itemData['sub'],
        itemData['id'],
        itemData['openmode'],
        itemData['plan'],
        itemData['queCount'],
        itemData['peopleCount'],
        itemData['cap'],
        itemData['fin'],
        itemData['finhand'],
        itemData['timeset'],
        itemData['cancel'] != null ? true : false,
        itemData['delete'],
        itemData['newOrNow'], // ★ QuesInfo のコンストラクタにも追加 (QuesInfoクラスの定義も変更が必要)
      );
    }).toList();
    notifyListeners();
    if(snapshot2.docs.isNotEmpty){
      lastDoc = snapshot2.docs.last;
    }

    await FirebaseFirestore.instance
        .collection('users').doc(uid2)
        .collection('hostRoom').doc(id)
        .collection('que')
        .orderBy('date', descending: true)
        .where('delete',isEqualTo: false)
        .count().get().then((value) {
      dataCount = value.count;
    });
    if(list.isEmpty){
      queListNullCheck = true;
    }
    notifyListeners();
  }

  Future fetchReQueList(id) async{
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final QuerySnapshot<Map<String, dynamic>> snapshot2 =
    await FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('hostRoom').doc(id)
        .collection('que')
        .orderBy('date', descending: true)
        .where('delete',isEqualTo: false)
        .startAfterDocument(lastDoc).limit(limitCount).get();
    final List<Future<Map<String, dynamic>>> futureListItems = snapshot2.docs.map((DocumentSnapshot document) async {
      Map<String, dynamic> data = document.data() as Map<String, dynamic>;
      final Map<String, dynamic> makeque = data['makeque'];
      final Timestamp date = data['date'];
      final String id = data['id'];
      final String? openLimit = makeque['openlimit']; // openlimit を取得

      // ★ 修正：分散カウンターから最新の参加人数を取得
      final int latestPeopleCount = await _getShardCount(id);
      // 各アイテムの new/now ステータスを決定
      final String newOrNowStatus = await determineNewOrNowStatus(id, openLimit);

      return { // Map形式で返す
        'icon': makeque['icon'],
        'date': date,
        'startTime': makeque['starttime'],
        'endTime': makeque['endtime'],
        'title': makeque['title'],
        'sub': makeque['sub'],
        'id': id,
        'quepassword': makeque['quepassword'],
        'openmode': makeque['openmode'],
        'openlimit': openLimit,
        'plan': '',
        'queCount': makeque['queCount'],
        'peopleCount': latestPeopleCount, // ★ 修正
        'peopleLimit': makeque['peopleLimit'], // ★ 修正
        'cap': makeque['cap'],
        'fin': data['fin'],
        'finhand': makeque['finhand'],
        'timeset': data['timeset'],
        'cancel': data['cancel'],
        'delete': data['delete'],
        'newOrNow': newOrNowStatus, // ★ newOrNow の結果を追加
      };
    }).toList();

    // 全ての new/now ステータス取得処理が終わるのを待つ
    final List<Map<String, dynamic>> resolvedListItems = await Future.wait(futureListItems);
    list.addAll(resolvedListItems); // 結果をリストに追加

    // QuesInfo にも同様に newOrNow を含める場合
    this.queinfo = resolvedListItems.map((itemData) {
      return QuesInfo(
        itemData['icon'],
        itemData['date'],
        itemData['startTime'],
        itemData['endTime'],
        itemData['title'],
        itemData['sub'],
        itemData['id'],
        itemData['openmode'],
        itemData['plan'],
        itemData['queCount'],
        itemData['peopleCount'],
        itemData['cap'],
        itemData['fin'],
        itemData['finhand'],
        itemData['timeset'],
        itemData['cancel'] != null ? true : false,
        itemData['delete'],
        itemData['newOrNow'], // ★ QuesInfo のコンストラクタにも追加 (QuesInfoクラスの定義も変更が必要)
      );
    }).toList();
    notifyListeners();
    if(snapshot2.docs.isNotEmpty){
      lastDoc = snapshot2.docs.last;
    }
    notifyListeners();
  }
  Future fetchRank(rankid) async{
    final uid3 = FirebaseAuth.instance.currentUser!.uid;
    makeRankList(rankid);
    final Stream<QuerySnapshot<Map<String, dynamic>>> snapshot2 =
    await FirebaseFirestore.instance
        .collection('users').doc(uid3)
        .collection('hostRoom').doc(id)
        .collection('rank').doc(rankid)
        .collection('rankList')
        .orderBy('point', descending: true).limit(3).snapshots();

    snapshot2.listen((snapshot) {
      List<YourRankInfo>? yourrankinfo = snapshot.docs.map((DocumentSnapshot document) {

        Map<String, dynamic> data = document.data() as Map<String, dynamic>;
        final Map<String, dynamic> yourrank =  data['yourrank'];
        final int? point = data['point'];
        rank += 1;
        rankList.add({
          'point': point,
          'id': yourrank['id'],
          'name': yourrank['name'],
          'rank': rank
        });
        return YourRankInfo(
            point,yourrank['id'],yourrank['name'],rank
        );
      }).toList();
      this.yourrankinfo = yourrankinfo;
      rank = 0;
    });
    notifyListeners();
  }
  Future makeRankList(rankid)async{
    final uid4 = FirebaseAuth.instance.currentUser!.uid;
    final Stream<QuerySnapshot<Map<String, dynamic>>> snapshot2 =
    await FirebaseFirestore.instance
        .collection('users').doc(uid4)
        .collection('hostRoom').doc(id)
        .collection('rank').doc(rankid)
        .collection('queList').snapshots();

    snapshot2.listen((snapshot) {
      List<QueListInfo>? quelistinfo = snapshot.docs.map((DocumentSnapshot document) {

        Map<String, dynamic> data = document.data() as Map<String, dynamic>;
        final Map<String, dynamic> makequelist =  data['makequelist'];
        quelist.addAll({
          makequelist['title']:makequelist['id']
        });
        return QueListInfo(
            makequelist['title'],makequelist['id']
        );
      }).toList();
      this.quelistinfo = quelistinfo;
      rank = 0;
    });
    notifyListeners();
  }

  Future NewOrNowCheck(roomid,queid) async{
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snapshots =
    await FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid)
        .collection('answeredUsers').doc(uid).snapshots();
    snapshots.listen((snapshot) {
      final data = snapshot.data();
      if(data == null){
        newOrNow = 'new';
      }else{
        newOrNow = 'now';
      }
    });
    notifyListeners();
    //  これ消したらvisible行かれて見えなくなるから絶対消すな
  }

}