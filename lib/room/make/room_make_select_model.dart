
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/roominfo.dart';

class RoomMakeSelectModel extends ChangeNotifier{
  String? plan;
  List<RoomInfo>? roominfo;
  List list = [];
  bool isLoading = false;

  void startLoading(){
    isLoading = true;
    notifyListeners();
  }

  void endingLoading(){
    isLoading = false;
    notifyListeners();
  }

  Future limitSelect() async {
   plan = 'リミットプラン';
  }

  Future spreadSelect() async {
    plan = 'スプレッドプラン';
  }

}