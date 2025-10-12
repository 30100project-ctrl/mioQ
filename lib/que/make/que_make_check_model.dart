import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:qganizer/domain/allowlist.dart';
import 'package:qganizer/domain/quecontentinfo.dart';
import 'package:timezone/timezone.dart' as tz;

class QueMakeCheckModel extends ChangeNotifier{

  QueMakeCheckModel({
    required this.openlimit,
    required this.id,
});

  //登録時に入るデータ
  String? openlimit;
  int count = 0;
  int? pushId;
  String? icon;
  String? roomname;
  String? title;
  String? sub;
  String? id;
  String? queid;
  String? openmode;
  String? pointcheck;
  String? tokenText;
  String? playerpointcheck;
  String? playernowcheck;
  String? pushNotificationId;
  int? queCount;
  var queList;
  Timestamp? starttime;
  Timestamp? endtime;
  bool? starttimefree;
  bool? endtimefree;
  bool? full;
  bool? timesetCancelBool;
  bool? deleteCheckBool;
  bool fullFinal = true;
  bool? deletePush;
  int? queCounts;
  int number = 0;

  bool makeMessageIsLoading = false;
  bool makequeMessageIsLoading = false;
  List<QueContentInfo> ? quecontentinfo;
  List<AllowList> ? allowList;
  var ids2 = [];
  var pushIds = [];
  var currentIterationPushIds = [];
  List queMakeBoolList = [1,2,3,5,6,7,9,10,12,13,16,18,19,21,22,26,];


  var nowtime = FieldValue.serverTimestamp();
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();


  bool isLoading = false;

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

  final _localNotifications = FlutterLocalNotificationsPlugin();
  getScheduled(year,month,day,hour,minutes) async {
    final List<PendingNotificationRequest> pendingNotificationRequests =
    await _localNotifications.pendingNotificationRequests();
    debugPrint('予約済みの通知');
    for (var pendingNotificationRequest in pendingNotificationRequests) {
      debugPrint(
          '予約済みの通知: ['
          '$year/$month/$day $hour:$minutes'
              'id: ${pendingNotificationRequest.id},'
              'title: ${pendingNotificationRequest.title},'
              'body: ${pendingNotificationRequest.body},'
              'payload: ${pendingNotificationRequest.payload}]');
    }
  }

