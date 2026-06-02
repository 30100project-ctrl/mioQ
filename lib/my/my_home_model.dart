import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/playlistinfo.dart';
import 'package:qganizer/domain/pre.dart';
import 'package:qganizer/domain/queinfo.dart';
import 'package:qganizer/domain/roominfo.dart';
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_functions/cloud_functions.dart'; // ★追加
import 'package:qganizer/domain/playlistinfo.dart';
import 'package:qganizer/domain/roominfo.dart';
import 'dart:async';

class MyHomeModel extends ChangeNotifier {
  bool isLoading = false;
  String? name;
  String? username;

  int? checkNumber;
  int? checkerNumber;

  String? sub;
  String? url1;
  String? url2;
  String? icon;
  //辻褄用
  var prePlan;

  int? startLimitCount;
  int? playListStartLimitCount;
  int limitCount = 4;
  int playListLimitCount = 4;
  int? dataCount;
  int? playListDataCount;

  List<RoomInfo>? roominfo;
  var list = [];
  var playlist = [];

  bool reFetchListBool = false;
  bool? private;
  bool? roomListNullCheck;
  bool? playListNullCheck;

  var lastDoc;
  var playListLastDoc;

  // ★ Functionsインスタンス
  final _functions = FirebaseFunctions.instanceFor(region: "asia-northeast1");

  void startLoading() {
    isLoading = true;
    notifyListeners();
  }

  void endingLoading() {
    isLoading = false;
    notifyListeners();
  }

  //辻褄用
  Future limitSelect() async {
    prePlan = 'リミットプラン';
  }

  //辻褄用
  Future spreadSelect() async {
    prePlan = 'スプレッドプラン';
  }


