
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:qganizer/domain/allowlist.dart';
import 'package:qganizer/domain/answerinfo.dart';
import 'package:qganizer/domain/deletepushnotificationinfo.dart';
import 'package:qganizer/domain/owneranswerinfo.dart';
import 'package:qganizer/domain/quecontentinfo.dart';
import 'package:qganizer/domain/wordguessinfo.dart';
import '../../domain/roominfo.dart';
import 'package:timezone/timezone.dart' as tz;

class OwnerAnswerCheckModel extends ChangeNotifier {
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

  String? roomname, openlimit, title, sub, myid, queid, roomid, voteid, myname;
  int? pushCount, peopleCount, queLimit, voteCounter, guessCount;
  var guessList, timezone, toRemove, voteCount;
  String? guessId, guessData, answer, pushNotificationId;
  bool? now, timeest, cancel, deleteCheckBool, deletePush, alreadyBool;
  Timestamp? time;

  List<RoomInfo>? roominfo;
  List<AnswerInfo>? answerinfo;
  List<AllowList>? allowList, allowlist;
  List ids = [], ids2 = [];
  bool pushBool = false;
  List<QueContentInfo>? quecontentinfo;
  List<WordGuessInfo>? wordguessinfo;
  List<OwnerAnswerInfo>? owneranswerinfo;
  List<deletePushNotificaionInfo>? deletepushnotificaioninfo;
  List queAnswerBoolList = [1, 2, 3, 4, 5, 7, 8, 9, 11, 12, 14, 17, 18, 24];

  DateTime nowtime = DateTime.now();
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  List list = [], pushNotificationList = [], pushNotificationList2 = [], answerLists = [];
  int? element;

  bool isLoading = false;
  String loadingMessage = ''; // ユーザーに状況を伝えるための追加
  bool makeMessageIsLoading = false;
  bool timesetCancelBool = false;

  void startLoading([String message = '処理中...']) {
    isLoading = true;
    loadingMessage = message;
    notifyListeners();
  }

  void endingLoading() {
    isLoading = false;
    loadingMessage = '';
    notifyListeners();
  }

  bool _isDisposed = false;
  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  void _safeNotifyListeners() {
    if (!_isDisposed) notifyListeners();
  }

  // 既存の複雑なロジックを維持
  Future fetchpush(s) async {
    if (myid == null || roomid == null || queid == null) return;
    try {
      DateTime truncateToSecond() => DateTime(s.year, s.month, s.day, s.hour, s.minute, s.second);
      final doc = await FirebaseFirestore.instance.collection('users').doc(myid).collection('hostRoom').doc(roomid).collection('que').doc(queid).get();
      final data = doc.data();
      if (data?['pushNotificationId'] == null) {
        alreadyBool = false;
      } else if (data?['pushNotificationId'] != null) {
        Timestamp createdAtTimestamp = Timestamp.fromDate(truncateToSecond());
        final QuerySnapshot<Map<String, dynamic>> snapshots = await FirebaseFirestore.instance.collection('users').doc(myid).collection('hostRoom').doc(roomid).collection('que').doc(queid).collection('deletePushNotification').where('date', isEqualTo: createdAtTimestamp).get();
        pushNotificationList.clear();
        snapshots.docs.forEach((doc) => pushNotificationList.add(doc.id));
        if (pushNotificationList.isNotEmpty) {
          alreadyBool = true;
          pushNotificationId = pushNotificationList[0];
        } else {
          alreadyBool = false;
        }
      }
    } catch (e) {
      pushNotificationId = null;
    }
    _safeNotifyListeners();
  }

  Future deletePushNotification(time) async {
    final doc = FirebaseFirestore.instance.collection('users').doc(myid).collection('hostRoom').doc(roomid).collection('que').doc(queid).collection('deletePushNotification').doc();
    await doc.set({'date': time, 'delete': false}, SetOptions(merge: true));
    pushNotificationId = doc.id;
    await FirebaseFirestore.instance.collection('users').doc(myid).collection('hostRoom').doc(roomid).collection('que').doc(queid).update({'pushNotificationId': doc.id});
  }

  Future checkFinhand(myid, roomid, queid, time) async {
    DateTime truncateToSecond() => DateTime(time.year, time.month, time.day, time.hour, time.minute, time.second);
    Timestamp createdAtTimestamp = Timestamp.fromDate(truncateToSecond());
    final snapshots = await FirebaseFirestore.instance.collection('users').doc(myid).collection('hostRoom').doc(roomid).collection('que').doc(queid).collection('deletePushNotification').where('date', isEqualTo: createdAtTimestamp).get();
    pushNotificationList2.clear();
    snapshots.docs.forEach((doc) => pushNotificationList2.add(doc['delete']));
    if (pushNotificationList2.isEmpty || pushNotificationList2[0] == true) {
      timesetCancelBool = true;
    } else {
      timesetCancelBool = false;
    }
    _safeNotifyListeners();
  }

