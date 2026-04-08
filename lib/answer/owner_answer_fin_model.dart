import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/answerinfo.dart';
import 'package:qganizer/domain/quecontentinfo.dart';
import 'package:qganizer/domain/queinfo.dart';

import '../../domain/roominfo.dart';

class OwnerAnswerFinModel extends ChangeNotifier{

  OwnerAnswerFinModel({
    required this.myid,
    required this.roomid,
    required this.queid,
  });
  final String? myid;
  final String? roomid;
  final String? queid;

  List? makeroom;

  String? roomname;
  String? roomsub;
  String? roompassword;

  String? openmode;
  String? openlimit;
  String? playerPoint;
  String? playerRank;

  Timestamp? date;
  String? guess;
  int? point;
  bool? result;
  String? title;

  int? sum;

  List<QueContentInfo>? quecontentinfo;
  List<AnswerInfo>? answerinfo;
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
  void fetchUser() async{
    final QuerySnapshot snapshot2 =
    await FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid).collection('queList')
        .orderBy('count').get();

    List<QueContentInfo>? quecontentinfo = snapshot2.docs.map((DocumentSnapshot document) {
      Map<String, dynamic> data = document.data() as Map<String, dynamic>;
      final Map<String, dynamic> makeque =  data['makecontent'];
      final items = makeque['contentList'];
      var map =
      items != null ?
      Map.fromIterable(
        items,
        key: (v) => v.toString(),
        value: (v) => false,
      ):
      null;
      list.add({
        'date': makeque['date'],
        'id': makeque['id'],
        'type': makeque['type'],
        'title': makeque['title'],
        'truePoint': makeque['truePoint'],
        'falsePoint': makeque['falsePoint'],
        'contentList':map,
        'carful': makeque['carful'],
        'answer': makeque['answer'],
        'guess': '',
        'newGuess':'',
        'vote':0,
        'newVote':0,
      });
      return QueContentInfo(
          makeque['date'],
          makeque['id'],
          makeque['type'],
          makeque['title'],
          makeque['truePoint'],
          makeque['falsePoint'],
          makeque['contentList'],
          makeque['carful'],
          makeque['answer'],
          ''
      );
    }).toList();
    this.quecontentinfo = quecontentinfo;

    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snapshots =
    await FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid)
        .collection('answeredUsers').doc(uid).snapshots();
    snapshots.listen((snapshot) {
      final data = snapshot.data();
      sum = data?['makeanswer']['total'];
      notifyListeners();
    });
    notifyListeners();
  }
  final uid = FirebaseAuth.instance.currentUser!.uid;
  Future fetchAnswer(contentid) async{
    final snapshot2 =
    await FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid)
        .collection('queList').doc(contentid)
        .collection('users').doc(uid)
        .snapshots();

    snapshot2.listen((snapshot) {
      final data = snapshot.data();
      date = data!['makeanswer']['date'];
      guess = data['makeanswer']['guess'];
      point = data['makeanswer']['point'];
      result = data['makeanswer']['result'];
      title =  data['makeanswer']['title'];
      notifyListeners();
    });
  }
}