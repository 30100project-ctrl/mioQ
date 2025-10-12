import 'package:cloud_firestore/cloud_firestore.dart';

class QuessInfo {
  QuessInfo(
      this.icon,
      this.date,
      this.startTime,
      this.endTime,
      this.title,
      this.sub,
      this.type,
      this.id,
      this.quepassword,
      this.openmode,
      this.openlimit,
      this.playerPoint,
      this.playerRank,
      this.playernowcheck,
      this.playerpointcheck,
      this.plan,
      this.queCount,
      this.peopleCount,
      this.cap,
      this.fin,
      this.finhand,
      this.timeset,
      );
  String? icon;
  Timestamp? date;
  DateTime? startTime;
  DateTime endTime;
  String? title;
  String? sub;
  String? type;
  String? id;
  String? quepassword;
  String? openmode;
  String? openlimit;
  String? playerPoint;
  String? playerRank;
  String? playernowcheck;
  String? playerpointcheck;
  String? plan;
  int? queCount;
  int? peopleCount;
  int? cap;
  bool? fin;
  bool? finhand;
  Timestamp? timeset;
}