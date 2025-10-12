import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:qganizer/domain/quecontentinfo.dart';
import 'package:timezone/timezone.dart' as tz;

class QueSaveCheckModel extends ChangeNotifier{

  QueSaveCheckModel({
    required this.id,
    required this.openlimit,
  });

  //登録時に入るデータ
  int count = 0;
  String? openlimit;
  String? icon;
  String? roomname;
  String? title;
  String? sub;
  String? id;
  String? openmode;
  String? pointcheck;
  String? playerpointcheck;
  String? playernowcheck;
  int? queCount;
  var queList;
  Timestamp? starttime;
  Timestamp? endtime;
  bool? starttimefree;
  bool? endtimefree;
  bool makeMessageIsLoading = false;

  int? queCounts;

  List<QueContentInfo> ? quecontentinfo;

  DateTime nowtime = DateTime.now();
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();
  List queMakeBoolList = [1,2,3,5,6,7,9,10,12,13,16,18,19,21,22,26,];


  List list = [];//引数に現在日時

  bool isLoading = false;
  bool _isDisposed = false;

  void startLoading(){
    isLoading = true;
    notifyListeners();
  }

  void endingLoading(){
    isLoading = false;
    notifyListeners();
  }

  void _safeNotifyListeners() {
    if (!_isDisposed) {
      notifyListeners();
    } else {
      debugPrint("QueMakeCheckModel is disposed. Skipping notifyListeners.");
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
      "キューのテーマ:'$title'",
      "の回答期限まであと5分です。",
      _convertTime(year, month, day, hour, minutes),
      NotificationDetails(
        android: AndroidNotificationDetails(
          'your channel id $sound',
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
  }

  Future makeque() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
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
      if(starttime != endtime){
        final e = endtime!.toDate();
        final delayE = e.add(Duration(minutes: 5) * -1);
        scheduledNotification(
            year: delayE.year,
            month: delayE.month,
            day: delayE.day,
            hour: delayE.hour,
            minutes: delayE.minute,
            id: 42,
            sound: '',
            title: title!);
      }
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
            'キュー：\n"$title"\nが作成されました。\n \n'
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
            'キュー：\n"$title"\nが作成されました。\n \n',
        'date':nowtime,
        'accessId':id,
        'queMassegeType':'',
        'queMassege':'',
      },);
    }
  }
  Future saveque() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('hostRoom').doc(id)
        .collection('save').doc();
    queCount = queList.length;
    await doc.set({
      'date': nowtime,
      'id': doc.id,
      'makeque':{
        'icon': icon,
        'title': title,
        'sub': sub,
        'queCount':queCount,
        'openmode': openmode,
        'pointcheck' : pointcheck,
        'playerpointcheck': playerpointcheck,
        'playernowcheck' : playernowcheck,
        'starttime' : starttime,
        'endtime' : endtime,
        'peopleCount' : 0,
      }
    });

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
    }else if(openlimit == ''){
      await doc2.update({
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
    final FirebaseFunctions functions = FirebaseFunctions.instanceFor(region: "us-central1");
    try {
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
      makeMessageIsLoading = false;
      _safeNotifyListeners();
      debugPrint("makemessage process finished.");
    }
  }
}