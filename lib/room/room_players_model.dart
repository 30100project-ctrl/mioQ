import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/allowlist.dart';
import 'package:qganizer/domain/queinfo.dart';
import 'package:qganizer/domain/rankinfo.dart';

class RoomPlayersModel extends ChangeNotifier {
  RoomPlayersModel({
    required this.homeid,
    required this.roomid,
  });
  final String? homeid;
  final String? roomid;

  // --- 修正ポイント：破棄フラグ ---
  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true; // 破棄されたことを記録
    super.dispose();
  }

  // --- 修正ポイント：安全な通知メソッドのオーバーライド ---
  @override
  void notifyListeners() {
    if (!_isDisposed) {
      super.notifyListeners();
    }
  }

  List? makeroom;
  String? roomname;
  String? roomsub;
  String? roompassword;
  String? fullCheckId;
  Timestamp? now;
  String? openmode;
  String? openlimit;
  String? playerPoint;
  String? playerRank;
  String? newOrNow;
  String? plan;
  int? queCount;
  int? queLimit;
  int? peopleCount;
  int? peopleLimit;
  int? cap;
  int? startLimitCount;
  int limitCount = 4;
  int? dataCount;

  bool? requestBool;
  bool reFetchListBool = false;
  bool? myNowBool;
  bool? queListNullCheck;
  bool? delete;

  List<QuesInfo>? quesinfo;
  List<RankInfo>? rankinfo;
  List list = [];
  List rankInfoList = [];
  List allowList = [];

  var lastDoc;
  String? lastId;
  DateTime nowtime = DateTime.now(); //引数に現在日時

  bool isLoading = true;

  void startLoading() {
    isLoading = true;
  }

  void endingLoading() {
    isLoading = false;
  }

  Future<void> initializeData() async {
    isLoading = true;
    notifyListeners();
    try {
      print('1. getNowTime start');
      await getNowTime();
      if (_isDisposed) return;
      // 各awaitの後に破棄チェックを入れる
      print('2. fetchUser start');
      await fetchUser();
      if (_isDisposed) return;

      print('3. fetchQueList start');
      await fetchQueList();
    } catch (e) {
      print('Error initializing data: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void NowCheck(openlimit, queid) async {
    startLoading();
    if (openlimit != '') {
      await allowQueRequestFetch(homeid, roomid, queid);
      if (_isDisposed) return;
    }
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snapshots = FirebaseFirestore.instance
        .collection('users')
        .doc(homeid)
        .collection('hostRoom')
        .doc(roomid)
        .collection('que')
        .doc(queid)
        .collection('answeredUsers')
        .doc(uid)
        .snapshots();

    snapshots.listen((snapshot) {
      if (_isDisposed) return; // 破棄されていたら何もしない
      final data = snapshot.data();
      if (data == null) {
        myNowBool = false;
      } else {
        myNowBool = true;
      }
      notifyListeners();
    });
  }

  Future fetchUser() async {
    startLoading();

    final snapshots = FirebaseFirestore.instance
        .collection('users')
        .doc(homeid)
        .collection('hostRoom')
        .doc(roomid)
        .snapshots();

    snapshots.listen((snapshot) {
      if (_isDisposed) return;
      final data = snapshot.data();
      delete = data?['delete'];
      roomname = data?['makeroom']['roomname'];
      roomsub = data?['makeroom']['roomsub'];
      roompassword = data?['makeroom']['roompassword'];
      openmode = data?['makeroom']['openmode'];
      openlimit = data?['makeroom']['openlimit'];
      playerPoint = data?['makeroom']['playerPoint'];
      playerRank = data?['makeroom']['playerRank'];
      plan = data?['makeroom']['plan'];
      queCount = data?['makeroom']['queCount'];
      queLimit = data?['makeroom']['queLimit'];
      peopleCount = data?['makeroom']['peopleCount'];
      peopleLimit = data?['makeroom']['peopleLimit'];
      cap = data?['cap'];
      notifyListeners();
    });

    final rankSnapshots = await FirebaseFirestore.instance
        .collection('users')
        .doc(homeid)
        .collection('hostRoom')
        .doc(roomid)
        .collection('rank')
        .orderBy('now', descending: true)
        .limit(1)
        .get();

    if (_isDisposed) return;

    List<RankInfo>? rankinfo = rankSnapshots.docs.map((DocumentSnapshot document) {
      Map<String, dynamic> data = document.data() as Map<String, dynamic>;
      final Map<String, dynamic> makerank = data['makerank'];
      rankInfoList.add({
        'id': makerank['id'],
        'openmode': makerank['openmode'],
        'openlimit': makerank['openlimit'],
        'plan': makerank['plan'],
        'rankPassword': makerank['rankPaasword'],
        'rankname': makerank['rankname'],
        'now': makerank['now'],
      });
      return RankInfo(
        makerank['id'],
        makerank['openmode'],
        makerank['openlimit'],
        makerank['plan'],
        makerank['rankPaasword'],
        makerank['rankname'],
        makerank['now'],
      );
    }).toList();
    this.rankinfo = rankinfo;
    endingLoading();
    notifyListeners();
  }

  Future getNowTime() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = FirebaseFirestore.instance.collection('users').doc(homeid);
    await doc.set({
      'now': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    if (_isDisposed) return;

    final DocumentSnapshot<Map<String, dynamic>> snapshotNowTimes =
    await FirebaseFirestore.instance.collection('users').doc(homeid).get();

    if (_isDisposed) return;
    final data = snapshotNowTimes.data();
    this.now = data?['now'];
    notifyListeners();
  }

  Future<String> determineNewOrNowStatus(String queId, String? openLimit) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return 'new';

    try {
      final docSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(homeid)
          .collection('hostRoom')
          .doc(roomid)
          .collection('que')
          .doc(queId)
          .collection('answeredUsers')
          .doc(uid)
          .get();

      if (docSnapshot.exists) {
        return 'now';
      } else {
        return 'new';
      }
    } catch (e) {
      print('Error in determineNewOrNowStatus for queId $queId: $e');
      return 'new';
    }
  }

  // ★ 修正：分散カウンターから合計人数を算出する内部メソッド
  Future<int> _getShardCount(String queId) async {
    int total = 0;
    final shardSnapshots = await FirebaseFirestore.instance
        .collection('users').doc(homeid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queId)
        .collection('shards').get();
    for (var doc in shardSnapshots.docs) {
      total += (doc.data()['peopleCount'] as num? ?? 0).toInt();
    }
    return total;
  }

  Future<void> fetchQueList() async {
    if (reFetchListBool == true) {
      reFetchListBool = false;
    } else {
      list.clear();
      quesinfo?.clear();
      startLimitCount = 4;
      lastDoc = null;
    }

    final QuerySnapshot<Map<String, dynamic>> snapshot2 = await FirebaseFirestore.instance
        .collection('users')
        .doc(homeid)
        .collection('hostRoom')
        .doc(roomid)
        .collection('que')
        .orderBy('date', descending: true)
        .where('delete', isEqualTo: false)
        .limit(startLimitCount!)
        .get();

    if (_isDisposed) return;

    final List<Future<Map<String, dynamic>>> futureListItems = snapshot2.docs.map((DocumentSnapshot document) async {
      Map<String, dynamic> data = document.data() as Map<String, dynamic>;
      final Map<String, dynamic> makeque = data['makeque'];
      final Timestamp date = data['date'];
      final String id = data['id'];
      final String? openLimit = makeque['openlimit'];

      // ★ 修正：分散カウンターから最新の参加人数を取得
      final int latestPeopleCount = await _getShardCount(id);
      final String newOrNowStatus = await determineNewOrNowStatus(id, openLimit);

      return {
        'icon': makeque['icon'],
        'date': date,
        'startTime': makeque['starttime'],
        'endTime': makeque['endtime'],
        'title': makeque['title'],
        'sub': makeque['sub'],
        'id': id,
        'quepassword': makeque['quepassword'],
        'openmode': makeque['openmode'],
        'openlimit': openLimit,
        'plan': '',
        'queCount': makeque['queCount'],
        'peopleCount': latestPeopleCount, // ★ 修正
        'peopleLimit': makeque['peopleLimit'], // ★ 修正：個別QueのLimitを表示
        'cap': makeque['cap'],
        'fin': data['fin'],
        'finhand': makeque['finhand'],
        'timeset': data['timeset'],
        'cancel': data['cancel'],
        'delete': data['delete'],
        'newOrNow': newOrNowStatus,
      };
    }).toList();

    final List<Map<String, dynamic>> resolvedListItems = await Future.wait(futureListItems);

    if (_isDisposed) return;

    list.addAll(resolvedListItems);
    this.quesinfo = resolvedListItems.map((itemData) {
      return QuesInfo(
        itemData['icon'],
        itemData['date'],
        itemData['startTime'],
        itemData['endTime'],
        itemData['title'],
        itemData['sub'],
        itemData['id'],
        itemData['openmode'],
        itemData['plan'],
        itemData['queCount'],
        itemData['peopleCount'],
        itemData['cap'],
        itemData['fin'],
        itemData['finhand'],
        itemData['timeset'],
        itemData['cancel'] != null ? true : false,
        itemData['delete'],
        itemData['newOrNow'],
      );
    }).toList();

    if (snapshot2.docs.isNotEmpty) {
      lastDoc = snapshot2.docs.last;
    }

    await FirebaseFirestore.instance
        .collection('users')
        .doc(homeid)
        .collection('hostRoom')
        .doc(roomid)
        .collection('que')
        .orderBy('date', descending: true)
        .where('delete', isEqualTo: false)
        .count()
        .get()
        .then((value) {
      if (!_isDisposed) dataCount = value.count;
    });

    if (list.isEmpty) {
      queListNullCheck = true;
    }
    notifyListeners();
  }

  Future addAllowQueinfo(myid, roomid, queid) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = FirebaseFirestore.instance
        .collection('users')
        .doc(myid)
        .collection('hostRoom')
        .doc(roomid)
        .collection('que')
        .doc(queid)
        .collection('allowMember')
        .doc(uid);
    await doc.set({
      'allowinfo': {
        'id': uid,
        'bool': true,
      }
    });
  }

  Future<void> addAllowQueRequestUser(myid, roomid, queid) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final QuerySnapshot<Map<String, dynamic>> snapshot2 = await FirebaseFirestore.instance
        .collection('users')
        .doc(myid)
        .collection('hostRoom')
        .doc(roomid)
        .collection('que')
        .doc(queid)
        .collection('allowMember')
        .where('full', isEqualTo: false)
        .get();

    if (_isDisposed) return;

    List<AllowList>? allowlist = snapshot2.docs.map((DocumentSnapshot document) {
      fullCheckId = document.id;
      allowList.add({
        'id': fullCheckId,
      });
      return AllowList(fullCheckId);
    }).toList();
    this.allowList = allowlist;

    final doc = FirebaseFirestore.instance
        .collection('users')
        .doc(myid)
        .collection('hostRoom')
        .doc(roomid)
        .collection('que')
        .doc(queid)
        .collection('allowMember')
        .doc(fullCheckId);
    await doc.set({
      'id': [uid, false]
    });
  }

  Future allowQueRequestFetch(myid, roomid, queid) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snapshots = FirebaseFirestore.instance
        .collection('users')
        .doc(myid)
        .collection('hostRoom')
        .doc(roomid)
        .collection('que')
        .doc(queid)
        .collection('allowMember')
        .doc(uid)
        .snapshots();

    snapshots.listen((snapshot) {
      if (_isDisposed) return;
      final data = snapshot.data();
      if (data == null) {
        requestBool = null;
      } else {
        requestBool = data['allowinfo']['bool'];
      }
      notifyListeners();
    });
  }

  Future fetchReQueList() async {
    final QuerySnapshot<Map<String, dynamic>> snapshot2 = await FirebaseFirestore.instance
        .collection('users')
        .doc(homeid)
        .collection('hostRoom')
        .doc(roomid)
        .collection('que')
        .orderBy('date', descending: true)
        .where('delete', isEqualTo: false)
        .startAfterDocument(lastDoc)
        .limit(limitCount)
        .get();

    if (_isDisposed) return;

    final List<Future<Map<String, dynamic>>> futureListItems = snapshot2.docs.map((DocumentSnapshot document) async {
      Map<String, dynamic> data = document.data() as Map<String, dynamic>;
      final Map<String, dynamic> makeque = data['makeque'];
      final Timestamp date = data['date'];
      final String id = data['id'];
      final String? openLimit = makeque['openlimit'];

      // ★ 修正：分散カウンターから最新の参加人数を取得
      final int latestPeopleCount = await _getShardCount(id);
      final String newOrNowStatus = await determineNewOrNowStatus(id, openLimit);

      return {
        'icon': makeque['icon'],
        'date': date,
        'startTime': makeque['starttime'],
        'endTime': makeque['endtime'],
        'title': makeque['title'],
        'sub': makeque['sub'],
        'id': id,
        'quepassword': makeque['quepassword'],
        'openmode': makeque['openmode'],
        'openlimit': openLimit,
        'plan': '',
        'queCount': makeque['queCount'],
        'peopleCount': latestPeopleCount, // ★ 修正
        'peopleLimit': makeque['peopleLimit'], // ★ 修正
        'cap': makeque['cap'],
        'fin': data['fin'],
        'finhand': makeque['finhand'],
        'timeset': data['timeset'],
        'cancel': data['cancel'],
        'delete': data['delete'],
        'newOrNow': newOrNowStatus,
      };
    }).toList();

    final List<Map<String, dynamic>> resolvedListItems = await Future.wait(futureListItems);

    if (_isDisposed) return;

    list.addAll(resolvedListItems);

    this.quesinfo = resolvedListItems.map((itemData) {
      return QuesInfo(
        itemData['icon'],
        itemData['date'],
        itemData['startTime'],
        itemData['endTime'],
        itemData['title'],
        itemData['sub'],
        itemData['id'],
        itemData['openmode'],
        itemData['plan'],
        itemData['queCount'],
        itemData['peopleCount'],
        itemData['cap'],
        itemData['fin'],
        itemData['finhand'],
        itemData['timeset'],
        itemData['cancel'] != null ? true : false,
        itemData['delete'],
        itemData['newOrNow'],
      );
    }).toList();
    if (snapshot2.docs.isNotEmpty) {
      lastDoc = snapshot2.docs.last;
    }
    notifyListeners();
  }

  void NewOrNowCheck(openlimit, queid) async {
    startLoading();
    if (openlimit != '') {
      await allowQueRequestFetch(homeid, roomid, queid);
      if (_isDisposed) return;
    }
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snapshots = FirebaseFirestore.instance
        .collection('users')
        .doc(homeid)
        .collection('hostRoom')
        .doc(roomid)
        .collection('que')
        .doc(queid)
        .collection('answeredUsers')
        .doc(uid)
        .snapshots();

    snapshots.listen((snapshot) {
      if (_isDisposed) return;
      final data = snapshot.data();
      if (data == null) {
        newOrNow = 'new';
      } else {
        newOrNow = 'now';
      }
      notifyListeners();
    });
  }
}