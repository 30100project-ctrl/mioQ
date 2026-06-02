import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';

class PlayerCheckModel extends ChangeNotifier {
  PlayerCheckModel({required this.id});

  final String? id;
  bool isLoading = false;
  int dataCount = 0;
  int limitCount = 5;
  int? startLimitCount;
  var lastDoc;

  bool reFetchListBool = false;
  bool? checkListNullCheck;

  var list = [];
  List idList = [];

  void startLoading() {
    isLoading = true;
    notifyListeners();
  }

  void endingLoading() {
    isLoading = false;
    notifyListeners();
  }
  final functions = FirebaseFunctions.instanceFor(region: "asia-northeast1");

  // ★1. N+1問題を解決し、通信エラー対策を施した一括取得
  Future<void> fetchUser() async {
    if (isLoading) return;
    startLoading();

    try {
      final QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('users').doc(id).collection('check')
          .orderBy('number', descending: false)
          .get()
          .timeout(const Duration(seconds: 10));

      idList.clear();
      for (var doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        final List ids = data['id'];
        for (var singleId in ids) {
          idList.add(singleId);
        }
      }
      dataCount = idList.length;

      if (!reFetchListBool) {
        startLimitCount = 10;
        list.clear();
      }
      reFetchListBool = false;

      if (idList.isNotEmpty) {
        final targetIds = idList.take(startLimitCount!).toList();

        // 削除対象を一時保存するリスト
        List<String> trashIds = [];

        // 並列取得（内部で生存確認を行う）
        final List<Future<Map<String, dynamic>?>> detailFutures = targetIds.map((uid) async {
          final userData = await _fetchSingleUserData(uid);
          if (userData == null) {
            // ★相手が見つからなかった、または削除済みの場合はゴミリストへ
            trashIds.add(uid);
          }
          return userData;
        }).toList();

        final results = await Future.wait(detailFutures);
        list.addAll(results.whereType<Map<String, dynamic>>());

        // ★修正箇所：Functionsを呼び出してバックグラウンドで安全に掃除する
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
        }
      }

      checkListNullCheck = list.isEmpty;
    } catch (e) {
      rethrow;
    } finally {
      endingLoading();
    }
  }

  Future<void> _cleanupTrashIds(List<String> trashIds) async {
    try {
      // リストの持ち主（id）のバケットから、存在しないtrashIdsを消すようFunctionsに依頼
      // ユーザーのFirestore権限に依存せず、Admin SDKで安全に削除を実行する
      await functions.httpsCallable('cleanupUserCheckBucket').call({
        'ownerId': id,       // リストの持ち主
        'targetIds': trashIds, // 削除したいゴミIDリスト
      }).timeout(const Duration(seconds: 15));

      // クライアント側でもカウントを減らす
      dataCount -= trashIds.length;
      notifyListeners();
    } catch (e) {
      print("Cleanup Error: $e");
    }
  }

  // ★4. 追加読み込みの一括取得化
  Future<void> fetchReUSerList() async {
    if (isLoading) return;
    startLoading();
    try {
      final startIndex = list.length;
      final nextIds = idList.skip(startIndex).take(limitCount).toList();

      if (nextIds.isEmpty) return;

      final List<Future<Map<String, dynamic>?>> detailFutures = nextIds.map((uid) async {
        return await _fetchSingleUserData(uid);
      }).toList();

      final results = await Future.wait(detailFutures);
      list.addAll(results.whereType<Map<String, dynamic>>());

      final snapshots = await FirebaseFirestore.instance
          .collection('users')
          .orderBy('date', descending: false)
          .where('uid', whereIn: nextIds)
          .get();
      if (snapshots.docs.isNotEmpty) {
        lastDoc = snapshots.docs.last;
      }
    } catch (e) {
      rethrow;
    } finally {
      endingLoading();
    }
  }

  // ★5. 内部的な詳細取得関数（N+1回避用）
  Future<Map<String, dynamic>?> _fetchSingleUserData(String userId) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users').doc(userId).get()
          .timeout(const Duration(seconds: 10));
      // ★ドキュメントが存在しない、または削除フラグがある場合は null を返す
      if (!doc.exists || doc.data()?['delete'] != null) {
        return null;
      }

      final data = doc.data();
      if (data == null) return null;

      int totalCheck = 0;
      int totalChecker = 0;
      final shardSnaps = await FirebaseFirestore.instance
          .collection('users').doc(userId).collection('shards').get();

      for (var s in shardSnaps.docs) {
        totalCheck += (s.data()['checkNumber'] as num? ?? 0).toInt();
        totalChecker += (s.data()['checkerNumber'] as num? ?? 0).toInt();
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
      if (e.code == 'not-found') return null; // 公式に存在しない場合
      rethrow;
    } catch (e) {
      return null;
    }
  }

  void deleteList() {
    list.clear();
    notifyListeners();
  }
}