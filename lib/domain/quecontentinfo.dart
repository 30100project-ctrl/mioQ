
import 'package:cloud_firestore/cloud_firestore.dart';

class QueContentInfo {
  QueContentInfo(
      this.date,
      this.id,
      this.type,
      this.title,
      this.truePoint,
      this.falsePoint,
      this.contentList,
      this.carful,
      this.answer,
      this.guess,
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
  String? guess;
}