import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/answerinfo.dart';
import 'package:qganizer/domain/quecontentinfo.dart';

enum FetchStatus { loading, success, error }

class AnswerOwnerCheckModel extends ChangeNotifier {
  AnswerOwnerCheckModel({
    required this.myid,
    required this.roomid,
    required this.queid,
  });

  final String? myid;
  final String? roomid;
  final String? queid;

  // 状態管理用フィールド
  FetchStatus status = FetchStatus.loading;
  bool _isDisposed = false;

  List<QueContentInfo>? quecontentinfo;
  List<AnswerInfo>? answerinfo;
  List list = [];

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  void _safeNotifyListeners() {
    if (!_isDisposed) notifyListeners();
  }

  // 通信エラー時の再試行用メソッド
  Future<void> retry() async {
    await fetchUser();
  }

  Future<void> fetchUser() async {
    // すでにロード中なら二重に実行しない
    if (status == FetchStatus.loading && quecontentinfo != null) return;

    status = FetchStatus.loading;
    _safeNotifyListeners();

    try {
      final QuerySnapshot snapshot2 = await FirebaseFirestore.instance
          .collection('users')
          .doc(myid)
          .collection('hostRoom')
          .doc(roomid)
          .collection('que')
          .doc(queid)
          .collection('queList')
          .orderBy('count')
          .get()
          .timeout(const Duration(seconds: 15)); // 15秒でタイムアウト

      List<QueContentInfo> tempQueContentInfo = [];
      List tempDataList = [];

      for (var document in snapshot2.docs) {
        Map<String, dynamic> data = document.data() as Map<String, dynamic>;
        final Map<String, dynamic> makeque = data['makecontent'];
        final items = makeque['contentList'];

        var map = items != null
            ? Map.fromIterable(
          items,
          key: (v) => v.toString(),
          value: (v) => false,
        )
            : null;

        tempDataList.add({
          'date': makeque['date'],
          'id': makeque['id'],
          'type': makeque['type'],
          'title': makeque['title'],
          'truePoint': makeque['truePoint'],
          'falsePoint': makeque['falsePoint'],
          'contentList': map,
          'carful': makeque['carful'],
          'answer': makeque['answer'],
          'guess': '',
          'newGuess': '',
          'newGuessBool': false,
          'vote': 0,
          'newVote': 0,
        });

        tempQueContentInfo.add(QueContentInfo(
            makeque['date'],
            makeque['id'],
            makeque['type'],
            makeque['title'],
            makeque['truePoint'],
            makeque['falsePoint'],
            makeque['contentList'],
            makeque['carful'],
            makeque['answer'],
            ''));
      }

      this.quecontentinfo = tempQueContentInfo;
      this.list = tempDataList;
      this.status = FetchStatus.success;

    } catch (e) {
      debugPrint("Error fetching user data: $e");
      this.status = FetchStatus.error;
    } finally {
      _safeNotifyListeners();
    }
  }
}
