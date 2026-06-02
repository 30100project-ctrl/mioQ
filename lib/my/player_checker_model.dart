import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:cloud_functions/cloud_functions.dart'; // ★追加

class PlayerCheckerModel extends ChangeNotifier {
  PlayerCheckerModel({
    required this.id,
  });

  String? id;
  bool isLoading = false;
  int dataCount = 0;
  int limitCount = 5;
  int? startLimitCount;
  var lastDoc;

  var list = [];
  var idList = [];
  bool reFetchListBool = false;
  bool? checkerListNullCheck;

  // ★Functionsのインスタンス定義
  final functions = FirebaseFunctions.instanceFor(region: "asia-northeast1");

  void startLoading() {
    isLoading = true;
    notifyListeners();
  }

  void endingLoading() {
    isLoading = false;
    notifyListeners();
  }

  Future<void> fetchUser() async {
    if (isLoading) return;
    startLoading();

    try {
      final QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(id)
          .collection('checker')
          .orderBy('number', descending: false)
          .get()
          .timeout(const Duration(seconds: 10));

      idList.clear();
      dataCount = 0;
      for (var doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        final List ids = data['id'];
        dataCount += ids.length;
        for (var singleId in ids) {
          idList.add(singleId);
        }
      }

      if (!reFetchListBool) {
        startLimitCount = 10;
        list.clear();
      }
      reFetchListBool = false;

      if (idList.isNotEmpty) {
        final targetIds = idList.take(startLimitCount!).toList();

        // ★削除対象（ゴミID）を収集するリスト
        List<String> trashIds = [];

        final List<Future<Map<String, dynamic>?>> detailFutures = targetIds.map((uid) async {
          final userData = await _fetchSingleUserData(uid);
          if (userData == null) {
            trashIds.add(uid); // ★取得失敗＝削除済みとしてマーク
          }
          return userData;
        }).toList();

        final results = await Future.wait(detailFutures);
        list.addAll(results.whereType<Map<String, dynamic>>());

        // ★ Functionsによる一括クリーンアップの実行
        if (trashIds.isNotEmpty) {
          _cleanupTrashIds(trashIds);
        }

        final snapshots = await FirebaseFirestore.instance
            .collection('users')
            .orderBy('date', descending: false)
            .where('uid', whereIn: targetIds)
            .get();
        if (snapshots.docs.isNotEmpty) {
          lastDoc = snapshots.docs.last;
          for (var doc in snapshots.docs) {
            idList.remove(doc.id);
          }
        }
      }

      // ★【以前のループ削除ロジックをここに移植せずに廃止し、Functionsで一括処理】
      // 既存のループ削除コードは trashIds を使った Functions 呼び出しに集約されました。

      checkerListNullCheck = list.isEmpty;
    } catch (e) {
      rethrow;
    } finally {
      endingLoading();
    }
  }

  // ★追加：Functions呼び出し用プライベートメソッド
  Future<void> _cleanupTrashIds(List<String> trashIds) async {
    try {
      await functions.httpsCallable('cleanupUserCheckerBucket').call({
        'ownerId': id,
        'targetIds': trashIds,
      }).timeout(const Duration(seconds: 15));

      dataCount -= trashIds.length;
      notifyListeners();
    } catch (e) {
      print("Cleanup Error: $e");
    }
  }

  // ★ fetchReUSerList 内も同様に trashIds ロジックを組み込むことで、追加読み込み時の掃除も可能になります

  Future<void> fetchReUSerList() async {
    if (isLoading) return;
    startLoading();
    try {
      final nextIds = idList.take(limitCount).toList();
      if (nextIds.isEmpty) return;

      List<String> trashIds = [];
      final List<Future<Map<String, dynamic>?>> detailFutures = nextIds.map((uid) async {
        final userData = await _fetchSingleUserData(uid);
        if (userData == null) trashIds.add(uid);
        return userData;
      }).toList();

      final results = await Future.wait(detailFutures);
      list.addAll(results.whereType<Map<String, dynamic>>());

      if (trashIds.isNotEmpty) {
        _cleanupTrashIds(trashIds);
      }

      final snapshots = await FirebaseFirestore.instance
          .collection('users')
          .orderBy('date', descending: false)
          .where('uid', whereIn: nextIds)
          .get();
      if (snapshots.docs.isNotEmpty) {
        lastDoc = snapshots.docs.last;
        for (var doc in snapshots.docs) {
          idList.remove(doc.id);
        }
      }
    } catch (e) {
      rethrow;
    } finally {
      endingLoading();
    }
  }

  Future<Map<String, dynamic>?> _fetchSingleUserData(String userId) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users').doc(userId).get()
          .timeout(const Duration(seconds: 10));

      // ★存在確認と削除フラグのチェックを追加
      if (!snapshot.exists || snapshot.data()?['delete'] != null) {
        return null;
      }

      final data = snapshot.data()!;
      int totalCheck = 0;
      int totalChecker = 0;
      final shardSnapshots = await FirebaseFirestore.instance
          .collection('users').doc(userId).collection('shards').get();

      for (var doc in shardSnapshots.docs) {
        totalCheck += (doc.data()['checkNumber'] as num? ?? 0).toInt();
        totalChecker += (doc.data()['checkerNumber'] as num? ?? 0).toInt();
      }

      final Timestamp? time = data['date'];
      final s = time?.toDate();
      final dateStr = s != null ? '${s.year}/${s.month}/${s.day} ${s.hour}:${s.minute}' : '';

      return {
        'id': userId,
        'date': dateStr,
        'name': data['name'] ?? '',
        'username': data['username'] ?? '',
        'checkNumber': totalCheck,
        'checkerNubber': totalChecker,
        'sub': data['sub'] ?? '',
        'url1': data['url1'] ?? '',
        'url2': data['url2'] ?? '',
        'icon': data['icon'] ?? '',
        'massege': data['massege'] ?? '',
      };
    } on FirebaseException catch (e) {
      if (e.code == 'not-found') return null;
      rethrow;
    } catch (e) {
      return null;
    }
  }

  Future<void> deleteList() async {
    list.clear();
    notifyListeners();
  }
}