  tz.TZDateTime _convertTime(
      int year,
      int month,
      int day,
      int hour,
      int minutes) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);

    tz.TZDateTime scheduleDate = tz.TZDateTime(
      tz.local,
      year,
      month,
      day,
      hour,
      minutes,
    );
    if (scheduleDate.isBefore(now)) {
      scheduleDate = scheduleDate.add(const Duration(days: 1));
    }
    return scheduleDate;
  }

  scheduledNotification({
    required int year,
    required int month,
    required int day,
    required int hour,
    required int minutes,
    required int id,
    required String sound,
    required String title,
  }) async {
    await flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      "キュー:'$title'",
      "の回答期限まであと5分です。",
      _convertTime(year, month, day, hour, minutes),
      NotificationDetails(
        android: AndroidNotificationDetails(
          'your channel id $pushId',
          'your channel name',
          channelDescription: 'your channel description',
          importance: Importance.max,
          priority: Priority.high,
          // sound: RawResourceAndroidNotificationSound(sound),
        ),
        // iOS: IOSNotificationDetails(sound: '$sound.mp3'),
        iOS: const DarwinNotificationDetails(),
      ),
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
      // matchDateTimeComponents: DateTimeComponents.time, // 毎日同じ時間に
      // matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime // 毎週同じ時間に
      payload: 'It could be anything you pass',
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );

    getScheduled(year, month,day,hour,minutes,);
  }

  Future fetchUser() async{
    startLoading();
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final DocumentSnapshot<Map<String, dynamic>> snapshots =
    await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final data = snapshots.data();
    this.pushId = data?['pushId'];
    notifyListeners();
  }

  Future deletePushNotification() async{
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('hostRoom').doc(id)
        .collection('que')
        .doc(queid).collection('deletePushNotification')
        .doc();
    await doc.set({
      'date':  starttime,
      'delete': false,
    },
      SetOptions(merge: true),
    );
    this.pushNotificationId = doc.id;
  }


  Future checkFinhand(time) async{
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snapshot1 =
    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('hostRoom')
        .doc(id).collection('que')
        .doc(queid).get();
    final data1 = snapshot1.data();
    if(data1?['delete'] == true){
      deleteCheckBool = true;
    }else{
      deleteCheckBool = false;
    }

    final DocumentSnapshot<Map<String, dynamic>> doc2 =
    await FirebaseFirestore.instance.collection('users').doc(uid)
        .collection('hostRoom').doc(id)
        .collection('que').doc(queid)
        .get();

    final data = doc2.data();
    this.pushNotificationId = data?['pushNotificationId'];

    final DocumentSnapshot<Map<String, dynamic>> doc3 =
    await FirebaseFirestore.instance.collection('users').doc(uid)
        .collection('hostRoom').doc(id)
        .collection('que').doc(queid)
        .collection('deletePushNotification').doc(pushNotificationId)
        .get();

    final data3 = doc3.data();
    this.deletePush = data3?['delete'];
    if(deletePush == false){
      timesetCancelBool = false;
    }else if(deletePush == true){
      timesetCancelBool = true;
    }
    print(timesetCancelBool);
  }

  deleteCheck()async{
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final DocumentSnapshot<Map<String, dynamic>> snapshots =
    await FirebaseFirestore.instance.
    collection('users').doc(uid)
        .collection('hostRoom').doc(id)
        .collection('que').doc(queid).get();
    final data = snapshots.data();
    final delete = data?['delete'];

    if(delete == true){
      deleteCheckBool = true;
    }else{
      deleteCheckBool = false;
    }
  }

  Future makeque() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('hostRoom').doc(id)
        .collection('que').doc();
    queid = doc.id;
    queCount = queList.length;
    if(endtime != null){
      await doc.set({
        'date': nowtime,
        'id': doc.id,
        'delete': false,
        'makeque':{
          'icon': icon,
          'title': title,
          'sub': sub,
          'queCount':queCount,
          'starttime' : starttime,
          'endtime' : endtime,
          'finhand' : false,
          'peopleCount' : 0,
        }
      });
    }else{
      await doc.set({
        'date': nowtime,
        'id': doc.id,
        'delete': false,
        'makeque':{
          'icon': icon,
          'title': title,
          'sub': sub,
          'queCount':queCount,
          'starttime' : starttime,
          'endtime' : starttime,
          'finhand' : false,
          'peopleCount' : 0,
        }
      });
    }

    queList.forEach((que)async{
      count += 1;
      final Map<String, dynamic> quedata =  que;
      final doc3 = FirebaseFirestore.instance
          .collection('users').doc(uid)
          .collection('hostRoom').doc(id)
          .collection('que').doc(doc.id)
          .collection('queList').doc();
      if(quedata['type'] == '選択問題'){
        var answerPer = quedata['wordList'].length;
        List<int> voteCount = List.filled(answerPer, 0);
        await doc3.set({
          'count':count,
          'makecontent':{
            'date': nowtime,
            'id':doc3.id,
            'type': quedata['type'],
            'title': quedata['title'],
            'truePoint': quedata['truePoint'],
            'falsePoint': quedata['falsePoint'],
            'contentList': quedata['wordList'],
            'voteCount' : voteCount,
            'answer': quedata['answer'],
          }
        });
      }else{
        await doc3.set({
          'count':count,
          'makecontent':{
            'date': nowtime,
            'id':doc3.id,
            'type': quedata['type'],
            'title': quedata['title'],
            'truePoint': quedata['truePoint'],
            'falsePoint':quedata['falsePoint'],
            'carful': quedata['carful'],
            'answer': quedata['answer'],
          }
        });
      }
    });

    final snapshot =
    await FirebaseFirestore.instance.collection('users').doc(uid)
        .collection('hostRoom').doc(id).get();
    final data = snapshot.data();
    queCounts = data?['makeroom']['queCount'];

    final doc4 = FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('hostRoom').doc(id);
    await doc4.update({
      'date': nowtime,
      'qwner': uid,
      'makeroom.queCount': queCounts! - queCount!,
    },);

    count = 0;
    //
    // if(openlimit != ''){
    //  makeAllowmessage(uid, id);
    // }
    // if(openlimit == ""){
    //   makequeMessageIsLoading = true;
    //   while (fullFinal == true) {
    //     number += 1;
    //     final DocumentSnapshot<Map<String, dynamic>> snapshot2 =
    //     await FirebaseFirestore.instance
    //         .collection('users')
    //         .doc(uid)
    //         .collection('checker')
    //         .doc('follower-stock$number-$uid')
    //         .get();
    //
    //     if (!snapshot2.exists) {
    //       print("Document follower-stock$number-$uid does not exist. Ending loop.");
    //       fullFinal = false;
    //       break;
    //     }
    //
    //     final data3 = snapshot2.data();
    //     this.full = data3?['full'] as bool? ?? false;
    //     List<String> currentIterationPushIds = [];
    //     final dynamic rawPushIds = data3?['id'];
    //
    //     if (rawPushIds is List) {
    //       currentIterationPushIds = rawPushIds.map((item) => item.toString()).toList();
    //     }
    //
    //     if (currentIterationPushIds.isEmpty) {
    //       fullFinal = this.full!;
    //       if (fullFinal == false) {
    //         print("Document follower-stock$number-$uid had no pushIds and its 'full' was false. Ending loop.");
    //       } else {
    //         print("Document follower-stock$number-$uid had no pushIds but its 'full' was true. Continuing loop.");
    //       }
    //     } else {
    //       final int totalIdsInCurrentList = currentIterationPushIds.length;
    //       int processedIdCount = 0;
    //
    //       for (String id in currentIterationPushIds) {
    //         final snapshots =
    //         await FirebaseFirestore.instance.collection('users').doc(id).snapshots();
    //         snapshots.listen((snapshot) {
    //           final data = snapshot.data();
    //           final fcmToken = data?['fcm'] as String?;
    //           if (fcmToken != null) {
    //             tokenText = fcmToken;
    //             push(tokenText, id); // tokenText! から tokenText に変更 (nullチェック済みのため)
    //           }
    //
    //           processedIdCount++;
    //           if (processedIdCount == totalIdsInCurrentList) {
    //             fullFinal = this.full!; // this.full は上で bool? ?? false で更新済み
    //           }
    //         });
    //       }
    //     }
    //   }
    //   makequeMessageIsLoading = false;
    // }
    notifyListeners();
  }

  final functions1 = FirebaseFunctions.instanceFor(region: 'us-central1');
  void push(token,id){
    if(makequeMessageIsLoading == true){
      try {
        final HttpsCallable callable = functions.httpsCallable('pushtalk');
        callable.call({
          'title': '${roomname}にて キュー：${title} ',
          'body': 'が作成されました',
          'token': token
        });
      } catch (e) {
        print('エラ: $e'); // エラーハンドリング
      }
    }
  }

  Future savemakeque() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    await FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('hostRoom').doc(id)
        .collection('save').doc(queid).delete();

    final doc = FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('hostRoom').doc(id)
        .collection('que').doc();
    queCount = queList.length;
    if(endtime != null){
      await doc.set({
        'date': nowtime,
        'id': doc.id,
        'delete': false,
        'makeque':{
          'icon': icon,
          'title': title,
          'sub': sub,
          'queCount':queCount,
          'starttime' : starttime,
          'endtime' : endtime,
          'finhand' : false,
          'peopleCount' : 0,
        }
      });
    }else{
      await doc.set({
        'date': nowtime,
        'id': doc.id,
        'delete': false,
        'makeque':{
          'icon': icon,
          'title': title,
          'sub': sub,
          'queCount':queCount,
          'starttime' : starttime,
          'endtime' : starttime,
          'finhand' : false,
          'peopleCount' : 0,
        }
      });
    }

    queList.forEach((que)async{
      count += 1;
      final Map<String, dynamic> quedata =  que;
      final doc3 = FirebaseFirestore.instance
          .collection('users').doc(uid)
          .collection('hostRoom').doc(id)
          .collection('que').doc(doc.id)
          .collection('queList').doc();
      if(quedata['type'] == '選択問題'){
        var answerPer = quedata['wordList'].length;
        List<int> voteCount = List.filled(answerPer, 0);
        await doc3.set({
          'count':count,
          'makecontent':{
            'date': nowtime,
            'id':doc3.id,
            'type': quedata['type'],
            'title': quedata['title'],
            'truePoint': quedata['truePoint'],
            'falsePoint': quedata['falsePoint'],
            'contentList': quedata['wordList'],
            'voteCount' : voteCount,
            'answer': quedata['answer'],
          }
        });
      }else{
        await doc3.set({
          'count':count,
          'makecontent':{
            'date': nowtime,
            'id':doc3.id,
            'type': quedata['type'],
            'title': quedata['title'],
            'truePoint': quedata['truePoint'],
            'falsePoint':quedata['falsePoint'],
            'carful': quedata['carful'],
            'answer': quedata['answer'],
          }
        });
      }

      if(openlimit == ""){
        while (fullFinal == true) {
          number += 1;
          final DocumentSnapshot<Map<String, dynamic>> snapshot2 =
          await FirebaseFirestore.instance
              .collection('users')
              .doc(uid)
              .collection('checker')
              .doc('follower-stock$number-$uid')
              .get();

          if (!snapshot2.exists) {
            print("Document follower-stock$number-$uid does not exist. Ending loop.");
            fullFinal = false;
            break;
          }

          final data3 = snapshot2.data();
          this.full = data3?['full'] as bool? ?? false;
          List<String> currentIterationPushIds = [];
          final dynamic rawPushIds = data3?['id'];

          if (rawPushIds is List) {
            currentIterationPushIds = rawPushIds.map((item) => item.toString()).toList();
          }

          if (currentIterationPushIds.isEmpty) {
            fullFinal = this.full!;
            if (fullFinal == false) {
              print("Document follower-stock$number-$uid had no pushIds and its 'full' was false. Ending loop.");
            } else {
              print("Document follower-stock$number-$uid had no pushIds but its 'full' was true. Continuing loop.");
            }
          } else {
            final int totalIdsInCurrentList = currentIterationPushIds.length;
            int processedIdCount = 0;

            for (String id in currentIterationPushIds) {
              final snapshots =
              await FirebaseFirestore.instance.collection('users').doc(id).snapshots();
              snapshots.listen((snapshot) {
                final data = snapshot.data();
                final fcmToken = data?['fcm'] as String?;
                if (fcmToken != null) {
                  tokenText = fcmToken;
                  push(tokenText, id); // tokenText! から tokenText に変更 (nullチェック済みのため)
                }

                processedIdCount++;
                if (processedIdCount == totalIdsInCurrentList) {
                  fullFinal = this.full!; // this.full は上で bool? ?? false で更新済み
                }
              });
            }
          }
        }
      }
    });
  }
  Future saveque() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    if(queid != ''){
      await FirebaseFirestore.instance
          .collection('users').doc(uid)
          .collection('hostRoom').doc(id)
          .collection('save').doc(queid).delete();
    }

    final doc = FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('hostRoom').doc(id)
        .collection('save').doc();
    queCount = queList.length;
    if(endtime != null){
      await doc.set({
        'date': nowtime,
        'id': doc.id,
        'delete': false,
        'makeque':{
          'startTimeFree':starttimefree,
          'endTimeFree':endtimefree,
          'icon': icon,
          'title': title,
          'sub': sub,
          'queCount':queCount,
          'starttime' : starttimefree == true ? nowtime : starttime,
          'endtime' : endtime,
          'finhand' : false,
          'peopleCount' : 0,
        }
      });
    }else{
      await doc.set({
        'date': nowtime,
        'id': doc.id,
        'delete': false,
        'makeque':{
          'startTimeFree':starttimefree,
          'endTimeFree':endtimefree,
          'icon': icon,
          'title': title,
          'sub': sub,
          'queCount':queCount,
          'starttime' : starttimefree == true ? nowtime : starttime,
          'endtime' : starttimefree == true ? nowtime : starttime,
          'finhand' : false,
          'peopleCount' : 0,
        }
      });
    }

    queList.forEach((que)async{
      count += 1;
      final Map<String, dynamic> quedata =  que;
      final doc3 = FirebaseFirestore.instance
          .collection('users').doc(uid)
          .collection('hostRoom').doc(id)
          .collection('save').doc(doc.id)
          .collection('queList').doc();
      if(quedata['type'] == '選択問題'){
        var answerPer = quedata['wordList'].length;
        List<int> voteCount = List.filled(answerPer, 0);
        await doc3.set({
          'count':count,
          'makecontent':{
            'date': nowtime,
            'id':doc3.id,
            'type': quedata['type'],
            'title': quedata['title'],
            'truePoint': quedata['truePoint'],
            'falsePoint': quedata['falsePoint'],
            'contentList': quedata['wordList'],
            'voteCount' : voteCount,
            'answer': quedata['answer'],
          }
        });
      }else{
        await doc3.set({
          'count':count,
          'makecontent':{
            'date': nowtime,
            'id':doc3.id,
            'type': quedata['type'],
            'title': quedata['title'],
            'truePoint': quedata['truePoint'],
            'falsePoint':quedata['falsePoint'],
            'carful': quedata['carful'],
            'answer': quedata['answer'],
          }
        });
      }
    });
  }

  final FirebaseFunctions functions = FirebaseFunctions.instanceFor(region: "us-central1");
  Future<void> pushNow(token) async {
    if(makeMessageIsLoading == true)
    try {
      final HttpsCallable callable = functions.httpsCallable('pushtalk');
      await callable.call({
        'title': 'ルーム：${roomname}にて、キュー：${title} ',
        'body': 'が作成されました。',
        'token': token
      });
      // 関数を呼び出し、引数を渡す
      ids2.remove(id);
      if(ids2.isEmpty){
        makeMessageIsLoading  = false;
      }
    } catch (e) {
      print('エラ: $e'); // エラーハンドリング
    }
  }

  Future makemessage() async {

    if (makeMessageIsLoading) {
      debugPrint("Notification process (makemessage) is already in progress.");
      return;
    }
    makeMessageIsLoading = true;
    _safeNotifyListeners();


      final uid = FirebaseAuth.instance.currentUser!.uid;
      final doc2 = FirebaseFirestore.instance
          .collection('users').doc(uid);
      if(openlimit == 'allow'){
        await doc2.update({
          'queMassegeType':'que',
          'queMassege':
          'ルーム：\n"$roomname"\nにて。\n'
              'キュー：\n"$title"\nが作成されました。\n \n'
              'ルームの入室を許可された\n'
              'プレイヤーのみ回答可能です。\n',
          'date':nowtime,
          'accessId':id,
        },);
      }else if(openlimit == 'password'){
        await doc2.set({
          'queMassegeType':'que',
          'queMassege':
          'ルーム：\n"$roomname"\nにて。\n'
              'キュー：\n"$title"\nが作成されました。\n \n'
              'ルームの入室を許可された\n'
              'プレイヤーのみ回答可能です。\n',
          'date':nowtime,
          'accessId':id,
        },);
      }else if(openlimit == ''){
        await doc2.set({
          'massegeType':'que',
          'massege':
          'ルーム：\n"$roomname"\nにて。\n'
              'キュー：\n"$title"\nが作成されました。\n \n',
          'date':nowtime,
          'accessId':id,
          'queMassegeType':'',
          'queMassege':'',
        },);
      }// 引数は不要、クラスメンバーの id (ルームID) と queid を使用する想定

    final String? currentUserId = FirebaseAuth.instance.currentUser?.uid;
    if (currentUserId == null) {
      debugPrint("Error: Current user is not logged in.");
      makeMessageIsLoading = false;
      _safeNotifyListeners();
      return;
    }

    // キューのタイトルとルーム名がセットされているか確認 (通知メッセージに使われるため)
    final String notificationTitle = 'ルーム：${this.roomname ?? "未設定"}にて、キュー：${this.title ?? "未設定"}';
    final String notificationBody = 'が作成されました。'; // 必要に応じて変更

    if (this.title == null || this.title!.isEmpty) {
      debugPrint("Warning: Que title is not set. Notification message might be incomplete.");
      // 必要に応じて、ここで処理を中断するか、デフォルトのタイトルを設定する
    }
    if (this.roomname == null || this.roomname!.isEmpty) {
      debugPrint("Warning: Room name is not set. Notification message might be incomplete.");
      // 必要に応じて、ここで処理を中断するか、デフォルトのルーム名を設定する
    }

    // 1. チェックしてくれているユーザーのIDをFirestoreから取得し、allCheckerUserIds に格納
    List<String> allCheckerUserIds = [];
    List<String> deleteUserIds = [];
    bool checkerFetchFull = true;
    int checkerDocNumber = 0;

    try {
      while (checkerFetchFull) {
        checkerDocNumber++;
        final DocumentSnapshot<Map<String, dynamic>> checkerDocSnapshot =
        await FirebaseFirestore.instance
            .collection('users')
            .doc(currentUserId) // 自分のID
            .collection('checker') // フォロワー(チェックしてくれている人)のIDが格納されているコレクション
            .doc('follower-stock$checkerDocNumber-$currentUserId') // ドキュメント命名規則に従う
            .get();

        if (!checkerDocSnapshot.exists) {
          debugPrint("Checker document follower-stock$checkerDocNumber-$currentUserId does not exist. Ending fetch.");
          checkerFetchFull = false; // ループ終了条件
          break; // ループを抜ける
        }

        final data = checkerDocSnapshot.data();
        final List<dynamic>? idsInDoc = data?['id'] as List<dynamic>?; // 'id'フィールドにユーザーIDのリストがあると仮定

        if (idsInDoc != null && idsInDoc.isNotEmpty) {
          allCheckerUserIds.addAll(idsInDoc.map((id) => id.toString()).toList());
        }

        // 'full' フラグを確認して、次のドキュメントを取得するか判断
        // (元のコードのロジックを参考にしています)
        checkerFetchFull = data?['full'] as bool? ?? false;

        // 元のコードにあった、'full'がfalseでもIDがあればもう一度、というロジックを簡略化
        // checkerFetchFull が false なら、次のループの開始条件で終了する
        if (!checkerFetchFull) {
          debugPrint("Checker document follower-stock$checkerDocNumber-$currentUserId has 'full':false. Will stop fetching after this document if no more IDs.");
        }
      }
      allCheckerUserIds = allCheckerUserIds.toSet().toList(); // 重複を除外

      debugPrint("Fetched all checker user IDs: ${allCheckerUserIds.length} users -> $allCheckerUserIds");

    } catch (e) {
      debugPrint("Error fetching checker user IDs: $e");
      makeMessageIsLoading = false;
      notifyListeners();
      return;
    }

    for (String id in allCheckerUserIds){
      final snapshots =
      await FirebaseFirestore.instance.collection('users').doc(id).get();
      final data = snapshots.data();
      final pushNumber = data?['pushNumber'];
      print('Id is $id,pushNumber is $pushNumber');
      if(queMakeBoolList.contains(pushNumber) == false){
        deleteUserIds.add(id);
        print('You could remove $id!');
      }
    }

    allCheckerUserIds.removeWhere((id) => deleteUserIds.contains(id));

    if (allCheckerUserIds.isEmpty) {
      debugPrint("No checker users found. No notifications will be sent.");
      makeMessageIsLoading = false;
      _safeNotifyListeners();
      return;
    }
    // 2. Cloud Function を呼び出して通知を送信
    try {
      if(makeMessageIsLoading == true){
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

      }
    } catch (e) {
      debugPrint("Error calling Cloud Function 'sendNotificationToUsers': $e");
      if (e is FirebaseFunctionsException) {
        debugPrint("FirebaseFunctionsException details: Code: ${e.code}, Message: ${e.message}, Details: ${e.details}");
      }
    } finally {
      makeMessageIsLoading = false;
      _safeNotifyListeners(); 
      debugPrint("makemessage process finished.");
    }

  }

  // QueMakeCheckModel 内 (続き)

