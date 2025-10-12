import 'package:cloud_firestore/cloud_firestore.dart';

class WordGuessInfo {
  WordGuessInfo(
      this.guessId,
      this.guessData,
      this.guessCount,
      );

  String? guessId;
  String? guessData;
  int? guessCount;
}