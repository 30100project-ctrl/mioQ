
import 'package:flutter/material.dart';

class RoomMakeRuleModel extends ChangeNotifier{
  final roomnameController = TextEditingController();
  final roomsubController = TextEditingController();
  final roompasswordController = TextEditingController();

  String? roomname;
  String? roomsub;
  String? roompassword = '';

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

  void setName(String roomname){
    this.roomname = roomname;
    notifyListeners();
  }

  void setSub(String roomsub){
    this.roomsub = roomsub;
    notifyListeners();
  }

  void setRoompassword(String roompassword){
    this.roompassword = roompassword;
    notifyListeners();
  }

  Future roomInfoPreSet() async {
    this.roomname = roomnameController.text;
    this.roomsub = roomsubController.text;
    if(openlimit != null && roompassword != null){
      this.roompassword = roompasswordController.text;
    }
  }


}