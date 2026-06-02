import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MyCheckerModel extends ChangeNotifier {
  MyCheckerModel({required this.id});

  final String? id;
  bool isLoading = false;
  int dataCount = 0;
  int limitCount = 5;
  int? startLimitCount;
  var lastDoc;

  var list = [];
  var idList = [];
  bool reFetchListBool = false;
  bool? checkerListNullCheck;

  void startLoading() {
    isLoading = true;
    notifyListeners();
  }

  void endingLoading() {
    isLoading = false;
    notifyListeners();
  }

  // ★1. N+1問題を解決し、最後に一括でnotifyListeners()を呼ぶ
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
      for (var doc in snapshot.docs) {
        final List ids = doc.get('id');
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
        // 現在の表示範囲のUIDを取得
        final targetIds = idList.take(startLimitCount!).toList();

        // ★2. 並列でデータを準備。内部で安全な削除判定を行う
        final List<Future<Map<String, dynamic>?>> detailFutures = targetIds.map((uid) async {
          return await _getSingleUserDataWithSafetyCleanup(uid);
        }).toList();

        final results = await Future.wait(detailFutures);
        list.addAll(results.whereType<Map<String, dynamic>>());

        // ページネーション用のlastDoc設定
        if (targetIds.isNotEmpty) {
          final snapshots = await FirebaseFirestore.instance
              .collection('users')
              .where('uid', isEqualTo: targetIds.last)
              .get();
          if (snapshots.docs.isNotEmpty) {
            lastDoc = snapshots.docs.last;
          }
        }
      }

      checkerListNullCheck = list.isEmpty;
    } catch (e) {
      print("fetchUser Error: $e");
      rethrow;
    } finally {
      endingLoading();
    }
  }

  // ★3. 追加読み込み
  Future<void> fetchReUSerList() async {
    if (isLoading) return;
    startLoading();
    try {
      final startIndex = list.length;
      final nextIds = idList.skip(startIndex).take(limitCount).toList();

      if (nextIds.isEmpty) return;

      final List<Future<Map<String, dynamic>?>> detailFutures = nextIds.map((uid) async {
        return await _getSingleUserDataWithSafetyCleanup(uid);
      }).toList();

      final results = await Future.wait(detailFutures);
      list.addAll(results.whereType<Map<String, dynamic>>());

      if (nextIds.isNotEmpty) {
        final snapshots = await FirebaseFirestore.instance
            .collection('users')
            .where('uid', isEqualTo: nextIds.last)
            .get();
        if (snapshots.docs.isNotEmpty) {
          lastDoc = snapshots.docs.last;
        }
      }
    } catch (e) {
      print("fetchReUSerList Error: $e");
      rethrow;
    } finally {
      endingLoading();
    }
  }

  // ★4. 高精度な安全削除ロジックを搭載したデータ取得関数
  Future<Map<String, dynamic>?> _getSingleUserDataWithSafetyCleanup(String userId) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get()
          .timeout(const Duration(seconds: 5));

      // A. 相手が存在しない、または明示的に削除フラグがある場合
      if (!doc.exists || doc.data()?['delete'] != null) {
        await _executeSafetyCleanup(userId);
        return null;
      }

      final data = doc.data()!;

      // B. 通常のデータ取得とシャード計算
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
        'name': data['name'] ?? '',
        'username': data['username'] ?? '',
        'checkNumber': totalCheck,
        'checkerNubber': totalChecker,
        'icon': data['icon'] ?? '',
      };
    } on FirebaseException catch (e) {
      // C. 通信エラー（電波が悪い等）の場合は、削除せずに単にスキップする
      // Firebase公式の 'not-found' エラーコードの場合のみクリーンアップを実行
      if (e.code == 'not-found') {
        await _executeSafetyCleanup(userId);
      }
      return null;
    } catch (e) {
      // その他の不明なエラーは削除せずスキップ
      return null;
    }
  }

  // ★5. 削除専用ロジックの抽出（一貫性の維持）
  Future<void> _executeSafetyCleanup(String targetUserId) async {
    final myUid = FirebaseAuth.instance.currentUser?.uid;
    if (myUid == null) return;

    try {
      // シャードの減算
      final shardId = (DateTime.now().millisecond % 10).toString();
      final myShardRef = FirebaseFirestore.instance
          .collection('users').doc(myUid)
          .collection('shards').doc(shardId);

      await myShardRef.set({
        'checkerNumber': FieldValue.increment(-1),
      }, SetOptions(merge: true));

      // 該当IDを含むバケットを探して削除
      final followerSnapshot = await FirebaseFirestore.instance
          .collection('users').doc(myUid)
          .collection('checker')
          .where('id', arrayContains: targetUserId)
          .get();

      final batch = FirebaseFirestore.instance.batch();
      for (var doc in followerSnapshot.docs) {
        batch.update(doc.reference, {
          'id': FieldValue.arrayRemove([targetUserId]),
        });
      }
      await batch.commit();

      dataCount--;
      print("クリーンアップ完了: $targetUserId をチェッカーから除外しました");
    } catch (e) {
      print("クリーンアップ失敗: $e");
    }
  }

  void deleteList() {
    list.clear();
    notifyListeners();
  }
}