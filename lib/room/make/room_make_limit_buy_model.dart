
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class RoomMakeLimitBuyModel extends ChangeNotifier{
  final peopleController = TextEditingController();
  final queController = TextEditingController();
  int? peopleCap;
  int? queCap;

  String? plan;
  bool isLoading = false;

  void startLoading(){
    isLoading = true;
    notifyListeners();
  }

  void endingLoading(){
    isLoading = false;
    notifyListeners();
  }

  Future<void> roomMakeSelect() async{

  }
  Future limitSelect() async {
    plan = 'リミットプラン';
  }

}