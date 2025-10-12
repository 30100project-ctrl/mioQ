import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/queinfo.dart';

import '../../domain/roominfo.dart';

class RankMakeQueModel extends ChangeNotifier{

  RankMakeQueModel({
   required this.roomid,
});
  final String? roomid;

  List? makeroom;

  String? rankname;
  String? roomsub;
  String? roompassword;

  String? openmode;
  String? openlimit;
  String? playerPoint;
  String? playerRank;

  String? plan;
  int? queCount;
  int? queLimit;
  int? peopleCount;
  int? peopleLimit;
  int? cap;
  int? startLimitCount;
  int limitCount = 4;
  int? dataCount;

  List<QuesInfo>? queinfo;
  List list = [];

  DateTime nowtime = DateTime.now(); //引数に現在日時

  bool isLoading = false;
  bool reFetchListBool = false;
  bool? queListNullCheck;

  var lastDoc;

  void startLoading(){
    isLoading = true;
    notifyListeners();
  }

  void endingLoading(){
    isLoading = false;
    notifyListeners();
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
          .doc(uid) // homeid はモデルのプロパティとしてアクセス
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
      queinfo?.clear(); // quesinfo もクリア
      startLimitCount = 4; // 初回読み込みのアイテム数
      lastDoc = null; // lastDoc もリセット
    }

    final uid = FirebaseAuth.instance.currentUser!.uid;
    final QuerySnapshot<Map<String, dynamic>> snapshot2 =
    await FirebaseFirestore.instance
        .collection('users').doc(uid)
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
        'trueOrFalse': false, // ★ newOrNow の結果を追加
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

    // notifyListeners(); // initializeData または呼び出し元でまとめて通知

    if (snapshot2.docs.isNotEmpty) {
      lastDoc = snapshot2.docs.last;
    }

    // 全体のカウント取得 (これは変更なし)
    await FirebaseFirestore.instance
        .collection('users').doc(uid)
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

    notifyListeners();
  }

  Future fetchReQueList() async{
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final QuerySnapshot<Map<String, dynamic>> snapshot2 =
    await FirebaseFirestore.instance
        .collection('users').doc(uid)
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
        'trueOrFalse': false,  // ★ newOrNow の結果を追加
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
}