
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/quecontentinfo.dart';
import 'package:qganizer/domain/wordguessinfo.dart';
import 'package:qganizer/stock/stock_event_page.dart';

import '../../domain/roominfo.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/quecontentinfo.dart';
import 'package:qganizer/domain/wordguessinfo.dart';
import 'package:qganizer/stock/stock_event_page.dart';
import '../../domain/roominfo.dart';

class AnswerRecheckModel extends ChangeNotifier {
  // 登録時に入るデータ
  String? myid;
  String? queid;
  String? roomid;
  dynamic guessList;

  // 状態管理用
  bool? delete;
  bool? finhand;
  bool? finalGudgeBool;
  bool isLoading = false;

  final FirebaseFunctions functions =
  FirebaseFunctions.instanceFor(region: "asia-northeast1");

  void startLoading() {
    isLoading = true;
    notifyListeners();
  }

  void endingLoading() {
    isLoading = false;
    notifyListeners();
  }

  /// サーバーの最新ステータス（削除や手動終了）を確認
  Future<void> gudgefinhand(String? myid, String? roomid, String? queid) async {
    if (myid == null || roomid == null || queid == null) return;

    try {
      final snapshots = await FirebaseFirestore.instance
          .collection('users')
          .doc(myid)
          .collection('hostRoom')
          .doc(roomid)
          .collection('que')
          .doc(queid)
          .get();

      final data = snapshots.data();
      if (data == null) return;

      if (data['delete'] == true) {
        delete = true;
      }

      final Map<String, dynamic>? makeque = data['makeque'];
      if (makeque != null) {
        finhand = makeque['finhand'];
      }
      notifyListeners();
    } catch (e) {
      debugPrint("ステータス確認エラー: $e");
    }
  }

  /// 回答を確定させる（Cloud Functions 経由）
  Future<void> makeanswer(BuildContext context, Timestamp timeLimit) async {
    // 1. 二重送信防止ガード
    if (isLoading) return;

    startLoading();
    finalGudgeBool = null; // 判定状態をリセット

    try {
      // タイムアウトを30秒に明示的に設定（Cold Start対策）
      final HttpsCallable callable = functions.httpsCallable(
        'updateAnswer',
        options: HttpsCallableOptions(timeout: const Duration(seconds: 30)),
      );

      // リストのクレンジング（Functionsに送る必要最小限のデータ）
      final List<Map<String, dynamic>> cleanList =
      (guessList as List).map((que) {
        return {
          'id': que['id'],
          'type': que['type'],
          'title': que['title'],
          'vote': que['vote'],
          'newVote': que['newVote'],
          'guess': que['guess'],
          'newGuess': que['newGuess'],
        };
      }).toList();

      await callable.call(<String, dynamic>{
        'myid': myid,
        'roomid': roomid,
        'queid': queid,
        'guessList': cleanList,
        'timeLimitStr': timeLimit.toDate().toIso8601String(),
      });

      finalGudgeBool = true; // 成功

    } on FirebaseFunctionsException catch (e) {
      debugPrint("Functions Error: [${e.code}] ${e.message}");
      finalGudgeBool = false;

      if (context.mounted) {
        if (e.code == 'deadline-exceeded') {
          // 期限切れダイアログ
          showDialog<void>(
            context: context,
            barrierDismissible: false,
            builder: (_) => TimeOverDialog(),
          );
        } else {
          // その他の通信エラー時の再試行ダイアログ
          _showErrorRetryDialog(context, timeLimit);
        }
      }
    } catch (e) {
      debugPrint("予期せぬエラー: $e");
      finalGudgeBool = false;
      if (context.mounted) {
        _showErrorRetryDialog(context, timeLimit);
      }
    } finally {
      endingLoading();
    }
  }

  /// エラー時の再試行ダイアログを表示
  void _showErrorRetryDialog(BuildContext context, Timestamp timeLimit) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('通信エラー', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('回答の送信に失敗しました。電波の良い場所で再度お試しください。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              makeanswer(context, timeLimit); // 再実行
            },
            child: const Text('再試行する'),
          ),
        ],
      ),
    );
  }
}