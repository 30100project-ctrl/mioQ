
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';

class AnswerOwnerEditModel extends ChangeNotifier{

  AnswerOwnerEditModel({
    required this.myid,
    required this.queid,
    required this.roomid,
    required this.newGuess,
  }){
    guessController.text = newGuess!;
  }
  String? myid;
  String? queid;
  String? roomid;
  bool? isLoading;

  Timestamp? date;
  String? guess;
  String? newGuess;
  int? newVote;
  int? vote;
  String? wordGuess;
  String? contentid;
  String? title;

  final guessController = TextEditingController();
  var stopWatch = Stopwatch();

  void startLoading(){
    isLoading = true;
    stopWatch.start();
    notifyListeners();
  }

  void endingLoading() {
    isLoading = false;
    stopWatch.stop();
    notifyListeners();
  }

  void setGuess(String guess){
    this.newGuess = guess;
    notifyListeners();
  }

  void fetchAnswer(contentid) async{
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snapshots =
    await FirebaseFirestore.instance.collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid).collection('queList').doc(contentid)
        .collection('users').doc(uid).get();
    final data = snapshots.data();
    this.date = data?['makeanswer']['date'];
    this.guess = data?['makeanswer']['guess'];
    this.newGuess = data?['makeanswer']['guess'];
    this.vote = data?['makeanswer']['vote'];
    this.newVote = data?['makeanswer']['vote'];
    guessController.text = newGuess!;
    this.contentid = data?['makeanswer']['id'];
    this.title = data?['makeanswer']['title'];
    notifyListeners();
  }
}