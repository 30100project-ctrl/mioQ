import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_native_timezone/flutter_native_timezone.dart';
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
  String? timezone;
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

  String? _formatTimestamp(Timestamp? ts) {
    if (ts == null) return null;
    final location = tz.getLocation(this.timezone ?? "Asia/Tokyo");
    return tz.TZDateTime.from(ts.toDate(), location).toIso8601String();
  }

  Future fetchUser() async{
    startLoading();
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final DocumentSnapshot<Map<String, dynamic>> snapshots =
    await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final data = snapshots.data();
    this.pushId = data?['pushId'];
    this.timezone = data?['timezone'];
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
        //'date': nowtime,
       // 'id': doc.id,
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

  final FirebaseFunctions functions = FirebaseFunctions.instanceFor(region: "asia-northeast1");

  Future makemessage() async {
    if (makeMessageIsLoading) return;
    makeMessageIsLoading = true;
    _safeNotifyListeners();

    try {
      final String? currentUserId = FirebaseAuth.instance.currentUser?.uid;
      if (currentUserId == null) return;

      // 1. 自分のステータス更新（既存ロジック・綴りも維持）
      final doc2 = FirebaseFirestore.instance.collection('users').doc(currentUserId);
      if (openlimit == 'allow' || openlimit == 'password') {
        await doc2.update({
          'queMassegeType': 'que',
          'queMassege': 'ルーム：\n"$roomname"\nにて、\nイベント：\n"$title"\nが作成されました。',
          'date': nowtime, 'accessId': id,
        });
      } else if (openlimit == '') {
        await doc2.update({
          'massegeType': 'que',
          'massege': 'ルーム：\n"$roomname"\nにて、\nイベント：\n"$title"\nが作成されました。',
          'date': nowtime, 'accessId': id, 'queMassegeType': '', 'queMassege': '',
        });
      }

      // 2. 通知対象の抽出はサーバーに任せるため、IDリストの収集ロジックは全削除

      // 3. Cloud Function を呼び出し (targetUserIds ではなく hostUid を渡す)
      final HttpsCallable callable = functions.httpsCallable('sendNotificationToUsersVerQue');

      await callable.call(<String, dynamic>{
        'hostUid': currentUserId, // 自分のUIDを渡す
        'title': 'mioQからの通知',
        'body': '新しいイベントが作成されました!',
        'startTime': starttimefree == true ? null : _formatTimestamp(starttime),
        'endTime': _formatTimestamp(endtime),
      });

      debugPrint("Notifications scheduled successfully via server-side list fetching.");

    } catch (e) {
      debugPrint("Error in makemessage: $e");
    } finally {
      makeMessageIsLoading = false;
      _safeNotifyListeners();
    }
  }

  Future makeAllowmessage(String roomid) async {
    if (makeMessageIsLoading) { // 共通のローディングフラグを使用
      debugPrint("Notification process (makeAllowmessage) is already in progress.");
      return;
    }
    makeMessageIsLoading = true;
    _safeNotifyListeners();

    try{
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final doc2 = FirebaseFirestore.instance
          .collection('users').doc(uid);
      if(openlimit == 'allow'){
        await doc2.update({
          'queMassegeType':'que',
          'queMassege':
          'ルーム：\n"$roomname"\nにて、\n'
              'イベント：\n"$title"\nが作成されました。\n \n'
              'ルームの入室を許可された\n'
              'プレイヤーのみ回答可能です。\n',
          'date':nowtime,
          'accessId':id,
        },);
      }else if(openlimit == 'password'){
        await doc2.update({
          'queMassegeType':'que',
          'queMassege':
          'ルーム：\n"$roomname"\nにて、\n'
              'イベント：\n"$title"\nが作成されました。\n \n'
              'ルームの入室を許可された\n'
              'プレイヤーのみ回答可能です。\n',
          'date':nowtime,
          'accessId':id,
        },);
      }else if(openlimit == ''){
        await doc2.update({
          'massegeType':'que',
          'massege':
          'ルーム：\n"$roomname"\nにて、\n'
              'イベント：\n"$title"\nが作成されました。\n \n',
          'date':nowtime,
          'accessId':id,
          'queMassegeType':'',
          'queMassege':'',
        },);
      }// 引数は不要、クラスメンバーの id (ルームID) と queid を使用する想定
      final HttpsCallable callable = functions.httpsCallable('sendNotificationToUsersVerAllowQue');

      await callable.call(<String, dynamic>{
        'hostUid': uid,
        'roomid': roomid,
        'title': 'mioQからの通知',
        'body': 'ルームが作成/更新されました!確認してみましょう！',
        'startTime': starttimefree == true ? null : _formatTimestamp(starttime),
        'endTime': _formatTimestamp(endtime),
      });

      debugPrint("Allow notifications scheduled successfully via server-side.");

    } catch (e) {
      debugPrint("Error in makeAllowmessage: $e");
    } finally {
      makeMessageIsLoading = false;
      if (!_isDisposed) {
        _safeNotifyListeners();
      }
    }
  }

  Future<String?> createQueByFunction() async {
    // Cloud Functionに渡すデータを作成
    DateTime? localStart = starttime?.toDate();
    DateTime? localEnd = endtime?.toDate();

    String? startString;
    if (localStart != null) {
      final location = tz.getLocation(this.timezone!); // "Asia/Tokyo" などを取得
      final zonedTime = tz.TZDateTime.from(localStart, location);
      startString = zonedTime.toIso8601String(); // これで "2025-11-11T09:00:00.000+09:00" のような文字列が生成される
    }

    String? endString;
    if (localEnd != null) {
      final location = tz.getLocation(this.timezone!);
      final zonedTime = tz.TZDateTime.from(localEnd, location);
      endString = zonedTime.toIso8601String();
    }

    final Map<String, dynamic> data = {
      'roomId': id,       // あなたのコードではidがルームIDを指している
      'icon': icon,
      'title': title,
      'sub': sub,
      'queList': queList,
      // TimestampをISO 8601形式の文字列に変換して送信
      'starttime': startString,
      'endtime': endString,
      'timezone': this.timezone,
    };

    try {
      // Cloud Functionのインスタンスを取得し、'createQue'を呼び出す
      final HttpsCallable callable = FirebaseFunctions.instanceFor(region: "asia-northeast1").httpsCallable('createQue');
      final result = await callable.call(data);

      // 成功した場合、Cloud Functionから返されたキューIDを取得して返す
      if (result.data['success'] == true) {
        final newQueId = result.data['queId'] as String?;
        this.queid = newQueId; // モデルのqueidを更新
        return newQueId;
      } else {
        // 成功フラグがfalseの場合 (念のため)
        print("Cloud Function reported failure: ${result.data}");
        return null;
      }
    } on FirebaseFunctionsException catch (e) {
      // Cloud Functionのエラーをここでハンドリング
      print("イベントの作成に失敗しました (Functions Error): ${e.code} - ${e.message}");

      // ★★★ エラーメッセージをユーザーに伝えるためのヒント ★★★
      String userMessage = 'イベントの作成に失敗しました。';
      if (e.code == 'invalid-argument') {
        // サーバーから送られてきたメッセージをそのまま表示する
        userMessage = e.message ?? '入力内容に誤りがあります。';
      } else if (e.code == 'failed-precondition') {
        userMessage = e.message ?? '問題の作成上限数を超えています。';
      }

      // この userMessage をSnackBarなどでユーザーに表示すると親切です。
      // (UIの表示はDialogやModelの責務ではないので、呼び出し元に例外を投げるか、
      // stateとしてエラーメッセージを保持するのが一般的です)

      return null;
    }
  }
} // QueMakeCheckModel クラスの終わり
