import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/addqueinfo.dart';
import 'package:qganizer/domain/quecontentinfo.dart';

class QueMakeContentModel extends ChangeNotifier{

  QueMakeContentModel({
    required this.id,
  });
  final String? id;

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

  Future fetchque() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final QuerySnapshot snapshot =
    await FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('hostRoom').doc()
        .collection('que').doc()
        .collection('queList').get();

    List<AddQueInfo>? addqueinfo = snapshot.docs.map((DocumentSnapshot document) {
      Map<String, dynamic> data = document.data() as Map<String, dynamic>;
      final String? title = data['title'];
      final String? carful = data['carful'];
      final String? answer = data['answer'];
      final List? contentList = data['contentList'];
      final int? falsePoint = data['falsePoint'];
      final int? truePoint = data['truePoint'];

      list.add({
        'title': title,
        'carful': carful,
        'answer': answer,
        'contentList': contentList,
        'falsePoint': falsePoint,
        'truePoint': truePoint,
      });
      return AddQueInfo(title,answer,carful,contentList,falsePoint,truePoint
      );
    }).toList();
    this.addqueinfo = addqueinfo;
    notifyListeners();
  }


}