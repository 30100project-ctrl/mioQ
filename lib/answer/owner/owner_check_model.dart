import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:qganizer/domain/allowlist.dart';
import 'package:qganizer/domain/quecontentinfo.dart';
import 'package:qganizer/domain/voteinfo.dart';
import 'package:qganizer/domain/wordguessinfo.dart';

import '../../domain/owneranswerinfo.dart';

class OwnerCheckModel extends ChangeNotifier{

  OwnerCheckModel({
    required this.myid,
    required this.roomid,
    required this.queid,
    required this.myname,
    required this.title,
  });
  final String? myid;
  final String? roomid;
  final String? queid;
  final String? myname;
  final String? title;

  List? makeroom;
  String? roomsub;
  String? roompassword;

  String? openmode;
  String? openlimit;
  String? playerPoint;
  String? playerRank;
  String? tokenText;

  String? plan;
  int? queCount;
  int? queLimit;
  int? peopleCount;
  int? peopleLimit;
  int? cap;
  List guessList = [];

  List<VoteInfo>? voteinfo;
  List<AllowList>? allowList;
  List<WordGuessInfo>? wordguessinfo;
  List<QueContentInfo>? quecontentinfo;
  List<OwnerAnswerInfo>? owneranswerinfo;
  List list = [];
  List list2 = [];
  List ids = [];
  List ids2 = [];
  List voteList = [];
  List answerLists = [];
  List queFinishBoolList = [1,2,3,4,6,7,8,10,11,13,15,17,19,20,25];

  DateTime nowtime = DateTime.now(); //引数に現在日時

  bool isLoading = false;
  bool finhandIsLoading = false;
  bool finhandMessagingIsLoading = false;
  bool finishBool = false;

  void startLoading(){
    isLoading = true;
    notifyListeners();
  }

  Future endingLoading() async{
    isLoading = false;
    notifyListeners();
  }

  bool _isDisposed = false; // ★ disposeされたかどうかのフラグ

  void dispose() {
    _isDisposed = true; // ★ dispose時にフラグを立てる
    super.dispose();
  }

  // ★ notifyListeners を呼び出す前にフラグを確認するラッパーメソッド (オプション)
  void _safeNotifyListeners() {
    if (!_isDisposed) {
      notifyListeners();
    } else {
      debugPrint("QueMakeCheckModel is disposed. Skipping notifyListeners.");
    }
  }

  // ★ 他のメソッドで notifyListeners を呼ぶ箇所も同様に修正するか、safeNotifyListeners を使う
  void setIsLoading(bool isLoading) {
    if (!_isDisposed) { // 例: ローディング状態変更時
      this.isLoading = isLoading;
      _safeNotifyListeners(); // または直接 if (!_isDisposed) notifyListeners();
    }
  }

  final _localNotifications = FlutterLocalNotificationsPlugin();
  void fetchUser() async{
    final QuerySnapshot snapshot2 =
    await FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid).collection('queList')
        .orderBy('count').get();

