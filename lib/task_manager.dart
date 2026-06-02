// lib/managers/task_manager.dart (新規作成・完全なコード)

import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart'; // FirebaseAuthを追加

enum TaskStatus {
  idle,
  processing,
}

class TaskManager extends ChangeNotifier {
  // --- シングルトン化のための定型句 ---
  TaskManager._privateConstructor();
  static final TaskManager _instance = TaskManager._privateConstructor();
  static TaskManager get instance => _instance;
  // ------------------------------------

  final _functions = FirebaseFunctions.instanceFor(region: "asia-northeast1");
  final Map<String, TaskStatus> _processingStatus = {};

  bool isProcessing(String? taskId) {
    if (taskId == null || taskId.isEmpty) {
      return false;
    }
    return _processingStatus[taskId] == TaskStatus.processing;
  }

  void _startTask(String taskId) {
    _processingStatus[taskId] = TaskStatus.processing;
    notifyListeners();
  }

  void _endTask(String taskId) {
    _processingStatus.remove(taskId);
    notifyListeners();
  }

  // --- PlayerHomeModel / SearchHomeModel から委任される処理 ---

  Future<void> addCheckUser(String? followedId) async {
    if (followedId == null) return;
    final taskId = 'user-check-$followedId';
    if (isProcessing(taskId)) return;
    _startTask(taskId);
    try {
      final callable = _functions.httpsCallable('addcheckuser');
      await callable.call({'followedId': followedId});
    } catch (e) {
      print('TaskManager: Error during addCheckUser: $e');
    } finally {
      _endTask(taskId);
    }
  }

  Future<void> deleteCheckUser(String? followedId) async {
    if (followedId == null) return;
    final taskId = 'user-check-$followedId';
    if (isProcessing(taskId)) return;
    _startTask(taskId);
    try {
      final callable = _functions.httpsCallable('deletecheckuser');
      await callable.call({'followedId': followedId});
    } catch (e) {
      print('TaskManager: Error during deleteCheckUser: $e');
    } finally {
      _endTask(taskId);
    }
  }

  Future<void> addAllowRequestUser(String? id) async {
    if (id == null) return;
    final taskId = 'user-allow-$id';
    if (isProcessing(taskId)) return;
    _startTask(taskId);
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final snapshot = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      final data = snapshot.data();
      final inusername = data?['username'];

      final doc = FirebaseFirestore.instance.collection('users').doc(id).collection('allowMember').doc(uid);
      await doc.set({
        'allowinfo': {'username': inusername, 'id': uid, 'bool': false}
      });
    } catch (e) {
      print('TaskManager: Error during addAllowRequestUser: $e');
    } finally {
      _endTask(taskId);
    }
  }

  Future<void> deleteBool(String? id) async {
    if (id == null) return;
    final taskId = 'user-allow-$id';
    if (isProcessing(taskId)) return;
    _startTask(taskId);
    try {
      final myId = FirebaseAuth.instance.currentUser!.uid;
      await FirebaseFirestore.instance.collection('users').doc(id).collection('allowMember').doc(myId).delete();
    } catch (e) {
      print('TaskManager: Error during deleteBool: $e');
    } finally {
      _endTask(taskId);
    }
  }

  Future<void> addAllowRoomRequestUser(String? myid, String? roomid, String? id) async {
    if(myid == null || roomid == null || id == null) return;
    final taskId = 'room-allow-$id-$roomid';
    if(isProcessing(taskId)) return;
    _startTask(taskId);
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final snapshot = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      final data = snapshot.data();
      final username = data?['username'];

      final doc = FirebaseFirestore.instance.collection('users').doc(id).collection('hostRoom').doc(roomid).collection('allowMember').doc(myid);
      await doc.set({
        'allowinfo': { 'username': username, 'id': myid, 'bool': false, }
      });
    } catch (e) {
      print('TaskManager: Error during addAllowRoomRequestUser: $e');
    } finally {
      _endTask(taskId);
    }
  }
}