
import 'package:flutter/material.dart';

class RoomMakeSaveModel extends ChangeNotifier{
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final idController = TextEditingController();
  final passwordController = TextEditingController();
  final rePasswordController = TextEditingController();

  String? name;
  String? email;
  String? username;
  String? password;
  String? repassword;

  bool isLoading = false;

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

  Future signup() async {
    this.name = usernameController.text;
    this.email = emailController.text;
    this.username = idController.text;
    this.password = passwordController.text;
    this.repassword = rePasswordController.text;
  }
}