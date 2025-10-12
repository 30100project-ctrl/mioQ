
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/quecontentinfo.dart';
import 'package:qganizer/domain/wordguessinfo.dart';

import '../../domain/roominfo.dart';

class AnswerRecheckModel extends ChangeNotifier{

  //登録時に入るデータ
  String? title;
  String? sub;
  String? myid;
  String? queid;
  String? roomid;
  var guessList;

  int? queLimit;
  var voteCount;

  String? guessId;
  String? guessData;
  int? guessCount;

  String? newGuessId;
  String? newGuessData;
  int? newGuessCount;

  Timestamp? now;
  Timestamp? timeLimit;

  bool? delete;
  bool? finhand;
  bool? owner;
  bool? finalGudgeBool;

  List<RoomInfo>? roominfo;

  List<QueContentInfo> ? quecontentinfo;

  List<WordGuessInfo> ? wordguessinfo;
  List<WordGuessInfo> ? newwordguessinfo;

  DateTime nowtime = DateTime.now();

  List list = [];//引数に現在日時

  bool isLoading = false;

  void startLoading(){
    isLoading = true;
    notifyListeners();
  }

  void endingLoading(){
    isLoading = false;
    notifyListeners();
  }
  Future gudgefinhand(myid,roomid,queid) async {
    final snapshots =
    await FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid).get();
    final data = snapshots.data();
    final Map<String, dynamic> makeque = data?['makeque'];
    finhand = makeque['finhand'];
    if (data?['delete'] == true) {
      delete = true;
      notifyListeners();
    }
  }

  Future ownerCheck() async{
    final uid = FirebaseAuth.instance.currentUser!.uid;
    if(myid == uid){
      owner = true;
    }else{
      owner = false;
    }
  }
  Future makeanswer() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    guessList.forEach((que)async{
      final Map<String, dynamic> quedata =  que;
      final doc = FirebaseFirestore.instance
          .collection('users').doc(myid)
          .collection('hostRoom').doc(roomid)
          .collection('que').doc(queid)
          .collection('queList').doc(quedata['id'])
          .collection('users').doc(uid);

      if(quedata['type'] == '選択問題') {
        await doc.update({
          'makeanswer':{
            'date': nowtime,
            'id':doc.id,
            'vote' :quedata['newVote'],
            'guess': quedata['guess'],
            'title': quedata['title'],
          }
        },);

        final snapshot =
        await FirebaseFirestore.instance.collection('users').doc(myid)
            .collection('hostRoom').doc(roomid).collection('que').doc(queid)
            .collection('queList').doc(quedata['id']).get();
        final data = snapshot.data();;
        voteCount= data?['makecontent']['voteCount'];
        voteCount[quedata['vote']] -= 1;
        voteCount[quedata['newVote']] += 1;

        final doc2 = FirebaseFirestore.instance
            .collection('users').doc(myid)
            .collection('hostRoom').doc(roomid)
            .collection('que').doc(queid)
            .collection('queList').doc(quedata['id']);

        await doc2.update({
          'makecontent.voteCount': voteCount,
        },);
      }
      else if(quedata['type'] == '記述問題'){
        if(quedata['newGuess'] != ''){
          await doc. update({
            'makeanswer.date':nowtime,
            'makeanswer.id':doc.id,
            'makeanswer.guess':quedata['newGuess'],
            'makeanswer.title':quedata['title'],
          },);
        }else{
          await doc.update({
            'makeanswer.date':nowtime,
            'makeanswer.id':doc.id,
            'makeanswer.guess':quedata['guess'],
            'makeanswer.title':quedata['title'],
          },);
        }

        if(quedata['newGuess'] != ''){
          final snapshot =
          await FirebaseFirestore.instance
              .collection('users').doc(myid)
              .collection('hostRoom').doc(roomid)
              .collection('que').doc(queid)
              .collection('queList').doc(quedata['id'])
              .collection('vote').where('guessData', isEqualTo: quedata['guess']).get();
          List<WordGuessInfo>? wordguessinfo = snapshot.docs.map((DocumentSnapshot document) {
            Map<String, dynamic> data = document.data() as Map<String, dynamic>;
            this.guessId = data['guessId'];
            this.guessData = data['guessData'];
            this.guessCount = data['guessCount'];
            final doc2 = FirebaseFirestore.instance
                .collection('users').doc(myid)
                .collection('hostRoom').doc(roomid)
                .collection('que').doc(queid)
                .collection('queList').doc(quedata['id'])
                .collection('vote')
                .doc(guessId);

            doc2.set({
              'guessCount': this.guessCount! - 1,
            },
              SetOptions(merge: true),
            );
            return WordGuessInfo(
                guessId,guessData,guessCount
            );
          }).toList();
          this.wordguessinfo = wordguessinfo;

          final newSnapshot =
          await FirebaseFirestore.instance.collection('users').doc(myid)
              .collection('hostRoom').doc(roomid).collection('que').doc(queid)
              .collection('queList').doc(quedata['id']).collection('vote')
              .where('guessData', isEqualTo: quedata['newGuess']).get();
          List<WordGuessInfo>? newwordguessinfo = newSnapshot.docs.map((DocumentSnapshot document) {
            Map<String, dynamic> data = document.data() as Map<String, dynamic>;
            this.newGuessId = data['guessId'];
            this.newGuessCount = data['guessCount'];
            return WordGuessInfo(
                newGuessId,newGuessData,newGuessCount
            );
          }).toList();
          this.newwordguessinfo = newwordguessinfo;

          final doc2new = FirebaseFirestore.instance
              .collection('users').doc(myid)
              .collection('hostRoom').doc(roomid)
              .collection('que').doc(queid)
              .collection('queList').doc(quedata['id'])
              .collection('vote')
              .doc(newGuessId);

          if(newGuessId == null){
            await doc2new.set({
              'guessId':doc2new.id,
              'guessData':quedata['newGuess'],
              'guessCount': 1,
            },);
          }else if(newGuessId != null){
            await doc2new.update({
              'guessId':doc2new.id,
              'guessData':quedata['newGuess'],
              'guessCount': this.newGuessCount! + 1,
            },);
          }
        }
      }
    });


    final doc = FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid)
        .collection('answeredUsers').doc(uid);

    await doc.update({
      'makeanswer.date':nowtime,
    });
  }

  Future finalTimeGudge1(timeLimit) async{
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = FirebaseFirestore.instance.collection('time').doc(uid);
    await doc.set({
      'now':FieldValue.serverTimestamp(),
      'timeLimit':timeLimit,
    });
    await finalTimeGudge2();
    notifyListeners();
  }

  Future finalTimeGudge2() async{
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final DocumentSnapshot<Map<String, dynamic>> snapshots =
    await FirebaseFirestore.instance.collection('time').doc(uid).get();
    final data = snapshots.data();
    this.now = data?['now'];
    this.timeLimit = data?['timeLimit'];
    var n = now!.toDate();
    var t = timeLimit!.toDate();

    if(n.isBefore(t) == false){
      finalGudgeBool = false;
    }else{
      finalGudgeBool = true;
    }
    final doc = FirebaseFirestore.instance.collection('time').doc(uid);
    doc.delete();
    notifyListeners();
  }
}