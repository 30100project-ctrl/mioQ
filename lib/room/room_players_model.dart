import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/allowlist.dart';
import 'package:qganizer/domain/queinfo.dart';
import 'package:qganizer/domain/rankinfo.dart';


class RoomPlayersModel extends ChangeNotifier{

  RoomPlayersModel({
    required this.homeid,
    required this.roomid,
  });
  final String? homeid;
  final String? roomid;

  List? makeroom;

  String? roomname;
  String? roomsub;
  String? roompassword;
  String? fullCheckId;

  Timestamp? now;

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

  bool? requestBool;
  bool reFetchListBool = false;
  bool? myNowBool;
  bool? queListNullCheck;
  bool? delete;

  List<QuesInfo>? quesinfo;
  List<RankInfo>? rankinfo;
  List list = [];
  List rankInfoList = [];
  List allowList = [];

  var lastDoc;
  String? lastId;
  DateTime nowtime = DateTime.now(); //引数に現在日時

  bool isLoading = true;

  void startLoading(){
    isLoading = true;
  }

  void endingLoading(){
    isLoading = false;
  }

  Future<void> initializeData() async { // 初期化処理をまとめる
    isLoading = true;
    notifyListeners(); // 初期ローディング開始を通知
    try {
      await getNowTime(); // まずサーバー時刻を取得
      await fetchUser();    // 次にユーザー情報を取得
      await fetchQueList(); // 最後にキューリストを取得 (この中で各アイテムのNewOrNowも解決できると理想)
    } catch (e) {
      // エラーハンドリング
      print('Error initializing data: $e');
    } finally {
      isLoading = false;
      notifyListeners(); // 全ての初期化完了を通知
    }
  }

