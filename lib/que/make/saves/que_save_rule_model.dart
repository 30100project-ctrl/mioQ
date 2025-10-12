
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class QueSaveRuleModel extends ChangeNotifier{

  QueSaveRuleModel(
    this.roomname,
    this.icon,
    this.title,
    this.sub,
    this.queLimit,
    this.queCount,
    this.timeLimit,
    this.peopleCount,
    this.peopleLimit,
    this.myid,
    this.roomid,
    this.queid,
    this.queList,
  ){
  }

  String? roomname;
  String? icon;
  String? title;
  String? sub;
  int? queLimit;
  int? queCount;
  Timestamp? timeLimit;
  int? peopleCount;
  int? peopleLimit;
  String? myid;
  String? roomid;
  String? queid;
  List<Map<String, dynamic>> queList;
  final quepasswordController = TextEditingController();

  String? quepassword = '';

  bool pointCheck = false;
  bool playerPointCheck = false;
  bool playerNowCheck = false;
  int? cap;

  bool isLoading = false;

  void startLoading(){
    isLoading = true;
    notifyListeners();
  }

  void endingLoading(){
    isLoading = false;
    notifyListeners();
  }

  void setQuepassword(String quepassword){
    this.quepassword = quepassword;
    notifyListeners();
  }
}