  String? _formatTimestamp(Timestamp? ts) {
    if (ts == null) return null;
    final location = tz.getLocation(timezone ?? "Asia/Tokyo");
    return tz.TZDateTime.from(ts.toDate(), location).toIso8601String();
  }

  final FirebaseFunctions functions = FirebaseFunctions.instanceFor(region: "asia-northeast1");

  Future makemessage(String myid, String roomid) async {
    if (makeMessageIsLoading) return;
    makeMessageIsLoading = true;
    startLoading("通知を送信予約中...");
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final doc2 = FirebaseFirestore.instance.collection('users').doc(uid);

      // ★ Firestoreの更新に10秒のタイムアウトを設定
      if (openlimit == 'allow' || openlimit == 'password') {
        await doc2.update({
          'queMassegeType': 'que',
          'queMassege': 'ルーム：\n"$roomname"\nで、\nイベント：\n"$title"\nの答えが発表されました。\n',
          'date': FieldValue.serverTimestamp(),
          'accessId': roomid
        }).timeout(const Duration(seconds: 10)); // 追加
      } else {
        await doc2.update({
          'massegeType': 'que',
          'massege': 'ルーム：\n"$roomname"\nで、\nイベント：\n"$title"\nの答えが発表されました。\n \n',
          'date': FieldValue.serverTimestamp(),
          'accessId': roomid,
          'queMassegeType': '',
          'queMassege': '',
        }).timeout(const Duration(seconds: 10)); // 追加
      }

      final List<Map<String, dynamic>> serializableGuessList = [];
      if (guessList != null) {
        for (var item in guessList) serializableGuessList.add({'id': item['id'], 'guess': item['guess']});
      }

      final HttpsCallable callable = functions.httpsCallable(
        'sendNotificationToUsersVerAnswer',
        options: HttpsCallableOptions(timeout: const Duration(seconds: 30)),
      );
      await callable.call(<String, dynamic>{
        'hostUid': myid, 'roomid': roomid, 'queid': queid, 'title': 'mioQからの通知', 'body': 'クイズの正解が発表されました!',
        'scheduledTime': _formatTimestamp(time), 'guessList': serializableGuessList,
      });
    } catch (e) {
      debugPrint("Error in makemessage: $e");
      // ★ エラーを再投下してページ側の catch ブロックに伝える
      rethrow;
    } finally {
      makeMessageIsLoading = false;
      endingLoading();
    }
  }

  Future delayedPushNotification(s) async {
    if (alreadyBool == false) {
      Duration age = s!.difference(DateTime.now());
      Future.delayed(age, () async {
        await checkFinhand(myid, roomid, queid, s);
        await deleteCheck(myid, roomid, queid);
        if (deleteCheckBool == false && timesetCancelBool == false) {
          await makemessage(myid!, roomid!);
        }
      });
    } else if (alreadyBool == true) {
      await FirebaseFirestore.instance.collection('users').doc(myid).collection('hostRoom').doc(roomid).collection('que').doc(queid).collection('deletePushNotification').doc(pushNotificationId).update({'delete': false});
    }
  }

  Future changeDeletePushNotification() async {
    await FirebaseFirestore.instance.collection('users').doc(myid).collection('hostRoom').doc(roomid).collection('que').doc(queid).collection('deletePushNotification').doc(pushNotificationId).update({'delete': true});
    deletePush = true;
    _safeNotifyListeners();
  }

  Future deleteCheck(myid, roomid, queid) async {
    final snapshots = await FirebaseFirestore.instance.collection('users').doc(myid).collection('hostRoom').doc(roomid).collection('que').doc(queid).get();
    deleteCheckBool = snapshots.data()?['delete'] == true;
  }

  Future clearList() async {
    list.clear();
  }

  Future timesetCancel(myid, roomid, queid) async {
    final doc = FirebaseFirestore.instance.collection('users').doc(myid).collection('hostRoom').doc(roomid).collection('que').doc(queid);
    await doc.update({'cancel': true, 'fin': FieldValue.delete(), 'timeset': FieldValue.delete()});
    final doc2 = await doc.get();
    final String? pId = doc2.data()?['pushNotificationId'];
    if (pId != null && pId.isNotEmpty) {
      pushNotificationId = pId;
      await doc.collection('deletePushNotification').doc(pId).set({'delete': true}, SetOptions(merge: true));
    }
  }
}