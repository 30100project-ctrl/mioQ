import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/quecontentinfo.dart';

// フェッチ状態を管理する列挙型
enum FetchStatus { initial, loading, success, error }

class AnswerOwnerCheckModel extends ChangeNotifier {
  AnswerOwnerCheckModel({
    required this.myid,
    required this.roomid,
    required this.queid,
  });

  final String? myid;
  final String? roomid;
  final String? queid;

  // 状態管理
  FetchStatus status = FetchStatus.initial;

  // 取得したデータの保持
  List<QueContentInfo>? quecontentinfo;
  List list = [];

  // --- ローディング制御 ---
  void _updateStatus(FetchStatus newStatus) {
    status = newStatus;
    notifyListeners();
  }

  // 再試行用の公開メソッド
  Future<void> retry() async {
    await fetchUser();
  }

  Future<void> fetchUser() async {
    // 取得開始
    _updateStatus(FetchStatus.loading);

    // リストをリセット（再試行時の重複防止）
    list = [];

    try {
      if (myid == null || roomid == null || queid == null) {
        throw Exception("必要なIDが不足しています");
      }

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

      final List<QueContentInfo> results = snapshot2.docs.map((DocumentSnapshot document) {
        final Map<String, dynamic> data = document.data() as Map<String, dynamic>;

        // makecontent フィールドの安全な取得
        final Map<String, dynamic> makeque = data['makecontent'] ?? {};
        final dynamic items = makeque['contentList'];

        // contentList の Map 変換処理
        Map<String, bool>? map;
        if (items is List) {
          map = Map.fromIterable(
            items,
            key: (v) => v.toString(),
            value: (v) => false,
          );
        }

        // ページ遷移用に渡す list への格納
        list.add({
          'date': makeque['date'],
          'id': makeque['id'] ?? document.id,
          'type': makeque['type'] ?? '未定義',
          'title': makeque['title'] ?? '',
          'truePoint': makeque['truePoint'] ?? 0,
          'falsePoint': makeque['falsePoint'] ?? 0,
          'contentList': map,
          'carful': makeque['carful'] ?? '',
          'answer': makeque['answer'] ?? '',
          'guess': '',
          'newGuess': '',
          'newGuessBool': false,
          'vote': 0,
          'newVote': 0,
        });

        // ドメインモデルの生成
        return QueContentInfo(
          makeque['date'],
          makeque['id'] ?? document.id,
          makeque['type'] ?? '未定義',
          makeque['title'] ?? '',
          makeque['truePoint'] ?? 0,
          makeque['falsePoint'] ?? 0,
          makeque['contentList'],
          makeque['carful'] ?? '',
          makeque['answer'] ?? '',
          '',
        );
      }).toList();

      quecontentinfo = results;
      _updateStatus(FetchStatus.success);

    } catch (e) {
      debugPrint("AnswerOwnerCheckModel fetch error: $e");
      _updateStatus(FetchStatus.error);
    }
  }
}