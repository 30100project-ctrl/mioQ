import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/queinfo.dart';
import 'package:qganizer/domain/quesaveinfo.dart';
import 'package:qganizer/domain/rankinfo.dart';
import 'package:qganizer/domain/yourrankinfo.dart';

class QueMakeSaveModel extends ChangeNotifier{

  QueMakeSaveModel({
    required this.id,
  });
  final String id;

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

  String? rankid;
  String? rankplan;
  Timestamp? ranknow;
  String? rankname;

  List<RankInfo>? rankinfo;
  List<QuesInfo>? queinfo;
  List<QueSaveInfo>? quesaveinfo;
  List<YourRankInfo>? yourrankinfo;
  List list = [];

  int rank = 0;
  DateTime nowtime = DateTime.now(); //引数に現在日時

  bool disposeBool = false;
  bool isLoading = false;

  void startLoading(){
    isLoading = true;
    notifyListeners();
  }

  void endingLoading(){
    isLoading = false;
    notifyListeners();
  }

  Future fetchQueList() async{
    final uid2 = FirebaseAuth.instance.currentUser!.uid;
    final QuerySnapshot<Map<String, dynamic>> snapshot =
    await FirebaseFirestore.instance
        .collection('users').doc(uid2)
        .collection('hostRoom').doc(id)
        .collection('save')
        .orderBy('date', descending: true)
        .where('delete', isEqualTo: false).get();
      List<QueSaveInfo>? quesaveinfo = snapshot.docs.map((DocumentSnapshot document) {

        Map<String, dynamic> data = document.data() as Map<String, dynamic>;
        final Map<String, dynamic> makeque =  data['makeque'];
        final Timestamp date = data['date'];
        final String id = data['id'];
        final bool? fin = data['fin'];
        list.add({
          'icon': makeque['icon'],
          'date': date,
          'startTime': makeque['starttime'],
          'entTime': makeque['endtime'],
          'title': makeque['title'],
          'sub': makeque['sub'],
          'type': makeque['type'],
          'id': id,
          'openmode': makeque['openmode'],
          'plan':'',
          'queCount': makeque['queCount'],
          'peopleCount':'',
          'cap':makeque['cap'],
          'fin':fin,
          'finhand':makeque['finhand'],
          'timeset': data['timeset'],
          'cancel': data['cancel'],
          'startTimeFree':makeque['startTimeFree'],
          'endTimeFree':makeque['endTimeFree'],
        });
        return QueSaveInfo(
          makeque['icon'],
          date,
          makeque['starttime'],
          makeque['endtime'],
          makeque['title'],
          makeque['sub'],
          makeque['type'],
          id,
          makeque['openmode'],
          makeque['plan'],
          makeque['queCount'],
          makeque['peopleCount'],
          makeque['cap'],
          fin,
          makeque['finhand'],
          data['timeset'],
          data['cancel'] != null ? true : false,
          makeque['startTimeFree'],
          makeque['endTimeFree'],
        );
      }).toList();
      this.quesaveinfo = quesaveinfo;
      notifyListeners();
  }
}