// (makemessage メソッドは前回提示したもので完成としています)

  Future makeAllowmessage(String roomid) async {
    if (makeMessageIsLoading) { // 共通のローディングフラグを使用
      debugPrint("Notification process (makeAllowmessage) is already in progress.");
      return;
    }
    makeMessageIsLoading = true;
    _safeNotifyListeners();

    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc2 = FirebaseFirestore.instance
        .collection('users').doc(uid);
    if(openlimit == 'allow'){
      await doc2.update({
        'queMassegeType':'que',
        'queMassege':
        'ルーム：\n"$roomname"\nにて。\n'
            'キュー：\n"$title"\nが作成されました。\n \n'
            'ルームの入室を許可された\n'
            'プレイヤーのみ回答可能です。\n',
        'date':nowtime,
        'accessId':id,
      },);
    }else if(openlimit == 'password'){
      await doc2.update({
        'queMassegeType':'que',
        'queMassege':
        'ルーム：\n"$roomname"\nにて。\n'
            'キュータイトル：\n"$title"\nが作成されました。\n \n'
            'ルームの入室を許可された\n'
            'プレイヤーのみ回答可能です。\n',
        'date':nowtime,
        'accessId':id,
      },);
    }else if(openlimit == ''){
      await doc2.update({
        'massegeType':'que',
        'massege':
        'ルーム：\n"$roomname"\nにて。\n'
            'キュータイトル：\n"$title"\nが作成されました。\n \n',
        'date':nowtime,
        'accessId':id,
        'queMassegeType':'',
        'queMassege':'',
      },);
    }// 引数は不要、クラスメンバーの id (ルームID) と queid を使用する想定


    List<String> targetUserIdsForAllow = [];
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final QuerySnapshot<Map<String, dynamic>> snapshot2 =
      await FirebaseFirestore.instance
          .collection('users').doc(uid) // 自分のID
          .collection('hostRoom').doc(roomid) // 対象のルームID
          .collection('allowMember').get(); // このルームへの参加を許可されたメンバーのリスト

      if (snapshot2.docs.isNotEmpty) {
        for (var document in snapshot2.docs) {
          Map<String, dynamic> data = document.data();
          // allowinfo の構造に合わせて適切にキャスト
          final Map<String, dynamic>? allowinfo =  data['allowinfo'] as Map<String, dynamic>?;
          final String? allowedUserId = allowinfo?['id'] as String?;
          final bool? allowedUserBool = allowinfo?['bool'];// allowinfoの中にユーザーIDがあると仮定

          if(allowedUserBool == true){
            if (allowedUserId != null
                && allowedUserId.isNotEmpty
                && allowedUserId != uid) { // nullチェック、空文字チェック、自分自身には送らない
              targetUserIdsForAllow.add(allowedUserId);
            }
          }else{
            print("$allowedUserId don't allow");
          }
        }
      }
      targetUserIdsForAllow = targetUserIdsForAllow.toSet().toList(); // 重複除去
      debugPrint("Fetched all allowed member IDs for room $roomid: ${targetUserIdsForAllow.length} users -> $targetUserIdsForAllow");

    } catch (e) {
      debugPrint("Error fetching allowed member IDs for room $roomid: $e");
      makeMessageIsLoading = false;
      _safeNotifyListeners();
      return;
    }

    if (targetUserIdsForAllow.isEmpty) {
      debugPrint("No allowed members found to notify for room $roomid.");
      makeMessageIsLoading = false;
      _safeNotifyListeners();
      return;
    }

    // 通知メッセージの準備
    // this.roomname や this.title がこの時点で適切に設定されていることを確認してください。
    final String allowNotificationTitle = 'ルーム「${this.roomname ?? "不明なルーム"}」のキュー「${this.title ?? "無題のキュー"}」';
    final String allowNotificationBody = 'が作成/更新されました。確認してみましょう！'; // メッセージ内容は適宜調整

    // Cloud Function を呼び出して通知を送信
    try {
      // functions インスタンスはクラスメンバーとして定義済みのはず
      final HttpsCallable callable = functions.httpsCallable('sendNotificationToUsers'); // 作成したCloud Function名
      final HttpsCallableResult result = await callable.call(<String, dynamic>{
        'targetUserIds': targetUserIdsForAllow, // 通知対象のユーザーIDのリスト
        'title': allowNotificationTitle,
        'body': allowNotificationBody,
        // 必要に応じて追加情報を渡す
        // 'roomId': roomid,
        // 'queId': this.queid,
        // 'type': 'allowMessage', // 通知の種類を識別する情報など
      });

      debugPrint('Cloud Function result for allowMessage: ${result.data}');

      if (result.data?['success'] == true) {
        debugPrint('Allow notifications sent successfully via Cloud Function. Success count: ${result.data?['successCount']}, Failure count: ${result.data?['failureCount']}');
      } else {
        debugPrint('Cloud Function (allowMessage) reported an issue or no notifications sent: ${result.data?['message']}');
      }

    } catch (e) {
      debugPrint("Error calling Cloud Function 'sendNotificationToUsers' for allowMessage: $e");
      if (e is FirebaseFunctionsException) {
        debugPrint("FirebaseFunctionsException details: Code: ${e.code}, Message: ${e.message}, Details: ${e.details}");
      }
    } finally {
      makeMessageIsLoading = false;
      if (!_isDisposed) { // ★ finally ブロックでも確認
        _safeNotifyListeners(); // または safeNotifyListeners();
      } else {
        debugPrint("QueMakeCheckModel disposed before finally block in makemessage could notify.");
      }
    }
  }

// push, pushNow, _sendPushNotificationToChecker といったメソッドは、
// 新しいCloud Function呼び出し(`sendNotificationToUsers`)のアプローチに
// 置き換えられたため、削除するか、コメントアウトしておくことを推奨します。
// もし特定の状況で古いロジックが必要な場合は、その旨を教えていただければ別途検討します。

// 例えば、元の push メソッドは不要になります。
// void push(token,id){
//   // ... (古いロジック) ...
// }

// pushNow メソッドも不要になります。
// Future<void> pushNow(token) async {
//   // ... (古いロジック) ...
// }

// _sendPushNotificationToChecker メソッドも不要になります。
// Future<void> _sendPushNotificationToChecker({ ... }) async {
//   // ... (古いロジック) ...
// }

} // QueMakeCheckModel クラスの終わり
