import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:qganizer/domain/allowlist.dart';
import 'package:qganizer/domain/quecontentinfo.dart';
import 'package:qganizer/domain/voteinfo.dart';
import 'package:qganizer/domain/wordguessinfo.dart';

import '../../domain/owneranswerinfo.dart';

class OwnerCheckModel extends ChangeNotifier {
  OwnerCheckModel({
    required this.myid,
    required this.roomid,
    required this.queid,
    required this.myname,
    required this.title,
  });

  final String? myid, roomid, queid, myname, title;

  // 既存の変数を全て保持
  List? makeroom;
  String? roomsub, roompassword, openmode, openlimit, playerPoint, playerRank, tokenText, plan;
  int? queCount, queLimit, peopleCount, peopleLimit, cap;
  List guessList = [], list = [], list2 = [], ids = [], ids2 = [], voteList = [], answerLists = [];
  List<VoteInfo>? voteinfo;
  List<AllowList>? allowList;
  List<WordGuessInfo>? wordguessinfo;
  List<QueContentInfo>? quecontentinfo;
  List<OwnerAnswerInfo>? owneranswerinfo;
  List queFinishBoolList = [1,2,3,4,6,7,8,10,11,13,15,17,19,20,25];
  DateTime nowtime = DateTime.now();
  bool isLoading = false, finhandIsLoading = false, finhandMessagingIsLoading = false, finishBool = false;
  bool isError = false; // 通信エラー検知用に追加

  final functions = FirebaseFunctions.instanceFor(region: 'asia-northeast1');
  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  void _safeNotifyListeners() {
    if (!_isDisposed) notifyListeners();
  }

  void startLoading() {
    isLoading = true;
    _safeNotifyListeners();
  }

  Future endingLoading() async {
    isLoading = false;
    _safeNotifyListeners();
  }

  // シャードループを廃止し、Functionsの集計値を採用。タイムアウトを追加。
  void fetchUser() async {
    isError = false;
    startLoading();
    try {
      // --- 手順1: Functionsを叩いて最新の集計値を voteCount に書き込ませる ---
      final HttpsCallable aggregateCallable =
      functions.httpsCallable('aggregateVoteResults');
      await aggregateCallable.call(<String, dynamic>{
        'ownerId': myid,
        'roomId': roomid,
        'queId': queid,
      }).timeout(const Duration(seconds: 30));

      // --- 手順2: 集計が終わった「親ドキュメント」だけを読み取る ---
      final QuerySnapshot snapshot2 = await FirebaseFirestore.instance
          .collection('users')
          .doc(myid)
          .collection('hostRoom')
          .doc(roomid)
          .collection('que')
          .doc(queid)
          .collection('queList')
          .orderBy('count')
          .get()
          .timeout(const Duration(seconds: 15));

      List<VoteInfo> voteinfoList = [];

      for (var document in snapshot2.docs) {
        Map<String, dynamic> data = document.data() as Map<String, dynamic>;
        final Map<String, dynamic> makecontent = data['makecontent'];

        // Functionsによって書き込まれた最新の集計済み配列
        List<dynamic>? rawVotes = makecontent['voteCount'];
        List<int> totalVotes;

        if (rawVotes != null) {
          totalVotes = rawVotes.map((v) => (v as num).toInt()).toList();
        } else {
          // 万が一データがない場合のフォールバック
          final List<dynamic>? contentList = makecontent['contentList'];
          totalVotes = List<int>.filled(contentList?.length ?? 0, 0);
        }

        voteinfoList.add(VoteInfo(
          makecontent['date'],
          makecontent['id'],
          makecontent['type'],
          makecontent['title'],
          makecontent['truePoint'],
          makecontent['falsePoint'],
          makecontent['contentList'],
          makecontent['carful'],
          makecontent['answer'],
          totalVotes,
        ));
      }
      this.voteinfo = voteinfoList;
    } catch (e) {
      isError = true;
      debugPrint("fetchUser Error: $e");
    } finally {
      endingLoading();
    }
  }

  // 既存の関数をそのまま維持
  void fetchVote(contentId) async {
    try {
      final QuerySnapshot snapshot2 = await FirebaseFirestore.instance
          .collection('users').doc(myid).collection('hostRoom').doc(roomid)
          .collection('que').doc(queid).collection('queList').doc(contentId)
          .collection('vote').orderBy('guessCount', descending: true).limit(3)
          .get().timeout(const Duration(seconds: 15));

      this.wordguessinfo = snapshot2.docs.map((document) {
        Map<String, dynamic> data = document.data() as Map<String, dynamic>;
        return WordGuessInfo(data['guessId'], data['guessData'], data['guessCount']);
      }).toList();
      _safeNotifyListeners();
    } catch (e) {
      debugPrint("fetchVote Error: $e");
    }
  }

// その他既存関数（makemessage, removeque, finhand, push, timesetCancel）はそのまま
// （変更なしのため省略。あなたの今のコードのものをそのまま使います
// --- 既存のメソッド（そのまま保持） ---

  Future removeque() async {
    startLoading();
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid);
    await doc.update({
      'delete': true,
    },);
  }

  Future saveremoveque() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('hostRoom').doc(roomid)
        .collection('save').doc(queid);
    await doc.update({
      'delete': true,
    },);
  }

  Future finhand() async {
    finhandIsLoading = true;
    final doc = FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid);

    await doc.update({
      'date': nowtime,
      'makeque.finhand':true,
    },);

    final QuerySnapshot<Map<String, dynamic>> snapshot2 =
    await FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid).collection('answeredUsers').get();
    List<AllowList>? allowlist = snapshot2.docs.map((DocumentSnapshot document) {
      Map<String, dynamic> data = document.data() as Map<String, dynamic>;
      final Map<String, dynamic> makeanswer =  data['makeanswer'];
      ids.add(
        makeanswer['id'],
      );
      ids.remove(myid);
      return AllowList(
        makeanswer['id'],
      );
    }).toList();
    this.allowList = allowlist;

    notifyListeners();
  }

  Future makemessage() async {
    if (finhandMessagingIsLoading) {
      debugPrint("Notification process (makemessage) is already in progress.");
      return;
    }
    finhandMessagingIsLoading = true;
    _safeNotifyListeners();

    final String? currentUserId = FirebaseAuth.instance.currentUser?.uid;
    if (currentUserId == null) {
      debugPrint("Error: Current user is not logged in.");
      finhandMessagingIsLoading = false;
      _safeNotifyListeners();
      return;
    }

    final String notificationTitle = 'mioQからの通知';
    final String notificationBody = 'イベントの回答受付が締め切れられました!';

    try {
      final HttpsCallable callable = functions.httpsCallable('sendNotificationToUsersFinhand');
      final HttpsCallableResult result = await callable.call(<String, dynamic>{
        'hostUid': currentUserId,
        'roomid': roomid,
        'queid': queid,
        'title': notificationTitle,
        'body': notificationBody,
      });

      if (result.data?['success'] == true) {
        debugPrint('Finhand notifications scheduled successfully.');
      }
    } catch (e) {
      debugPrint("Error calling Cloud Function 'sendNotificationToUsersFinhand': $e");
    } finally {
      finhandMessagingIsLoading = false;
      _safeNotifyListeners();
    }
  }
}