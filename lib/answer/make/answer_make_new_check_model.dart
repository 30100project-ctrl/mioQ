import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/stock/stock_event_page.dart'; // TimeOverDialog, FinhandDialogのため

class AnswerMakeNewCheckModel extends ChangeNotifier {
  final FirebaseFunctions functions = FirebaseFunctions.instanceFor(region: "asia-northeast1");
  bool isLoading = false;

  void startLoading() {
    isLoading = true;
    notifyListeners();
  }

  void endingLoading() {
    isLoading = false;
    notifyListeners();
  }

  /// サーバーサイドで安全に回答処理を実行する。
  Future<bool> attemptToAnswerQuiz({
    required BuildContext context,
    required String? myid,
    required String? roomid,
    required String? queid,
    required dynamic list,
  }) async {
    if (isLoading) return false;
    startLoading();

    try {
      // 安全なデータ検証：Map型であることを確認しながら必要な5項目を抽出
      final List<Map<String, dynamic>> serializableAnswers = [];
      if (list is List) {
        for (var item in list) {
          if (item is Map) {
            serializableAnswers.add({
              'id': item['id']?.toString() ?? '',
              'type': item['type']?.toString() ?? '',
              'vote': item['vote'] ?? 0,
              'guess': item['guess']?.toString() ?? '',
              'title': item['title']?.toString() ?? '',
            });
          }
        }
      }

      final HttpsCallable callable = functions.httpsCallable(
        'participateInQuiz',
        options: HttpsCallableOptions(timeout: const Duration(seconds: 15)),
      );

      await callable.call(<String, dynamic>{
        'ownerId': myid,
        'roomId': roomid,
        'queId': queid,
        'answers': serializableAnswers,
      });

      endingLoading();
      return true;

    } on FirebaseFunctionsException catch (e) {
      endingLoading();
      if (!context.mounted) return false;
      // OSレベルの通信不通やオフライン時は unavailable が投げられる
      _showErrorDialog(context, e.code);
      return false;
    } catch (e) {
      endingLoading();
      if (!context.mounted) return false;
      // タイムアウトやその他の予期せぬエラー
      _showErrorDialog(context, 'deadline-exceeded');
      return false;
    }
  }

  /// エラー内容を日本語の適切なダイアログに変換して表示する
  void _showErrorDialog(BuildContext context, String errorCode) {
    Widget dialog;
    switch (errorCode) {
      case 'deadline-exceeded':
      case 'unavailable': // オフライン・通信切断時
        dialog = TimeOverDialog();
        break;
      case 'aborted':
      case 'not-found':
      case 'already-exists':
      case 'resource-exhausted':
        dialog = FinhandDialog();
        break;
      default:
      // 想定外のエラーでも英語をそのまま出さず、親切な日本語を提示
        dialog = AlertDialog(
          title: const Text(
            "通信エラー",
            style: TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.bold),
          ),
          content: const SingleChildScrollView(
            child: Text(
              "通信に失敗しました。電波の良い場所で再度お試しください。",
              style: TextStyle(fontFamily: 'Murecho'),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("OK"),
            ),
          ],
        );
        break;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => dialog,
    );
  }
}