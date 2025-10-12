import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/followerinfo.dart';
import 'package:qganizer/domain/followinfo.dart';
import 'package:qganizer/domain/pre.dart';
import 'package:qganizer/domain/preroominfo.dart';
import 'package:qganizer/domain/roominfo.dart';
import 'package:qganizer/domain/startinfo.dart';

class PlayerHomeModel extends ChangeNotifier{

   PlayerHomeModel ({
     required this.id,
   });
   final String? id;

  bool isLoading = true;
  String? email;
  String? myname;
  String? name;
  String? inname;
  String? myusername;
  String? username;
  String? inusername;

  int? myCheckNumber;
  int checkNumber = 0;
  int checkerNumber = 0;
  int fetchNumber = 0;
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
  String? inicon;

  bool? requestUserBool;
  bool? requestRoomBool;
  bool? roomListNullCheck;
  String? requestId;
  String? roomid;

  String? checkname;
  bool? checkbool;
   bool? checkerChangeBool;
  String? idPath;

  bool? requestMember;
  bool? private;
  bool lock = false;

  var stopWatch = Stopwatch();

   bool reFetchListBool = false;
  List<RoomInfo>? roominfo;
  List<PreRoomInfo>? preroominfo;
  List<StartInfo>? startinfo;
  List<Followinfo>? followinfo;
  List<prewwww>? Prewwww;
  List<Follower>? follower;
  var lastDoc;
  var list = [];
  var prelist = [];
  var followList = [];
  List infoList = [];
  List followInfoList = [];
  bool? deleteAcount;


  void startLoading(){
    isLoading = true;
    notifyListeners();
  }

  void endingLoading() {
    isLoading = false;
    notifyListeners();
  }

  void fetchUser() async{
    final DocumentSnapshot<Map<String, dynamic>> snapshots =
    await FirebaseFirestore.instance.collection('users').doc(id).get();
    final data = snapshots.data();
    if(data != null){
      this.name = data['name'];
      this.username = data['username'];
      this.checkNumber = data['checkNumber'];
      this.checkerNumber = data['checkerNumber'];
      this.sub = data['sub'];
      this.url1 = data['url1'];
      this.url2 = data['url2'];
      this.icon = data['icon'];
      this.private = data['private'];

      checkuser(private);

      if(this.private == true){
        final uid = FirebaseAuth.instance.currentUser!.uid;
        final QuerySnapshot<Map<String, dynamic>> snapshots =
        await FirebaseFirestore.instance.collection('users').doc(uid)
            .collection('check').where('id',arrayContains: id).get();
        List<Followinfo>? followinfo = snapshots.docs.map((DocumentSnapshot document) {
          Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
          followInfoList.add({
            'full': data['full'],
            'id': data['id'],
            'number':data['number'],
          });
          return Followinfo(
              data['full'],data['id'],data['number']
          );
        }).toList();
        this.followinfo = followinfo;
        if(followInfoList.isEmpty){
          lock = true;
        }else{
          lock = false;
        }
      }

      if(private == true){
        final uid = FirebaseAuth.instance.currentUser!.uid;
        final snapshots =
        await FirebaseFirestore.instance
            .collection('users').doc(id)
            .collection('allowMember').doc(uid).snapshots();
        snapshots.listen((snapshot) {
          final data = snapshot.data();
          if(data == null){
            requestUserBool = null;
          }else{
            requestUserBool = data['allowinfo']['bool'];
          }
        });
        notifyListeners();
      }
    }else if(data == null){
      deleteAcount = true;
    }
    endingLoading();
    notifyListeners();
  }

   void fetchCheckNumber() async{
     startLoading();
     final DocumentSnapshot<Map<String, dynamic>> snapshots =
     await FirebaseFirestore.instance.collection('users').doc(id).get();
     final data = snapshots.data();
     this.checkNumber = data?['checkNumber'];
     endingLoading();
     notifyListeners();
   }

