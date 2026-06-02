
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/quecontentinfo.dart';

enum FetchStatus { loading, success, error }

class OwnerAnswerModel extends ChangeNotifier {
  OwnerAnswerModel({
    required this.myid,
    required this.queid,
    required this.roomid,
  });
  final String myid;
  final String queid;
  final String roomid;

  FetchStatus status = FetchStatus.loading;
  List list = [];
  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  void _safeNotifyListeners() {
    if (!_isDisposed) notifyListeners();
  }

  // 全ての回答が入力されているか動的に判定する（手動カウンターを廃止）
  bool isAllAnswered(int? targetCount) {
    if (targetCount == null) return false;
    int currentCount = list.where((item) => item['guess'] != null && item['guess'] != '').length;
    return currentCount >= targetCount;
  }

  // 選択問題のチェック状態を更新する（ページ側からロジックを移行）
  void updateSelection(int itemIndex, String optionKey, int optionIndex) {
    var item = list[itemIndex];
    bool isCurrentOptionSelected = item['contentList'][optionKey] == true;

    // 一旦すべてをfalseにする
    item['contentList'].updateAll((key, value) => false);

    if (isCurrentOptionSelected) {
      // すでに選択されているものを押した場合は解除
      item['guess'] = '';
      item['vote'] = 0;
    } else {
      // 新しく選択
      item['contentList'][optionKey] = true;
      item['guess'] = optionKey;
      item['vote'] = optionIndex;
    }
    _safeNotifyListeners();
  }

  // 記述問題のテキストを更新する
  void updateTextGuess(int itemIndex, String text) {
    var item = list[itemIndex];
    item['guess'] = text;
    item['guessBool'] = text.isNotEmpty;
    _safeNotifyListeners();
  }

  Future fetchContentinfo() async {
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
          .timeout(const Duration(seconds: 15)); // タイムアウト設定

      List tempList = [];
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

        tempList.add({
          'date': makeque['date'],
          'id': makeque['id'],
          'type': makeque['type'],
          'title': makeque['title'],
          'truePoint': makeque['truePoint'],
          'falsePoint': makeque['falsePoint'],
          'contentList': map,
          'carful': makeque['carful'],
          'answer': makeque['answer'],
          'vote': 0,
          'guess': '',
          'guessBool': false,
        });
      }
      this.list = tempList;
      this.status = FetchStatus.success;
    } catch (e) {
      debugPrint("Error fetching content: $e");
      this.status = FetchStatus.error;
    } finally {
      _safeNotifyListeners();
    }
  }
}