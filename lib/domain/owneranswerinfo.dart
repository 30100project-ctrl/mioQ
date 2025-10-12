import 'package:cloud_firestore/cloud_firestore.dart';

class OwnerAnswerInfo {
  OwnerAnswerInfo(
      this.type,
      this.date,
      this.answer,
      this.guess,
      this.contentid,
      this.guessid,
      this.title,
      );
  String? type;
  Timestamp? date;
  String? answer;
  String? guess;
  String? contentid;
  String? guessid;
  String? title;
}