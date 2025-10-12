import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/queinfo.dart';
import 'package:qganizer/domain/rankinfo.dart';
import 'package:qganizer/domain/yourrankinfo.dart';

import '../../domain/roominfo.dart';

class RankModel extends ChangeNotifier{

  RankModel({
    required this.myid,
    required this.roomid,
    required this.rankid,
    required this.plan,
    required this.rankname,
  });
  final String? myid;
  final String? roomid;
  final String? rankid;
  final String? plan;
  final String? rankname;

  int? yourrank;
  int rank = 0;
  int tieRank = 0;
  List<RankInfo>? rankinfo;
  List<YourRankInfo>? yourrankinfo;
  List<QuesInfo>? queinfo;
  List list = [];
  int usedPoint = 0;
  List rankList = [];
  final uid = FirebaseAuth.instance.currentUser!.uid;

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

  void fethckRankList()async{
    final snapshot =
    await FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('rank').doc(rankid)
        .collection('rankList').doc(uid).get();
    final data = snapshot.data();
    yourrank = data?['point'];

    final  snapshot2 =
    await FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('rank').doc(rankid)
        .collection('rankList').doc('rank$uid').get();
    final data2 = snapshot2.data();
    rankList = data2?['ranklist'];

    rank = 0;
  }

  void fetchRank() async{
    final snapshot =
    await FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('rank').doc(rankid)
        .collection('rankList').doc(uid).get();
      final data = snapshot.data();
      yourrank = data?['point'];

    final Stream<QuerySnapshot<Map<String, dynamic>>> snapshot2 =
    await FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('rank').doc(rankid)
        .collection('rankList')
        .orderBy('point', descending: true).snapshots();

    snapshot2.listen((snapshot) {
      List<YourRankInfo>? yourrankinfo = snapshot.docs.map((DocumentSnapshot document) {

        Map<String, dynamic> data = document.data() as Map<String, dynamic>;
        final Map<String, dynamic> yourrank =  data['yourrank'];
        final int? point = data['point'];
        if(usedPoint == point){
          tieRank += 1;
        }else if(tieRank == 0){
          rank += 1;
        }else if(tieRank != 0){
          rank += 1 + tieRank;
          tieRank = 0;
        }
        list.add({
          'point': point,
          'id': yourrank['id'],
          'name': yourrank['name'],
          'rank': rank
        });
        usedPoint = point!;
        return YourRankInfo(
            point,yourrank['id'],yourrank['name'],rank
        );
      }).toList();
      this.yourrankinfo = yourrankinfo;
      notifyListeners();
    });
    rank = 0;
  }
}