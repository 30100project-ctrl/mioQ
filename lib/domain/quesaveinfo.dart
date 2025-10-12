import 'package:cloud_firestore/cloud_firestore.dart';

class QueSaveInfo {
  QueSaveInfo(
      this.icon,
      this.date,
      this.startTime,
      this.endTime,
      this.title,
      this.sub,
      this.type,
      this.id,
      this.openmode,
      this.plan,
      this.queCount,
      this.peopleCount,
      this.cap,
      this.fin,
      this.finhand,
      this.timeset,
      this.cancel,
      this.startTimeFree,
      this.endTimeFree,
      );
  String? icon;
  Timestamp? date;
  Timestamp? startTime;
  Timestamp endTime;
  String? title;
  String? sub;
  String? type;
  String? id;
  String? openmode;
  String? plan;
  int? queCount;
  int? peopleCount;
  int? cap;
  bool? fin;
  bool? finhand;
  Timestamp? timeset;
  bool? cancel;
  bool? startTimeFree;
  bool? endTimeFree;
}