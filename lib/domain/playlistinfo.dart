import 'package:cloud_firestore/cloud_firestore.dart';

class PlayListInfo {
  PlayListInfo(
      this.date,
      this.myid,
      this.roomid
      );
  Timestamp? date;
  String? myid;
  String? roomid;
}