  void NowCheck(openlimit,queid) async{
    startLoading();
    if(openlimit != ''){
      allowQueRequestFetch(homeid,roomid,queid);
    }
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snapshots =
    await FirebaseFirestore.instance
        .collection('users').doc(homeid)
        .collection('hostRoom').doc(roomid)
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

  Future fetchUser() async{
    startLoading();

    final snapshots =
    await FirebaseFirestore.instance.collection('users').doc(homeid)
        .collection('hostRoom').doc(roomid).snapshots();
    snapshots.listen((snapshot){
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
    await FirebaseFirestore.instance.collection('users').doc(homeid)
        .collection('hostRoom').doc(roomid).collection('rank')
        .orderBy('now',descending: true).limit(1).get();
      List<RankInfo>? rankinfo = rankSnapshots.docs.map((DocumentSnapshot document) {

        Map<String, dynamic> data = document.data() as Map<String, dynamic>;
        final Map<String, dynamic> makerank =  data['makerank'];
        final Timestamp date = data['now'];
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
      notifyListeners();
  }

  Future getNowTime() async{
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = FirebaseFirestore.instance.collection('users').doc(homeid);
    await doc.set({
      'now':FieldValue.serverTimestamp(),
    },
      SetOptions(merge: true),);

    final DocumentSnapshot<Map<String, dynamic>> snapshotNowTimes =
    await FirebaseFirestore.instance.collection('users').doc(homeid).get();
    final data = snapshotNowTimes.data();
    this.now = data?['now'];

  }

  Future<String> determineNewOrNowStatus(String queId, String? openLimit) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return 'new'; // ユーザーがいない場合はデフォルトで 'new' (またはエラー処理)
    }

    // openLimit に対する処理 (allowQueRequestFetch) はオプション。
    // new/now の判定に直接必要なければ、ここでは一旦除外してシンプルに。
    // if (openLimit != null && openLimit.isNotEmpty) {
    //   await allowQueRequestFetch(homeid, roomid, queId); // この関数の役割と戻り値も要確認
    // }

    try {
      final docSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(homeid) // homeid はモデルのプロパティとしてアクセス
          .collection('hostRoom')
          .doc(roomid) // roomid はモデルのプロパティとしてアクセス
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
      return 'new'; // エラー時はデフォルトで 'new' (または適切なエラーハンドリング)
    }
  }

  Future<void> fetchQueList() async {
    // isLoading = true; // initializeData で管理
    // notifyListeners(); // initializeData で管理

    if (reFetchListBool == true) {
      reFetchListBool = false;
      // startLimitCount は既に設定されているはず
    } else {
      list.clear(); // 新規取得時はリストをクリア
      quesinfo?.clear(); // quesinfo もクリア
      startLimitCount = 4; // 初回読み込みのアイテム数
      lastDoc = null; // lastDoc もリセット
    }

    final QuerySnapshot<Map<String, dynamic>> snapshot2 =
    await FirebaseFirestore.instance
        .collection('users').doc(homeid)
        .collection('hostRoom').doc(roomid)
        .collection('que')
        .orderBy('date', descending: true)
        .where('delete', isEqualTo: false)
        .limit(startLimitCount!)
        .get();

    // map のコールバックを async にして Future<QuesInfo> を返すようにする
    // その後、Future.wait で全ての Future が完了するのを待つ
    final List<Future<Map<String, dynamic>>> futureListItems = snapshot2.docs.map((DocumentSnapshot document) async {
      Map<String, dynamic> data = document.data() as Map<String, dynamic>;
      final Map<String, dynamic> makeque = data['makeque'];
      final Timestamp date = data['date'];
      final String id = data['id'];
      final String? openLimit = makeque['openlimit']; // openlimit を取得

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
        'peopleCount': makeque['peopleCount'],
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
    this.quesinfo = resolvedListItems.map((itemData) {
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

    // notifyListeners(); // initializeData または呼び出し元でまとめて通知

    if (snapshot2.docs.isNotEmpty) {
      lastDoc = snapshot2.docs.last;
    }

    // 全体のカウント取得 (これは変更なし)
    await FirebaseFirestore.instance
        .collection('users').doc(homeid)
        .collection('hostRoom').doc(roomid)
        .collection('que')
        .orderBy('date', descending: true)
        .where('delete', isEqualTo: false)
        .count().get().then((value) {
      dataCount = value.count;
      // notifyListeners(); // initializeData または呼び出し元でまとめて通知
    });

    if (list.isEmpty) {
      queListNullCheck = true;
    }
    // endingLoading(); // initializeData で管理
    // notifyListeners(); // initializeData で管理
  }

  Future addAllowQueinfo(myid,roomid,queid) async {

    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc =
    await FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid)
        .collection('allowMember').doc(uid);
    await doc.set({
      'allowinfo': {
        'id': uid,
        'bool': true,
      }
    });
  }

  Future<void> addAllowQueRequestUser(myid,roomid,queid) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final QuerySnapshot<Map<String, dynamic>> snapshot2 =
    await FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid)
        .collection('allowMember')
        .where('full',isEqualTo: false).get();

    List<AllowList>? allowlist = snapshot2.docs.map((DocumentSnapshot document) {
    fullCheckId = document.id;
      allowList.add({
        'id': fullCheckId,
      });
      return AllowList(
        fullCheckId
      );
    }).toList();
    this.allowList = allowlist;


    final doc = FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid)
        .collection('allowMember').doc(fullCheckId);
    await doc.set({
      'id': [uid,false]
    });
  }

  Future allowQueRequestFetch(myid,roomid,queid) async{
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snapshots =
    await FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid)
        .collection('allowMember').doc(uid).snapshots();
    snapshots.listen((snapshot){
      final data = snapshot.data();
      if(data == null){
        requestBool = null;
      }else{
        requestBool = data['allowinfo']['bool'];
      }
    });
    notifyListeners();
  }

  Future fetchReQueList() async{
    final QuerySnapshot<Map<String, dynamic>> snapshot2 =
    await FirebaseFirestore.instance
        .collection('users').doc(homeid)
        .collection('hostRoom').doc(roomid)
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
        'peopleCount': makeque['peopleCount'],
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
    this.quesinfo = resolvedListItems.map((itemData) {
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
  void NewOrNowCheck(openlimit,queid) async{
    startLoading();
    if(openlimit != ''){
      allowQueRequestFetch(homeid,roomid,queid);
    }
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snapshots =
    await FirebaseFirestore.instance
        .collection('users').doc(homeid)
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
  }
}
