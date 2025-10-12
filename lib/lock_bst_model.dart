
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/pre.dart';
import 'package:qganizer/domain/roominfo.dart';

class LockBarModel extends ChangeNotifier{
  bool isLoading = false;
  String? email;
  String? name;
  String? username;

  int? checkNumber;
  int? checkerNumber;
  String? sub;
  String? url1;
  String? url2;
  String? icon;

  bool? requestMember;

  List<RoomInfo>? roominfo;
  List<prewwww>? Prewwww;
  var list = [];

  void startLoading(){
    isLoading = true;
    notifyListeners();
  }

  void endingLoading() {
    isLoading = false;
    notifyListeners();
  }
  void fetchUser() async{
    final user = FirebaseAuth.instance.currentUser;
    this.email = user?.email;

    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snapshot1 =
    await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final data = snapshot1.data();
    this.name = data?['name'];
    this.username = data?['username'];
    this.checkNumber = data?['checkNumber'];
    this.checkerNumber = data?['checkerNumber'];
    this.sub = data?['sub'];
    this.url1 = data?['url1'];
    this.url2 = data?['url2'];
    this.icon = data?['icon'];
    fetchRoomList();
    notifyListeners();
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
        'delete': data['delete'],
        'date': date,
        'id' : makeroom['id'],
        'type': makeroom['type'],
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
}