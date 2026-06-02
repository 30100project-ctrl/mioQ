import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class LoginAlreadyModel extends ChangeNotifier {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  String? email;
  String? password;
  User? user;
  bool _isDisposed = false; // ★Disposedフラグ

  @override
  void dispose() {
    _isDisposed = true;
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _safeNotify() {
    if (!_isDisposed) notifyListeners();
  }

  void setEmail(String email) { this.email = email; _safeNotify(); }
  void setPassword(String password) { this.password = password; _safeNotify(); }

  Future<bool> login() async {
    this.email = emailController.text;
    this.password = passwordController.text;

    if (email == null || email!.isEmpty || password == null || password!.isEmpty) return false;

    try {
      final UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email!, password: password!);

      this.user = userCredential.user;
      if (this.user == null) throw FirebaseAuthException(code: 'user-not-found');

      // ★ パスワード更新（セキュリティ向上）: ログイン自体を妨げないよう分離
      _updatePasswordQuietly();

      await this.user!.reload();
      if (!this.user!.emailVerified) {
        throw FirebaseAuthException(code: 'email-not-verified');
      }

      return true;
    } catch (e) {
      rethrow;
    }
  }

  // セキュリティ向上のためのサイレント更新
  Future<void> _updatePasswordQuietly() async {
    try {
      if (user != null && password != null) {
        await user!.updatePassword(password!);
      }
    } catch (e) {
      debugPrint("Silent password update failed (non-critical): $e");
    }
  }

  final fcm = FirebaseMessaging.instance;

  Future<void> getToken() async {
    try {
      String? token;
      int retryCount = 0;

      while (token == null && retryCount < 5) { // タイムアウトに合わせてリトライ回数調整
        try {
          if (Platform.isIOS) {
            final apnsToken = await fcm.getAPNSToken();
            if (apnsToken == null) throw Exception('waiting-apns');
          }
          token = await fcm.getToken();
        } catch (e) {
          retryCount++;
          if (retryCount >= 5) break;
          await Future.delayed(const Duration(seconds: 1));
        }
      }

      if (token != null && user != null) {
        await FirebaseFirestore.instance
            .collection('users').doc(user!.uid)
            .collection('token').doc(user!.uid)
            .set({'fcm': token}, SetOptions(merge: true));
      }
    } catch (e) {
      debugPrint("getToken background error: $e");
    }
    // ★ 画面が閉じられていてもエラーにならないよう notifyListeners は呼ばない
  }
}