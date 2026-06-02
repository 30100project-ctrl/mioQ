import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/stock/stock_event_page.dart'; // TimeOverDialog, FinhandDialogのため

class OwnerAnswerMakeNewCheckModel extends ChangeNotifier {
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

  /// UIから呼び出される唯一の公開メソッド。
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
      final List<Map<String, dynamic>> serializableAnswers = (list as List).map((answer) {
        return {
          'id': answer['id'],
          'type': answer['type'],
          'vote': answer['vote'],
          'guess': answer['guess'],
          'title': answer['title'],
        };
      }).toList();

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
      // 修正ポイント1: サーバーエラーだけでなく、通信不通(unavailable)もここでキャッチされる場合がある
      _showErrorDialog(context, e.code, e.message);
      return false;
    } catch (e) {
      endingLoading();
      if (!context.mounted) return false;
      // 修正ポイント2: OSレベルのオフラインエラー等をすべて日本語のタイムアウトダイアログへ誘導する
      _showErrorDialog(context, 'deadline-exceeded');
      return false;
    }
  }

  /// エラーコードに基づいてダイアログを出し分ける
  void _showErrorDialog(BuildContext context, String errorCode, [String? errorMessage]) {
    Widget dialog;

    switch (errorCode) {
      case 'deadline-exceeded':
      case 'unavailable': // 修正ポイント3: 通信不通（オフライン）時もタイムアウトと同じ扱いにする
        dialog = OwnerTimeOverDialog();
        break;
      case 'aborted':
      case 'not-found':
      case 'already-exists':
      case 'resource-exhausted':
        dialog = OwnerFinhandDialog();
        break;
      default:
      // 修正ポイント4: 予期せぬエラーでも英語をそのまま出さず、必ず日本語を添える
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