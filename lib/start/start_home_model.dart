
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/followerinfo.dart';
import 'package:qganizer/domain/pre.dart';
import 'package:qganizer/domain/startinfo.dart';
import 'package:qganizer/domain/userinfo.dart';

class StartHomeModel extends ChangeNotifier{
  bool isLoading = true;
  String? idPath;

  String? email;
  String? name;
  String? username;

  int? checkNumber;
  int? checkerNumber;
  String? sub;
  String? url1;
  String? url2;
  String? icon;
  String? icon2;
  String? roomname;
  String? roomsub;
  String? roompassword;
  String? openmode;
  String? openlimit;
  String? playerPoint;
  String? playerRank;
  String? plan;
  String? prePlan;
  int? pushId;
  int? queCount;
  int?queLimit;
  int? peopleCount;
  int? peopleLimit;
  int? cap;
  int? startLimitCount;
  int? playListStartLimitCount;
  int limitCount = 4;
  int playListLimitCount = 4;
  int? dataCount;
  int? playListDataCount;
  List<prewwww>? Prewwww;
  var list = [];
  var playlist = [];
  bool reFetchListBool = false;

  bool? private;
  bool? roomListNullCheck;
  bool? playListNullCheck;
  bool? delete;


  List<UserInfos>? userinfos;
  List<StartInfo>? startinfo;
  List idList = [];
  List deletedList = [];
  List deleteIdList = [];
  List miniIdList = [];
  int? followDataCount;
  int? followNumber;
  String? date;
  String? massegeType;
  String? queMassegeType;
  String? massege;
  String? queMassege;

  var lastDoc;
  String? lastId;
  DateTime nowtime = DateTime.now(); //引数に現在日時

  // ★★★ 追加 ★★★
  // モデルが破棄されたかどうかを追跡するフラグ
  bool _isDisposed = false;

  // ★★★ 追加 ★★★
  // ChangeNotifierのdisposeメソッドをオーバーライドする
  @override
  void dispose() {
    _isDisposed = true; // 破棄されたらフラグを立てる
    super.dispose(); // 親クラスのdisposeを呼び出す
  }

