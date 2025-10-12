import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class RoomOwnerBuyEditModel extends ChangeNotifier{
  RoomOwnerBuyEditModel(
      this.id,
      this.queCount, this.newQueCount,
      this.peopleCount, this.newPeopleCount){
    peopleController.text = newPeopleCount!.toString();
    queController.text = newQueCount!.toString();
  }
  final peopleController = TextEditingController();
  final queController = TextEditingController();

  List list = [];

  DateTime nowtime = DateTime.now();

  String? id;
  int? queCount;
  int? newQueCount;
  int? peopleCount;
  int? newPeopleCount;

  int? queLimit;
  int? peopleLimit;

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

  Future extendroom() async {

    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snapshot =
    await FirebaseFirestore.instance.collection('users').doc(uid)
        .collection('hostRoom').doc(id).get();
    final data = snapshot.data();
    queLimit = data?['makeroom']['queLimit'];
    peopleLimit = data?['makeroom']['peopleLimit'];

    final doc = FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('hostRoom').doc(id);
    await doc.update({
      'date': nowtime,
      'makeroom.queCount': newQueCount,
      'makeroom.peopleCount' : newPeopleCount,
      'makeroom.queLimit': queLimit! + newQueCount! - queCount!,
      'makeroom.peopleLimit': peopleLimit! + newPeopleCount! - peopleCount!,
    },);
  }

}