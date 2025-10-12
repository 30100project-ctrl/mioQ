

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:qganizer/domain/quecontentinfo.dart';
import 'package:qganizer/domain/wordguessinfo.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../domain/roominfo.dart';

class AnswerMakeNewCheckModel extends ChangeNotifier{

  //登録時に入るデータ
  int? peopleLimit;
  int? pushId;
  int? pushNeoId;
  String? title;
  String? sub;
  String? myid;
  String? queid;
  String? roomid;
  String? voteid;
  String? tokenText;
  int? peopleCount;
  var guessList;

  var voteCount;
  int? voteCounter;

  String? guessId;
  String? guessData;
  int? guessCount;
  int? pushNumber;

  Timestamp? now;
  Timestamp? timeLimit;

  bool? finhand;
  bool? delete;
  bool? owner;
  bool? finalGudgeBool;
  bool? deleteCheckBool;
  bool? makeMessageIsLoading;
  List<RoomInfo>? roominfo;

  List<QueContentInfo> ? quecontentinfo;
  List<WordGuessInfo> ? wordguessinfo;
  List queAnswerBoolList = [1,2,3,4,5,7,8,9,11,12,14,17,18,24];

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _localNotifications =
  FlutterLocalNotificationsPlugin();


  DateTime nowtime = DateTime.now();

  List list = [];//引数に現在日時

  bool isLoading = false;

  void startLoading(){
    isLoading = true;
    notifyListeners();
  }

