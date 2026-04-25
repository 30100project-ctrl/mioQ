import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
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

  Future<bool> updateRoomWithFunction() async {
    // 1. インジケーターを開始
    startLoading();

    // 渡されたプロパティをCloud Functionに送るデータとしてまとめる
    final Map<String, dynamic> data = {
      'roomId': id, // 更新対象のルームID
      'roomname': roomname,
      'roomsub': roomsub,
      'roompassword': roompassword,
      'openlimit': openlimit,
    };

    try {
      // 'updateRoom'関数を呼び出す
      await FirebaseFunctions.instanceFor(region: "asia-northeast1")
          .httpsCallable('updateRoom')
          .call(data);

      print("ルームの更新に成功しました。");
      return true; // 成功したことを示す

    } on FirebaseFunctionsException catch (e) {
      print("ルームの更新に失敗しました: ${e.code} - ${e.message}");
      return false; // 失敗したことを示す
    } catch (e) {
      print("予期せぬエラーが発生しました: $e");
      return false; // 失敗したことを示す
    } finally {
      // 2. 成功・失敗に関わらず、最後に必ずインジケーターを停止
      endingLoading();
    }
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