  Future<void> fetchUser() async {
    // すでにロード中なら二重実行を防ぐ
    if (isLoading) return;

    // ロード開始（ここで変数のリセットは行わない ＝ 前のデータがUIに残り続ける）
    startLoading();

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      try {
        final HttpsCallable callable = _functions.httpsCallable('aggregateUserStats');
        // 自分自身のIDを渡して集計を実行
        await callable.call({'targetId': uid}).timeout(const Duration(seconds: 5));
      } catch (e) {
        // 集計失敗は致命的なエラーではないため、ログ出力のみで続行
        debugPrint('Stats aggregation failed, continuing with current data: $e');
      }

      // ユーザー情報とカウント用のシャードを並列で取得（10秒タイムアウト）
      final userFuture = FirebaseFirestore.instance.collection('users').doc(uid).get()
          .timeout(const Duration(seconds: 10));
      final shardFuture = FirebaseFirestore.instance.collection('users').doc(uid).collection('shards').get().timeout(const Duration(seconds: 10));

      final results = await Future.wait([userFuture, shardFuture]);
      final userSnap = results[0] as DocumentSnapshot<Map<String, dynamic>>;
      final shardSnap = results[1] as QuerySnapshot<Map<String, dynamic>>;

      final data = userSnap.data();

      // ★ここで初めて取得した最新データを代入（上書き）
      this.name = data?['name'];
      this.username = data?['username'];
      this.sub = data?['sub'];
      this.url1 = data?['url1'];
      this.url2 = data?['url2'];
      this.icon = data?['icon'];
      this.private = data?['private'];

      // シャードから合計値を計算
      int totalCheck = 0;
      int totalChecker = 0;
      for (var doc in shardSnap.docs) {
        totalCheck += (doc.data()['checkNumber'] as num? ?? 0).toInt();
        totalChecker += (doc.data()['checkerNumber'] as num? ?? 0).toInt();
      }
      this.checkNumber = totalCheck;
      this.checkerNumber = totalChecker;

      // ★ここに追加！これで名前が即座に表示されます
      notifyListeners();

      // 下部のリスト取得を開始（ここは元々ここにあるので動かさない）
      await Future.wait([
        fetchRoomList(isSilent: true),
        fetchPlayLists(isSilent: true),
      ]);

    } catch (e) {
      // 通信エラー時はPage側に例外を投げてダイアログを表示させる
      rethrow;
    } finally {
      // 成功・失敗に関わらずローディングを終了
      endingLoading();
    }
  }

  Future<void> fetchRoomList({bool isSilent = false}) async {
    if (!isSilent) startLoading();
    try {
      if (!reFetchListBool) {
        startLimitCount = 4;
        list.clear();
      }
      reFetchListBool = false;
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final snapshots = await FirebaseFirestore.instance
          .collection('users').doc(uid)
          .collection('hostRoom')
          .orderBy('date', descending: true)
          .where('delete', isEqualTo: false)
          .limit(startLimitCount!).get().timeout(const Duration(seconds: 10));

      for (var doc in snapshots.docs) {
        Map<String, dynamic> data = doc.data();
        final Map<String, dynamic> makeroom = data['makeroom'] ?? {};
        final String roomId = makeroom['id'] ?? '';
        if (list.any((item) => item['id'] == roomId)) continue;
        list.add({
          'delete': data['delete'], 'date': data['date'], 'id': roomId,
          'roomname': makeroom['roomname'], 'roomsub': makeroom['roomsub'],
          'roompassword': makeroom['roompassword'], 'openmode': makeroom['openmode'],
          'openlimit': makeroom['openlimit'], 'plan': makeroom['plan'],
          'queCount': makeroom['queCount'], 'peopleCount': makeroom['peopleCount'], 'cap': makeroom['cap'],
        });
      }
      if (snapshots.docs.isNotEmpty) lastDoc = snapshots.docs.last;
      final countSnap = await FirebaseFirestore.instance.collection('users').doc(uid).collection('hostRoom').where('delete', isEqualTo: false).count().get().timeout(const Duration(seconds: 10));
      dataCount = countSnap.count;
      roomListNullCheck = list.isEmpty;
    } catch (e) {
      rethrow;
    } finally {
      if (!isSilent) endingLoading();
    }
  }

  Future<void> fetchPlayLists({bool isSilent = false}) async {
    if (!isSilent) startLoading();
    try {
      if (!reFetchListBool) {
        playListStartLimitCount = 4;
        playlist.clear();
      }
      reFetchListBool = false;
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final snapshots = await FirebaseFirestore.instance
          .collection('users').doc(uid)
          .collection('playlist')
          .orderBy('date', descending: true)
          .limit(playListStartLimitCount!).get().timeout(const Duration(seconds: 10));

      if (snapshots.docs.isEmpty) {
        playListNullCheck = true;
      } else {
        playListNullCheck = false;
        playListLastDoc = snapshots.docs.last;

        List<String> trashRoomIds = []; // ★ゴミ箱

        final List<Future<Map<String, dynamic>?>> detailFutures = snapshots.docs.map((doc) async {
          final ids = doc.data()['ids'] ?? {};
          final String ownerId = ids['myid'] ?? '';
          final String roomId = ids['roomid'] ?? '';
          if (playlist.any((p) => p['roomid'] == roomId)) return null;

          final detail = await _fetchRoomDetail(ownerId, roomId);
          if (detail == null) {
            trashRoomIds.add(roomId); // ★削除済みを検知
          }
          return detail;
        }).toList();

        final details = await Future.wait(detailFutures);
        for (var d in details) { if (d != null) playlist.add(d); }

        // ★ Functionsで一括掃除
        if (trashRoomIds.isNotEmpty) {
          _requestPlaylistCleanup(trashRoomIds);
        }
      }

      final countSnap = await FirebaseFirestore.instance.collection('users').doc(uid).collection('playlist').count().get().timeout(const Duration(seconds: 10));
      playListDataCount = countSnap.count;
    } catch (e) {
      rethrow;
    } finally {
      if (!isSilent) endingLoading();
    }
  }

  // ★ Functions呼び出し
  Future<void> _requestPlaylistCleanup(List<String> roomIds) async {
    try {
      await _functions.httpsCallable('cleanupPlaylist').call({'targetRoomIds': roomIds});
      // 画面上の総数カウントを補正
      if (playListDataCount != null) playListDataCount = playListDataCount! - roomIds.length;
      notifyListeners();
    } catch (e) {
      debugPrint("Cleanup Playlist Error: $e");
    }
  }

  Future<Map<String, dynamic>?> _fetchRoomDetail(String ownerId, String roomId) async {
    try {
      final futures = await Future.wait([
        FirebaseFirestore.instance.collection('users').doc(ownerId).get().timeout(const Duration(seconds: 10)),
        FirebaseFirestore.instance.collection('users').doc(ownerId).collection('hostRoom').doc(roomId).get().timeout(const Duration(seconds: 10))
      ]);
      final userSnap = futures[0] as DocumentSnapshot<Map<String, dynamic>>;
      final roomSnap = futures[1] as DocumentSnapshot<Map<String, dynamic>>;

      if (!roomSnap.exists || roomSnap.data()?['delete'] == true) return null;

      final makeroom = roomSnap.data()!['makeroom'] ?? {};
      return {
        'myid': ownerId, 'roomid': roomId, 'icon2': userSnap.data()?['icon'] ?? '',
        'roomname': makeroom['roomname'] ?? '', 'roomsub': makeroom['roomsub'] ?? '',
        'roompassword': makeroom['roompassword'] ?? '', 'openmode': makeroom['openmode'] ?? '',
        'openlimit': makeroom['openlimit'] ?? '', 'plan': makeroom['plan'] ?? '',
        'queCount': makeroom['queCount'] ?? 0, 'peopleCount': makeroom['peopleCount'] ?? 0, 'delete': false,
      };
    } catch (e) {
      return null;
    }
  }

  Future<void> fetchReRoomList() async {
    if (isLoading || lastDoc == null) return;
    startLoading();
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final snapshots = await FirebaseFirestore.instance
          .collection('users').doc(uid)
          .collection('hostRoom')
          .orderBy('date', descending: true)
          .where('delete', isEqualTo: false)
          .startAfterDocument(lastDoc).limit(limitCount).get().timeout(const Duration(seconds: 10));

      for (var doc in snapshots.docs) {
        Map<String, dynamic> data = doc.data();
        final makeroom = data['makeroom'] ?? {};
        if (list.any((item) => item['id'] == makeroom['id'])) continue;
        list.add({
          'delete': data['delete'], 'date': data['date'], 'id': makeroom['id'],
          'roomname': makeroom['roomname'], 'roomsub': makeroom['roomsub'],
          'roompassword': makeroom['roompassword'], 'openmode': makeroom['openmode'],
          'openlimit': makeroom['openlimit'], 'plan': makeroom['plan'],
          'queCount': makeroom['queCount'], 'peopleCount': makeroom['peopleCount'], 'cap': makeroom['cap'],
        });
      }
      if (snapshots.docs.isNotEmpty) lastDoc = snapshots.docs.last;
    } catch (e) {
      rethrow;
    } finally {
      endingLoading();
    }
  }

  Future<void> fetchRePlayLists() async {
    if (isLoading || playListLastDoc == null) return;
    startLoading();
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final snapshots = await FirebaseFirestore.instance
          .collection('users').doc(uid)
          .collection('playlist')
          .orderBy('date', descending: true)
          .startAfterDocument(playListLastDoc).limit(playListLimitCount).get().timeout(const Duration(seconds: 10));

      if (snapshots.docs.isNotEmpty) {
        playListLastDoc = snapshots.docs.last;
        List<String> trashRoomIds = [];
        final List<Future<Map<String, dynamic>?>> detailFutures = snapshots.docs.map((doc) async {
          final ids = doc.data()['ids'] ?? {};
          final detail = await _fetchRoomDetail(ids['myid'] ?? '', ids['roomid'] ?? '');
          if (detail == null) trashRoomIds.add(ids['roomid'] ?? '');
          return detail;
        }).toList();

        final details = await Future.wait(detailFutures);
        for (var d in details) {
          if (d != null && !playlist.any((p) => p['roomid'] == d['roomid'])) playlist.add(d);
        }
        if (trashRoomIds.isNotEmpty) _requestPlaylistCleanup(trashRoomIds);
      }
    } catch (e) {
      rethrow;
    } finally {
      endingLoading();
    }
  }
}