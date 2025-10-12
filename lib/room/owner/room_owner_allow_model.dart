import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/allowlist.dart';
import 'package:qganizer/domain/followerinfo.dart';
import 'package:qganizer/domain/pre.dart';
import 'package:qganizer/domain/startinfo.dart';
import 'package:qganizer/domain/userrequestinfo.dart';

class RoomOwnerAllowModel extends ChangeNotifier{
  RoomOwnerAllowModel({
   required this.roomid,
    required this.roomname,
});
   String? roomname;
  String? roomid;
  bool isLoading = false;
  bool reFetchListBool = false;
  bool? allowListNullCheck;
  String? id;
  String? email;
  String? name;
  String? username;
  String? idPath;
  bool? allowPath;
  int? checkNumber;
  int? checkerNumber;
  int? startLimitCount;
  int? followDataCount;
  int? followerDataCount;
  int? followerNumber;
  int limitCount = 4;
  int dataCount = 0;
  String? sub;
  String? fcm;
  String? url1;
  String? url2;
  String? icon;

  var lastDoc;

  List<UserRequestInfo>? userrequestinfo;
  List<AllowList>? allowlist;
  List<prewwww>? Prewwww;
  List<StartInfo>? startinfo;
  List<Follower>? follower;
  var list = [];
  var idList = [];
  var followList = [];
  var preList = [];
  var allCheckerUserIds = [];
  List roomAllowBoolList = [1,2,4,5,6,8,9,10,14,15,16,20,21,23,27];
  bool? request;
  bool? messagingLoading;
  bool? checkerListNullCheck;
  bool allowMembetBool = false;


  void startLoading(){
    isLoading = true;
    notifyListeners();
  }

  void endingLoading() {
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

  Future fetchUser() async{
    startLoading();
    if(reFetchListBool == true){
      reFetchListBool = false;
    }else{
      startLimitCount = 4;
    }
    final myId = FirebaseAuth.instance.currentUser!.uid;
    final QuerySnapshot snapshot =
    await FirebaseFirestore.instance
        .collection('users').doc(myId)
        .collection('hostRoom').doc(roomid)
        .collection('allowMember').limit(startLimitCount!)
        .get();
    List<UserRequestInfo>userrequestinfo = snapshot.docs.map((DocumentSnapshot document) {
      Map<String, dynamic> data = document.data() as Map<String, dynamic>;
      final String id = data['allowinfo']['id'];
      final String username = data['allowinfo']['username'];
      final bool? requestBool = data['allowinfo']['bool'];
      preList.add({
        'id':id,
        'username':username,
        'requestBool':requestBool,
      });
      fetchDataList(id,requestBool);
      return UserRequestInfo(
          id,username,requestBool);
    }).toList();
    this.userrequestinfo = userrequestinfo;
    if(snapshot.docs.isNotEmpty){
      lastDoc = snapshot.docs.last;
    }
    await FirebaseFirestore.instance
        .collection('users').doc(myId)
        .collection('hostRoom').doc(roomid)
        .collection('allowMember')
        .count().get().then((value) {
      dataCount = value.count!;
    });
    notifyListeners();
  }

  Future fetchDataList(id,bool) async {
    final snapshot =
    await FirebaseFirestore.instance
        .collection('users').doc(id).get();
    final data = snapshot.data();
    if(data != null){
      final Timestamp? time = data['date'];
      final s = time?.toDate();
      final date = '${s?.year}/${s?.month}/${s?.day} ${s?.hour}:${s?.minute}';
      final String? email = 'email';
      final String? name = data['name'];
      final String? username = data['username'];
      final int? checkNumber = data['checkNumber'];
      final int? checkerNumber = data['checkerNumber'];
      final String? sub = data['sub'];
      final String? url1 = data['url1'];
      final String? url2 = data['url2'];
      final String? icon = data['icon'];
      final String? massege = data['massege'];
        list.add({
          'id':id,
          'date': date,
          'email':email,
          'name':name,
          'username':username,
          'checkNumber':checkNumber,
          'checkerNubber':checkerNumber,
          'sub':sub,
          'url1':url1,
          'url2':url2,
          'icon':icon,
          'massege':massege,
          'bool':bool,
        });
    }
    if(data == null) {
      deleteBool(id);
    }

    if(list.isNotEmpty){
      checkerListNullCheck = null;
    }

    notifyListeners();
  }

  Future fetchReUser() async {
    final myId = FirebaseAuth.instance.currentUser!.uid;
    final QuerySnapshot snapshot =
    await FirebaseFirestore.instance
        .collection('users').doc(myId)
        .collection('hostRoom').doc(roomid)
        .collection('allowMember').startAfterDocument(lastDoc).limit(limitCount)
        .get();
    List<UserRequestInfo>userrequestinfo = snapshot.docs.map((DocumentSnapshot document) {
      Map<String, dynamic> data = document.data() as Map<String, dynamic>;
      final String id = data['allowinfo']['id'];
      final String username = data['allowinfo']['username'];
      final bool? requestBool = data['allowinfo']['bool'];
      preList.add({
        'id':id,
        'username':username,
        'requestBool':requestBool,
      });
      fetchDataList(id,requestBool);
      return UserRequestInfo(
          id,username,requestBool);
    }).toList();
    this.userrequestinfo = userrequestinfo;
    if(snapshot.docs.isNotEmpty){
      lastDoc = snapshot.docs.last;
    }
    await FirebaseFirestore.instance
        .collection('users').doc(myId)
        .collection('hostRoom').doc(roomid)
        .collection('allowMember')
        .count().get().then((value) {
      dataCount = value.count!;
    });
    notifyListeners();
  }

  Future chengebool(bool,id) async {

    final myId = FirebaseAuth.instance.currentUser!.uid;
    final doc =
    await FirebaseFirestore.instance
        .collection('users').doc(myId)
        .collection('hostRoom').doc(roomid)
        .collection('allowMember').doc(id);
    await doc.update({
      'allowinfo.bool': bool,
    },);
    if(bool == true){
      allCheckerUserIds.clear();
      messagingLoading = true;
      if(messagingLoading == true){
        try {
          allCheckerUserIds.add(id);
          print(allCheckerUserIds);
          final HttpsCallable callable = functions.httpsCallable('sendNotificationToUsers'); // 作成したCloud Function名
          final HttpsCallableResult result = await callable.call(<String, dynamic>{
            'targetUserIds': allCheckerUserIds, // 通知対象のユーザーIDのリスト
            'title': 'ルーム:${roomname}',
            'body': 'への入室が許可されました。',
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
          _safeNotifyListeners();
          debugPrint("makemessage process finished.");
        }
        messagingLoading = false;
      }
    }

  }

  Future deleteBool(id) async{
    final myId = FirebaseAuth.instance.currentUser!.uid;
    await FirebaseFirestore.instance
        .collection('users').doc(myId)
        .collection('hostRoom').doc(roomid)
        .collection('allowMember').doc(id).delete();
  }

  Future deleteList() async{
    list.clear();
  }

  final functions = FirebaseFunctions.instanceFor(region: 'us-central1');
  void push(roomname,tokenText,id) async {
    if(allowMembetBool == true){
      try {
        final HttpsCallable callable = functions.httpsCallable('pushtalk');
        await callable.call({
          'title': 'ルーム：${roomname} ',
          'body': 'への入室が許可されました。',
          'token': tokenText
        });// 関数を呼び出し、引数を渡す
      } catch (e) {
        print('エラー: $e'); // エラーハンドリング
      }
      allowMembetBool = false;
    }
  }
}