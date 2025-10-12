import 'package:flutter/material.dart';
import 'package:qganizer/domain/quecontentinfo.dart';

class QueMakeEditModel extends ChangeNotifier{
  QueMakeEditModel(this.title, this.carful, this.answer){
    titleController.text = title!;
    carfulController.text = carful!;
    answerController.text = answer!;
  }
  final titleController = TextEditingController();
  final carfulController = TextEditingController();
  final answerController = TextEditingController();

  String? title;
  String? carful;
  String? answer;

  List<QueContentInfo>? queconetentinfo ;

  bool isLoading = false;

  void setTitle(String title){
    this.title = title;
    notifyListeners();
  }

  void setCarful(String carful){
    this.carful = carful;
    notifyListeners();
  }

  void setAnswer(String answer){
    this.answer = answer;
    notifyListeners();
  }

}