    List<VoteInfo>? voteinfo = snapshot2.docs.map((DocumentSnapshot document) {
      Map<String, dynamic> data = document.data() as Map<String, dynamic>;
      final Map<String, dynamic> makeque =  data['makecontent'];
      final contentItems = makeque['contentList'];
      var map =
      contentItems != null ?
      Map.fromIterable(
        contentItems,
        key: (v) => v.toString(),
        value: (v) => false,
      ):
      null;
      list.add({
        'date': makeque['date'],
        'id': makeque['id'],
        'type': makeque['type'],
        'title': makeque['title'],
        'truePoint': makeque['truePoint'],
        'falsePoint': makeque['falsePoint'],
        'contentList':map,
        'carful': makeque['carful'],
        'answer': makeque['answer'],
        'voteCOunt':makeque['voteCount'],
      });
      return VoteInfo(
          makeque['date'],
          makeque['id'],
          makeque['type'],
          makeque['title'],
          makeque['truePoint'],
          makeque['falsePoint'],
          makeque['contentList'],
          makeque['carful'],
          makeque['answer'],
        makeque['voteCount'],
      );
    }).toList();
    this.voteinfo = voteinfo;
    notifyListeners();
  }

  void fetchVote(contentId) async{
    final QuerySnapshot snapshot2 =
    await FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid)
        .collection('queList').doc(contentId)
        .collection('vote').orderBy('guessCount' ,descending: true).limit(3)
        .get();

    List<WordGuessInfo>? wordguessinfo = snapshot2.docs.map((DocumentSnapshot document) {
      Map<String, dynamic> data = document.data() as Map<String, dynamic>;
      voteList.add({
        'guessId':data['guessId'],
        'guessData':data['guessData'],
        'guessCount':data['guessCount'],
      });
      return WordGuessInfo(
        data['guessId'],data['guessData'],data['guessCount'],
      );
    }).toList();
    this.wordguessinfo = wordguessinfo;
    notifyListeners();
  }

  Future makemessage() async {

    if (finhandMessagingIsLoading) {
      debugPrint("Notification process (makemessage) is already in progress.");
      return;
    }
    finhandMessagingIsLoading = true;
    _safeNotifyListeners();


    final String? currentUserId = FirebaseAuth.instance.currentUser?.uid;
    if (currentUserId == null) {
      debugPrint("Error: Current user is not logged in.");
      finhandMessagingIsLoading = false;
      _safeNotifyListeners();
      return;
    }

    // キューのタイトルとルーム名がセットされているか確認 (通知メッセージに使われるため)
    final String notificationTitle = 'キュー：${this.title ?? "未設定"}';
    final String notificationBody = 'の回答受付が締め切れられました。'; // 必要に応じて変更

    if (this.title == null || this.title!.isEmpty) {
      debugPrint("Warning: Que title is not set. Notification message might be incomplete.");
      // 必要に応じて、ここで処理を中断するか、デフォルトのタイトルを設定する
    }

    // 1. チェックしてくれているユーザーのIDをFirestoreから取得し、allCheckerUserIds に格納
    List<String> allCheckerUserIds = [];
    List<String> deleteUserIds = [];

    try {
      final QuerySnapshot<Map<String, dynamic>> checkerDocSnapshot =
      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUserId)
          .collection('hostRoom')
          .doc(roomid)
          .collection('que')
          .doc(queid)// 自分のID
          .collection('answeredUsers') // フォロワー(チェックしてくれている人)のIDが格納されているコレクション// ドキュメント命名規則に従う
          .get();

      List<AllowList>? allowlist = checkerDocSnapshot.docs.map((DocumentSnapshot document) {
        Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
        final Map<String, dynamic> makeroom = data['makeanswer'];
        final String id = makeroom['id'];
        allCheckerUserIds.add(id);
        return AllowList(
          id,);
      }).toList();
      this.allowList = allowlist;

      allCheckerUserIds = allCheckerUserIds.toSet().toList(); // 重複を除外
      allCheckerUserIds.remove(currentUserId);

      debugPrint("Fetched all checker user IDs: ${allCheckerUserIds.length} users -> $allCheckerUserIds");

    }  catch (e) {
      debugPrint("Error fetching checker user IDs: $e");
      finhandMessagingIsLoading = false;
      notifyListeners();
      return;
    }

    for (String id in allCheckerUserIds){
      final snapshots =
      await FirebaseFirestore.instance.collection('users').doc(id).get();
      final data = snapshots.data();
      final pushNumber = data?['pushNumber'];
      print('Id is $id,pushNumber is $pushNumber');
      if(queFinishBoolList.contains(pushNumber) == false){
        deleteUserIds.add(id);
        print('You could remove $id!');
      }
    }

    allCheckerUserIds.removeWhere((id) => deleteUserIds.contains(id));

    if (allCheckerUserIds.isEmpty) {
      debugPrint("No checker users found. No notifications will be sent.");
      finhandMessagingIsLoading = false;
      _safeNotifyListeners();
      return;
    }

    // 2. Cloud Function を呼び出して通知を送信
    try {
      print(allCheckerUserIds);
      final HttpsCallable callable = functions.httpsCallable('sendNotificationToUsers'); // 作成したCloud Function名
      final HttpsCallableResult result = await callable.call(<String, dynamic>{
        'targetUserIds': allCheckerUserIds, // 通知対象のユーザーIDのリスト
        'title': notificationTitle,
        'body': notificationBody,
        // 必要に応じて、ルームIDやキューIDなどの追加情報を渡す
        // 'roomId': this.id,
        // 'queId': this.queid,
      });

      debugPrint('Cloud Function result: ${result.data}');
      // result.data には Cloud Function から返された情報 (例: { success: true, successCount: X, failureCount: Y }) が入る

      if (result.data?['success'] == true) {
        debugPrint('Notifications sent successfully via Cloud Function. Success count: ${result.data?['successCount']}, Failure count: ${result.data?['failureCount']}');
      } else {
        debugPrint('Cloud Function reported an issue or no notifications sent: ${result.data?['message']}');
      }

    } catch (e) {
      debugPrint("Error calling Cloud Function 'sendNotificationToUsers': $e");
      if (e is FirebaseFunctionsException) {
        debugPrint("FirebaseFunctionsException details: Code: ${e.code}, Message: ${e.message}, Details: ${e.details}");
      }
    } finally {
      finhandMessagingIsLoading = false;
      _safeNotifyListeners();
      debugPrint("makemessage process finished.");
    }

  }

  Future removeque() async {
    startLoading();
    final uid = FirebaseAuth.instance.currentUser!.uid;
    // final DocumentSnapshot<Map<String, dynamic>> snapshots =
    // await FirebaseFirestore.instance
    //     .collection('users').doc(uid)
    //     .collection('hostRoom').doc(roomid)
    //     .collection('que').doc(queid).get();
    // final data = snapshots.data();
    // final fiveCountPushId = data?['5CountPushId'];
    // final pushId = data?['pushId'];

    final doc = FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid);
    await doc.update({
      'delete': true,
    },);
  }

  Future saveremoveque() async {

    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('hostRoom').doc(roomid)
        .collection('save').doc(queid);
    await doc.update({
      'delete': true,
    },);
  }

  Future finhand() async {
    finhandIsLoading = true;
    final doc = FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid);

    await doc.update({
      'date': nowtime,
      'makeque.finhand':true,
    },);

    final QuerySnapshot<Map<String, dynamic>> snapshot2 =
    await FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid).collection('answeredUsers').get();
    List<AllowList>? allowlist = snapshot2.docs.map((DocumentSnapshot document) {
      Map<String, dynamic> data = document.data() as Map<String, dynamic>;
      final Map<String, dynamic> makeanswer =  data['makeanswer'];
      ids.add(
        makeanswer['id'],
      );
      ids.remove(myid);
      return AllowList(
        makeanswer['id'],
      );
    }).toList();
    this.allowList = allowlist;

    notifyListeners();
  }

  final functions = FirebaseFunctions.instanceFor(region: 'us-central1');
   void push(token,id){
       try {
         final HttpsCallable callable = functions.httpsCallable('pushtalk');
         callable.call({
           'title': '${myname}が キュー：${title} ',
           'body': 'の回答を締め切りました。',
           'token': token
         });
         // 関数を呼び出し、引数を渡す
         if(ids.isEmpty){
           finhandIsLoading = false;
         }
       } catch (e) {
         print('エラ: $e'); // エラーハンドリング
       }
  }

  Future timesetCancel(myid,roomid,queid) async {
    final doc = FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid);

    await doc.update({
      'cancel':true,
      'fin': FieldValue.delete(),
      'timeset': FieldValue.delete(),
    },);
  }
}