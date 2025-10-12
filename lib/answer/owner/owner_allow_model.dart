import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/allowlist.dart';
import 'package:qganizer/domain/userrequestinfo.dart';

class QueAllowModel extends ChangeNotifier{
  QueAllowModel({
    required this.roomid,
    required this.queid,
  });
  String? roomid;
  String? queid;
  bool isLoading = false;
  bool reFetchListBool = false;
  String? id;
  String? email;
  String? name;
  String? username;
  String? idPath;
  bool? allowPath;
  int? checkNumber;
  int? checkerNumber;
  int? startLimitCount;
  int limitCount = 4;
  int? dataCount;
  String? sub;
  String? url1;
  String? url2;
  String? icon;

  var lastDoc;

  List<UserRequestInfo>? userrequestinfo;
  List<AllowList>? allowlist;
  var list = [];

  bool? request;
  bool? allowListNullCheck;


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

  Future fetchDataList() async {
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
        .collection('que').doc(queid)
        .collection('allowMember').limit(startLimitCount!)
        .get();

    List<UserRequestInfo>userrequestinfo = snapshot.docs.map((DocumentSnapshot document) {
      Map<String, dynamic> data = document.data() as Map<String, dynamic>;
      final String id = data['allowinfo']['id'];
      final String name = data['allowinfo']['name'];
      final String username = data['allowinfo']['username'];
      final bool? requestBool = data['allowinfo']['bool'];
      final String icon = data['allowinfo']['icon'];
      list.add({
        'id':id,
        'username':username,
        'requestBool':requestBool,
      });
      return UserRequestInfo(
          id,username,requestBool);
    }).toList();
    if(snapshot.docs.isNotEmpty){
      lastDoc = snapshot.docs.last;
    }

    await FirebaseFirestore.instance
        .collection('users').doc(myId)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid)
        .collection('allowMember')
        .count().get().then((value) {
      dataCount = value.count;
      notifyListeners();
    });

    if(list.isEmpty){
      allowListNullCheck = true;
    }
  }

  Future fetchReDataList() async {

    final myId = FirebaseAuth.instance.currentUser!.uid;
    final QuerySnapshot snapshot =
    await FirebaseFirestore.instance
        .collection('users').doc(myId)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid)
        .collection('allowMember').startAfterDocument(lastDoc).limit(limitCount)
        .get();

    List<UserRequestInfo>userrequestinfo = snapshot.docs.map((DocumentSnapshot document) {
      Map<String, dynamic> data = document.data() as Map<String, dynamic>;
      final String id = data['allowinfo']['id'];
      final String name = data['allowinfo']['name'];
      final String username = data['allowinfo']['username'];
      final bool? requestBool = data['allowinfo']['bool'];
      final String icon = data['allowinfo']['icon'];
      list.add({
        'id':id,
        'username':username,
        'requestBool':requestBool,
      });
      return UserRequestInfo(
          id,username,requestBool);
    }).toList();
    if(snapshot.docs.isNotEmpty){
      lastDoc = snapshot.docs.last;
    }
    notifyListeners();
  }

  Future chengebool(bool,id) async {

    final myId = FirebaseAuth.instance.currentUser!.uid;
    final doc =
    await FirebaseFirestore.instance
        .collection('users').doc(myId)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid)
        .collection('allowMember').doc(id);
    await doc.update({
      'allowinfo.bool':bool
    },);
  }

  Future deleteBool(id) async{
    final myId = FirebaseAuth.instance.currentUser!.uid;
    await FirebaseFirestore.instance
        .collection('users').doc(myId)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid)
        .collection('allowMember').doc(id).delete();
  }

  Future deleteList() async{
    list.clear();
  }
}