  void endingLoading(){
    isLoading = false;
    notifyListeners();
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

  scheduled5CountNotification({
    required int year,
    required int month,
    required int day,
    required int hour,
    required int minutes,
    required int id,
    required String sound,
    required String title,
  }) async {
    await _localNotifications.zonedSchedule(
      id,
      "タイトル:'$title'",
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
      "タイトル:'$title'",
      "の回答期限が終了しました。",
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
      androidScheduleMode: AndroidScheduleMode.alarmClock,
    );
  }

  deleteCheck()async{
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
  final FirebaseFunctions functions = FirebaseFunctions.instanceFor(region: "us-central1");
  scheduledNotification2(
      int year, int month, int day, int hour, int minutes, String title) async {
    makeMessageIsLoading = true; // このフラグの管理は文脈によります

    // if(makeMessageIsLoading == true) { // このif文はmakeMessageIsLoadingをtrueにした直後なので、常にtrue。不要かもしれません。

    try { // エラーハンドリングのために try-catch を追加することを推奨
      final uid = FirebaseAuth.instance.currentUser!.uid;

      // Firestoreからデータを一度だけ取得し、完了を待つ
      final DocumentSnapshot<Map<String, dynamic>> userDoc =
      await FirebaseFirestore.instance.collection('users').doc(uid).get();

      if (userDoc.exists) {
        final data = userDoc.data();
        tokenText = data?['fcm'] as String?; // null安全なアクセスとキャスト
        pushNumber = data?['pushNumber'];
        print('FCM Token fetched: $tokenText'); // 取得したトークンをログに出力

        if (tokenText == null) {
          print('エラー: FCMトークンがFirestoreに存在しませんでした。');
          makeMessageIsLoading = false; // 必要に応じてフラグを更新
          return; // トークンがなければ処理を中断
        }
      } else {
        print('エラー: ユーザードキュメントが存在しませんでした。');
        makeMessageIsLoading = false; // 必要に応じてフラグを更新
        return; // ドキュメントがなければ処理を中断
      }
      if(queAnswerBoolList.contains(pushNumber)){
        // tokenText が設定された後に Cloud Function を呼び出す
        final HttpsCallable callable = functions.httpsCallable('pushtalk2');
        print('Calling pushtalk2 with token: $tokenText'); // 呼び出し直前のトークンを確認

        // Cloud Function の呼び出しも非同期なので、完了を待つか、エラーハンドリングを適切に行う
        callable.call({ // await を追加して関数の完了を待つ
          'title': "キューのテーマ:'$title'",
          'body': "$year/$month/$day $hour:$minutes の回答期間が終了しました。",
          'token': tokenText, // ここでは tokenText に値が入っているはず
        });
        print('pushtalk2 called successfully.');
      }

    } catch (e) {
      print('scheduledNotification2でエラーが発生しました: $e');
      if (e is FirebaseFunctionsException) {
        print('FirebaseFunctionsException Code: ${e.code}');
        print('FirebaseFunctionsException Message: ${e.message}');
        print('FirebaseFunctionsException Details: ${e.details}');
      }
    } finally { // 正常終了時もエラー時も最後に実行される
      makeMessageIsLoading = false;
    }
    // } // if(makeMessageIsLoading == true) の閉じ
  }

  Future ownerCheck() async{
    final uid = FirebaseAuth.instance.currentUser!.uid;
    if(myid == uid){
      owner = true;
    }else{
      owner = false;
    }
  }

  Future gudgefinhand(myid,roomid,queid) async{
    final snapshots =
    await FirebaseFirestore.instance.collection('users').doc(myid)
        .collection('hostRoom').doc(roomid).collection('que').doc(queid).get();
      final data = snapshots.data();
      delete = data?['delete'];
      if(data?['makeque'] != null){
        final Map<String, dynamic> makeque =  data?['makeque'];
        makeque['finhand'] == null ? finhand = false : finhand = makeque['finhand'];
      };
    notifyListeners();
  }

  Future fetchPushId() async{
    startLoading();
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final DocumentSnapshot<Map<String, dynamic>> snapshots =
    await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final data = snapshots.data();
    this.pushId = data?['pushId'];

    endingLoading();
    notifyListeners();
  }

  Future makeanswer(startTIme, timeLimit) async {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final e = timeLimit.toDate();

      if(startTIme != timeLimit){
        pushNeoId = pushId! + 1;
      scheduledNotification(
      year: e.year,
      month: e.month,
      day: e.day,
      hour: e.hour,
      minutes: e.minute,
      id: pushNeoId!,
      sound: '',
      title: title!);

      pushNeoId = pushId! + 2;
      final delayE = e.add(Duration(minutes: 5) * -1);
      if(nowtime.isAfter(delayE) == false && startTIme != timeLimit){
        scheduled5CountNotification(
            year: delayE.year,
            month: delayE.month,
            day: delayE.day,
            hour: delayE.hour,
            minutes: delayE.minute,
            id: pushNeoId!,
            sound: '',
            title: title!);
      }

        final doc0 = FirebaseFirestore.instance
            .collection('users').doc(uid);
        await doc0.update({
          'pushId': pushNeoId,
        },);
      };

      guessList.forEach((que)async{
        final Map<String, dynamic> quedata =  que;
        final doc = FirebaseFirestore.instance
            .collection('users').doc(myid)
            .collection('hostRoom').doc(roomid)
            .collection('que').doc(queid)
            .collection('queList').doc(quedata['id'])
            .collection('users').doc(uid);

        if(quedata['type'] == '選択問題'){
          await doc.set({
            'makeanswer':{
              'date': nowtime,
              'id':doc.id,
              'vote' :quedata['vote'],
              'guess': quedata['guess'],
              'title': quedata['title'],
            }
          });

          final snapshot =
          await FirebaseFirestore.instance.collection('users').doc(myid)
              .collection('hostRoom').doc(roomid).collection('que').doc(queid)
              .collection('queList').doc(quedata['id']).get();
          final data = snapshot.data();;
          voteCount= data?['makecontent']['voteCount'];
          voteCount[quedata['vote']] += 1;

          final doc2 = FirebaseFirestore.instance
              .collection('users').doc(myid)
              .collection('hostRoom').doc(roomid)
              .collection('que').doc(queid)
              .collection('queList').doc(quedata['id']);

          await doc2.set({
            'makecontent':{
              'voteCount':voteCount,
            }
          },SetOptions(merge: true),);

        }else if(quedata['type'] == '記述問題'){
          await doc.set({
            'makeanswer':{
              'date': nowtime,
              'id':doc.id,
              'guess': quedata['guess'],
              'title': quedata['title'],
            }
          });

          final snapshot =
          await FirebaseFirestore.instance.collection('users').doc(myid)
              .collection('hostRoom').doc(roomid).collection('que').doc(queid)
              .collection('queList').doc(quedata['id']).collection('vote')
              .where('guessData', isEqualTo: quedata['guess']).get();
          List<WordGuessInfo>? wordguessinfo = snapshot.docs.map((DocumentSnapshot document) {
            Map<String, dynamic> data = document.data() as Map<String, dynamic>;
            this.guessId = data['guessId'];
            this.guessData = data['guessData'];
            guessCount = data['guessCount'];
            return WordGuessInfo(
                guessId,guessData,guessCount
            );
          }).toList();
          this.wordguessinfo = wordguessinfo;

          final doc2 = FirebaseFirestore.instance
              .collection('users').doc(myid)
              .collection('hostRoom').doc(roomid)
              .collection('que').doc(queid)
              .collection('queList').doc(quedata['id'])
              .collection('vote')
              .doc(guessId);

          if(guessId == null){
            await doc2.set({
              'guessId':doc2.id,
              'guessData':quedata['guess'],
              'guessCount': 1,
            },SetOptions(merge: true),);
          }else if(guessId != null){
            await doc2.set({
              'guessCount': this.guessCount! + 1,
            },SetOptions(merge: true),
            );
          }
        }
      });

      final doc = FirebaseFirestore.instance
          .collection('users').doc(myid)
          .collection('hostRoom').doc(roomid)
          .collection('que').doc(queid)
          .collection('answeredUsers').doc(uid);

      await doc.set({
        'makeanswer':{
          'date': nowtime,
          'id':uid,
        }
      });

      final snapshot =
      await FirebaseFirestore.instance.collection('users').doc(myid)
          .collection('hostRoom').doc(roomid).collection('que').doc(queid).get();
      final data = snapshot.data();;
      peopleCount = data?['makeque']['peopleCount'];

      final doc2 = FirebaseFirestore.instance
          .collection('users').doc(myid)
          .collection('hostRoom').doc(roomid)
          .collection('que').doc(queid);

      await doc2.set({
        'makeque':{
          'peopleCount':peopleCount! + 1,
        }
      },
        SetOptions(merge: true),);
      if(peopleLimit == 0){
        final doc3 = FirebaseFirestore.instance
            .collection('users').doc(myid)
            .collection('hostRoom').doc(roomid);

        await doc3.set({
          'makeroom':{
            'peopleCount': FieldValue.increment(1),
          }
        },
          SetOptions(merge: true),);
      }
      notifyListeners();
  }

  Future addplaylist(myid) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    if(myid != uid){
      final doc =
      await FirebaseFirestore.instance
          .collection('users').doc(uid)
          .collection('playlist').doc(roomid).get();

      final data = doc.data();
      if(data != null){
        final doc2 = FirebaseFirestore.instance
            .collection('users').doc(uid)
            .collection('playlist').doc(roomid);
        await doc2.update({
          'date': nowtime,
        },);
      }else if(data == null){
        final doc2 = FirebaseFirestore.instance
            .collection('users').doc(uid)
            .collection('playlist').doc(roomid);
        await doc2.set({
          'date': nowtime,
          'ids': {
            'myid': myid,
            'roomid': roomid,
          }
        });
      }
    }
  }
  Future finalTimeGudge1(timeLimit) async{
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = FirebaseFirestore.instance.collection('time').doc(uid);
    await doc.set({
      'now':FieldValue.serverTimestamp(),
      'timeLimit':timeLimit,
    });
    await finalTimeGudge2();
    notifyListeners();
  }

  Future finalTimeGudge2() async{
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final DocumentSnapshot<Map<String, dynamic>> snapshots =
    await FirebaseFirestore.instance.collection('time').doc(uid).get();
    final data = snapshots.data();
    this.now = data?['now'];
    this.timeLimit = data?['timeLimit'];
    var n = now!.toDate();
    var t = timeLimit!.toDate();

    if(n.isBefore(t) == false){
      finalGudgeBool = false;
    }else{
      finalGudgeBool = true;
    }
    final doc = FirebaseFirestore.instance.collection('time').doc(uid);
    doc.delete();
    notifyListeners();
  }

}