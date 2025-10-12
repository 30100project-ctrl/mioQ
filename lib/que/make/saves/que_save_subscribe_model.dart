import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/addqueinfo.dart';
import 'package:qganizer/domain/quecontentinfo.dart';

class QueSaveSubscribeModel extends ChangeNotifier{

  QueSaveSubscribeModel({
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
  List<AddQueInfo>? addqueinfo;
  List list = [];
  List<Map<String, dynamic>> queList = [];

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
    fetchque();
    final QuerySnapshot snapshot2 =
    await FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('save').doc(queid).collection('queList')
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
        'vote':0,
        'guess': '',
        'guessBool': false,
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

  Future fetchque() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final QuerySnapshot snapshot =
    await FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('hostRoom').doc(roomid)
        .collection('save').doc(queid)
        .collection('queList').get();

    List<AddQueInfo>? addqueinfo = snapshot.docs.map((DocumentSnapshot document) {
      Map<String, dynamic> data = document.data() as Map<String, dynamic>;

      final Map<String, dynamic> makecontent =  data['makecontent'];
      final String? type = makecontent['type'];
      final String? title = makecontent['title'];
      final String? answer = makecontent['answer'];
      final List? contentList = makecontent['contentList'];
      final int? falsePoint = makecontent['falsePoint'];
      final int? truePoint = makecontent['truePoint'];

      queList.add({
        'type': type,
        'count': data['count'],
        'title': title,
        'carful': makecontent['carful'] != null ? makecontent['carful'] : '',
        'answer': answer,
        'wordList': makecontent['contentList'] != null ? makecontent['contentList'] : [],
        'falsePoint': falsePoint,
        'truePoint': truePoint,
      });
      return AddQueInfo(title,answer, makecontent['carful'],contentList,falsePoint,truePoint
      );
    }).toList();
    this.addqueinfo = addqueinfo;
    notifyListeners();
  }
}