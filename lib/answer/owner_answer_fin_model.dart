import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/answerinfo.dart';
import 'package:qganizer/domain/quecontentinfo.dart';
import 'package:qganizer/domain/queinfo.dart';

import '../../domain/roominfo.dart';

import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/quecontentinfo.dart';

enum OwnerFetchStatus { loading, success, error }

class OwnerAnswerFinModel extends ChangeNotifier {
  OwnerAnswerFinModel({
    required this.myid,
    required this.roomid,
    required this.queid,
  });

  final String? myid;
  final String? roomid;
  final String? queid;

  OwnerFetchStatus status = OwnerFetchStatus.loading;
  List<QueContentInfo>? quecontentinfo;
  Map<String, Map<String, dynamic>> userAnswers = {}; // 問題IDをキーにした回答データ
  int? sum;
  bool _isDisposed = false;
  StreamSubscription? _sumSubscription;

  @override
  void dispose() {
    _isDisposed = true;
    _sumSubscription?.cancel();
    super.dispose();
  }

  void _safeNotifyListeners() {
    if (!_isDisposed) notifyListeners();
  }

  Future<void> fetchUser() async {
    status = OwnerFetchStatus.loading;
    _safeNotifyListeners();

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || myid == null) return;

    try {
      // 1. 問題リストと回答データを一括取得
      final results = await Future.wait([
        FirebaseFirestore.instance
            .collection('users').doc(myid)
            .collection('hostRoom').doc(roomid)
            .collection('que').doc(queid).collection('queList')
            .orderBy('count').get(),
        FirebaseFirestore.instance
            .collection('users').doc(myid)
            .collection('hostRoom').doc(roomid)
            .collection('que').doc(queid).collection('answeredUsers').doc(uid).get(),
        FirebaseFirestore.instance
            .collection('users').doc(myid)
            .collection('hostRoom').doc(roomid)
            .collection('que').doc(queid).collection('queList').get()
      ]).timeout(const Duration(seconds: 15));

      final querySnapshot = results[0] as QuerySnapshot;
      final totalAnswerDoc = results[1] as DocumentSnapshot;

      // 合計点のStream監視 (クローズ管理付き)
      _sumSubscription?.cancel();
      _sumSubscription = FirebaseFirestore.instance
          .collection('users').doc(myid)
          .collection('hostRoom').doc(roomid)
          .collection('que').doc(queid)
          .collection('answeredUsers').doc(uid).snapshots().listen((snapshot) {
        if (snapshot.exists) {
          final data = snapshot.data() as Map<String, dynamic>;
          sum = (data['makeanswer']['total'] as num?)?.toInt();
          _safeNotifyListeners();
        }
      });

      // 問題リストのパース
      quecontentinfo = querySnapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        final makeque = data['makecontent'] as Map<String, dynamic>;
        return QueContentInfo(
          makeque['date'], makeque['id'], makeque['type'], makeque['title'],
          makeque['truePoint'], makeque['falsePoint'], makeque['contentList'],
          makeque['carful'], makeque['answer'], '',
        );
      }).toList();

      // 各問題への自分の回答をMapに格納 (N+1問題の解消)
      for (var qDoc in querySnapshot.docs) {
        final aDoc = await qDoc.reference.collection('users').doc(uid).get();
        if (aDoc.exists) {
          final aData = aDoc.data() as Map<String, dynamic>;
          userAnswers[qDoc.id] = Map<String, dynamic>.from(aData['makeanswer']);
        }
      }

      status = OwnerFetchStatus.success;
    } catch (e) {
      debugPrint("Fetch Error: $e");
      status = OwnerFetchStatus.error;
    } finally {
      _safeNotifyListeners();
    }
  }
}