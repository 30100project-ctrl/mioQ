
import 'package:cloud_firestore/cloud_firestore.dart';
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

  // 選択されたタイムゾーンを更新するメソッド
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
  }

}