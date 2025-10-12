
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class MyProfileModel extends ChangeNotifier{

  MyProfileModel(
      this.icon,
      this.name,
      this.sub,
      this.url1,
      this.url2,
      this.private,){
    nameController.text = name!;
    subController.text = sub!;
    url1Controller.text = url1!;
    url2Controller.text = url2!;
  }

  final nameController = TextEditingController();
  final subController = TextEditingController();
  final url1Controller = TextEditingController();
  final url2Controller = TextEditingController();

  String? email;

  String? name;
  String? sub;
  String? url1;
  String? url2;
  String? icon;
  bool? private;

  bool isLoading = false;

  File? imageFile;
  final picker = ImagePicker();


  void startLoading(){
    isLoading = true;
    notifyListeners();
  }

  void endingLoading() {
    isLoading = false;
    notifyListeners();
  }

  void setName(String name){
    this.name = name;
    notifyListeners();
  }

  void setEmail(String email){
    this.email = email;
    notifyListeners();
  }

  void setSub(String sub){
    this.sub = sub;
    notifyListeners();
  }

  void setUrl1(String url1){
    this.url1 = url1;
    notifyListeners();
  }

  void setUrl2(String url2){
    this.url2 = url2;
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
    this.sub = data?['sub'];
    this.url1 = data?['url1'];
    this.url2 = data?['url2'];
    this.icon = data?['icon'];
    this.private = data?['private'];
    notifyListeners();
  }

  Future pickImage() async{
    final pickedFile = await picker.pickImage(source:ImageSource.gallery);

    if (pickedFile != null){
      imageFile = File(pickedFile.path);
      notifyListeners();
    }
  }

  Future updateProfile(private) async {
    if(imageFile != null){
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final doc = FirebaseFirestore.instance.collection('users').doc();

      String? icon;

      final task = await FirebaseStorage.instance
          .ref('users/${doc.id}')
          .putFile(imageFile!);
      icon = await task.ref.getDownloadURL();

      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'name': name,
        'sub': sub,
        'url1': url1,
        'url2': url2,
        'icon': icon,
        'private': private,
      });
    }else if(imageFile == null){
      final uid = FirebaseAuth.instance.currentUser!.uid;
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'name': name,
        'sub': sub,
        'url1': url1,
        'url2': url2,
        'icon': icon,
        'private': private,
      });
    }
  }
}