  void startLoading(){
    isLoading = true;
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  void endingLoading() {
    isLoading = false;
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  void fetchUser() async{
    startLoading();
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final DocumentSnapshot<Map<String, dynamic>> snapshots =
    await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final data = snapshots.data();
    this.name = data?['name'];
    this.username = data?['username'];
    this.checkNumber = data?['checkNumber'];
    this.checkerNumber = data?['checkerNumber'];
    this.sub = data?['sub'];
    this.url1 = data?['url1'];
    this.url2 = data?['url2'];
    this.pushId = data?['pushId'];

    fetchUserList();
    if (!_isDisposed) {
      notifyListeners();
    }
  }


  Future fetchUserList() async{
    final myId = FirebaseAuth.instance.currentUser!.uid;

    final QuerySnapshot snapshot =
    await FirebaseFirestore.instance
        .collection('users').doc(myId).collection('check')
        .get();

    final List<prewwww> Prewwww = snapshot.docs.map((DocumentSnapshot document) {
      Map<String, dynamic> data = document.data() as Map<String, dynamic>;
      final List ids = data['id'];
      dataCount = ids.length;
      for (var id in ids){
        idList.add(id);
      }
      return prewwww(ids);
    }).toList();
    this.Prewwww = Prewwww;
    if (!_isDisposed) {
      notifyListeners();
    }

    if(reFetchListBool == true){
      reFetchListBool = false;
    }else{
      startLimitCount = 10;
    }
    if(idList.isNotEmpty){
      final QuerySnapshot<Map<String, dynamic>> snapshots =
      await FirebaseFirestore.instance
          .collection('users')
          .where('uid', whereIn: idList)
          .orderBy('date', descending: true)
          .limit(startLimitCount!).get();
      final List<StartInfo> startinfo = snapshots.docs.map((DocumentSnapshot document) {
        final String id = document.id;
        miniIdList.add(id);
        deleteIdList.add(id);
        idList.remove(id);
        final String name = 'as';
        final String username = 'sd';
        return StartInfo(id,name,username);
      }).toList();
      this.startinfo = startinfo;
      fetchDataList(miniIdList);
      if(snapshots.docs.isNotEmpty){
        lastDoc = snapshots.docs.last;
      }
      // if(idList.isNotEmpty){
      //   for(String id in idList){
      //     dataCount -= 1;
      //     final uid = FirebaseAuth.instance.currentUser!.uid;
      //
      //     final doc2 = FirebaseFirestore.instance.
      //     collection('users').doc(uid);
      //     await doc2.set({
      //       'checkNumber': FieldValue.increment(-1),
      //     },
      //       SetOptions(merge: true),);
      //
      //     final followSnapshot =
      //     await FirebaseFirestore.instance.collection('users').doc(uid).
      //     collection('check').where('id', arrayContains: id).get();
      //     List<prewwww>? Prewwww = followSnapshot.docs.map((DocumentSnapshot document) {
      //       Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
      //       final List id = data['id'];
      //       final number = data['number'];
      //       followDataCount = id.length;
      //       followNumber = number;
      //       deletedList.add({
      //         id
      //       });
      //       return prewwww(
      //           id
      //       );
      //     }).toList();
      //     this.Prewwww = Prewwww;
      //
      //     final doc = FirebaseFirestore.instance
      //         .collection('users').doc(uid)
      //         .collection('check').doc('follow-stock$followNumber-$uid');
      //
      //     await doc.update({
      //       'id':FieldValue.arrayRemove([id]),},
      //     );
      //   }
      // }
    }
    endingLoading();
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  Future fetchReUSerList() async{

    final QuerySnapshot<Map<String, dynamic>> snapshots =
    await FirebaseFirestore.instance
        .collection('users')
        .orderBy('date', descending: true)
        .where('uid', whereIn: idList).startAfterDocument(lastDoc).limit(limitCount).get();
    final List<StartInfo> startinfo = snapshots.docs.map((DocumentSnapshot document) {
      Map<String, dynamic> data = document.data() as Map<String, dynamic>;
      final String id = document.id;
      miniIdList.add(id);
      final String name = data['name'];
      final String username = data['username'];
      return StartInfo(id,name,username);
    }).toList();
    this.startinfo = startinfo;
    fetchDataList(miniIdList);
    if(snapshots.docs.isNotEmpty){
      lastDoc = snapshots.docs.last;
    }
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  Future fetchDataList(miniIdList) async {
    for(String id in miniIdList){
      final snapshot =
      await FirebaseFirestore.instance
          .collection('users').doc(id).get();

      final data = snapshot.data();
      final Timestamp? time = data!['date'];
      final s = time?.toDate();
      final String name = data['name'];
      final String username = data['username'];
      date = s != null ?
      '${s.year}/${s.month}/${s.day} ${s.hour}:${s.minute}' : null;
      massegeType = data['massegeType'];
      queMassegeType = data['queMassegeType'];
      massege = data['massege'];
      queMassege = data['queMassege'];
      icon = data['icon'];
      if(data.isNotEmpty){
        if(queMassege != '' && queMassege != null){
          final uid = FirebaseAuth.instance.currentUser!.uid;
          final snapshot =
          await FirebaseFirestore.instance
              .collection('users').doc(id)
              .collection('hostRoom').doc(data['accessId'])
              .collection('allowMember').doc(uid).get();
          final data2 = snapshot.data();
          if(data2 == null || data2?['allowinfo']['bool'] == false){
            list.add({
              'allow':data2?['allowinfo']['bool'],
              'id':id,
              'name':name,
              'username':username,
              'date': date,
              'massegeType':massegeType,
              'massege': massege,
              'queMassege': '',
              'icon': icon,
            });
          }else if(data2!.isNotEmpty || data2['allowinfo']['bool'] == true){
          list.add({
            'allow':data2?['allowinfo']['bool'],
            'massegeType':queMassegeType,
            'id':id,
            'name':name,
            'username':username,
            'date': date,
            'massege':'',
            'queMassege': queMassege,
            'icon': icon,
          });
          }
        }else{
          list.add({
            'allow':false,
            'id':id,
            'name':name,
            'username':username,
            'date': date,
            'massegeType':massegeType,
            'massege': massege,
            'queMassege': '',
            'icon': icon,
          });
        }
      }
    }
    miniIdList.clear();
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  void deleteList() async{
    idList.clear();
    list.clear();
  }
  
}

