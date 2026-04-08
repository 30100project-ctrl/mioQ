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

  var list;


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

  final fcm = FirebaseMessaging.instance;
  Future getToken() async {
    final token = await fcm.getToken();
    if (token != null) {
      tokenText = token;
    } else {
      // トークンが取得できなかった場合の処理
      tokenText = 'トークンの取得に失敗しました。';
      print("FCM Token is null.");
    }
    notifyListeners();

    final uid = FirebaseAuth.instance.currentUser!.uid;
      final doc = FirebaseFirestore.instance
          .collection('users').doc(uid)
          .collection('token').doc(uid);
        await doc.set({
          'fcm' : tokenText,
        },
          SetOptions(merge: true),);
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

  final FirebaseFunctions functions = FirebaseFunctions.instanceFor(region: "us-central1"); // リージョンを合わせる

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
    try {
      print("--- signIn()が呼び出されました (Cloud Function版) ---");
      print("アカウント作成をサーバーに依頼します: Email=$email");

      // 依頼に必要な情報が揃っているかクライアント側でチェック
      if (email == null || password == null || username == null || name == null) {
        print("エラー: アカウント作成に必要な情報がクライアント側で不足しています。");
        return false;
      }

      // 1. Cloud Functionsを呼び出す
      final HttpsCallable callable = FirebaseFunctions.instanceFor(region: "us-central1")
          .httpsCallable('createVerifiedUser');

      // サーバーに渡すデータをまとめる
      final HttpsCallableResult result = await callable.call(<String, dynamic>{
        'email': email,
        'password': password,
        'name': name, // あなたのコードでは'name'を使っていたので、それに合わせます
        'username': username,
        'selectedTimeZoneId':selectedTimeZoneId,
      });

      // 2. Cloud Functionからの結果を確認する
      if (result.data?['success'] == true) {
        print("サーバー側でのアカウント作成とデータ保存に成功しました。UID: ${result.data?['uid']}");

        // 3. クライアント側でログイン処理を行う
        // サーバーでアカウントが作られただけなので、クライアントはログインする必要がある
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email!,
          password: password!,
        );

        final currentUser = FirebaseAuth.instance.currentUser;
        if (currentUser == null) {
          // 基本的にここは通らないが、念のため
          throw Exception("クライアント側のログインに失敗しました。");
        }
        print("クライアント側のログインに成功しました。UID: ${currentUser.uid}");

        // 4. FCMトークンの保存処理
        // ログイン後にUIDが取得できるので、このタイミングで実行する
        // この処理はサーバー側で行っても良いが、クライアント側で保持している最新のトークンを
        // 保存するならこのタイミングが確実
        if (tokenText != null) {
          await FirebaseFirestore.instance
              .collection('users').doc(currentUser.uid).collection('token').doc(currentUser.uid)
              .set({'fcm': tokenText}); // doc.setで良い（新規作成なので）
          print("FCMトークンをFirestoreに保存しました。");
        }

        // 5. ログインしたユーザーオブジェクトをモデルに保持する
        this.user = currentUser;

        return true; // すべての処理が成功

      } else {
        // サーバー側でエラーが起きた場合
        print("サーバー側での処理に失敗しました: ${result.data?['message']}");
        throw Exception(result.data?['message'] ?? 'アカウントの作成に失敗しました。');
      }

    } on FirebaseFunctionsException catch (e) {
      // Cloud Function呼び出し自体のエラー
      print("Cloud Functionの呼び出しでエラー: ${e.code} - ${e.message}");
      rethrow; // UI側にエラーを伝える
    } catch (e) {
      // その他のエラー（ログイン失敗など）
      print("signIn処理全体で予期せぬエラー: $e");
      rethrow; // UI側にエラーを伝える
    }
  }

  Future<void> signUpAndSendVerification(
      String email,
      String password) async {
    try {
      // 1. Firebase Authでユーザーを作成
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = userCredential.user;
      if (user != null) {
        // 2. ユーザー作成後、Cloud Functionを呼び出してメール送信をリクエスト
        HttpsCallable callable = FirebaseFunctions.instanceFor(region: 'us-central1') // あなたのリージョンに合わせる
            .httpsCallable('requestEmailVerication');

        final response = await callable.call(<String, dynamic>{
          'userId': user.uid,
          'email': user.email,
        });

        print("Cloud Function called successfully: ${response.data}");

        // ここでユーザーに「確認メールを送信しました」というメッセージを表示する
      }
    } on FirebaseAuthException catch (e) {
      // Firebase Authのエラー処理
      print('FirebaseAuthException: ${e.message}');
    } on FirebaseFunctionsException catch (e) {
      // Cloud Functionsの呼び出しエラー処理
      print('FirebaseFunctionsException: ${e.code} ${e.message}');
    } catch (e) {
      // その他のエラー処理
      print('An unexpected error occurred: $e');
    }
  }

}