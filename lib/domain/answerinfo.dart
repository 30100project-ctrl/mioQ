import 'package:cloud_firestore/cloud_firestore.dart';

class AnswerInfo {
  AnswerInfo(
      this.date,
      this.guess,
      this.contentid,
      this.title,
      );
  Timestamp? date;
  String? guess;
  String? contentid;
  String? title;
}