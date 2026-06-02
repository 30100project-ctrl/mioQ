
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

class LoginYetModel extends ChangeNotifier{
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final idController = TextEditingController();
  final passwordController = TextEditingController();
  final rePasswordController = TextEditingController();

  String? name;
  String? email;
  String? username = '';
  String? password;
  String? repassword;
  String? fcmToken;

  // 選択されたタイムゾーンIDを保持する (例: "Asia/Tokyo")
  String? selectedTimezoneId;

  // タイムゾーンIDの一覧を保持する
  List<String> timezoneIds = [];

  // モデル初期化時にタイムゾーン関連のデータを設定
  LoginYetModel() {
    _initTimezones();
  }

  void _initTimezones() async {
    // ここでタイムゾーンの一覧とデフォルト値を設定
    // 詳細はLoginYetPageのStateで実装するため、ここでは空でもOK
  }

  String lastCheckedName = '';
  bool? isUsernameAvailable;

  void _updateLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  void setTimezone(String timezoneId) {
    selectedTimezoneId = timezoneId;
    notifyListeners();
  }

  String? uid;

  bool isLoading = false;
  bool checkUid = false;

  void startLoading(){
    isLoading = true;
    notifyListeners();
  }

  void endingLoading(){
    isLoading = false;
    notifyListeners();
  }

  void setName(String name){
    this.name = name;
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

  void setUsername(String username){
    this.username = username;
    notifyListeners();
  }

  void checkUsername() async{
    final snapshot = await FirebaseFirestore.instance
        .collection('usersList').doc(username).get();
    final data = snapshot.data();
    this.uid = data?['uid'];
    if(this.uid == null){
      checkUid = false;
    }else{
      checkUid = true;
    }
    notifyListeners();
  }

  Future signup() async {
    this.name = usernameController.text;
    this.email = emailController.text;
    this.username = idController.text;
    this.password = passwordController.text;
    this.repassword = rePasswordController.text;
    // fcmToken は fetchToken で既に入っている状態を維持
  }

  Future<void> fetchToken() async {
    try {
      // 起動時にFCMトークンを取得
      fcmToken = await FirebaseMessaging.instance.getToken();
      debugPrint("Device Token Acquired: $fcmToken");
    } catch (e) {
      debugPrint("FCM Token Error: $e");
    }
  }

  Future<String?> checkUsernameDuplicate() async {
    final name = idController.text.trim();
    if (name.isEmpty || name.length < 6) return '6文字以上で入力してください';

    _updateLoading(true);
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('usersList')
          .doc(name)
          .get()
          .timeout(const Duration(seconds: 10));

      // 1. まず「最後にチェックした名前」を保存（これでPage側の表示条件がONになる）
      lastCheckedName = name;
      // 2. 重複結果を保存
      isUsernameAvailable = !snapshot.exists;
      checkUid = snapshot.exists;

      notifyListeners();
      return null;
    } catch (e) {
      return '通信エラーが発生しました。';
    } finally {
      _updateLoading(false);
    }
  }

  void onUsernameChanged(String text) {
    // ユーザーが文字を入力した瞬間、前回のチェック結果を「無効」にする
    // これにより、もう一度チェックボタンを押す必要が出て、連打も防止される
    if (lastCheckedName != text) {
      lastCheckedName = '';
      isUsernameAvailable = null;
      checkUid = false; // 前回の結果をクリア
      notifyListeners();
    }
  }

  // バリデーション：パスワード一致チェック
  bool isPasswordMatched() => passwordController.text == rePasswordController.text;
}