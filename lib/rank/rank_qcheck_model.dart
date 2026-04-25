
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/quecontentinfo.dart';
import 'package:qganizer/domain/roomrankinfo.dart';
import 'package:qganizer/domain/totalinfo.dart';
import 'package:qganizer/stock/stock_massege_page.dart';

import '../../domain/roominfo.dart';

class RankCheckModel extends ChangeNotifier{

  RankCheckModel({
    required this.roomname,
    required this.roomid,
    required this.queList,
    required this.rankname,
    required this.rankpassword,
    required this.openmode,
    required this.openlimit,
    required this.playerPoint,
    required this.playerRank,
    required this.plan,
  });
  final String? roomname;
  final String? roomid;
  final Map queList;

  final String? rankname;
  final String? rankpassword;

  final String? openmode;
  final String? openlimit;
  final String? playerPoint;
  final String? playerRank;

  final String? plan;

  List<RoomInfo>? roominfo;
  List<TotalInfo>? totalinfo;
  List<RoomRankInfo>? roomrankinfo;
  List<QueContentInfo> ? quecontentinfo;

  DateTime nowtime = DateTime.now();

  List list = [];//引数に現在日時
  Map<String, int> sumPoint = {};

  Map queLists = {};
  String? name;
  String? id;
  String? rankid;
  String? rankId; // 生成されたランキングID
  int? total;
  bool isLoading = false;
  bool? rankListExist;

  void startLoading(){
    isLoading = true;
    notifyListeners();
  }

  void endingLoading(){
    isLoading = false;
    notifyListeners();
  }

  void trueRankListExist(){
    rankListExist = false;
    notifyListeners();
  }

  Future makeNewRank()async{
    final uid = FirebaseAuth.instance.currentUser!.uid;

    queList.forEach((queTitle, queId) async{
      final snapshot =
      await FirebaseFirestore.instance
          .collection('users').doc(uid)
          .collection('hostRoom').doc(roomid)
          .collection('que').doc(queId).collection('answeredUsers').get();

      List<TotalInfo>? totalinfo = snapshot.docs.map((DocumentSnapshot document) {

        Map<String, dynamic> data = document.data() as Map<String, dynamic>;
        final Map<String, dynamic> makeanswer =  data['makeanswer'];
        id = makeanswer['id'];
        total = makeanswer['total'] == null ? 0 : makeanswer['total'];
        list.add({
          'id': id,
          'total': total,
        });
        sumTotalPoint(id,total);
        return TotalInfo(
            makeanswer['date'],makeanswer['id'],makeanswer['total']
        );
      }).toList();
      this.totalinfo = totalinfo;
    });
    notifyListeners();
  }

  Future sumTotalPoint(id,total) async{
    if(sumPoint.containsKey(id) == true){
      final point = sumPoint[id];
      final int plusPoint = total;
      sumPoint.remove(id);
      sumPoint.addAll({
        '$id': point! + plusPoint,
      });
    }else{
      final int plusPoint = total;
      sumPoint.addAll({
        '$id': plusPoint,
      });
    }
    notifyListeners();
  }

  Future makeRankInfo() async{
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('hostRoom').doc(roomid)
        .collection('rank').doc();

    await doc.set({
      'now': nowtime,
      'makerank':{
        'id': doc.id,
        'rankname': rankname,
        'rankPassword': rankpassword,
        'openmode': openmode,
        'openlimit': openlimit,
        'plan': plan,
      }
    });

    rankid = doc.id;

    queList.forEach((queTitle, queid) async {
      final doc2 = FirebaseFirestore.instance
          .collection('users').doc(uid)
          .collection('hostRoom').doc(roomid)
          .collection('rank').doc(doc.id)
          .collection('queList').doc();

      await doc2.set({
        'makequelist':{
          'id': queid,
          'title':queTitle,
        }
      });
    });

    notifyListeners();
  }

  Future makeSuminfo()async{
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final doc3 = FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('hostRoom').doc(roomid)
        .collection('rank').doc(rankid)
        .collection('rankList').doc('ranklist$uid');

    await doc3.set({
      'ranklist':[]
    });

    sumPoint.forEach((id, point) async {
      DocumentSnapshot<Map<String, dynamic>> snapshot =
      await FirebaseFirestore.instance.collection('users').doc(id).get();
      final data = snapshot.data();
      this.name = data?['name'];
      if(name != null){
        final doc4 = FirebaseFirestore.instance
            .collection('users').doc(uid)
            .collection('hostRoom').doc(roomid)
            .collection('rank').doc(rankid)
            .collection('rankList').doc('ranklist$uid');

        await doc4.update({
          'ranklist':FieldValue.arrayUnion([{'point':point,'id':id,'name':name}])
        });
      }
    });

    sumPoint.forEach((id, point) async {
      DocumentSnapshot<Map<String, dynamic>> snapshot =
      await FirebaseFirestore.instance.collection('users').doc(id).get();
      final data = snapshot.data();
      this.name = data?['name'];
      if(name != null){
        final doc5 = FirebaseFirestore.instance
            .collection('users').doc(uid)
            .collection('hostRoom').doc(roomid)
            .collection('rank').doc(rankid)
            .collection('rankList').doc(id);

        await doc5.set({
          'point': point,
          'yourrank':{
            'id': id,
            'name':name,
          }
        });
      }
    });
    rankListExist = false;
    notifyListeners();
  }

  Future<void> makeNewRankingOnServer() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    try {
      // 1. Functions の呼び出し準備
      final HttpsCallable callable = FirebaseFunctions.instanceFor(region: "asia-northeast1")
          .httpsCallable('generateRanking');

      // 2. サーバー側へ渡すデータの整形
      final response = await callable.call({
        'roomid': roomid,
        'queList': queList,
        'rankname': rankname,
        'rankpassword': rankpassword,
        'openmode': openmode,
        'openlimit': openlimit,
        'plan': plan,
        'hostUid': uid,
      });

      // 3. 生成されたランキングIDを保持
      if (response.data != null && response.data['rankId'] != null) {
        rankId = response.data['rankId'];
      }

      notifyListeners();
    } catch (e) {
      print("Ranking Generation Error: $e");
      rethrow; // エラーはUI側でハンドリング
    }
  }
}