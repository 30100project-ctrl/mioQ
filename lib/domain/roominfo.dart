import 'package:cloud_firestore/cloud_firestore.dart';

class RoomInfo {
  RoomInfo(
      this.delete,
      this.date,
      this.type,
      this.id,
      this.roomname,
      this.roomsub,
      this.roompassword,
      this.openmode,
      this.openlimit,
      this.plan,
      this.queCount,
      this.peopleCount,
      this.cap,
  );
  bool? delete;
  Timestamp? date;
  String? type;
  String? id;
  String? roomname;
  String? roomsub;
  String? roompassword;

  String? openmode;
  String? openlimit;

  String? plan;
  int? queCount;
  int? peopleCount;
  int? cap;
}