   void fetchCheckerNumber() async{
     startLoading();
     final DocumentSnapshot<Map<String, dynamic>> snapshots =
     await FirebaseFirestore.instance.collection('users').doc(id).get();
     final data = snapshots.data();
     this.checkerNumber = data?['checkerNumber'];
     endingLoading();
     notifyListeners();
   }
  void fetchReUser() async{
     final Stream<DocumentSnapshot<Map<String, dynamic>>> snapshots =
     await FirebaseFirestore.instance.collection('users').doc(id).snapshots();
     snapshots.listen((snapshot) {
       final data = snapshot.data();
       this.name = data?['name'];
       this.username = data?['username'];
       this.checkNumber = data?['checkNumber'];
       this.checkerNumber = data?['checkerNumber'];
       this.sub = data?['sub'];
       this.url1 = data?['url1'];
       this.url2 = data?['url2'];
       this.icon = data?['icon'];
       this.private = data?['private'];

       notifyListeners();
     });
   }

   Future fetchRoomList() async{
     if(reFetchListBool == true){
       reFetchListBool = false;
     }else{
       startLimitCount = 4;
     }
     final QuerySnapshot<Map<String, dynamic>> snapshots =
     await FirebaseFirestore.instance
         .collection('users').doc(id)
         .collection('hostRoom')
         .orderBy('date', descending: true)
         .where('delete',isEqualTo: false)
         .limit(startLimitCount!).get();
       List<RoomInfo>? roominfo = snapshots.docs.map((DocumentSnapshot document) {
         Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
         final Map<String, dynamic> makeroom =  data['makeroom'];
         final Timestamp date = data['date'];
         this.roomid = makeroom['id'];
         list.add({
           'delete': data['delete'],
           'date': date,
           'type': makeroom['type'],
           'id': makeroom['id'],
           'roomname': makeroom['roomname'],
           'roomsub': makeroom['roomsub'],
           'roompassword': makeroom['roompassword'],
           'openmode': makeroom['openmode'],
           'openlimit': makeroom['openlimit'],
           'plan':makeroom['plan'],
           'queCount': makeroom['queCount'],
           'peopleCount': makeroom['peopleCount'],
           'cap':makeroom['cap'],
         });
         return RoomInfo(
           data['delete'],
           date,
           makeroom['type'],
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
     if(snapshots.docs.isNotEmpty){
       lastDoc = snapshots.docs.last;
     }

     await FirebaseFirestore.instance
         .collection('users').doc(id)
         .collection('hostRoom')
         .orderBy('date', descending: true)
         .where('delete',isEqualTo: false)
         .count().get().then((value) {
       dataCount = value.count;
     });
     if(list.isEmpty){
       roomListNullCheck = true;
     }
     notifyListeners();
   }
   Future fetchReRoomList() async{
     final QuerySnapshot<Map<String, dynamic>> snapshots =
     await FirebaseFirestore.instance
         .collection('users').doc(id)
         .collection('hostRoom')
         .orderBy('date', descending: true)
         .where('delete',isEqualTo: false)
         .startAfterDocument(lastDoc).limit(limitCount).get();
     List<RoomInfo>? roominfo = snapshots.docs.map((DocumentSnapshot document) {
       Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
       final Map<String, dynamic> makeroom =  data['makeroom'];
       final Timestamp date = data['date'];
       this.roomid = makeroom['id'];
       list.add({
         'delete':data['delete'],
         'date': date,
         'type': makeroom['type'],
         'id': makeroom['id'],
         'roomname': makeroom['roomname'],
         'roomsub': makeroom['roomsub'],
         'roompassword': makeroom['roompassword'],
         'openmode': makeroom['openmode'],
         'openlimit': makeroom['openlimit'],
         'plan':makeroom['plan'],
         'queCount': makeroom['queCount'],
         'peopleCount': makeroom['peopleCount'],
         'cap':makeroom['cap'],
       });
       return RoomInfo(
         data['delete'],
         date,
         makeroom['type'],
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
lastDoc = snapshots.docs.last;
notifyListeners();
   }

   Future<void> addAllowQueRequestUser(myid,roomid,queid) async {
     final uid = FirebaseAuth.instance.currentUser!.uid;
     final snapshot =
     await FirebaseFirestore.instance.collection('users').doc(uid).get();

     final data = snapshot.data();
     final name = data?['name'];
     final username = data?['username'];
     final icon = data?['icon'];

     final doc = FirebaseFirestore.instance
         .collection('users').doc(myid)
         .collection('hostRoom').doc(roomid)
         .collection('que').doc(queid)
         .collection('allowMember').doc(uid);
     await doc.set({
       'allowinfo': {
         'username': username,
         'id': doc.id,
         'bool': false,
       }
     });
   }

   Future checkuser(private) async{
    final DocumentSnapshot<Map<String, dynamic>> mySnapshots =
    await FirebaseFirestore.instance.collection('users').doc(id).get();
    final mydata = mySnapshots.data();
    this.followNumber = null;

    this.myCheckNumber = mydata?['checkNumber'] == null ? 0 : mydata?['checkNumber'];
     final uid = FirebaseAuth.instance.currentUser!.uid;
       final QuerySnapshot<Map<String, dynamic>> snapshots =
       await FirebaseFirestore.instance
           .collection('users')
           .doc(uid)
           .collection('check')
           .where('id',arrayContains: id)
           .get();

       List<prewwww>? Prewwww = snapshots.docs.map((DocumentSnapshot document) {
         Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
         final List id = data['id'];
         final number = data['number'];
         followDataCount = id.length;
         followNumber = number;
         list.add({
           id
         });
         return prewwww(
             id
         );
       }).toList();
       this.Prewwww = Prewwww;

       if(followNumber == null){
         this.checkbool = false;
       }else{
         this.checkbool = true;
       }

       if(private == true){
         final uid = FirebaseAuth.instance.currentUser!.uid;
         final snapshots =
         await FirebaseFirestore.instance
             .collection('users').doc(id)
             .collection('allowMember').doc(uid).snapshots();
         snapshots.listen((snapshot) {
           final data = snapshot.data();
           if(data == null){
             requestUserBool = null;
           }else{
             requestUserBool = data['allowinfo']['bool'];
           }
         });
         notifyListeners();
       }
     notifyListeners();
   }

   Future<void> addcheckuser() async{
     checkerNumber += 1;
     final uid = FirebaseAuth.instance.currentUser!.uid;
     final followSnapshot =
     await FirebaseFirestore.instance.collection('users').doc(uid).
     collection('check').where('full', isEqualTo: false).get();
     List<prewwww>? Prewwww = followSnapshot.docs.map((DocumentSnapshot document) {
       Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
       final List id = data['id'];
       final number = data['number'];
       followDataCount = id.length;
       followNumber = number;
       list.add({
         id
       });
       return prewwww(
         id
       );
     }).toList();
     this.Prewwww = Prewwww;
     if (followDataCount! + 1 <= 5000){
       final doc = FirebaseFirestore.instance
           .collection('users').doc(uid)
           .collection('check').doc('follow-stock$followNumber-$uid');

       await doc.update({
         'id': FieldValue.arrayUnion([id]),
       });
     }

     final mysnapshot =
     await FirebaseFirestore.instance
         .collection('users').doc(uid).get();
     final mydata = mysnapshot.data();
     this.myname = mydata?['name'];
     this.myusername = mydata?['username'];

     final followerSnapshot =
     await FirebaseFirestore.instance.collection('users').doc(id).
     collection('checker').where('full', isEqualTo: false).get();
     List<Follower>? follower = followerSnapshot.docs.map((DocumentSnapshot document) {
       Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
       final List id = data['id'];
       final number = data['number'];
       followerDataCount = id.length;
       followerNumber = number;
       list.add({
         id
       });
       return Follower(
           id
       );
     }).toList();
     this.follower = follower;

     if (followerDataCount! + 1 <= 1000){
       final doc = FirebaseFirestore.instance
           .collection('users').doc(id)
           .collection('checker').doc('follower-stock$followerNumber-$id');

       await doc.update({
         'id': FieldValue.arrayUnion([uid]),
       }
       );
     }else if(followerDataCount! + 1 > 1000){
       final doc = FirebaseFirestore.instance
           .collection('users').doc(id)
           .collection('checker').doc('follower-stock$followerNumber-$id');

       await doc.update({
         'full': true,
       }
       );
       final doc2 = FirebaseFirestore.instance
           .collection('users').doc(id)
           .collection('checker').doc('follower-stock${followerNumber! + 1}-$id');

       await doc2.set({
         'id':[uid],
         'full':false,
         'number':followerNumber! + 1,
       });
     }

     final doc3 = FirebaseFirestore.instance.
     collection('users').doc(uid);
     await doc3.update({
       'checkNumber': FieldValue.increment(1),
     },);


     final doc4 = FirebaseFirestore.instance
         .collection('users').doc(id);
     await doc4.update({
       'checkerNumber': FieldValue.increment(1),
     },);

     notifyListeners();
   }
   Future<void> addAllowRequestUser(id) async {
     final uid = FirebaseAuth.instance.currentUser!.uid;
     final snapshot =
     await FirebaseFirestore.instance.collection('users').doc(uid).get();

     final data = snapshot.data();
     inname = data?['name'];
     inusername = data?['username'];
     inicon = data?['icon'];
     final doc = FirebaseFirestore.instance
         .collection('users').doc(id)
         .collection('allowMember').doc(uid);
     await doc.set({
       'allowinfo': {
         'username': inusername,
         'id': uid,
         'bool': false,
       }
     });
   }

   Future<void> deletecheckuser() async{
    checkerNumber -= 1;
     final uid = FirebaseAuth.instance.currentUser!.uid;

     FirebaseFirestore.instance
         .collection('users').doc(id)
         .collection('checker').doc(uid).delete();

     final doc2 = FirebaseFirestore.instance.
     collection('users').doc(uid);
     await doc2.update({
       'checkNumber': FieldValue.increment(-1),
     },);

     final doc3 = FirebaseFirestore.instance
         .collection('users').doc(id);
     await doc3.update({
       'checkerNumber': FieldValue.increment(-1),
     },);

     final followSnapshot =
     await FirebaseFirestore.instance.collection('users').doc(uid).
     collection('check').where('id', arrayContains: id).get();
     List<prewwww>? Prewwww = followSnapshot.docs.map((DocumentSnapshot document) {
       Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
       final List id = data['id'];
       final number = data['number'];
       followDataCount = id.length;
       followNumber = number;
       list.add({
         id
       });
       return prewwww(
           id
       );
     }).toList();
     this.Prewwww = Prewwww;
     final doc = FirebaseFirestore.instance
         .collection('users').doc(uid)
         .collection('check').doc('follow-stock$followNumber-$uid');

     await doc.update({
       'id':FieldValue.arrayRemove([id]),},
     );

     final followerSnapshot =
     await FirebaseFirestore.instance.collection('users').doc(id).
     collection('checker').where('id', arrayContains: uid).get();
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
         .collection('users').doc(id)
         .collection('checker').doc('follower-stock$followerNumber-$id');
     await doc4.update({
       'id':FieldValue.arrayRemove([uid]),},
     );
   }

   Future<void> addAllowRoomRequestUser(myid,roomid,id) async {
     final uid = FirebaseAuth.instance.currentUser!.uid;
     final snapshot =
     await FirebaseFirestore.instance.collection('users').doc(uid).get();

       final data = snapshot.data();
       name = data?['name'];
       username = data?['username'];
       icon = data?['icon'];
     final doc = FirebaseFirestore.instance
         .collection('users').doc(id)
         .collection('hostRoom').doc(roomid)
         .collection('allowMember').doc(myid);
     await doc.set({
       'allowinfo': {
         'username': username,
         'id': myid,
         'bool': false,
       }
     });
   }

   Future allowRoomRequestFetch(roomid) async{
    startLoading();
     final uid = FirebaseAuth.instance.currentUser!.uid;
     final snapshots =
     await FirebaseFirestore.instance
         .collection('users').doc(id)
         .collection('hostRoom').doc(roomid)
         .collection('allowMember').doc(uid).snapshots();
     snapshots.listen((snapshot) {
       final data = snapshot.data();
       if(data == null){
         requestRoomBool = null;
       }else{
         requestRoomBool = data['allowinfo']['bool'];
       }
     });
    endingLoading();
     notifyListeners();
   }

   Future allowQueRequestFetch(roomid, queid) async{
     startLoading();
     final uid = FirebaseAuth.instance.currentUser!.uid;
     final snapshots =
     await FirebaseFirestore.instance
         .collection('users').doc(id)
         .collection('hostRoom').doc(roomid)
         .collection('que').doc(queid)
         .collection('allowMember').doc(uid).snapshots();
     snapshots.listen((snapshot) {
       final data = snapshot.data();
       if(data == null){
         requestRoomBool = null;
       }else{
         requestRoomBool = data['allowinfo']['bool'];
       }
       endingLoading();
     });
     notifyListeners();
   }

   Future deleteBool(id) async{
     final myId = FirebaseAuth.instance.currentUser!.uid;
     await FirebaseFirestore.instance
         .collection('users').doc(id)
         .collection('allowMember').doc(myId).delete();
   }
}