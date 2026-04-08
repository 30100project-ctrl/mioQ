import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/stock/stock_event_page.dart'; // TimeOverDialog, FinhandDialogのため

// ★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★
// ★★★ これが、重複コードと古いロジックを完全に一掃した最終版です ★★★
// ★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★

class OwnerAnswerMakeNewCheckModel extends ChangeNotifier {

  // ★★★★★【最終・完全修正】★★★★★
  // 重複していたインスタンスを削除し、モデルの先頭で一度だけ宣言する
  final FirebaseFunctions functions = FirebaseFunctions.instanceFor(region: "us-central1");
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
    required dynamic list,
  }) async {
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

      final HttpsCallable callable = functions.httpsCallable('participateInQuiz');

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
      // サーバーからのエラーサインを判別してダイアログを表示
      _showErrorDialog(context, e.code, e.message);
      return false;
    } catch (e) {
      endingLoading();
      if (!context.mounted) return false;
      _showErrorDialog(context, 'internal', e.toString());
      return false;
    }
  }

  /// エラーコードに基づいてダイアログを出し分ける
  void _showErrorDialog(BuildContext context, String errorCode, [String? errorMessage]) {
    Widget dialog;

    switch (errorCode) {
      case 'deadline-exceeded':
      // 期限切れ、またはホストの手動終了時
        dialog = OwnerTimeOverDialog();
        break;
      case 'resource-exhausted':
      // 満員時
        dialog = OwnerFinhandDialog(); // または満員専用のダイアログがあればそれ
        break;
      case 'not-found':
      // 問題が削除された、または見つからない時
      // もし DeleteDialog() が定義されていればそちらに変更してください
        dialog = AlertDialog(title: Text("この問題は削除されました。"));
        break;
      default:
        dialog = AlertDialog(
          title: Text("エラー"),
          content: Text(errorMessage ?? "予期せぬエラーが発生しました。"),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text("OK"))],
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

