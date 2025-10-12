import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class LoginSendResetmailModel extends ChangeNotifier{
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  String? email;
  String? password;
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

  Future sendResetMail() async {
    this.email = emailController.text;
    if(email != null){
      FirebaseAuth.instance.
      sendPasswordResetEmail(email: email!);
    }
  }
}