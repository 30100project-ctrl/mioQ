import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/allowlist.dart';
import 'package:qganizer/domain/userrequestinfo.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class QueAllowModel extends ChangeNotifier {
  QueAllowModel({required this.roomid, required this.queid});

  String? roomid;
  String? queid;
  bool isLoading = false;
  bool isMoreLoading = false; // 「さらに読み込む」専用のフラグ
  bool hasError = false;

  int limitCount = 4;
  int? dataCount;
  var lastDoc;
  var list = [];
  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  void _safeNotifyListeners() {
    if (!_isDisposed) notifyListeners();
  }

  // 初期データ取得
  Future<void> fetchDataList() async {
    isLoading = true;
    hasError = false;
    list.clear();
    _safeNotifyListeners();

    try {
      final myId = FirebaseAuth.instance.currentUser!.uid;
      final QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('users').doc(myId)
          .collection('hostRoom').doc(roomid)
          .collection('que').doc(queid)
          .collection('allowMember')
          .limit(limitCount)
          .get();

      for (var document in snapshot.docs) {
        Map<String, dynamic> data = document.data() as Map<String, dynamic>;
        final Map<String, dynamic> info = data['allowinfo'];
        list.add({
          'id': info['id'],
          'name': info['name'],
          'username': info['username'],
          'requestBool': info['bool'],
          'icon': info['icon'],
        });
      }

      if (snapshot.docs.isNotEmpty) {
        lastDoc = snapshot.docs.last;
      }

      final countSnap = await FirebaseFirestore.instance
          .collection('users').doc(myId)
          .collection('hostRoom').doc(roomid)
          .collection('que').doc(queid)
          .collection('allowMember')
          .count().get();

      dataCount = countSnap.count;
    } catch (e) {
      hasError = true;
      debugPrint("Fetch Error: $e");
    } finally {
      isLoading = false;
      _safeNotifyListeners();
    }
  }

  // 追加読み込み
  Future<void> fetchReDataList() async {
    if (isMoreLoading) return;
    isMoreLoading = true;
    _safeNotifyListeners();

    try {
      final myId = FirebaseAuth.instance.currentUser!.uid;
      final QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('users').doc(myId)
          .collection('hostRoom').doc(roomid)
          .collection('que').doc(queid)
          .collection('allowMember')
          .startAfterDocument(lastDoc)
          .limit(limitCount)
          .get();

      for (var document in snapshot.docs) {
        Map<String, dynamic> data = document.data() as Map<String, dynamic>;
        final Map<String, dynamic> info = data['allowinfo'];
        list.add({
          'id': info['id'],
          'name': info['name'],
          'username': info['username'],
          'requestBool': info['bool'],
          'icon': info['icon'],
        });
      }

      if (snapshot.docs.isNotEmpty) {
        lastDoc = snapshot.docs.last;
      }
    } catch (e) {
      debugPrint("ReFetch Error: $e");
    } finally {
      isMoreLoading = false;
      _safeNotifyListeners();
    }
  }

  // 許可・解除
  Future<void> chengebool(bool status, String id) async {
    try {
      final myId = FirebaseAuth.instance.currentUser!.uid;
      await FirebaseFirestore.instance
          .collection('users').doc(myId)
          .collection('hostRoom').doc(roomid)
          .collection('que').doc(queid)
          .collection('allowMember').doc(id)
          .update({'allowinfo.bool': status});

      // ローカルリストの値を更新してUIに反映
      final index = list.indexWhere((element) => element['id'] == id);
      if (index != -1) {
        list[index]['requestBool'] = status;
      }
    } catch (e) {
      debugPrint("Update Error: $e");
    } finally {
      _safeNotifyListeners();
    }
  }

  // 削除処理（削除して再取得までをモデルで完結）
  Future<void> deleteItem(String id) async {
    try {
      final myId = FirebaseAuth.instance.currentUser!.uid;
      await FirebaseFirestore.instance
          .collection('users').doc(myId)
          .collection('hostRoom').doc(roomid)
          .collection('que').doc(queid)
          .collection('allowMember').doc(id).delete();

      // 削除成功後、現在の表示数に合わせて再取得
      await fetchDataList();
    } catch (e) {
      debugPrint("Delete Error: $e");
    }
  }
}