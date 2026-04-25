import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/stock/stock_event_page.dart'; // TimeOverDialog, FinhandDialogのため

// ★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★
// ★★★ これが、重複コードと古いロジックを完全に一掃した最終版です ★★★
// ★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★

class AnswerMakeNewCheckModel extends ChangeNotifier {

  // ★★★★★【最終・完全修正】★★★★★
  // 重複していたインスタンスを削除し、モデルの先頭で一度だけ宣言する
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

  // --- このモデルに必要なのは、以下の2つのメソッドだけです ---

  /// UIから呼び出される唯一の公開メソッド。
  /// サーバーサイドで安全に回答処理を実行する。
  Future<bool> attemptToAnswerQuiz({
    required BuildContext context,
    required String? myid,
    required String? roomid,
    required String? queid,
    required dynamic list, // 回答データ
  }) async {
    startLoading();

    try {
      // 1. `list` の中身を、Cloud Functionsが確実に理解できる型のみで再構築する。
      final List<Map<String, dynamic>> serializableAnswers = List<Map<String, dynamic>>.from(list as List)
          .map((answer) {
        // 安全な型のみを持つ新しいマップを作成する
        return {
          'id': answer['id'],
          'type': answer['type'],
          'vote': answer['vote'],
          'guess': answer['guess'],
          'title': answer['title'],
        };
      }).toList();

      // 2. 'participateInQuiz' Cloud Functionを呼び出す。
      final HttpsCallable callable = functions.httpsCallable('participateInQuiz');
      await callable.call(<String, dynamic>{
        'ownerId': myid,
        'roomId': roomid,
        'queId': queid,
        'answers': serializableAnswers,
      });

      // 3. サーバーでの処理が成功した場合
      endingLoading();
      return true;

    } on FirebaseFunctionsException catch (e) {
      endingLoading();
      if (!context.mounted) return false;
      _showErrorDialog(context, e.code, e.message);
      return false;

    } catch (e) {
      endingLoading();
      if (!context.mounted) return false;
      print("予期せぬエラーが発生しました: $e");
      _showErrorDialog(context, 'internal', e.toString());
      return false;
    }
  }

  /// Cloud Functionから返されたエラーコードに基づいて、適切なダイアログを表示する。
  void _showErrorDialog(BuildContext context, String errorCode, [String? errorMessage]) {
    Widget dialog;
    String contentText = errorMessage ?? "詳細不明のエラーです。";

    switch (errorCode) {
      case 'deadline-exceeded':
        dialog = TimeOverDialog();
        break;
      case 'aborted':
      case 'not-found':
      case 'already-exists':
      case 'resource-exhausted':
        dialog = FinhandDialog();
        break;
      default: // 'internal' やその他の予期せぬエラー
        dialog = AlertDialog(
          title: Text("エラー ($errorCode)"),
          content: SingleChildScrollView(child: Text(contentText)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text("OK"),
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

// --- 以下のプロパティとメソッドはすべて不要、かつ危険なので完全に削除しました ---
}
