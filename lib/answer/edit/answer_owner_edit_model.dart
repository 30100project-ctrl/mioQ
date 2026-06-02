
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';

// 通信状態を管理する列挙型（UI側でのリトライボタン表示に使用）
enum FetchStatus { initial, loading, success, error }

class AnswerOwnerEditModel extends ChangeNotifier {
  AnswerOwnerEditModel({
    required this.myid,
    required this.queid,
    required this.roomid,
    required this.newGuess,
  }) {
    // 強制アンラップ ! を避け、安全に初期値を代入
    guessController.text = newGuess ?? '';
    this.newGuess = newGuess;
  }

  final String? myid;
  final String? queid;
  final String? roomid;

  // 状態管理
  FetchStatus status = FetchStatus.initial;
  bool isLoading = false;

  // 保持するデータ（Firebaseの構造を維持）
  Timestamp? date;
  String? guess;
  String? newGuess;
  int? newVote;
  int? vote;
  String? wordGuess;
  String? contentid;
  String? title;

  final guessController = TextEditingController();

  // メモリリーク防止のため dispose を追加
  @override
  void dispose() {
    guessController.dispose();
    super.dispose();
  }

  void startLoading() {
    isLoading = true;
    status = FetchStatus.loading;
    notifyListeners();
  }

  void endingLoading() {
    isLoading = false;
    notifyListeners();
  }

  // 入力値の反映（ロジックは変えず、通知のみ行う）
  void setGuess(String guess) {
    this.newGuess = guess;
    notifyListeners();
  }

  // Firebaseからのデータ取得（エラーハンドリングを追加）
  Future<void> fetchAnswer(String contentid) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final uid = user.uid;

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
          .doc(uid)
          .get()
          .timeout(const Duration(seconds: 15)); // 通信タイムアウト設定

      final data = snapshots.data();
      if (data != null && data['makeanswer'] != null) {
        final answerData = data['makeanswer'];

        date = answerData['date'];
        guess = answerData['guess'];
        newGuess = answerData['guess'];
        vote = answerData['vote'];
        newVote = answerData['vote'];

        // コントローラーへの反映（null安全に配慮）
        guessController.text = newGuess ?? '';

        this.contentid = answerData['id'];
        this.title = answerData['title'];

        status = FetchStatus.success;
      } else {
        // データが存在しない場合も正常終了とする
        status = FetchStatus.success;
      }
    } catch (e) {
      debugPrint("AnswerOwnerEditModel fetch error: $e");
      status = FetchStatus.error;
    } finally {
      endingLoading();
    }
  }

  // 再試行用
  Future<void> retry(String contentid) async {
    await fetchAnswer(contentid);
  }
}