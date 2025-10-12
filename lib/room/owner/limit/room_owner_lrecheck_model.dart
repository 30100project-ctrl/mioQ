import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../domain/roominfo.dart';


class RoomOwnerLrecheckModel extends ChangeNotifier{

  //登録時に入るデータ
  String? id;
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

  List list = [];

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

  Future makeroom() async {

    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('hostRoom').doc(id);
    await doc.update({
      'date': nowtime,
      'qwner': uid,
      'makeroom.id': doc.id,
      'makeroom.roomname': roomname,
      'makeroom.roomsub': roomsub,
      'makeroom.roompassword': roompassword,
      'makeroom.openmode': openmode,
      'makeroom.openlimit': openlimit,
      'makeroom.playerPoint': playerPoint,
      'makeroom.playerRank': playerRank,
    },);
  }

  Future removeroom() async {

    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('hostRoom').doc(id);
    await doc.update({
      'delete': true,
      },);
  }

}