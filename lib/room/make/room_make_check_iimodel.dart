import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/allowlist.dart';

import '../../domain/roominfo.dart';

class RoomMakeCheckModel extends ChangeNotifier{

  //登録時に入るデータ
  String? name;
  String? email;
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

  Future makeroom() async {

    final uid = FirebaseAuth.instance.currentUser!.uid;
        final doc = FirebaseFirestore.instance
            .collection('users').doc(uid)
            .collection('hostRoom').doc();
        await doc.set({
          'date': nowtime,
          'qwner': uid,
          'delete':false,
          'makeroom' :{
            'id': doc.id,
            'type': 'room',
            'roomname': roomname,
            'roomsub': roomsub,
            'roompassword': roompassword,
            'openmode': openmode,
            'openlimit': openlimit,
            'plan': plan,
            'queCount': queCount,
            'queLimit': queCount,
            'peopleCount': peopleCount,
            'peopleLimit': peopleCount,
            'cap': cap,
          }
        });


    makeRoomMassegeIsLoading = true;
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
        }
      }
    makeRoomMassegeIsLoading = false;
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
            'キューナーの許可が必要です。',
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
    }// 引数は不要、クラスメンバーの id (ルームID) と queid を使用する想定

    final String? currentUserId = FirebaseAuth.instance.currentUser?.uid;
    if (currentUserId == null) {
      debugPrint("Error: Current user is not logged in.");
      makeRoomMassegeIsLoading = false;
      _safeNotifyListeners();
      return;
    }

    // キューのタイトルとルーム名がセットされているか確認 (通知メッセージに使われるため)
    final String notificationTitle = 'ルーム：${this.roomname ?? "未設定"}';
    final String notificationBody = 'が作成されました。'; // 必要に応じて変更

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
      makeRoomMassegeIsLoading = false;
      notifyListeners();
      return;
    }

    for (String id in allCheckerUserIds){
      final snapshots =
      await FirebaseFirestore.instance.collection('users').doc(id).get();
      final data = snapshots.data();
      final pushNumber = data?['pushNumber'];
      print('Id is $id,pushNumber is $pushNumber');
      if(roomMakeBoolList.contains(pushNumber) == false){
        deleteUserIds.add(id);
        print('You could remove $id!');
      }
    }

    allCheckerUserIds.removeWhere((id) => deleteUserIds.contains(id));

    if (allCheckerUserIds.isEmpty) {
      debugPrint("No checker users found. No notifications will be sent.");
      makeRoomMassegeIsLoading = false;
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
      makeRoomMassegeIsLoading = false;
      _safeNotifyListeners();
      debugPrint("makemessage process finished.");
    }

  }

  final functions1 = FirebaseFunctions.instanceFor(region: 'us-central1');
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
        'type': 'room',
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
            'キューナーの許可が必要です。',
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
        'type': makeroom['type'],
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
        makeroom['type'],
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
      final HttpsCallableResult result = await callable.call<Map<String, dynamic>>({
        'idToken': idToken,
      });

      if (result.data?['success'] != true) {
        // サーバー側でエラーが発生した場合
        throw Exception(result.data?['message'] ?? 'アカウントの削除に失敗しました。');
      }

      // ★ 2. クライアント側で後処理（ログアウトなど）を実行
      // サーバー側でユーザーが削除されたので、クライアントはログアウトするだけ
      await FirebaseAuth.instance.signOut();

      // ★ 3. ユーザーリストから削除
      // これはCloud Functionに任せても良いが、即時性を求めるならクライアントでも実行
      await FirebaseFirestore.instance.collection('usersList').doc(username).delete();

      print('アカウントの削除リクエストが成功し、ログアウトしました。');

    } on FirebaseFunctionsException catch (e) {
      print("Cloud Functionの呼び出しに失敗しました: ${e.message}");
      // ユーザーにエラーを通知する
      rethrow; // エラーを呼び出し元に伝える
    } catch (e) {
      print("アカウント削除プロセスでエラーが発生しました: $e");
      // ユーザーにエラーを通知する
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
  final FirebaseFunctions functions = FirebaseFunctions.instanceFor(region: "us-central1");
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