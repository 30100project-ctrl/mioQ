import 'package:cloud_firestore/cloud_firestore.dart';

class RankInfo {
  RankInfo(
      this.id,
      this.openlimit,
      this.openmode,
      this.plan,
      this.rankPassword,
      this.rankname,
      this.now,
      );

  String? id;
  String? openlimit;
  String? openmode;
  String? plan;
  String? rankPassword;
  String? rankname;
  Timestamp? now;
}