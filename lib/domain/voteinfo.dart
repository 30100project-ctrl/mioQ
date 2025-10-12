import 'package:cloud_firestore/cloud_firestore.dart';

class VoteInfo {
  VoteInfo(
      this.date,
      this.id,
      this.type,
      this.title,
      this.truePoint,
      this.falsePoint,
      this.contentList,
      this.carful,
      this.answer,
      this.voteCount,
      );

  Timestamp? date;
  String? id;
  String? type;
  String? title;
  int? truePoint;
  int? falsePoint;
  var contentList;
  String? carful;
  String? answer;
  var voteCount;
}