import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/pre.dart';

class LoginCheckModel extends ChangeNotifier{
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final idController = TextEditingController();
  final passwordController = TextEditingController();
  final rePasswordController = TextEditingController();

  //登録時に入るデータ
  String? name;
  String? email;
  String? username;
  String? password;
  String? tokenText;
  String? repassword;
  String? selectedTimeZoneId;

  //ログインした後に入るデータ。今は空。
  int? checkNumber;
  int? checkerNumber;
  String? sub;
  String? url1;
  String? url2;
  var icon;
  User? user;
  var userCredential;

  var userResistCheck;
  String? fcmToken;

  var list;

  String loadingMessage = '';

  bool isLoading = false;

  List<prewwww>? Prewwww;

  void startLoading(){
    isLoading = true;
    notifyListeners();
  }

  void endingLoading(){
    isLoading = false;
    notifyListeners();
  }

  void _updateLoading(bool value, [String message = '']) {
    isLoading = value;
    loadingMessage = message;
    notifyListeners();
  }

  // FCMトークン取得（ログイン前なので安全に取得のみ）
  Future<void> fetchFCMToken() async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) tokenText = token;
    } catch (e) {
      debugPrint("Token Error: $e");
    }
  }

  // requestVerification メソッドのみ差し替え
  Future<String?> requestVerification() async {
    if (isLoading) return '現在、送信処理を行っています。お待ちください。';
    _updateLoading(true, 'サーバーに接続しています...');

    try {
      await fetchFCMToken();
      _updateLoading(true, '認証メールを送信しています...');

      final callable = FirebaseFunctions.instanceFor(region: 'asia-northeast1')
          .httpsCallable('requestEmailVerification',
          options: HttpsCallableOptions(timeout: const Duration(seconds: 20)));

      // 送信データ
      final result = await callable.call({
        'email': email,
        'fcmToken': tokenText,
      });

      if (result.data != null && result.data['success'] == true) {
        if (result.data['message'] != null && result.data['message'].contains('お待ちください')) {
          return result.data['message'];
        }
        return null; // 成功
      } else {
        return result.data?['message'] ?? '送信に失敗しました（データ空）';
      }
    } on FirebaseFunctionsException catch (e) {
      // デバッグログを出して、コードか設定どちらのミスか特定する
      debugPrint("FirebaseFunctionsException: ${e.code}, ${e.message}, ${e.details}");
      if (e.code == 'resource-exhausted') {
        return 'セキュリティ保護のため、新しいアドレスへの送信は1時間に1回制限されています。';
      }
      return _translateErrorCode(e.code);
    } catch (e) {
      debugPrint("General Catch Error: $e");
      return 'ネットワーク接続を確認して、もう一度お試しください。';
    } finally {
      _updateLoading(false);
    }
  }

  String _translateErrorCode(String code) {
    switch (code) {
      case 'deadline-exceeded': return '接続に時間がかかりすぎています。電波の良い場所で再度お試しください。';
      case 'unavailable': return '現在サーバーが混み合っています。数分後に再度お試しください。';
      case 'internal': return 'システムエラーが発生しました。時間を置いてやり直してください。';
      case 'invalid-argument': return 'メールアドレスが正しくありません。';
      default: return '通信エラーが発生しました。';
    }
  }

  final fcm = FirebaseMessaging.instance;
  Future getToken() async {
    try {
      final token = await fcm.getToken();
      if (token != null) {
        tokenText = token;
        debugPrint("💬 FCM TOKEN: $tokenText");
      } else {
        tokenText = 'トークンの取得に失敗しました。';
      }
      notifyListeners();

      // ★ 修正ポイント: ログイン中（currentUser != null）の時だけFirestoreに保存する
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final doc = FirebaseFirestore.instance
            .collection('users').doc(user.uid)
            .collection('token').doc(user.uid);
        await doc.set({
          'fcm' : tokenText,
        }, SetOptions(merge: true));
      }
    } catch (e) {
      debugPrint("getToken error: $e");
    }
  }

  Future preSignup() async {
    if(email != null && password != null){
      final userCredential = await FirebaseAuth.instance.
      createUserWithEmailAndPassword(email: email!, password: password!);
      userCredential.user!.sendEmailVerification();
    }
  }

  Future login() async {
    if(email != null && password != null){
      userResistCheck = await FirebaseAuth.instance.
      signInWithEmailAndPassword(email: email!, password: password!);
      user = userResistCheck.user;
    }
  }

  void fetchUser() async{
    startLoading();
    await getToken();
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if(uid != null){
      final DocumentSnapshot<Map<String, dynamic>> snapshots =
      await FirebaseFirestore.instance.collection('users').doc(uid).get();
      final data = snapshots.data();
      this.name = data?['name'];


      endingLoading();
      notifyListeners();
    }
  }

  final FirebaseFunctions functions = FirebaseFunctions.instanceFor(region: "asia-northeast1"); // リージョンを合わせる

  Future<Map<String, dynamic>> requestProvisionalRegistration(
      String email,
      String password,
      String name,
      String username) async {
    // TODO: クライアント側の入力バリデーションも行う

    isLoading = true;
    notifyListeners();

    try {
      // Cloud Function 'requestRegistration' を呼び出す
      final HttpsCallable callable = functions.httpsCallable('requestRegistration');
      final HttpsCallableResult result = await callable.call(<String, dynamic>{
        'email': email,
        'password': password, // ★ パスワードの扱いを再検討 (CF側でハッシュ化など)
        'username': username,
        'name': name,
      });
      // result.data は { success: true, message: "...", pendingId: "..." } のような形になる
      return result.data as Map<String, dynamic>;
    } on FirebaseFunctionsException catch (e) {
      print('Cloud Function exception: ${e.code} - ${e.message}');
      // エラーメッセージをユーザーに表示する処理
      throw e; // または、ハンドリングしてUIに表示するためのカスタムエラーを返す
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future deleteAccount() async{
    final userCredential = await FirebaseAuth.instance.
    signInWithEmailAndPassword(email: email!, password: password!);
    final user = userCredential.user;
    final uid = user!.uid;

    final doc = FirebaseFirestore.instance
        .collection('users').doc(uid);
    await doc.set({
      'delete':'delete'
    },
      SetOptions(merge: true),);

    final doc2 = FirebaseFirestore.instance
        .collection('deleteData').doc();
    await doc2.set({
      'uid':uid,
      'createdAt':FieldValue.serverTimestamp(),
    },).then((value) async => {
      FirebaseFirestore.instance.collection('usersList').doc(username).delete(),
      await FirebaseAuth.instance.signOut(),
    });
  }

  Future reSendEmail() async{
    if(email != null && password != null){
      final userCredential = await FirebaseAuth.instance.
      signInWithEmailAndPassword(email: email!, password: password!);
      userCredential.user!.sendEmailVerification();
    }
  }

  Future<bool> signIn() async {
    if (isLoading) return false;
    _updateLoading(true, 'アカウントを作成中...');
    try {
      final result = await FirebaseFunctions.instanceFor(region: "asia-northeast1")
          .httpsCallable('createVerifiedUser')
          .call({
        'email': email, 'password': password,
        'name': name, 'username': username,
        'selectedTimeZoneId': selectedTimeZoneId,
      });

      if (result.data?['success'] == true) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(email: email!, password: password!);
        // ログイン後に最新のFCMトークンを保存
        await getToken();
        return true;
      }
      return false;
    } on FirebaseFunctionsException catch (e) {
      debugPrint("Sign In Error: ${e.message}");
      return false;
    } catch (e) {
      return false;
    } finally {
      _updateLoading(false);
    }
  }

}