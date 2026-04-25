import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/yourrankinfo.dart';

class RankModel extends ChangeNotifier {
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

  int? yourPoint;
  int? myRank;
  List<YourRankInfo>? yourrankinfo;
  bool isLoading = false;
  final uid = FirebaseAuth.instance.currentUser!.uid;

  void startLoading() {
    isLoading = true;
    notifyListeners();
  }

  void endingLoading() {
    isLoading = false;
    notifyListeners();
  }

  /// ランキングデータを取得する
  void fetchRank() {
    // 1. 自分の順位・点数を個別に取得
    FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('rank').doc(rankid)
        .collection('rankUsers').doc(uid)
        .snapshots().listen((snapshot) {
      if (snapshot.exists) {
        final data = snapshot.data();
        yourPoint = data?['totalPoint'];
        myRank = data?['rank'];
        notifyListeners();
      }
    });

    // 2. 上位ランキングリストを取得 (例として上位100名)
    // 課金プランに応じて limit を変更するなどの拡張がここで行えます
    FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('rank').doc(rankid)
        .collection('rankUsers')
        .orderBy('rank', descending: false) // 順位順
        .limit(100)
        .snapshots().listen((snapshot) {

      yourrankinfo = snapshot.docs.map((doc) {
        final data = doc.data();
        return YourRankInfo(
          data['totalPoint'] ?? 0,
          data['uid'] ?? '',
          data['name'] ?? '名無し',
          data['rank'] ?? 0,
        );
      }).toList();

      notifyListeners();
    });
  }
}