import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/playlistinfo.dart';
import 'package:qganizer/domain/pre.dart';
import 'package:qganizer/domain/queinfo.dart';
import 'package:qganizer/domain/roominfo.dart';

class MyHomeModel extends ChangeNotifier{
  bool isLoading = false;
  String? name;
  String? username;

  int? checkNumber;
  int? checkerNumber;
  String? sub;
  String? url1;
  String? url2;
  String? icon;
  String? icon2;
  String? roomname;
  String? roomsub;
  String? roompassword;
  String? openmode;
  String? openlimit;
  String? playerPoint;
  String? playerRank;
  String? plan;
  String? prePlan;
  int? queCount;
  int?queLimit;
  int? peopleCount;
  int? peopleLimit;
  int? cap;
  int? startLimitCount;
  int? playListStartLimitCount;
  int limitCount = 4;
  int playListLimitCount = 4;
  int? dataCount;
  int? playListDataCount;
  List<RoomInfo>? roominfo;
  List<prewwww>? Prewwww;
  List<PlayListInfo>? playlistinfo;
  var list = [];
  var playlist = [];
  List<QuesInfo>? queinfo;
  bool reFetchListBool = false;

  bool? private;
  bool? roomListNullCheck;
  bool? playListNullCheck;
  bool? delete;

  var lastDoc;
  var playListLastDoc;
  void startLoading(){
    isLoading = true;
    notifyListeners();
  }

  Future limitSelect() async {
    prePlan = 'リミットプラン';
  }

  Future spreadSelect() async {
    prePlan = 'スプレッドプラン';
  }

  void endingLoading() {
    isLoading = false;
  }
  void fetchUser() async{
    startLoading();
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final DocumentSnapshot<Map<String, dynamic>> snapshots =
    await FirebaseFirestore.instance.collection('users').doc(uid).get();
      final data = snapshots.data();
      this.name = data?['name'];
      this.username = data?['username'];
    int totalCheck = 0;
    int totalChecker = 0;
    final shardSnapshots = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('shards')
        .get();

    for (var doc in shardSnapshots.docs) {
      totalCheck += (doc.data()['checkNumber'] as num? ?? 0).toInt();
      totalChecker += (doc.data()['checkerNumber'] as num? ?? 0).toInt();
    }
    this.checkNumber = totalCheck;
    this.checkerNumber = totalChecker;
    this.sub = data?['sub'];
    this.url1 = data?['url1'];
    this.url2 = data?['url2'];
    this.icon = data?['icon'];
    this.private = data?['private'];
    fetchRoomList();
    fetchPlayLists();
    endingLoading();
    notifyListeners();
  }

  void fetchReUser() async{
    startLoading();
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final DocumentSnapshot<Map<String, dynamic>> snapshots =
    await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final data = snapshots.data();
    this.name = data?['name'];
    this.username = data?['username'];
    int totalCheck = 0;
    int totalChecker = 0;
    final shardSnapshots = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('shards')
        .get();

    for (var doc in shardSnapshots.docs) {
      totalCheck += (doc.data()['checkNumber'] as num? ?? 0).toInt();
      totalChecker += (doc.data()['checkerNumber'] as num? ?? 0).toInt();
    }
    this.checkNumber = totalCheck;
    this.checkerNumber = totalChecker;
    this.sub = data?['sub'];
    this.url1 = data?['url1'];
    this.url2 = data?['url2'];
    this.icon = data?['icon'];
    fetchPlayLists();
    endingLoading();
    notifyListeners();
  }

  Future fetchRoomList() async{
    startLoading();
    if(reFetchListBool == true){
      reFetchListBool = false;
    }else{
      startLimitCount = 4;
    }
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final QuerySnapshot<Map<String, dynamic>> snapshots =
     await FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('hostRoom')
        .orderBy('date', descending: true)
         .where('delete',isEqualTo: false)
         .limit(startLimitCount!).get();
      List<RoomInfo>? roominfo = snapshots.docs.map((DocumentSnapshot document) {
        Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
        final Map<String, dynamic> makeroom =  data['makeroom'];
        final Timestamp date = data['date'];
        list.add({
          'delete': data['delete'],
          'date': date,
          'id': makeroom['id'],
          'roomname': makeroom['roomname'],
          'roomsub': makeroom['roomsub'],
          'roompassword': makeroom['roompassword'],
          'openmode': makeroom['openmode'],
          'openlimit': makeroom['openlimit'],
          'plan':makeroom['plan'],
          'queCount': makeroom['queCount'],
          'peopleCount': makeroom['peopleCount'],
          'cap':makeroom['cap'],
        });
        return RoomInfo(
          data['delete'],
          date,
          makeroom['id'],
          makeroom['roomname'],
          makeroom['roomsub'],
          makeroom['roompassword'],
          makeroom['openmode'],
          makeroom['openlimit'],
          makeroom['plan'],
          makeroom['queCount'],
          makeroom['peopleCount'],
          makeroom['cap'],
        );
      }).toList();
      this.roominfo = roominfo;
    if(snapshots.docs.isNotEmpty){
      lastDoc = snapshots.docs.last;
    }

    await FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('hostRoom')
        .orderBy('date', descending: true)
        .where('delete',isEqualTo: false)
        .count().get().then((value) {
      dataCount = value.count;
    });
    if(list.isEmpty){
      roomListNullCheck = true;
    }
    endingLoading();
    notifyListeners();
  }

