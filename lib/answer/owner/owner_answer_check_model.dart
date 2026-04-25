
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:qganizer/domain/allowlist.dart';
import 'package:qganizer/domain/answerinfo.dart';
import 'package:qganizer/domain/deletepushnotificationinfo.dart';
import 'package:qganizer/domain/deletepushnotificationinfo.dart';
import 'package:qganizer/domain/deletepushnotificationinfo.dart';
import 'package:qganizer/domain/deletepushnotificationinfo.dart';
import 'package:qganizer/domain/deletepushnotificationinfo.dart';
import 'package:qganizer/domain/followerinfo.dart';
import 'package:qganizer/domain/followinfo.dart';
import 'package:qganizer/domain/owneranswerinfo.dart';
import 'package:qganizer/domain/pre.dart';
import 'package:qganizer/domain/quecontentinfo.dart';
import 'package:qganizer/domain/wordguessinfo.dart';

import '../../domain/roominfo.dart';
import 'package:timezone/timezone.dart' as tz;

class OwnerAnswerCheckModel extends ChangeNotifier{

  OwnerAnswerCheckModel({
    required this.roomname,
    required this.openlimit,
    required this.myid,
    required this.roomid,
    required this.queid,
    required this.guessList,
    required this.title,
    required this.myname,
});

  //登録時に入るデータ
  String? roomname;
  String? openlimit;
  String? title;
  String? sub;
  String? myid;
  String? queid;
  String? roomid;
  String? voteid;
  String? myname;
  int? pushCount;
  int? peopleCount;
  var guessList;
  String? timezone;

  var toRemove = [];
  int? queLimit;
  var voteCount;
  int? voteCounter;

  String? guessId;
  String? guessData;
  int? guessCount;

  bool? now;
  bool? timeest;
  bool? cancel;
  bool? deleteCheckBool;
  bool? deletePush;
  bool? alreadyBool;
  Timestamp? time;
  String? answer;
  String? pushNotificationId;

  List<RoomInfo>? roominfo;
  List<AnswerInfo>? answerinfo;
  List<AllowList>? allowList;

  List ids = [];
  List ids2 = [];
  bool pushBool = false;


  List<QueContentInfo> ? quecontentinfo;
  List<WordGuessInfo> ? wordguessinfo;
  List<OwnerAnswerInfo>? owneranswerinfo;
  List<AllowList>? allowlist;
  List<deletePushNotificaionInfo>?deletepushnotificaioninfo;
  List queAnswerBoolList = [1,2,3,4,5,7,8,9,11,12,14,17,18,24];

  DateTime nowtime = DateTime.now();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  List list = [];//引数に現在日時
  List pushNotificationList = [];
  List pushNotificationList2 = [];
  List answerLists = [];
  int? element;

  bool isLoading = false;
  bool makeMessageIsLoading = false;
  bool timesetCancelBool = false;

  void startLoading(){
    isLoading = true;
    notifyListeners();
  }

