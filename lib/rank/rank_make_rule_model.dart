
import 'package:flutter/material.dart';

class RankMakeRuleModel extends ChangeNotifier{
  final ranknameController = TextEditingController();
  final rankpasswordController = TextEditingController();

  String? rankname;
  String? rankpassword = '';

  String? openmode = '公開';
  String openlimit = '';
  String playerPoint = '随時更新';
  String playerRank = '随時更新';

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

  void setName(String rankname){
    this.rankname = rankname;
    notifyListeners();
  }


  void setRoompassword(String rankpassword){
    this.rankpassword = rankpassword;
    notifyListeners();
  }

  Future roomInfoPreSet() async {
    this.rankname = ranknameController.text;
    if(openlimit != null && rankpassword != null){
      this.rankpassword = rankpasswordController.text;
    }
  }


}