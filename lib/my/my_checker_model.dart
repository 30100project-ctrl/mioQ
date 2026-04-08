import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/followerinfo.dart';
import 'package:qganizer/domain/pre.dart';
import 'package:qganizer/domain/startinfo.dart';

import '../domain/userinfo.dart';

class MyCheckerModel extends ChangeNotifier {
  MyCheckerModel({
    required this.id,
  });

  String? id;
  bool isLoading = false;
  String? name;
  String? username;

  int? checkNumber;
  int? checkerNumber;
  int dataCount = 0;
  int limitCount = 5;
  int? followerDataCount;
  int? followerNumber;
  String? sub;
  String? url1;
  String? url2;
  String? icon;

  int? startLimitCount;
  var lastDoc;

  String? idPath;
  List<prewwww>? Prewwww;
  List<StartInfo>? startinfo;
  List<UserInfos>? userinfos;
  List<Follower>? follower;
  var list = [];
  var idList = [];
  var deleteIdList = [];
  var followerList = [];
  List followList = [];

 bool reFetchListBool = false;
 bool? checkerListNullCheck;
  void startLoading() {
    isLoading = true;
    notifyListeners();
  }

  void endingLoading() {
    isLoading = false;
    notifyListeners();
  }

  Future fetchUser() async{
    startLoading();
    final QuerySnapshot snapshot =
    await FirebaseFirestore.instance
        .collection('users').doc(id)
        .collection('checker')
        .orderBy('number',descending:false)
        .where('delete',isEqualTo: null)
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
    endingLoading();

    if(reFetchListBool == true){
      reFetchListBool = false;
    }else{
      startLimitCount = 10;
    }

    if(idList.isNotEmpty){
      final QuerySnapshot<Map<String, dynamic>> snapshots =
      await FirebaseFirestore.instance
          .collection('users')
          .orderBy('date', descending: false)
          .where('uid', whereIn: idList)
          .limit(startLimitCount!).get();
      final List<StartInfo> startinfo = snapshots.docs.map((DocumentSnapshot document) {
        final String id = document.id;
        final String name = 'as';
        final String username = 'sd';
        idList.remove(id);
        fetchDataList(id);
        return StartInfo(id,name,username);
      }).toList();
      this.startinfo = startinfo;
      if(snapshots.docs.isNotEmpty){
        lastDoc = snapshots.docs.last;
      }
    }

    if(idList.isNotEmpty){
     for (String id in idList){
       dataCount -= 1;
       final uid = FirebaseAuth.instance.currentUser!.uid;

       final shardId = (DateTime.now().millisecond % 10).toString();
       final myShardRef = FirebaseFirestore.instance
           .collection('users').doc(uid)
           .collection('shards').doc(shardId);

       await myShardRef.set({
         'checkerNumber': FieldValue.increment(-1),
       }, SetOptions(merge: true));


       final followerSnapshot =
       await FirebaseFirestore.instance.collection('users').doc(uid).
       collection('checker').where('id', arrayContains: id).get();
       List<Follower>? follower = followerSnapshot.docs.map((DocumentSnapshot document) {
         Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
         final List id = data['id'];
         final number = data['number'];
         followerDataCount = id.length;
         followerNumber = number;
         followList.add({
           id
         });
         return Follower(
             id
         );
       }).toList();
       this.follower = follower;

       final doc4 = FirebaseFirestore.instance
           .collection('users').doc(uid)
           .collection('checker').doc('follower-stock$followerNumber-$uid');

       await doc4.update({
         'id':FieldValue.arrayRemove([id]),},
       );
     }
    }

    if(dataCount == 0){
      checkerListNullCheck = true;
    }
    notifyListeners();
  }

  Future fetchReUSerList() async{

    final QuerySnapshot<Map<String, dynamic>> snapshots =
    await FirebaseFirestore.instance
        .collection('users')
        .orderBy('date', descending: false).where('uid', whereIn: idList).startAfterDocument(lastDoc).limit(limitCount).get();
    final List<StartInfo> startinfo = snapshots.docs.map((DocumentSnapshot document) {
      Map<String, dynamic> data = document.data() as Map<String, dynamic>;
      final String id = document.id;
      final String name = data['name'];
      final String username = data['username'];
      fetchDataList(id);
      return StartInfo(id,name,username);
    }).toList();
    this.startinfo = startinfo;
    if(snapshots.docs.isNotEmpty){
      lastDoc = snapshots.docs.last;
    }
    notifyListeners();
  }

  Future fetchDataList(id) async {
    final snapshot =
    await FirebaseFirestore.instance
        .collection('users').doc(id).get();
    final data = snapshot.data();
    final String? delete = data?['delete'];
    if(delete == null){

      int totalCheck = 0;
      int totalChecker = 0;
      final shardSnapshots = await FirebaseFirestore.instance
          .collection('users').doc(id).collection('shards').get();

      for (var doc in shardSnapshots.docs) {
        totalCheck += (doc.data()['checkNumber'] as num? ?? 0).toInt();
        totalChecker += (doc.data()['checkerNumber'] as num? ?? 0).toInt();
      }

      final Timestamp? time = data!['date'];
      final s = time?.toDate();
      final date = '${s?.year}/${s?.month}/${s?.day} ${s?.hour}:${s?.minute}';
      final String name = data['name'];
      final String username = data['username'];
      final String sub = data['sub'];
      final String url1 = data['url1'];
      final String url2 = data['url2'];
      final String icon = data['icon'];
      final String massege = data['massege'];
      if(date.isNotEmpty){
        list.add({
          'id':id,
          'date': date,
          'name':name,
          'username':username,
          'checkNumber': totalCheck,
          'checkerNubber': totalChecker,
          'sub':sub,
          'url1':url1,
          'url2':url2,
          'icon':icon,
          'massege':massege,
        });
      }
    }else{
      deletecheckuser(id);
    }

    notifyListeners();
  }

  Future deleteList() async{
    list.clear();
  }

  Future<void> deletecheckuser(id) async{
    final uid = FirebaseAuth.instance.currentUser!.uid;

    // 修正：本体ドキュメントへの直接 increment を廃止
    final shardId = (DateTime.now().millisecond % 10).toString();
    final myShardRef = FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('shards').doc(shardId);

    await myShardRef.set({
      'checkerNumber': FieldValue.increment(-1),
    }, SetOptions(merge: true));

    final followSnapshot =
    await FirebaseFirestore.instance.collection('users').doc(uid).
    collection('checker').where('id', arrayContains: id).get();
    List<prewwww>? Prewwww = followSnapshot.docs.map((DocumentSnapshot document) {
      Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
      final List id = data['id'];
      final number = data['number'];
      followerDataCount = id.length;
      followerNumber = number;
      followerList.add({
        id
      });
      return prewwww(
          id
      );
    }).toList();
    this.Prewwww = Prewwww;


    final doc4 = FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('checker').doc('follower-stock$followerNumber-$uid');
    await doc4.update({
      'id':FieldValue.arrayRemove([id]),},
    );
  }
}