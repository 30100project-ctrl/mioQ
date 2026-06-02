
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AnswerEditModel extends ChangeNotifier {
  AnswerEditModel({
    required this.myid,
    required this.queid,
    required this.roomid,
    required this.newGuess,
  }) {
    // 初期値のセット (null安全を確保)
    guessController.text = newGuess ?? '';
  }

  String? myid;
  String? queid;
  String? roomid;

  // ロード状態を管理
  bool isLoading = false;
  bool _isDisposed = false;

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

  @override
  void dispose() {
    _isDisposed = true;
    guessController.dispose(); // メモリリーク防止
    super.dispose();
  }

  void _safeNotifyListeners() {
    if (!_isDisposed) notifyListeners();
  }

  void startLoading() {
    isLoading = true;
    stopWatch.start();
    _safeNotifyListeners();
  }

  void endingLoading() {
    isLoading = false;
    stopWatch.stop();
    _safeNotifyListeners();
  }

  void setGuess(String text) {
    this.newGuess = text;
    // UI側でsetStateを使っているため重複を避けるが、
    // Modelとしての整合性のために保持
    _safeNotifyListeners();
  }

  Future<void> fetchAnswer(String contentid) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    startLoading();

    try {
      final snapshots = await FirebaseFirestore.instance
          .collection('users')
          .doc(myid)
          .collection('hostRoom')
          .doc(roomid)
          .collection('que')
          .doc(queid)
          .collection('queList')
          .doc(contentid)
          .collection('users')
          .doc(user.uid)
          .get()
          .timeout(const Duration(seconds: 10)); // 10秒でタイムアウト

      final data = snapshots.data();
      if (data != null && data['makeanswer'] != null) {
        final answerData = data['makeanswer'];

        this.date = answerData['date'];
        this.guess = answerData['guess'];
        this.newGuess = answerData['guess'];
        this.vote = answerData['vote'];
        this.newVote = answerData['vote'];
        this.contentid = answerData['id'];
        this.title = answerData['title'];

        // 【一流の配慮】
        // ユーザーがロード完了前に入力（タイピング）を開始していた場合、
        // 取得した古いデータで上書きしないようにガードを入れる
        if (guessController.text.isEmpty && newGuess != null) {
          guessController.text = newGuess!;
        }
      }
    } catch (e) {
      debugPrint("fetchAnswer Error: $e");
      // エラー時は既存の newGuess を保持したままにする
    } finally {
      endingLoading();
    }
  }
}