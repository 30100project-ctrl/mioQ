import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/allowlist.dart';

import '../../domain/roominfo.dart';

class RoomMakeCheckModel extends ChangeNotifier{

  //登録時に入るデータ
  String? name;
  String? password;
  String? roomname;
  String? roomsub;
  String? roompassword;

  String? openmode;
  String? openlimit;
  String? playerPoint;
  String? playerRank;

  String? plan;
  int? queCount;
  int? peopleCount;
  int? cap;
  int number = 0;
  bool? private;
  bool makeRoomMassegeIsLoading = false;

  List<RoomInfo>? roominfo;
  List<AllowList>? allowList;

  bool? full;
  bool? fullFinal = true;
  List list = [];
  Map<String, Object> deleteData = {};
  var ids2 = [];
  List roomMakeBoolList = [1,3,4,5,6,11,12,13,14,15,16,22,23,28];


  DateTime nowtime = DateTime.now(); //引数に現在日時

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

  void _safeNotifyListeners() {
    if (!_isDisposed) {
      notifyListeners();
    } else {
      debugPrint("QueMakeCheckModel is disposed. Skipping notifyListeners.");
    }
  }

  final functions = FirebaseFunctions.instanceFor(region: 'asia-northeast1');

  Future<String?> makeroom() async {
    // makeRoomMassegeIsLoading = true; // isLoadingの管理は呼び出し元で行うのが望ましい
    // notifyListeners();

    try {
      // Cloud Functionに渡すデータをまとめる
      final Map<String, dynamic> roomData = {
        'roomname': roomname,
        'roomsub': roomsub,
        'roompassword': roompassword,
        'openmode': openmode,
        'openlimit': openlimit,
        'plan': plan,
        'queCount': queCount,
        'peopleCount': peopleCount,
        'cap': cap,
      };

      // Cloud Functionを呼び出す
      final result = await functions.httpsCallable('createRoom').call(roomData);

      print("Cloud Function 'createRoom' called successfully.");

      // 成功した場合、Cloud Functionから返されたroomIdを取得できる
      final String? newRoomId = result.data?['roomId'];

      // makeRoomMassegeIsLoading = false;
      // notifyListeners();
      return newRoomId; // 成功したルームIDを返す

    } on FirebaseFunctionsException catch (e) {
      // Cloud Functionが投げたエラーをハンドリングする
      print("Cloud Function 'createRoom' failed with error code: ${e.code}");
      print("Error message: ${e.message}");
      // makeRoomMassegeIsLoading = false;
      // notifyListeners();
      return null; // 失敗
    } catch (e) {
      // その他の予期せぬエラー
      print("An unexpected error occurred: $e");
      // makeRoomMassegeIsLoading = false;
      // notifyListeners();
      return null; // 失敗
    }
  }

