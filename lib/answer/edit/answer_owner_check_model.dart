import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/answerinfo.dart';
import 'package:qganizer/domain/quecontentinfo.dart';

class AnswerOwnerCheckModel extends ChangeNotifier{

  AnswerOwnerCheckModel({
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

  String? plan;
  int? queCount;
  int? queLimit;
  int? peopleCount;
  int? peopleLimit;
  int? cap;

  List<QueContentInfo>? quecontentinfo;
  List<AnswerInfo>? answerinfo;
  List list = [];

  DateTime nowtime = DateTime.now();//引数に現在日時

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
        'newGuessBool': false,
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
    notifyListeners();
  }
}