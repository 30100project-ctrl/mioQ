import 'package:cloud_firestore/cloud_firestore.dart';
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
  String? email;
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


  void startLoading(){
    isLoading = true;
    notifyListeners();
  }

  void endingLoading() {
    isLoading = false;
    notifyListeners();
  }

  Future fetchUser() async {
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
        .collection('allowMember')
        .count().get().then((value) {
      dataCount = value.count;
      notifyListeners();
    });

    if(list.isEmpty){
      allowListNullCheck = true;
    }
    endingLoading();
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
    List<UserRequestInfo>userrequestinfo = snapshot.docs.map((DocumentSnapshot document) {
      Map<String, dynamic> data = document.data() as Map<String, dynamic>;
      final String id = data['allowinfo']['id'];
      final String name = data['allowinfo']['name'];
      final String username = data['allowinfo']['username'];
      final bool? requestBool = data['allowinfo']['bool'];
      preList.add({
        'id':id,
        'username':username,
        'requestBool':requestBool,
      });
      return UserRequestInfo(
          id,username,requestBool);
    }).toList();
    this.userrequestinfo = userrequestinfo;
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
        .collection('allowMember').doc(id);
    await doc.update({
      'allowinfo.bool': bool,
    },);

    if(bool == true){

      final doc4 = FirebaseFirestore.instance.
      collection('users').doc(id);
      await doc4.update({
        'checkNumber': FieldValue.increment(1),
      },);

      final uid = FirebaseAuth.instance.currentUser!.uid;
      final followSnapshot =
      await FirebaseFirestore.instance.collection('users').doc(id).
      collection('check').where('full', isEqualTo: false).get();
      List<prewwww>? Prewwww = followSnapshot.docs.map((DocumentSnapshot document) {
        Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
        final List id = data['id'];
        final number = data['number'];
        followDataCount = id.length;
        followNumber = number;
        preList.add({
          id
        });
        return prewwww(
            id
        );
      }).toList();
      this.Prewwww = Prewwww;
      if (followDataCount! + 1 <= 5000){
        final doc = FirebaseFirestore.instance
            .collection('users').doc(id)
            .collection('check').doc('follow-stock$followNumber-$id');

        await doc.update({
          'id': FieldValue.arrayUnion([uid]),
        });
      }

      final mysnapshot =
      await FirebaseFirestore.instance
          .collection('users').doc(uid).get();
      final mydata = mysnapshot.data();
      this.myname = mydata?['name'];
      this.myusername = mydata?['username'];

      final followerSnapshot =
      await FirebaseFirestore.instance.collection('users').doc(uid).
      collection('checker').where('full', isEqualTo: false).get();
      List<Follower>? follower = followerSnapshot.docs.map((DocumentSnapshot document) {
        Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
        final List id = data['id'];
        final number = data['number'];
        followerDataCount = id.length;
        followerNumber = number;
        followerList.add({
          id
        });
        return Follower(
            id
        );
      }).toList();
      this.follower = follower;

      if (followerDataCount! + 1 <= 5000){
        final doc = FirebaseFirestore.instance
            .collection('users').doc(uid)
            .collection('checker').doc('follower-stock$followNumber-$uid');

        await doc.update({
          'id': FieldValue.arrayUnion([id]),
        });
      }

      final doc3 = FirebaseFirestore.instance.
      collection('users').doc(uid);
      await doc3.update({
        'checkerNumber': FieldValue.increment(1),
      },);

      notifyListeners();
    }else if(bool == false){
      final uid = FirebaseAuth.instance.currentUser!.uid;

      final doc2 = FirebaseFirestore.instance.
      collection('users').doc(uid);
      await doc2.update({
        'checkerNumber': FieldValue.increment(-1),
      },);

      final doc4 = FirebaseFirestore.instance.
      collection('users').doc(id);
      await doc4.update({
        'checkNumber': FieldValue.increment(-1),
      },);


      final followSnapshot =
      await FirebaseFirestore.instance.collection('users').doc(id).
      collection('check').where('id', arrayContains: uid).get();
      List<prewwww>? Prewwww = followSnapshot.docs.map((DocumentSnapshot document) {
        Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
        final List id = data['id'];
        final number = data['number'];
        followDataCount = id.length;
        followNumber = number;
        preList.add({
          id
        });
        return prewwww(
            id
        );
      }).toList();
      this.Prewwww = Prewwww;

      final doc = FirebaseFirestore.instance
          .collection('users').doc(id)
          .collection('check').doc('follow-stock$followNumber-$id');

      await doc.update({
        'id':FieldValue.arrayRemove([uid]),},
      );

      final followerSnapshot =
      await FirebaseFirestore.instance.collection('users').doc(uid).
      collection('checker').where('id', arrayContains: id).get();
      List<Follower>? follower = followerSnapshot.docs.map((DocumentSnapshot document) {
        Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
        final List id = data['id'];
        final number = data['number'];
        followerDataCount = id.length;
        followerNumber = number;
        followerList.add({
          id
        });
        return Follower(
            id
        );
      }).toList();
      this.follower = follower;

      final doc3 = FirebaseFirestore.instance
          .collection('users').doc(uid)
          .collection('checker').doc('follower-stock$followerNumber-$uid');

      await doc3.update({
        'id':FieldValue.arrayRemove([id]),},
      );
    }

  }

  Future deleteBool(id,bool) async{
    if(bool == true){
      final uid = FirebaseAuth.instance.currentUser!.uid;

      final doc2 = FirebaseFirestore.instance.
      collection('users').doc(id);
      await doc2.update({
        'checkNumber': FieldValue.increment(-1),
      },);

      final doc3 = FirebaseFirestore.instance
          .collection('users').doc(uid);
      await doc3.update({
        'checkerNumber': FieldValue.increment(-1),
      },);

      final followSnapshot =
      await FirebaseFirestore.instance.collection('users').doc(id).
      collection('check').where('id', arrayContains: uid).get();
      List<prewwww>? Prewwww = followSnapshot.docs.map((DocumentSnapshot document) {
        Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
        final List id = data['id'];
        final number = data['number'];
        followDataCount = id.length;
        followNumber = number;
        preList.add({
          id
        });
        return prewwww(
            id
        );
      }).toList();
      this.Prewwww = Prewwww;

      final doc = FirebaseFirestore.instance
          .collection('users').doc(id)
          .collection('check').doc('follow-stock$followNumber-$id');

      await doc.update({
        'id':FieldValue.arrayRemove([uid]),},
      );

      final followerSnapshot =
      await FirebaseFirestore.instance.collection('users').doc(uid).
      collection('checker').where('id', arrayContains: id).get();
      List<Follower>? follower = followerSnapshot.docs.map((DocumentSnapshot document) {
        Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
        final List id = data['id'];
        final number = data['number'];
        followerDataCount = id.length;
        followerNumber = number;
        followerList.add({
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

      final myId = FirebaseAuth.instance.currentUser!.uid;
      await FirebaseFirestore.instance
          .collection('users').doc(myId)
          .collection('allowMember').doc(id).delete();
    }else if(bool == false){
      final myId = FirebaseAuth.instance.currentUser!.uid;
      await FirebaseFirestore.instance
          .collection('users').doc(myId)
          .collection('allowMember').doc(id).delete();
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