  Future makemessage() async {

    if (makeRoomMassegeIsLoading) {
      debugPrint("Notification process (makemessage) is already in progress.");
      return;
    }
    makeRoomMassegeIsLoading = true;
    _safeNotifyListeners();


    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('hostRoom').doc();
    final doc2 = FirebaseFirestore.instance
        .collection('users').doc(uid);
    if(openlimit == 'allow'){
      await doc2.update({
        'massegeType':'room',
        'massege':'プラン：\n$plan\n'
            'ルーム：\n"$roomname"\nが作成されました。\n \n'
            '入室するには、\n'
            '主催者の許可が必要です。',
        'date':nowtime,
        'accessId':doc.id,
        'queMassege':'',
      },);
    }else if(openlimit == 'password'){
      await doc2.update({
        'massegeType':'room',
        'massege':'プラン：\n$plan\n'
            'ルーム：\n"$roomname"\nが作成されました。\n \n'
            '入室するには、\n'
            '主催者の入力が必要です。',
        'date':nowtime,
        'accessId':doc.id,
        'queMassege':'',
      },);
    }else if(openlimit == ''){
      await doc2.update({
        'massegeType':'room',
        'massege':'プラン：\n$plan\n'
            'ルーム：\n"$roomname"\nが作成されました',
        'date':nowtime,
        'accessId':doc.id,
        'queMassege':'',
      },);
    }// 引数は不要、クラスメンバーの id (ルームID) と queid を使用する想定

    final String? currentUserId = FirebaseAuth.instance.currentUser?.uid;
    if (currentUserId == null) {
      debugPrint("Error: Current user is not logged in.");
      makeRoomMassegeIsLoading = false;
      _safeNotifyListeners();
      return;
    }

    // キューのタイトルとルーム名がセットされているか確認 (通知メッセージに使われるため)
    final String notificationTitle = 'mioQからの通知';
    final String notificationBody = '新しいルームが作成されました!'; // 必要に応じて変更

    if (this.roomname == null || this.roomname!.isEmpty) {
      debugPrint("Warning: Room name is not set. Notification message might be incomplete.");
      // 必要に応じて、ここで処理を中断するか、デフォルトのルーム名を設定する
    }

    try {
      final HttpsCallable callable = functions.httpsCallable('sendNotificationToUsersVerRoom');
      final HttpsCallableResult result = await callable.call(<String, dynamic>{
        'hostUid': currentUserId,
        'title': notificationTitle,
        'body': notificationBody,
      });

      debugPrint('Cloud Function result: ${result.data}');

      if (result.data?['success'] == true) {
        debugPrint('Room notifications scheduled successfully via server-side.');
      } else {
        debugPrint('Cloud Function reported an issue: ${result.data?['message']}');
      }

    } catch (e) {
      debugPrint("Error calling Cloud Function 'sendNotificationToUsersVerRoom': $e");
      if (e is FirebaseFunctionsException) {
        debugPrint("FirebaseFunctionsException details: Code: ${e.code}, Message: ${e.message}, Details: ${e.details}");
      }
    } finally {
      makeRoomMassegeIsLoading = false;
      _safeNotifyListeners();
      debugPrint("makemessage process finished.");
    }

  }

  final functions1 = FirebaseFunctions.instanceFor(region: 'asia-northeast1');
  void push(token,id){
    if(makeRoomMassegeIsLoading == true){
      try {
        final HttpsCallable callable = functions1.httpsCallable('pushtalk');
        callable.call({
          'title': 'ルーム:${roomname}',
          'body': 'が作成されました',
          'token': token
        });
      } catch (e) {
        print('エラ: $e'); // エラーハンドリング
      }
    }
  }
  Future saveroom() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('hostsaveRoom').doc();
    await doc.set({
      'saveroom' :{
        'uid': uid,
        'roomname': roomname,
        'roomsub': roomsub,
        'roompassword': roompassword,
        'openmode': openmode,
        'openlimit': openlimit,
        'plan': plan,
        'queCount': queCount,
        'peopleCount': peopleCount,
        'cap': cap,
      }
    },);


