
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/quecontentinfo.dart';
import 'package:qganizer/domain/wordguessinfo.dart';
import 'package:qganizer/stock/stock_event_page.dart';

import '../../domain/roominfo.dart';

class AnswerOwnerRecheckModel extends ChangeNotifier{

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

  Future<void> makeanswer(BuildContext context, Timestamp timeLimit) async {
    startLoading();
    try {
      final HttpsCallable callable = functions.httpsCallable('updateAnswer');

      final List<Map<String, dynamic>> cleanList = (guessList as List).map((que) {
        return {
          'id': que['id'],
          'type': que['type'],
          'title': que['title'],
          'vote': que['vote'],
          'newVote': que['newVote'],
          'guess': que['guess'],
          'newGuess': que['newGuess'],
        };
      }).toList();

      await callable.call(<String, dynamic>{
        'myid': myid,
        'roomid': roomid,
        'queid': queid,
        'guessList': cleanList,
        // timeLimitStr はもはや判定には使われないが、互換性のために残す
        'timeLimitStr': timeLimit.toDate().toIso8601String(),
      });

      finalGudgeBool = true; // 成功フラグ

    } on FirebaseFunctionsException catch (e) {
      if (e.code == 'deadline-exceeded') {
        finalGudgeBool = false;
        // サーバーが「期限切れ」と言ってきたら、即座にダイアログを表示
        if (context.mounted) {
          showDialog<void>(
            context: context,
            barrierDismissible: false,
            builder: (_) => TimeOverDialog(),
          );
        }
      }
      rethrow;
    } catch (e) {
      rethrow;
    } finally {
      endingLoading();
      notifyListeners();
    }
  }

  Future makeanswered() async {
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

  final FirebaseFunctions functions = FirebaseFunctions.instanceFor(region: "us-central1");
  // Future<void> finalTimeGudge1(Timestamp timeLimit) async {
  //   startLoading(); // ローディングを開始
  //
  //   try {
  //     // 1. 作成したCloud Function 'checkTimeLimit' を呼び出す
  //     final HttpsCallable callable = functions.httpsCallable('checkTimeLimit');
  //
  //     // 2. 引数として、比較したい期限(timeLimit)を渡す
  //     final HttpsCallableResult result = await callable.call(<String, dynamic>{
  //       'timeLimit': timeLimit.toDate().toIso8601String(), // Functionが受け取れる形式に変換
  //     });
  //
  //     // 3. Functionからの結果を受け取り、判定フラグを更新する
  //     final bool isInTime = result.data['isInTime'];
  //     finalGudgeBool = isInTime;
  //
  //     print("時刻判定完了: 期限内か？ -> $finalGudgeBool");
  //
  //   } on FirebaseFunctionsException catch (e) {
  //     print("時刻判定Functionの呼び出しに失敗しました: ${e.code} - ${e.message}");
  //     // エラーの場合は安全側に倒し、期限切れ（false）として扱う
  //     finalGudgeBool = false;
  //   } catch (e) {
  //     print("時刻判定中に予期せぬエラーが発生しました: $e");
  //     finalGudgeBool = false;
  //   } finally {
  //     endingLoading(); // ローディングを終了
  //     notifyListeners(); // UIに変更を通知
  //   }
  // }
// メソッドの定義を String に変更
  Future<void> finalTimeGudge1(String timeLimitStr) async {
    startLoading();
    try {
      final HttpsCallable callable = functions.httpsCallable('checkTimeLimit');

      // サーバー側(index.js)が期待している "timeLimit" というキーで送信
      final HttpsCallableResult result = await callable.call(<String, dynamic>{
        'timeLimit': timeLimitStr,
      });

      // 戻り値の形式 { "isInTime": true/false } から結果を取り出す
      final bool isInTime = result.data['isInTime'] ?? false;
      finalGudgeBool = isInTime;

      print("時刻判定完了: 期限内か？ -> $finalGudgeBool");
    } on FirebaseFunctionsException catch (e) {
      print("時刻判定Functionエラー: ${e.code} - ${e.message}");
      finalGudgeBool = false;
    } catch (e) {
      print("予期せぬエラー: $e");
      finalGudgeBool = false;
    } finally {
      endingLoading();
      notifyListeners(); // 判定結果をUIに反映させるために必須
    }
  }
}
