import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

enum AnswerMakeStatus { initial, loading, success, error }

class AnswerMakeModel extends ChangeNotifier {
  final String? myid;
  final String? roomid;
  final String? queid;

  AnswerMakeStatus status = AnswerMakeStatus.initial;
  List<dynamic> list = [];
  int answerCount = 0;

  // 記述問題の入力を管理するコントローラー
  final Map<String, TextEditingController> controllers = {};

  AnswerMakeModel({
    required this.myid,
    required this.roomid,
    required this.queid,
    required List<dynamic>? initialList,
  }) {
    if (initialList != null && initialList.isNotEmpty) {
      // 1. キャッシュがあれば即座に反映（高速表示）
      list = List.from(initialList);
      _initializeControllers();
      _calculateAnswerCount();
      status = AnswerMakeStatus.success;

      // 2. 裏で最新の状態をチェック（整合性確認）
      fetchQueList(isSilent: true);
    } else {
      // 3. キャッシュがない場合は通常取得
      fetchQueList();
    }
  }

  @override
  void dispose() {
    for (var controller in controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Firestoreからクイズ一覧を取得
  Future<void> fetchQueList({bool isSilent = false}) async {
    if (myid == null || roomid == null || queid == null) return;

    if (!isSilent) {
      status = AnswerMakeStatus.loading;
      notifyListeners();
    }

    try {
      final snapshots = await FirebaseFirestore.instance
          .collection('users')
          .doc(myid)
          .collection('hostRoom')
          .doc(roomid)
          .collection('que')
          .doc(queid)
          .collection('queList')
          .orderBy('count') // お客様のデータ構造に合わせた count ソート
          .get()
          .timeout(const Duration(seconds: 15));

      final List<dynamic> newList = snapshots.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'type': data['makecontent']['type'],
          'title': data['makecontent']['title'],
          'truePoint': data['makecontent']['truePoint'],
          'falsePoint': data['makecontent']['falsePoint'],
          'contentList': data['makecontent']['contentList'] ?? [], // Listとして扱う
          'carful': data['makecontent']['carful'] ?? '',
          'guess': '', // 初期値
          'vote': 0,
          'guessBool': false,
        };
      }).toList();

      if (newList.isEmpty) {
        status = AnswerMakeStatus.error;
      } else {
        // 既存の入力内容をマージ
        _mergeExistingAnswers(newList);
        list = newList;
        _initializeControllers();
        _calculateAnswerCount();
        status = AnswerMakeStatus.success;
      }
    } catch (e) {
      debugPrint("AnswerMakeModel Fetch Error: $e");
      if (!isSilent) {
        status = AnswerMakeStatus.error;
      }
    } finally {
      notifyListeners();
    }
  }

  /// 現在の list にある入力済みの回答を、新しいリストに引き継ぐ
  void _mergeExistingAnswers(List<dynamic> newList) {
    if (list.isEmpty) return;

    for (var newItem in newList) {
      final existingItem = list.firstWhere(
            (oldItem) => oldItem['id'] == newItem['id'],
        orElse: () => null,
      );

      if (existingItem != null) {
        newItem['guess'] = existingItem['guess'];
        newItem['vote'] = existingItem['vote'];
        newItem['guessBool'] = existingItem['guessBool'];
        // contentListはList形式なので、以前のようなMapの書き換え処理(updateAll)は不要
      }
    }
  }

  void _initializeControllers() {
    for (var item in list) {
      if (item['type'] == '記述問題') {
        if (controllers.containsKey(item['id'])) {
          if (controllers[item['id']]!.text != item['guess']) {
            controllers[item['id']]!.text = item['guess'] ?? '';
          }
        } else {
          controllers[item['id']] = TextEditingController(text: item['guess']);
        }
      }
    }
  }

  void _calculateAnswerCount() {
    answerCount = list.where((item) => item['guess'] != null && item['guess'].toString().isNotEmpty).length;
  }

  /// 選択問題の回答を切り替える
  void toggleSelectAnswer(int itemIndex, String optionText, int optionIndex) {
    var item = list[itemIndex];

    // すでに同じものが選ばれているか判定
    bool isAlreadySelected = (item['guess'] == optionText);

    if (!isAlreadySelected) {
      // 新しく選択する場合
      item['guess'] = optionText;
      item['vote'] = optionIndex;
    } else {
      // 選択を解除する場合
      item['guess'] = '';
      item['vote'] = 0;
    }

    _calculateAnswerCount();
    notifyListeners();
  }

  /// 記述問題の回答を更新
  void updateWordAnswer(int itemIndex, String text) {
    var item = list[itemIndex];
    item['guess'] = text;
    item['guessBool'] = text.isNotEmpty;
    _calculateAnswerCount();
    notifyListeners();
  }
}