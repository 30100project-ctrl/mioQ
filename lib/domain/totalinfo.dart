import 'package:cloud_firestore/cloud_firestore.dart';

class TotalInfo {
  TotalInfo(
      this.date,
      this.id,
      this.total,
      );

  Timestamp? date;
  String? id;
  int? total;
}