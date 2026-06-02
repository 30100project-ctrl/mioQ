import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/allowlist.dart';
import 'package:qganizer/domain/followerinfo.dart';
import 'package:qganizer/domain/pre.dart';
import 'package:qganizer/domain/userrequestinfo.dart';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class MyAllowModel extends ChangeNotifier {
  bool isLoading = false;
  bool isMoreLoading = false;
  bool isActionLoading = false;

  List<Map<String, dynamic>> list = [];
  int? dataCount;
  var lastDoc;
  bool allowListNullCheck = false;
  bool checkUserBool = false;

  final functions = FirebaseFunctions.instanceFor(region: "asia-northeast1");

  Future<void> fetchUser() async {
    isLoading = true;
    notifyListeners();

    try {
      list.clear();
      final myId = FirebaseAuth.instance.currentUser!.uid;
      final snapshot = await FirebaseFirestore.instance
          .collection('users').doc(myId)
          .collection('allowMember')
          .orderBy('allowinfo.requestedAt', descending: true)
          .limit(4)
          .get()
          .timeout(const Duration(seconds: 10)); // ★タイムアウト追加

      if (snapshot.docs.isNotEmpty) {
        list = snapshot.docs.map((doc) {
          final data = doc.data()['allowinfo'];
          return {
            'id': data['id'],
            'username': data['username'],
            'name': data['name'] ?? '不明なユーザー',
            'icon': data['icon'] ?? '',
            'bool': data['bool'],
          };
        }).toList();
        lastDoc = snapshot.docs.last;
      }

      final countSnap = await FirebaseFirestore.instance
          .collection('users').doc(myId)
          .collection('allowMember')
          .count().get()
          .timeout(const Duration(seconds: 10)); // ★タイムアウト追加
      dataCount = countSnap.count;
      allowListNullCheck = list.isEmpty;
    } catch (e) {
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchReDataList() async {
    if (isMoreLoading) return;
    isMoreLoading = true;
    notifyListeners();

    try {
      final myId = FirebaseAuth.instance.currentUser!.uid;
      final snapshot = await FirebaseFirestore.instance
          .collection('users').doc(myId)
          .collection('allowMember')
          .orderBy('allowinfo.requestedAt', descending: true)
          .startAfterDocument(lastDoc)
          .limit(4)
          .get()
          .timeout(const Duration(seconds: 10)); // ★タイムアウト追加

      if (snapshot.docs.isNotEmpty) {
        final newList = snapshot.docs.map((doc) {
          final data = doc.data()['allowinfo'];
          return {
            'id': data['id'],
            'username': data['username'],
            'name': data['name'] ?? '不明なユーザー',
            'icon': data['icon'] ?? '',
            'bool': data['bool'],
          };
        }).toList();
        list.addAll(newList);
        lastDoc = snapshot.docs.last;
      }
    } finally {
      isMoreLoading = false;
      notifyListeners();
    }
  }

  Future<void> handleApproval(int index, bool isApprove) async {
    if (isActionLoading) return;
    isActionLoading = true;
    notifyListeners();

    final targetId = list[index]['id'];
    try {
      final myId = FirebaseAuth.instance.currentUser!.uid;

      // ★ 追加：相手の本体アカウントが削除されているかチェック
      final isDeleted = await _isUserDeleted(targetId);
      if (isDeleted) {
        // 相手が消えていれば、自分の allowMember からも削除して終了
        await FirebaseFirestore.instance
            .collection('users').doc(myId)
            .collection('allowMember').doc(targetId).delete();

        list.removeAt(index);
        if (list.isEmpty) allowListNullCheck = true;
        return; // これ以上処理しない
      }

      // --- 以下、既存の docSnap.exists チェック以降の処理を継続 ---
      final docRef = FirebaseFirestore.instance
          .collection('users').doc(myId)
          .collection('allowMember').doc(targetId);

      await docRef.update({'allowinfo.bool': isApprove}).timeout(const Duration(seconds: 10)); // ★タイムアウト追加

      if (isApprove) {
        await functions.httpsCallable('addallowuser').call({'followedId': targetId}).timeout(const Duration(seconds: 15)); // ★Functionsは少し長めに設定
      } else {
        await functions.httpsCallable('deleteallowuser').call({'followedId': targetId}).timeout(const Duration(seconds: 15));
      }

      list[index]['bool'] = isApprove;
    } catch (e) {
      print("handleApproval error: $e");
      if (e.toString().contains('permission-denied') || e.toString().contains('not-found')) {
        list.removeAt(index);
      }
      rethrow; // 画面側に伝える
    } finally {
      isActionLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteUser(int index) async {
    if (isActionLoading) return;
    isActionLoading = true;
    notifyListeners();

    final targetId = list[index]['id'];
    final wasApproved = list[index]['bool'];

    try {
      final myId = FirebaseAuth.instance.currentUser!.uid;
      final docRef = FirebaseFirestore.instance
          .collection('users').doc(myId)
          .collection('allowMember').doc(targetId);

      // ★ 追加：相手が消えているかチェック
      final isDeleted = await _isUserDeleted(targetId);

      if (isDeleted) {
        // 相手が消えていれば、Functionsは呼ばず、自分のドキュメントだけ消す
        await docRef.delete().timeout(const Duration(seconds: 10));
      } else {
        // 相手が存在し、かつ許可済みだった場合のみFunctionsでフォロー解除
        final docSnap = await docRef.get().timeout(const Duration(seconds: 10));
        if (docSnap.exists) {
          if (wasApproved == true) {
            await functions.httpsCallable('deleteallowuser').call({'followedId': targetId}).timeout(const Duration(seconds: 15));
          }
          await docRef.delete().timeout(const Duration(seconds: 10));
        }
      }
      list.removeAt(index);
      if (list.isEmpty) allowListNullCheck = true;
      dataCount = (dataCount ?? 1) - 1;
    } catch (e) {
      print("deleteUser error: $e");
      list.removeAt(index);
      rethrow;
    } finally {
      isActionLoading = false;
      notifyListeners();
    }
  }

  Future<bool> _isUserDeleted(String targetId) async {
    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users').doc(targetId).get()
          .timeout(const Duration(seconds: 5));

      // A. ドキュメントが存在しない、または delete フラグがある場合は「削除済み」と判定
      if (!userDoc.exists || userDoc.data()?['delete'] != null) {
        return true;
      }
      return false;
    } on FirebaseException catch (e) {
      // B. 公式の not-found エラーの場合も「削除済み」と判定
      if (e.code == 'not-found') return true;
      rethrow; // その他の通信エラーは上位でキャッチして再試行させる
    } catch (e) {
      rethrow;
    }
  }
}