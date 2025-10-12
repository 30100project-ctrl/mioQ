
import 'package:flutter/material.dart';

class QueMakeRuleModel extends ChangeNotifier{
  QueMakeRuleModel(){
  }

  String? quepassword;
  String openmode = '公開';
  bool pointCheck = false;
  bool playerPointCheck = false;
  bool playerNowCheck = false;

  int? queCount;
  int? peopleCount;
  int? cap;

  bool isLoading = false;

  void startLoading(){
    isLoading = true;
    notifyListeners();
  }

  void endingLoading(){
    isLoading = false;
    notifyListeners();
  }

  void setQuepassword(String quepassword){
    this.quepassword = quepassword;
    notifyListeners();
  }
}