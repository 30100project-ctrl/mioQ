import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class LoginSendResetmailModel extends ChangeNotifier {
  final emailController = TextEditingController();
  String? email;
  bool isLoading = false;

  void _updateLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  // クライアント側での簡易的なメールアドレスチェック
  bool isValidEmail() {
    final emailStr = emailController.text.trim();
    if (emailStr.isEmpty) return false;
    final emailRegex = RegExp(r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$");
    return emailRegex.hasMatch(emailStr);
  }

  /// パスワード再設定メールを送信
  /// 成功時は null、失敗時は日本語のエラーメッセージを返す
  Future<String?> sendResetMail() async {
    final emailStr = emailController.text.trim();

    if (!isValidEmail()) {
      return '有効なメールアドレスを入力してください。';
    }

    _updateLoading(true);
    try {
      // FirebaseAuth標準機能を使用（15秒でタイムアウト設定）
      await FirebaseAuth.instance
          .sendPasswordResetEmail(email: emailStr)
          .timeout(const Duration(seconds: 15));

      return null; // 成功
    } on FirebaseAuthException catch (e) {
      debugPrint("Auth Error: ${e.code}");
      return _translateErrorCode(e.code);
    } catch (e) {
      debugPrint("Unknown Error: $e");
      return '通信エラーが発生しました。電波の良い場所で再度お試しください。';
    } finally {
      _updateLoading(false);
    }
  }

  String? _translateErrorCode(String code) {
    switch (code) {
      case 'user-not-found':
      // セキュリティの観点から「送信しました」とするのが一般的ですが、
      // 必要であればここで「登録されていません」と出すことも可能です。
        return null; // 成功と同じ扱いにする（列挙攻撃対策）
      case 'invalid-email': return 'メールアドレスの形式が正しくありません。';
      case 'too-many-requests': return '短時間にリクエストが多すぎます。時間を置いてからお試しください。';
      default: return 'エラーが発生しました。入力内容を確認してください。';
    }
  }
}