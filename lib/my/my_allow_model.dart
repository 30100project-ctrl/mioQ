import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/allowlist.dart';
import 'package:qganizer/domain/followerinfo.dart';
import 'package:qganizer/domain/pre.dart';
import 'package:qganizer/domain/userrequestinfo.dart';

class MyAllowModel extends ChangeNotifier{

  String? roomid;
  bool isLoading = false;
  bool reFetchListBool = false;
  String? id;
  String? name;
  String? username;
  String? idPath;
  String? myname;
  String? myusername;
  bool? allowPath;
  int? checkNumber;
  int? checkerNumber;
  int? startLimitCount;
  int limitCount = 4;
  int? dataCount;
  int? followDataCount;
  int? followNumber;
  int? followerDataCount;
  int? followerNumber;
  String? sub;
  String? url1;
  String? url2;
  String? icon;

  var lastDoc;

  List<UserRequestInfo>? userrequestinfo;
  List<AllowList>? allowlist;
  List<prewwww>? Prewwww;
  List<Follower>? follower;
  var list = [];
  var preList = [];
  var followerList = [];

  bool? request;
  bool? allowListNullCheck;
  bool? checkUserBool;

  final functions = FirebaseFunctions.instanceFor(region: "asia-northeast1");

  void startLoading(){
    isLoading = true;
    notifyListeners();
  }

  void endingLoading() {
    isLoading = false;
    notifyListeners();
  }

