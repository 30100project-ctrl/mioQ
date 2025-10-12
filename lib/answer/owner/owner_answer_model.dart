
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:qganizer/domain/quecontentinfo.dart';
import 'package:qganizer/domain/quelistinfo.dart';
import 'package:qganizer/domain/yourrankinfo.dart';

class OwnerAnswerModel extends ChangeNotifier{

  OwnerAnswerModel({
    required this.myid,
    required this.queid,
    required this.roomid,
  });
  String myid;
  String queid;
  String roomid;
  bool? isLoading;

  Timestamp? date;
  String? guess;
  String? contentid;
  String? title;

  List<QueContentInfo>?  quecontentinfo;
  List<QueListInfo>? quelistinfo;

  List list = [];

  Future fetchContentinfo() async{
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
}