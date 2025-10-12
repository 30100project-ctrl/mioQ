import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/addqueinfo.dart';
import 'package:qganizer/domain/quecontentinfo.dart';

class QueSaveContentModel extends ChangeNotifier{

  QueSaveContentModel(this.title, this.sub, this.id,this.queList){
    titleController.text = title!;
    subController.text = sub!;
  }
  final String? id;
  List<Map<String, dynamic>> queList;
  final titleController = TextEditingController();
  final subController = TextEditingController();

  String? title;
  String? sub;

  int? truePoint;
  int? falsePoint;
  var contentList;
  String? carful;
  String? answer;

  List<QueContentInfo>? queconetentinfo ;
  List<AddQueInfo>? addqueinfo ;

  bool isLoading = false;

  var list = [];

  void startLoading(){
    isLoading = true;
    notifyListeners();
  }

  void endingLoading(){
    isLoading = false;
    notifyListeners();
  }

  void setTitle(String title){
    this.title = title;
    notifyListeners();
  }

  void setSub(String sub){
    this.sub = sub;
    notifyListeners();
  }

  Future roomInfoPreSet() async {
    this.title = titleController.text;
    this.sub = subController.text;
  }



}