  void endingLoading(){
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


  Future fetchpush(s) async{
    if (myid == null || roomid == null || queid == null) return;
    try {
      DateTime truncateToSecond() {
        return DateTime(
          s.year, s.month, s.day, s.hour, s.minute, s.second,
        );
      }
      print(truncateToSecond());
      final doc = await FirebaseFirestore.instance
          .collection('users').doc(myid)
          .collection('hostRoom').doc(roomid)
          .collection('que').doc(queid)
          .get();
      final data = doc.data();
      if(data?['pushNotificationId'] == null){
       alreadyBool = false;
       print("pushNotificationId isn't exist.alreadvBool is false."
           "make new deletePushNotification");
      }else if (data?['pushNotificationId'] != null){
        // this.pushNotificationId = data?['pushNotificationId'];
        // final doc2 =
        // await FirebaseFirestore.instance
        //     .collection('users').doc(myid)
        //     .collection('hostRoom').doc(roomid)
        //     .collection('que').doc(queid)
        //     .collection('deletePushNotification')
        //     .doc(pushNotificationId).get();
        // final data2 = doc2.data();
        // if(data2 == null){
        //   alreadyBool = true;
        // }else if(data2.isNotEmpty){
        //   alreadyBool = false;
        // }
        // print("pushNotificationId is exist.alreadvBool is true");

        DateTime truncateToSecond() {
          return DateTime(
            s.year, s.month, s.day, s.hour, s.minute, s.second,
          );
        }
        Timestamp createdAtTimestamp = Timestamp.fromDate(truncateToSecond());
        final QuerySnapshot<Map<String, dynamic>> snapshots =
        await FirebaseFirestore.instance
            .collection('users').doc(myid)
            .collection('hostRoom').doc(roomid)
            .collection('que').doc(queid)
            .collection('deletePushNotification')
            .where('date',isEqualTo: createdAtTimestamp).get();
        List<deletePushNotificaionInfo>? deletepushnotificaioninfo =
        snapshots.docs.map((DocumentSnapshot document) {
          pushNotificationList.add(document.id);
          return deletePushNotificaionInfo(
           document.id,
          );
        }).toList();
        this.deletepushnotificaioninfo = deletepushnotificaioninfo;
        if(pushNotificationList.isNotEmpty){
          alreadyBool = true;
          this.pushNotificationId = pushNotificationList[0];
        }else if(pushNotificationList.isEmpty){
          alreadyBool = false;
        }
      }
    } catch (e) {
      print("Error fetching pushNotificationId: $e");
      this.pushNotificationId = null;
    }

  }
  Future makeanswer(timeSetBool) async {
    final s = time?.toDate();
    final uid = FirebaseAuth.instance.currentUser!.uid;
    if(timeSetBool == false){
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
    }


    if (cancel == true) {
      final QuerySnapshot answeredUsersSnapshot = await FirebaseFirestore.instance
          .collection('users').doc(myid)
          .collection('hostRoom').doc(roomid)
          .collection('que').doc(queid)
          .collection('answeredUsers')
          .get();

      if (answeredUsersSnapshot.docs.isNotEmpty) {
        // WriteBatch を作成
        WriteBatch batch = FirebaseFirestore.instance.batch();

        for (var docSnapshot in answeredUsersSnapshot.docs) {
          DocumentReference docRef = docSnapshot.reference;
          // バッチに更新操作を追加
          batch.update(docRef, {
            'makeanswer.total': FieldValue.delete(),
          });
        }

        // バッチ処理をコミット (一度のネットワークリクエストで全ての更新を実行)
        try {
          await batch.commit();
          print('Successfully deleted makeanswer.total from all relevant documents in a batch.');
        } catch (e) {
          print('Error committing batch delete of makeanswer.total: $e');
        }
      } else {
        print('No documents found in answeredUsers to update.');
      }
    }

    final doc = FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid);
    if(now == true){
      await doc.update({
        'date': nowtime,
        'fin': true,
        'cancel':FieldValue.delete(),
      },);
    }else if(timeest == true){
      await doc.update({
        'date': nowtime,
        'fin': true,
        'timeset':time,
        'cancel':FieldValue.delete(),
        'pushNotificationId':pushNotificationId,
      },);
    }
    for(Map que in guessList){
      final doc = FirebaseFirestore.instance
          .collection('users').doc(myid)
          .collection('hostRoom').doc(roomid)
          .collection('que').doc(queid)
          .collection('queList').doc(que['id']);

      await doc.update({
        'makecontent.answer': que['guess'],
      },);
    };

    final QuerySnapshot snapshot2 =
    await FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid).collection('queList')
        .get();

