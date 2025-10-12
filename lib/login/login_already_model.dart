import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

class LoginAlreadyModel extends ChangeNotifier{
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  String? email;
  String? password;
  String? tokenText;
  bool isLoading = false;
  var isVerified;
  User? user;

  var userResisitCheck;
  void startLoading(){
    isLoading = true;
    notifyListeners();
  }

  void endingLoading(){
    isLoading = false;
    notifyListeners();
  }

  void setEmail(String email){
    this.email = email;
    notifyListeners();
  }
  void setPassword(String password){
    this.password = password;
    notifyListeners();
  }

  Future<bool> login() async {
    this.email = emailController.text;
    this.password = passwordController.text;

    if (email == null || email!.isEmpty || password == null || password!.isEmpty) {
      print("EmailまたはPasswordが入力されていません。");
      return false;
    }

    try {
      print("signInWithEmailAndPasswordを試行します...");
      final UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email!, password: password!);

      this.user = userCredential.user;

      if (this.user == null) {
        // 基本的にここは通らない
        throw FirebaseAuthException(code: 'user-not-found');
      }

      // ★★★ これが最終解決策：手動でのパスワード更新処理 ★★★
      try {
        print("ログイン成功。セキュリティ向上のためパスワードを更新します...");
        // ログインに成功した直後、全く同じパスワードで updatePassword を呼び出す。
        // これにより、Firebase側でハッシュ値が強制的に最新のアルゴリズムに更新される。
        await this.user!.updatePassword(this.password!);
        print("パスワードのハッシュ形式が正常に更新されました。");
      } catch (e) {
        // このエラーは、多くの場合「最近ログインしていません(requires-recent-login)」だが、
        // 直前にログインしているので、通常は発生しない。
        // もし発生しても、ログイン自体は成功しているので、ここではエラーを無視して処理を続行する。
        print("パスワード更新中に軽微なエラーが発生しましたが、ログイン処理は続行します: $e");
      }
      // ★★★ ここまでが追加部分 ★★★


      // 正常にログインできたので、メール検証チェックを行う
      await this.user!.reload();
      if (!this.user!.emailVerified) {
        print("ログイン成功、しかしメール未検証です。");
        throw FirebaseAuthException(
            code: 'email-not-verified',
            message: 'メールアドレスの確認が完了していません。'
        );
      }

      print("ログイン処理成功。");
      return true;

    } on FirebaseAuthException catch (e) {
      print("FirebaseAuthエラー発生: [${e.code}] ${e.message}");
      rethrow;
    } catch (e) {
      print("loginメソッドで予期せぬエラー: $e");
      rethrow;
    }
  }

  final fcm = FirebaseMessaging.instance;
  Future getToken() async {
    final token = await fcm.getToken();
    tokenText = token!;

    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = FirebaseFirestore.instance
        .collection('users').doc(uid).collection('token').doc(uid);
    await doc.update({
      'fcm' : tokenText,
    },);
  }
}