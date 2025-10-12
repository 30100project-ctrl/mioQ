
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SettingModel extends ChangeNotifier{
  bool isLoading = false;
  String? email;
  String? name;
  String? username;
  String? discription;

  void startLoading(){
    isLoading = true;
    notifyListeners();
  }

  void endingLoading() {
    isLoading = false;
    notifyListeners();
  }
  void fetchUser() async{
    final user = FirebaseAuth.instance.currentUser;
    this.email = user?.email;

    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snapshot =
    await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final data = snapshot.data();
    this.name = data?['name'];
    this.username = data?['username'];
    this.discription = data?['discription'];
    notifyListeners();
  }

  Future logout() async{
    await FirebaseAuth.instance.signOut();
    notifyListeners();
  }
}