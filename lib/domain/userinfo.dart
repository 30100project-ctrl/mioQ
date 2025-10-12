
import 'package:cloud_firestore/cloud_firestore.dart';

class UserInfos {
  UserInfos(
      this.id,
      this.date,
      this.email,
      this.name,
      this.username,
      this.checkNumber,
      this.checkerNumber,
      this.sub,
      this.url1,
      this.url2,
      this.icon,
      this.massege,
      );

  String? id;
  String? date;
  String? email;
  String? name;
  String? username;
  int? checkNumber;
  int? checkerNumber;
  String? sub;
  String? url1;
  String? url2;
  String? icon;
  String? massege;
}