    final doc2 = FirebaseFirestore.instance
        .collection('users').doc(uid);
    if(openlimit == 'allow'){
      await doc2.update({
        'massegeType':'room',
        'massege':'プラン：\n$plan\n'
            'ルーム：\n"$roomname"\nが作成されました。\n \n'
            '入室するには、\n'
            '主催者の許可が必要です。',
        'date':nowtime,
        'accessId':doc.id,
        'queMassege':'',
      },);
    }else if(openlimit == 'password'){
      await doc2.update({
        'massegeType':'room',
        'massege':'プラン：\n$plan\n'
            'ルーム：\n"$roomname"\nが作成されました。\n \n'
            '入室するには、\n'
            'パスワードの入力が必要です。',
        'date':nowtime,
        'accessId':doc.id,
        'queMassege':'',
      },);
    }else if(openlimit == ''){
      await doc2.update({
        'massegeType':'room',
        'massege':'プラン：\n$plan\n'
            'ルーム：\n"$roomname"\nが作成されました',
        'date':nowtime,
        'accessId':doc.id,
        'queMassege':'',
      },);
    }
  }

  Future fetchRoomList() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final QuerySnapshot snapshot =
    await FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('hostRoom').get();

    List<RoomInfo>? roominfo = snapshot.docs.map((DocumentSnapshot document) {
      Map<String, dynamic> data = document.data() as Map<String, dynamic>;
      final Map<String, dynamic> makeroom =  data['makeroom'];
      final Timestamp date = data['date'];
      list.add({
        'date': date,
        'id': makeroom['id'],
        'roomname': makeroom['roomname'],
        'roomsub': makeroom['roomsub'],
        'roompassword': makeroom['roompassword'],
        'openmode': makeroom['openmode'],
        'openlimit': makeroom['openlimit'],
        'plan':makeroom['plan'],
        'queCount': makeroom['queCount'],
        'peopleCount': makeroom['peopleCount'],
        'requestMember':false,
        'cap':makeroom['cap'],
      });
      return RoomInfo(
        data['delete'],
        date,
        makeroom['id'],
        makeroom['roomname'],
        makeroom['roomsub'],
        makeroom['roompassword'],
        makeroom['openmode'],
        makeroom['openlimit'],
        makeroom['plan'],
        makeroom['queCount'],
        makeroom['peopleCount'],
        makeroom['cap'],
      );
    }).toList();
    this.roominfo = roominfo;
    notifyListeners();
  }

  Future<void> deleteAccount(String username) async {
    // ★ 1. Cloud Functionsを呼び出して、認証情報の削除をリクエストする
    try {
      // これから削除するユーザーのIDトークンを取得（本人確認のため）
      final String? idToken = await FirebaseAuth.instance.currentUser?.getIdToken(true);
      if (idToken == null) {
        throw Exception('ユーザー認証に失敗しました。再ログインしてください。');
      }

      final HttpsCallable callable = functions.httpsCallable('deleteUserAccount');

      // サーバー側の処理（全サブコレクション削除・ユーザーリスト削除・Auth削除）が終わるのを待つ
      final HttpsCallableResult result = await callable.call<Map<String, dynamic>>({
        'idToken': idToken,
      });

      if (result.data?['success'] != true) {
        // サーバー側でエラーが発生した場合
        throw Exception(result.data?['message'] ?? 'アカウントの削除に失敗しました。');
      }

      // ★ 2. クライアント側で後処理（ログアウト）を実行
      // サーバー側で既にユーザーは削除されていますが、アプリ側のログイン状態をクリアします
      await FirebaseAuth.instance.signOut();

      // ★ 3. ユーザーリストからの削除はサーバー側(Functions)に移動したため、ここでは行いません。
      // これにより、サインアウト後の権限エラー(permission-denied)を回避します。

      print('アカウントの削除リクエストが成功し、ログアウトしました。');

    } on FirebaseFunctionsException catch (e) {
      print("Cloud Functionの呼び出しに失敗しました: ${e.message}");
      rethrow;
    } catch (e) {
      print("アカウント削除プロセスでエラーが発生しました: $e");
      rethrow;
    }
  }

  Future makeAllowmessage(myid) async {

    final QuerySnapshot<Map<String, dynamic>> snapshot2 =
    await FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('checker').get();
    List<AllowList>? allowlist = snapshot2.docs.map((DocumentSnapshot document) {
      Map<String, dynamic> data = document.data() as Map<String, dynamic>;
      final Map<String, dynamic> allowinfo =  data['allowinfo'];
      ids2.add(
        allowinfo['id'],
      );
      ids2.remove(myid);
      return AllowList(
        allowinfo['id'],
      );
    }).toList();
    this.allowList = allowlist;
    notifyListeners();
  }

  Future<void> pushNow(token) async {
    try {
      final HttpsCallable callable = functions.httpsCallable('pushtalk');
      await callable.call({
        'title': 'ルーム：${roomname}',
        'body': 'が作成されました。',
        'token': token
      });
      // 関数を呼び出し、引数を渡す
    } catch (e) {
      print('エラ: $e'); // エラーハンドリング
    }
  }
}