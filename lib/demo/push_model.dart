import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class PushModel extends ChangeNotifier{
  bool isLoading = false;
  int? pushNumber;
  bool roomMakeBool = false;
  List roomMakeBoolList = [1,3,4,5,6,11,12,13,14,15,16,22,23,28];
  bool roomAllowBool = false;
  List roomAllowBoolList = [1,2,4,5,6,8,9,10,14,15,16,20,21,23,27];
  bool queMakeBool = false;
  List queMakeBoolList = [1,2,3,5,6,7,9,10,12,13,16,18,19,21,22,26,];
  bool queFinishBool = false;
  List queFinishBoolList = [1,2,3,4,6,7,8,10,11,13,15,17,19,20,25];
  bool queAnswerBool = false;
  List queAnswerBoolList = [1,2,3,4,5,7,8,9,11,12,14,17,18,24];

  void startLoading(){
    isLoading = true;
    notifyListeners();
  }

  void endingLoading() {
    isLoading = false;
  }
  void fetchUser() async{
    startLoading();
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final DocumentSnapshot<Map<String, dynamic>> snapshots =
    await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final data = snapshots.data();
    this.pushNumber = data?['pushNumber'];

    if(roomMakeBoolList.contains(pushNumber) == true){
      roomMakeBool = true;
    }else if(roomMakeBoolList.contains(pushNumber) == false){
      roomMakeBool = false;
    }

    if(roomAllowBoolList.contains(pushNumber) == true){
      roomAllowBool = true;
    }else if(roomAllowBoolList.contains(pushNumber) == false){
      roomAllowBool = false;
    }

    if(queMakeBoolList.contains(pushNumber) == true){
      queMakeBool = true;
    }else if(queMakeBoolList.contains(pushNumber) == false){
      queMakeBool = false;
    }

    if(queFinishBoolList.contains(pushNumber) == true){
      queFinishBool = true;
    }else if(queFinishBoolList.contains(pushNumber) == false){
      queFinishBool = false;
    }

    if(queAnswerBoolList.contains(pushNumber) == true){
      queAnswerBool = true;
    }else if(queAnswerBoolList.contains(pushNumber) == false){
      queAnswerBool = false;
    }

    endingLoading();
    notifyListeners();
  }

  Future makeNewPushNumber()async{
    if(roomMakeBool == true &&
        roomAllowBool == true &&
        queMakeBool == true &&
        queFinishBool == true &&
        queAnswerBool == true)
    {pushNumber = 1;}
    else if(
    roomMakeBool == false &&
        roomAllowBool == true &&
        queMakeBool == true &&
        queFinishBool == true &&
        queAnswerBool == true)
    {pushNumber = 2;}
    else if(
    roomMakeBool == true &&
        roomAllowBool == false &&
        queMakeBool == true &&
        queFinishBool == true &&
        queAnswerBool == true)
    {pushNumber = 3;}
    else if(
    roomMakeBool == true &&
        roomAllowBool == true &&
        queMakeBool == false &&
        queFinishBool == true &&
        queAnswerBool == true)
    {pushNumber = 4;}
    else if(
    roomMakeBool == true &&
        roomAllowBool == true &&
        queMakeBool == true &&
        queFinishBool == false &&
        queAnswerBool == true)
    {pushNumber = 5;}
    else if(
    roomMakeBool == true &&
        roomAllowBool == true &&
        queMakeBool == true &&
        queFinishBool == true &&
        queAnswerBool == false)
    {pushNumber = 6;}
    else if(
    roomMakeBool == false &&
        roomAllowBool == false &&
        queMakeBool == true &&
        queFinishBool == true &&
        queAnswerBool == true)
    {pushNumber = 7;}
    else if(
    roomMakeBool == false &&
        roomAllowBool == true &&
        queMakeBool == false &&
        queFinishBool == true &&
        queAnswerBool == true)
    {pushNumber = 8;}
    else if(
    roomMakeBool == false &&
        roomAllowBool == true &&
        queMakeBool == true &&
        queFinishBool == false &&
        queAnswerBool == true)
    {pushNumber = 9;}
    else if(
    roomMakeBool == false &&
        roomAllowBool == true &&
        queMakeBool == true &&
        queFinishBool == true &&
        queAnswerBool == false)
    {pushNumber = 10;}
    else if(
    roomMakeBool == true &&
        roomAllowBool == false &&
        queMakeBool == false &&
        queFinishBool == true &&
        queAnswerBool == true)
    {pushNumber = 11;}
    else if(
    roomMakeBool == true &&
        roomAllowBool == false &&
        queMakeBool == true &&
        queFinishBool == false &&
        queAnswerBool == true)
    {pushNumber = 12;}
    else if(
    roomMakeBool == true &&
        roomAllowBool == false &&
        queMakeBool == true &&
        queFinishBool == true &&
        queAnswerBool == false)
    {pushNumber = 13;}
    else if(
    roomMakeBool == true &&
        roomAllowBool == true &&
        queMakeBool == false &&
        queFinishBool == false &&
        queAnswerBool == true)
    {pushNumber = 14;}
    else if(
    roomMakeBool == true &&
        roomAllowBool == true &&
        queMakeBool == false &&
        queFinishBool == true &&
        queAnswerBool == false)
    {pushNumber = 15;}
    else if(
    roomMakeBool == true &&
        roomAllowBool == true &&
        queMakeBool == true &&
        queFinishBool == false &&
        queAnswerBool == false)
    {pushNumber = 16;}
    else if(
    roomMakeBool == false &&
        roomAllowBool == false &&
        queMakeBool == false &&
        queFinishBool == true &&
        queAnswerBool == true)
    {pushNumber = 17;}
    else if(
    roomMakeBool == false &&
        roomAllowBool == false &&
        queMakeBool == true &&
        queFinishBool == false &&
        queAnswerBool == true)
    {pushNumber = 18;}
    else if(
    roomMakeBool == false &&
        roomAllowBool == false &&
        queMakeBool == true &&
        queFinishBool == true &&
        queAnswerBool == false)
    {pushNumber = 19;}
    else if(
    roomMakeBool == false &&
        roomAllowBool == true &&
        queMakeBool == false &&
        queFinishBool == true &&
        queAnswerBool == false)
    {pushNumber = 20;}
    else if(
    roomMakeBool == false &&
        roomAllowBool == true &&
        queMakeBool == true &&
        queFinishBool == false &&
        queAnswerBool == false)
    {pushNumber = 21;}
    else if(
    roomMakeBool == true &&
        roomAllowBool == false &&
        queMakeBool == true &&
        queFinishBool == false &&
        queAnswerBool == false)
    {pushNumber = 22;}
    else if(
    roomMakeBool == true &&
        roomAllowBool == true &&
        queMakeBool == false &&
        queFinishBool == false &&
        queAnswerBool == false)
    {pushNumber = 23;}
    else if(
    roomMakeBool == false &&
        roomAllowBool == false &&
        queMakeBool == false &&
        queFinishBool == false &&
        queAnswerBool == true)
    {pushNumber = 24;}
    else if(
    roomMakeBool == false &&
        roomAllowBool == false &&
        queMakeBool == false &&
        queFinishBool == true &&
        queAnswerBool == false)
    {pushNumber = 25;}
    else if(
    roomMakeBool == false &&
        roomAllowBool == false &&
        queMakeBool == true &&
        queFinishBool == false &&
        queAnswerBool == false)
    {pushNumber = 26;}
    else if(
    roomMakeBool == false &&
        roomAllowBool == true &&
        queMakeBool == false &&
        queFinishBool == false &&
        queAnswerBool == false)
    {pushNumber = 27;}
    else if(
    roomMakeBool == true &&
        roomAllowBool == false &&
        queMakeBool ==  false&&
        queFinishBool == false &&
        queAnswerBool == false)
    {pushNumber = 28;}
    else if(
    roomMakeBool == false &&
        roomAllowBool == false &&
        queMakeBool ==  false&&
        queFinishBool == false &&
        queAnswerBool == false)
    {pushNumber = 29;}

    final uid = FirebaseAuth.instance.currentUser!.uid;
    await FirebaseFirestore.instance.collection('users').doc(uid).update({
      'pushNumber': pushNumber,
    });

  }

}