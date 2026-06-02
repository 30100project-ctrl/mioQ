import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class MyCheckModel extends ChangeNotifier {
  MyCheckModel({
    required this.id,
  });

  String? id;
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

  // ★1. N+1問題を解決し、一括でデータを取得して最後に1回だけ通知する
  Future<void> fetchUser() async {
    if (isLoading) return;
    startLoading();

    try {
      final QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(id)
          .collection('check')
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
        // 現在の取得範囲を取得
        final targetIds = idList.take(startLimitCount!).toList();

        // ★2. Future.waitを使って並列でデータを取得し、一括通知
        final List<Future<Map<String, dynamic>?>> detailFutures = targetIds.map((docId) async {
          return await _getSingleUserDataWithSafetyCleanup(docId);
        }).toList();

        final results = await Future.wait(detailFutures);
        list.addAll(results.whereType<Map<String, dynamic>>());

        // ページネーション用のlastDoc設定
        final QuerySnapshot<Map<String, dynamic>> snapshots = await FirebaseFirestore.instance
            .collection('users')
            .where('uid', whereIn: targetIds)
            .get();
        if (snapshots.docs.isNotEmpty) {
          lastDoc = snapshots.docs.last;
        }
      }

      checkListNullCheck = list.isEmpty;
    } catch (e) {
      print("fetchUser Error: $e");
      rethrow;
    } finally {
      endingLoading();
    }
  }

  // ★3. さらに読み込むロジックも一括通知に修正
  Future<void> fetchReUSerList() async {
    if (isLoading) return;
    startLoading();
    try {
      final startIndex = list.length;
      final nextIds = idList.skip(startIndex).take(limitCount).toList();

      if (nextIds.isEmpty) return;

      final List<Future<Map<String, dynamic>?>> detailFutures = nextIds.map((docId) async {
        return await _getSingleUserDataWithSafetyCleanup(docId);
      }).toList();

      final results = await Future.wait(detailFutures);
      list.addAll(results.whereType<Map<String, dynamic>>());

      final QuerySnapshot<Map<String, dynamic>> snapshots = await FirebaseFirestore.instance
          .collection('users')
          .where('uid', whereIn: nextIds)
          .get();
      if (snapshots.docs.isNotEmpty) {
        lastDoc = snapshots.docs.last;
      }
    } catch (e) {
      print("fetchReUSerList Error: $e");
      rethrow;
    } finally {
      endingLoading();
    }
  }

  // ★4. 高精度な安全削除ロジック（通信エラー時は削除しない）
  Future<Map<String, dynamic>?> _getSingleUserDataWithSafetyCleanup(String userId) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get()
          .timeout(const Duration(seconds: 5));

      // 相手が存在しない、または削除フラグがある場合
      if (!doc.exists || doc.data()?['delete'] != null) {
        await _executeSafetyCleanup(userId);
        return null;
      }

      final data = doc.data()!;

      // シャードから件数を計算
      int totalCheck = 0;
      int totalChecker = 0;
      final shardSnaps = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('shards')
          .get();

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
        'email': 'email',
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
      // 公式に 'not-found' の場合のみ削除を実行
      if (e.code == 'not-found') {
        await _executeSafetyCleanup(userId);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // ★5. 削除専用ロジック
  Future<void> _executeSafetyCleanup(String targetUserId) async {
    final myUid = FirebaseAuth.instance.currentUser?.uid;
    if (myUid == null) return;

    try {
      final shardId = (DateTime.now().millisecond % 10).toString();
      final myShardRef = FirebaseFirestore.instance.collection('users').doc(myUid).collection('shards').doc(shardId);

      await myShardRef.set({
        'checkNumber': FieldValue.increment(-1),
      }, SetOptions(merge: true));

      final followSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(myUid)
          .collection('check')
          .where('id', arrayContains: targetUserId)
          .get();

      final batch = FirebaseFirestore.instance.batch();
      for (var doc in followSnapshot.docs) {
        batch.update(doc.reference, {
          'id': FieldValue.arrayRemove([targetUserId]),
        });
      }
      await batch.commit();
      dataCount--;
    } catch (e) {
      print("Cleanup error: $e");
    }
  }

  void deleteList() {
    list.clear();
    notifyListeners();
  }
}