    List<QueContentInfo>? quecontentinfo = snapshot2.docs.map((DocumentSnapshot document) {
      Map<String, dynamic> data = document.data() as Map<String, dynamic>;
      final Map<String, dynamic> makeque =  data['makecontent'];
      final items = makeque['contentList'];
      var map =
      items != null ?
      Map.fromIterable(
        items,
        key: (v) => v.toString(),
        value: (v) => false,
      ):
      null;
      list.insertAll(0,[{
        'date': makeque['date'],
        'id': makeque['id'],
        'type': makeque['type'],
        'title': makeque['title'],
        'truePoint': makeque['truePoint'],
        'falsePoint': makeque['falsePoint'],
        'contentList':map,
        'carful': makeque['carful'],
        'answer': makeque['answer'],
      }]);
      judgeAnswer(list);
      list.clear();
      return QueContentInfo(
          makeque['date'],
          makeque['id'],
          makeque['type'],
          makeque['title'],
          makeque['truePoint'],
          makeque['falsePoint'],
          makeque['contentList'],
          makeque['carful'],
          makeque['answer'],
          ''
      );
    }).toList();
    this.quecontentinfo = quecontentinfo;
    judgeAnswer(list);
    notifyListeners();
  }

  Future deletePushNotification(time) async {
    // 1. deletePushNotificationコレクションに新しいドキュメントを作成
    final doc = FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid)
        .collection('deletePushNotification')
        .doc();

    await doc.set({
      'date': time,
      'delete': false,
    }, SetOptions(merge: true));

    // 2. 生成されたIDをモデルの変数に保持
    this.pushNotificationId = doc.id;

    // ★重要: 生成されたIDをイベント本体(queドキュメント)の pushNotificationId フィールドに保存
    // これをしないと、後からキャンセルする時にどのドキュメントを消せばいいか分からなくなります
    await FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid)
        .update({
      'pushNotificationId': doc.id,
    });
  }


  Future checkFinhand(myid,roomid,queid,time) async{
    DateTime truncateToSecond() {
      return DateTime(
        time.year,
        time.month,
        time.day,
        time.hour,
        time.minute,
        time.second,
      );
    }
    Timestamp createdAtTimestamp = Timestamp.fromDate(truncateToSecond());
    final QuerySnapshot<Map<String, dynamic>> snapshots =
    await FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid)
        .collection('deletePushNotification')
        .where('date',isEqualTo: createdAtTimestamp).get();
    List<deletePushNotificaionInfo>? deletepushnotificaioninfo =
    snapshots.docs.map((DocumentSnapshot document) {
      pushNotificationList2.add(document['delete']);
      return deletePushNotificaionInfo(
        document.id,
      );
    }).toList();
    this.deletepushnotificaioninfo = deletepushnotificaioninfo;
    if(pushNotificationList2.isEmpty){
      timesetCancelBool = true;
    }else if(pushNotificationList2[0] == true){
      timesetCancelBool = true;
    }else if(pushNotificationList2[0] == false){
      timesetCancelBool = false;
    }
  }

  String? _formatTimestamp(Timestamp? ts) {
    if (ts == null) return null;
    final location = tz.getLocation(this.timezone ?? "Asia/Tokyo");
    return tz.TZDateTime.from(ts.toDate(), location).toIso8601String();
  }


  Future makemessage(String myid, String roomid) async {
    if (makeMessageIsLoading) return;
    makeMessageIsLoading = true;
    _safeNotifyListeners();

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final doc2 = FirebaseFirestore.instance.collection('users').doc(uid);

      // 自分のステータス更新処理（既存のまま）
      if (openlimit == 'allow' || openlimit == 'password') {
        await doc2.update({
          'queMassegeType': 'que',
          'queMassege': 'ルーム：\n"$roomname"\nで、\nイベント：\n"$title"\nの答えが発表されました。\n',
          'date': nowtime,
          'accessId': roomid,
        });
      } else if (openlimit == '') {
        await doc2.update({
          'massegeType': 'que',
          'massege': 'ルーム：\n"$roomname"\nで、\nイベント：\n"$title"\nの答えが発表されました。\n \n',
          'date': nowtime,
          'accessId': roomid,
          'queMassegeType': '',
          'queMassege': '',
        });
      }

      // ★ サーバー（Functions）に送るためにデータをクリーンなMap形式に変換
      final List<Map<String, dynamic>> serializableGuessList = [];
      if (guessList != null) {
        for (var item in guessList) {
          serializableGuessList.add({
            'id': item['id'],
            'guess': item['guess'],
          });
        }
      }

      // 3. Cloud Function呼び出し
      final HttpsCallable callable = functions.httpsCallable('sendNotificationToUsersVerAnswer');

      await callable.call(<String, dynamic>{
        'hostUid': myid,
        'roomid': roomid,
        'queid': queid,
        'title': 'mioQからの通知',
        'body': 'クイズの正解が発表されました!',
        'scheduledTime': _formatTimestamp(this.time),
        'guessList': serializableGuessList, // ★ 採点のために追加
      });

      debugPrint("Answer grading and notification requested to server.");
    } catch (e) {
      debugPrint("Error in makemessage: $e");
    } finally {
      makeMessageIsLoading = false;
      _safeNotifyListeners();
    }
  }

  Future delayedPushNotification(s) async{
    if(alreadyBool == false){
      print("Let's make new push notification sucadule.");
      Duration age = s!.difference(DateTime.now());
      Future.delayed(age,() async {
        await checkFinhand(myid, roomid, queid,s);
        await deleteCheck(myid, roomid, queid);
        if(deleteCheckBool == false){
          if(timesetCancelBool == true){
            timesetCancelBool = false;
          }else{
            await deleteCheck(myid, roomid, queid);
            if(deleteCheckBool == false){
                await makemessage(myid!,roomid!);
                timesetCancelBool = false;
            }
          }
        }
      });
    }else if(alreadyBool == true){
      final doc3 = FirebaseFirestore.instance
          .collection('users').doc(myid)
          .collection('hostRoom').doc(roomid)
          .collection('que')
          .doc(queid).collection('deletePushNotification')
          .doc(pushNotificationId);
      await doc3.update({
        'delete': false,
      },
      );
    }
  }

  Future changeDeletePushNotification()async{
    final doc3 = FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que')
        .doc(queid).collection('deletePushNotification')
        .doc(pushNotificationId);
    await doc3.update({
      'delete': true,
    },);
    deletePush = true;
  }

  deleteCheck(myid,roomid,queid)async{
    final DocumentSnapshot<Map<String, dynamic>> snapshots =
    await FirebaseFirestore.instance.
    collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid).get();
    final data = snapshots.data();
    final delete = data?['delete'];

    if(delete == true){
      deleteCheckBool = true;
    }else{
      deleteCheckBool = false;
    }
  }

  final FirebaseFunctions functions = FirebaseFunctions.instanceFor(region: "asia-northeast1");

  Future judgeAnswer(lists)async {

    list.forEach((list) async {
      final QuerySnapshot<Map<String, dynamic>> snapshotss =
          await FirebaseFirestore.instance
          .collection('users').doc(myid)
          .collection('hostRoom').doc(roomid)
          .collection('que').doc(queid)
          .collection('queList').doc(list['id'])
          .collection('users').get();

      List<OwnerAnswerInfo>? owneranswerinfo = snapshotss.docs.map((
          DocumentSnapshot document) {
        Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
        answerLists.insertAll(0,[{
          'type': list['type'],
          'date': data['makeanswer']['date'],
          'answer': list['answer'],
          'guess': data['makeanswer']['guess'],
          'contentid': list['id'],
          'guessid': data['makeanswer']['id'],
          'title': data['makeanswer']['title'],
          'truePoint':list['truePoint'],
          'falsePoint':list['falsePoint'],
        }]);

        DocumentReference<Map<String, dynamic>> doc = FirebaseFirestore.instance
            .collection('users').doc(myid)
            .collection('hostRoom').doc(roomid)
            .collection('que').doc(queid)
            .collection('queList').doc(answerLists[0]['contentid'])
            .collection('users').doc(answerLists[0]['guessid']);

        if(cancel == true){
          doc.update({
            'makeanswer.point': 0,
          },
          );
        }

        if(answerLists[0]['answer'] == answerLists[0]['guess']){
          doc.update({
          'makeanswer.result':true,
          'makeanswer.point':answerLists[0]['truePoint'],
          },);
          sumPoint(answerLists[0]['guessid'],answerLists[0]['truePoint']);
        }else{
          doc.update({
            'makeanswer.result': false,
            'makeanswer.point': answerLists[0]['falsePoint'],
          },);
          sumPoint(answerLists[0]['guessid'],answerLists[0]['falsePoint']);
        }
        answerLists.clear();
        return OwnerAnswerInfo(
          list['type'],
          data['makeanswer']['date'],
          list['guess'],
          data['makeanswer']['guess'],
          list['id'],
          data['makeanswer']['id'],
          data['makeanswer']['title'],
        );
      }).toList();
      this.owneranswerinfo = owneranswerinfo;
    });
  }

  Future sumPoint(guessid,point)async{

    DocumentReference<Map<String, dynamic>> totalDoc = FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid)
        .collection('answeredUsers').doc(guessid);

      totalDoc.update({
        'makeanswer.date':DateTime.now(),
        'makeanswer.id':guessid,
        'makeanswer.total':  FieldValue.increment(point),
      },);
  }

  Future clearList()async{
    list.clear();
  }

  Future timesetCancel(myid, roomid, queid) async {
    final doc = FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid);

    // 1. イベント本体の終了フラグ等をクリア
    await doc.update({
      'cancel': true,
      'fin': FieldValue.delete(),
      'timeset': FieldValue.delete(),
    });

    // 2. 最新の情報を取得してIDを確定させる
    final DocumentSnapshot<Map<String, dynamic>> doc2 = await doc.get();
    final data = doc2.data();
    final String? pId = data?['pushNotificationId'];

    // IDが取得できない場合は通知予約自体がないので終了
    if (pId == null || pId.isEmpty) {
      print("No pushNotificationId found. Skipping deletePushNotification update.");
      return;
    }

    this.pushNotificationId = pId;

    // 3. キャンセル用ドキュメントを更新
    // ★ updateではなくset(merge: true)を使うことで「Not Found」エラーを回避します
    final doc3 = doc.collection('deletePushNotification').doc(pId);
    await doc3.set({
      'delete': true,
    }, SetOptions(merge: true));
  }
}