  Future checkUser(id) async {
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final DocumentSnapshot<Map<String, dynamic>> snapshots =
      await FirebaseFirestore.instance
          .collection('users').doc(uid)
          .collection('allowMember').doc(id)
          .get();

      // ドキュメントが存在するかどうかをチェック
      if (snapshots.exists) {
        checkUserBool = true;
      } else {
        checkUserBool = false;
      }
    } catch (e) {
      // エラーが発生した場合はfalseにしておく、もしくはエラーハンドリング
      checkUserBool = false;
      print("Error checking user: $e");
    }
    // ローディング終了（内部でnotifyListeners()を呼んでいる想定）
  }

  Future fetchUser() async {
    startLoading();
    if(reFetchListBool == true){
      reFetchListBool = false;
    }else{
      startLimitCount = 4;
      list.clear(); // 新規取得時はリストをクリアして重複を防ぐ
    }

    final myId = FirebaseAuth.instance.currentUser!.uid;
    final QuerySnapshot snapshot =
    await FirebaseFirestore.instance
        .collection('users').doc(myId)
        .collection('allowMember').limit(startLimitCount!)
        .get();

    // ★ 1. まず申請リストの基本情報を一括取得
    final List<Map<String, dynamic>> requests = snapshot.docs.map((document) {
      Map<String, dynamic> data = document.data() as Map<String, dynamic>;
      return {
        'id': data['allowinfo']['id'],
        'username': data['allowinfo']['username'],
        'requestBool': data['allowinfo']['bool'],
      };
    }).toList();

    // ★ 2. 各ユーザーの詳細プロフィールを並列（一括）で取得
    final List<Future<void>> detailFutures = requests.map((req) async {
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(req['id']).get();
      final userData = userDoc.data();

      if (userData != null) {
        final Timestamp? time = userData['date'];
        final s = time?.toDate();
        final dateStr = s != null ? '${s.year}/${s.month}/${s.day} ${s.hour}:${s.minute}' : '';

        list.add({
          'id': req['id'],
          'date': dateStr,
          'name': userData['name'],
          'username': userData['username'],
          'checkNumber': userData['checkNumber'],
          'checkerNubber': userData['checkerNumber'],
          'sub': userData['sub'],
          'url1': userData['url1'],
          'url2': userData['url2'],
          'icon': userData['icon'],
          'massege': userData['massege'],
          'bool': req['requestBool'], // 申請ドキュメント側のboolを使用
        });
      } else {
        await deleteId(req['id']); // ユーザーが存在しない場合は削除
      }
    }).toList();

    // 全てのプロフィール取得が終わるまで待つ
    await Future.wait(detailFutures);

    if(snapshot.docs.isNotEmpty){
      lastDoc = snapshot.docs.last;
    }

    // ★ 3. カウント取得と最終通知
    await FirebaseFirestore.instance
        .collection('users').doc(myId)
        .collection('allowMember')
        .count().get().then((value) {
      dataCount = value.count;
    });

    allowListNullCheck = list.isEmpty;

    endingLoading(); // ここで1回だけ notifyListeners() が呼ばれる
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
      deleteId(id);
    }

    if(list.isNotEmpty){
      allowListNullCheck = null;
    }

    notifyListeners();
  }
  Future fetchReDataList() async {
    final myId = FirebaseAuth.instance.currentUser!.uid;
    final QuerySnapshot snapshot =
    await FirebaseFirestore.instance
        .collection('users').doc(myId)
        .collection('allowMember').startAfterDocument(lastDoc).limit(limitCount)
        .get();

    // ★ 修正：取得したドキュメントからプロフィールを一括取得する
    final List<Future<void>> detailFutures = snapshot.docs.map((document) async {
      Map<String, dynamic> data = document.data() as Map<String, dynamic>;
      final String id = data['allowinfo']['id'];
      final bool? requestBool = data['allowinfo']['bool'];

      final userDoc = await FirebaseFirestore.instance.collection('users').doc(id).get();
      final userData = userDoc.data();

      if (userData != null) {
        final Timestamp? time = userData['date'];
        final s = time?.toDate();
        final dateStr = s != null ? '${s.year}/${s.month}/${s.day} ${s.hour}:${s.minute}' : '';

        list.add({
          'id': id,
          'date': dateStr,
          'name': userData['name'],
          'username': userData['username'],
          'checkNumber': userData['checkNumber'],
          'checkerNubber': userData['checkerNumber'],
          'sub': userData['sub'],
          'url1': userData['url1'],
          'url2': userData['url2'],
          'icon': userData['icon'],
          'massege': userData['massege'],
          'bool': requestBool,
        });
      }
    }).toList();

    await Future.wait(detailFutures);

    if (snapshot.docs.isNotEmpty) {
      lastDoc = snapshot.docs.last;
    }
    notifyListeners();
  }

  Future chengebool(bool,id) async {

    final myId = FirebaseAuth.instance.currentUser!.uid;
    final doc =
    await FirebaseFirestore.instance
        .collection('users').doc(myId)
        .collection('allowMember').doc(id);
    await doc.update({
      'allowinfo.bool': bool,
    },);

    if(bool == true){
      await addallowuser(id);
    }else if(bool == false){
      await deleteallowuser(id);
    }

  }

  Future<void> deleteBool(id, bool) async {
    startLoading();
    try {
      if (bool == true) {
        await functions.httpsCallable('deleteallowuser').call({'followedId': id});
      }

      final myId = FirebaseAuth.instance.currentUser!.uid;
      await FirebaseFirestore.instance
          .collection('users').doc(myId)
          .collection('allowMember').doc(id).delete();

      // ★追加：削除ボタンが押されたときのみ、リストから完全に除去する
      list.removeWhere((item) => item['id'] == id);
      if (list.isEmpty) allowListNullCheck = true;

    } catch (e) {
      print("削除エラー: $e");
    } finally {
      endingLoading();
    }
  }

  Future<void> addallowuser(id) async{
    startLoading();
    try {
      await functions.httpsCallable('addallowuser').call({'followedId': id});
      print('addallowuser is successfully!');
    } catch (e) {
      print("addallowuser call failed: $e");
    } finally {
      endingLoading();
    }
  }

  Future<void> deletecheckuser(id) async {
    startLoading();
    try {
      await functions.httpsCallable('deletecheckuser').call({'followedId': id});
      print('deletecheckuser is successfully!');
    } catch (e) {
      print("delelecheckuser call failed: $e");
    } finally {
      endingLoading();
    }
  }
  Future<void> deleteallowuser(id) async {
    startLoading();
    try {
      // ★修正：await を追加して、Functionsの完了を待つ
      await functions.httpsCallable('deleteallowuser').call({'followedId': id});

      // ★追加：成功したら、再読み込みを待たずにローカルのリストから削除（即時反映）
      int index = list.indexWhere((item) => item['id'] == id);
      if (index != -1) {
        list[index]['bool'] = false;
      }

      print('deleteallowuser is successfully!');
    } catch (e) {
      print("deleteallowuser call failed: $e");
    } finally {
      endingLoading(); // ここで notifyListeners() が呼ばれ、画面が更新される
    }
  }

  Future deleteId(id) async{
    final myId = FirebaseAuth.instance.currentUser!.uid;
    await FirebaseFirestore.instance
        .collection('users').doc(myId)
        .collection('allowMember').doc(id).delete();
  }

  Future deleteList() async{
    list.clear();
  }
}