  Future fetchReRoomList() async{
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final QuerySnapshot<Map<String, dynamic>> snapshots =
    await FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('hostRoom')
        .orderBy('date', descending: true)
        .where('delete',isEqualTo: false)
        .startAfterDocument(lastDoc).limit(limitCount).get();
    List<RoomInfo>? roominfo = snapshots.docs.map((DocumentSnapshot document) {
      Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
      final Map<String, dynamic> makeroom =  data['makeroom'];
      final Timestamp date = data['date'];
      list.add({
        'delete':data['delete'],
        'date': date,
        'id': makeroom['id'],
        'roomname': makeroom['roomname'],
        'roomsub': makeroom['roomsub'],
        'roompassword': makeroom['roompassword'],
        'openmode': makeroom['openmode'],
        'openlimit': makeroom['openlimit'],
        'plan':makeroom['plan'],
        'queCount': makeroom['queCount'],
        'peopleCount': makeroom['peopleCount'],
        'cap':makeroom['cap'],
      });
      return RoomInfo(
        data['delete'],
        date,
        makeroom['id'],
        makeroom['roomname'],
        makeroom['roomsub'],
        makeroom['roompassword'],
        makeroom['openmode'],
        makeroom['openlimit'],
        makeroom['plan'],
        makeroom['queCount'],
        makeroom['peopleCount'],
        makeroom['cap'],
      );
    }).toList();
    this.roominfo = roominfo;
    if(snapshots.docs.isNotEmpty){
      lastDoc = snapshots.docs.last;
    }
    endingLoading();
    notifyListeners();
  }

  Future fetchPlayLists() async{
    if(reFetchListBool == true){
      reFetchListBool = false;
    }else{
      playListStartLimitCount = 4;
    }
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final QuerySnapshot<Map<String, dynamic>> snapshots =
    await FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('playlist')
        .orderBy('date', descending: true)
        .limit(playListStartLimitCount!).get();

      List<PlayListInfo>? playlistinfo = snapshots.docs.map((DocumentSnapshot document) {
        Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
        final Map<String, dynamic> ids =  data['ids'];
        final Timestamp date = data['date'];
        playlist.add({
          'date': date,
          'myid': ids['myid'],
          'roomid': ids['roomid'],
        });
        return PlayListInfo(
          date, ids['myid'], ids['roomid'],
        );
      }).toList();
      this.playlistinfo = playlistinfo;

    if(snapshots.docs.isNotEmpty){
      playListLastDoc = snapshots.docs.last;
    }

    await FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('playlist')
        .orderBy('date', descending: true)
        .count().get().then((value) {
      playListDataCount = value.count;
    });
    if(playlist.isEmpty){
      playListNullCheck = true;
    }
    notifyListeners();
  }

  Future fetchRePlayLists() async{
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final QuerySnapshot<Map<String, dynamic>> snapshots =
    await FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('playlist')
        .orderBy('date', descending: true)
        .startAfterDocument(playListLastDoc).limit(playListLimitCount).get();

    List<PlayListInfo>? playlistinfo = snapshots.docs.map((DocumentSnapshot document) {
      Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
      final Map<String, dynamic> ids =  data['ids'];
      final Timestamp date = data['date'];
      playlist.add({
        'date': date,
        'myid': ids['myid'],
        'roomid': ids['roomid'],
      });
      return PlayListInfo(
        date, ids['myid'], ids['roomid'],
      );
    }).toList();
    this.playlistinfo = playlistinfo;

    if(snapshots.docs.isNotEmpty){
      playListLastDoc = snapshots.docs.last;
    }
    notifyListeners();
  }

  Future fetchPlayList(myid,roomid) async{
    final snapshots1 =
    await FirebaseFirestore.instance.collection('users').doc(myid).get();
      final data2 = snapshots1.data();
      this.icon2 = data2?['icon'];
      fetchPlayList2(myid, roomid);
    notifyListeners();
  }
  Future fetchPlayList2(myid,roomid) async{

    final snapshots1 =
    await FirebaseFirestore.instance.collection('users').doc(myid).get();
    final data2 = snapshots1.data();
    this.icon2 = data2?['icon'];

    final snapshots2 =
    await FirebaseFirestore.instance.collection('users').doc(myid)
        .collection('hostRoom').doc(roomid).get();
      final data = snapshots2.data();
      if(data != null){
        if(data['delete'] == true){
          final uid = FirebaseAuth.instance.currentUser!.uid;
          await FirebaseFirestore.instance
              .collection('users').doc(uid)
              .collection('playlist').doc(roomid).delete();
        }

        delete = data['delete'];
        roomname = data['makeroom']['roomname'];
        roomsub = data['makeroom']['roomsub'];
        roompassword = data['makeroom']['roompassword'];
        openmode = data['makeroom']['openmode'];
        openlimit = data['makeroom']['openlimit'];
        playerPoint = data['makeroom']['playerPoint'];
        playerRank = data['makeroom']['playerRank'];
        plan = data['makeroom']['plan'];
        queCount = data['makeroom']['queCount'];
        queLimit = data['makeroom']['queLimit'];
        peopleCount = data['makeroom']['peopleCount'];
        peopleLimit = data['makeroom']['peopleLimit'];
        cap = data['cap'];
      }else if(data == null){
        final uid = FirebaseAuth.instance.currentUser!.uid;
        await FirebaseFirestore.instance
            .collection('users').doc(uid)
            .collection('playlist').doc(roomid).delete();
      }
    notifyListeners();
  }
}