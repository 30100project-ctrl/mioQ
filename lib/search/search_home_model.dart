
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/domain/followerinfo.dart';
import 'package:qganizer/domain/pre.dart';

import '../domain/queinfo.dart';

class SearchHomeModel extends ChangeNotifier{
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final idController = TextEditingController();
  final passwordController = TextEditingController();
  final rePasswordController = TextEditingController();

  String? name;
  String? inname;
  String? inusername;
  String? myname;
  String? myusername;
  String? email;
  String? username = '';
  String? usernames;
  String? password;
  String? repassword;

  List? makeroom;

  int? myCheckNumber;
  int? myCheckerNumber;
  int? checkNumber;
  int? checkerNumber;
  int? followDataCount;
  int? followNumber;
  int? followerDataCount;
  int? followerNumber;
  String? sub;
  String? url1;
  String? url2;
  String? icon;
  String? inicon;

  int? startLimitCount;
  int limitCount = 4;
  int? dataCount;

  bool? requestUserBool;
  bool? requestRoomBool;
  bool reFetchListBool = false;
  bool? queListNullCheck;

  bool? checkbool;
  String? checkname;
  bool? private;
  bool lock = false;

  var list = [];
  var idList = [];

  String? uid;
  List<prewwww>?Prewwww;
  List<Follower>? follower;
  List<QuesInfo>? queinfo;

  var lastDoc;

  bool isLoading = false;
  bool checkUid = false;

  void startLoading(){
    isLoading = true;
  }

  void endingLoading(){
    isLoading = false;
  }

  void setName(String name){
    this.name = name;
    notifyListeners();
  }

  void setEmail(String email){
    this.email = email;
    notifyListeners();
  }
  void setPassword(String password){
    this.password = password;
    notifyListeners();
  }


  Future<String> determineNewOrNowStatus(homeid,roomid,queId,openLimit) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return 'new'; // ユーザーがいない場合はデフォルトで 'new' (またはエラー処理)
    }

    // openLimit に対する処理 (allowQueRequestFetch) はオプション。
    // new/now の判定に直接必要なければ、ここでは一旦除外してシンプルに。
    // if (openLimit != null && openLimit.isNotEmpty) {
    //   await allowQueRequestFetch(homeid, roomid, queId); // この関数の役割と戻り値も要確認
    // }

    try {
      final docSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(homeid) // homeid はモデルのプロパティとしてアクセス
          .collection('hostRoom')
          .doc(roomid) // roomid はモデルのプロパティとしてアクセス
          .collection('que')
          .doc(queId)
          .collection('answeredUsers')
          .doc(uid)
          .get();

      if (docSnapshot.exists) {
        return 'now'; // answeredUsers にドキュメントが存在すれば 'now'
      } else {
        return 'new'; // 存在しなければ 'new'
      }
    } catch (e) {
      print('Error in determineNewOrNowStatus for queId $queId: $e');
      return 'new'; // エラー時はデフォルトで 'new' (または適切なエラーハンドリング)
    }
  }
  void setUsername(String username){
    this.username = username;
    notifyListeners();
  }
  Future fetchQueList(homeid,roomid) async{
    // isLoading = true; // initializeData で管理
    // notifyListeners(); // initializeData で管理

    if (reFetchListBool == true) {
      reFetchListBool = false;
      // startLimitCount は既に設定されているはず
    } else {
      list.clear(); // 新規取得時はリストをクリア
      queinfo?.clear(); // quesinfo もクリア
      startLimitCount = 4; // 初回読み込みのアイテム数
      lastDoc = null; // lastDoc もリセット
    }

    final QuerySnapshot<Map<String, dynamic>> snapshot2 =
    await FirebaseFirestore.instance
        .collection('users').doc(homeid)
        .collection('hostRoom').doc(roomid)
        .collection('que')
        .orderBy('date', descending: true)
        .where('delete', isEqualTo: false)
        .limit(startLimitCount!)
        .get();

    // map のコールバックを async にして Future<QuesInfo> を返すようにする
    // その後、Future.wait で全ての Future が完了するのを待つ
    final List<Future<Map<String, dynamic>>> futureListItems = snapshot2.docs.map((DocumentSnapshot document) async {
      Map<String, dynamic> data = document.data() as Map<String, dynamic>;
      final Map<String, dynamic> makeque = data['makeque'];
      final Timestamp date = data['date'];
      final String id = data['id'];
      final String? openLimit = makeque['openlimit']; // openlimit を取得

      // 各アイテムの new/now ステータスを決定
      final String newOrNowStatus = await determineNewOrNowStatus(homeid,roomid,id, openLimit);

      return { // Map形式で返す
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
        'peopleCount': makeque['peopleCount'],
        'cap': makeque['cap'],
        'fin': data['fin'],
        'finhand': makeque['finhand'],
        'timeset': data['timeset'],
        'cancel': data['cancel'],
        'delete': data['delete'],
        'newOrNow': newOrNowStatus, // ★ newOrNow の結果を追加
      };
    }).toList();

    // 全ての new/now ステータス取得処理が終わるのを待つ
    final List<Map<String, dynamic>> resolvedListItems = await Future.wait(futureListItems);
    list.addAll(resolvedListItems); // 結果をリストに追加

    // QuesInfo にも同様に newOrNow を含める場合
    this.queinfo = resolvedListItems.map((itemData) {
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
        itemData['newOrNow'], // ★ QuesInfo のコンストラクタにも追加 (QuesInfoクラスの定義も変更が必要)
      );
    }).toList();

    // notifyListeners(); // initializeData または呼び出し元でまとめて通知

    if (snapshot2.docs.isNotEmpty) {
      lastDoc = snapshot2.docs.last;
    }

    // 全体のカウント取得 (これは変更なし)
    await FirebaseFirestore.instance
        .collection('users').doc(homeid)
        .collection('hostRoom').doc(roomid)
        .collection('que')
        .orderBy('date', descending: true)
        .where('delete', isEqualTo: false)
        .count().get().then((value) {
      dataCount = value.count;
      // notifyListeners(); // initializeData または呼び出し元でまとめて通知
    });

    if (list.isEmpty) {
      queListNullCheck = true;
    }
    // endingLoading(); // initializeData で管理
    // notifyListeners(); // initializeData で管理
  }

  void preFetchUser() async{
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final QuerySnapshot snapshot =
    await FirebaseFirestore.instance
        .collection('users').doc(uid).collection('check').get();

    final List<prewwww> Prewwww = snapshot.docs.map((DocumentSnapshot document) {
      Map<String, dynamic> data = document.data() as Map<String, dynamic>;
      final List ids = data['id'];
      for (var id in ids){
        idList.add(id);
      }
      return prewwww(ids);
    }).toList();
    this.Prewwww = Prewwww;
    endingLoading();
    notifyListeners();
  }

  void fetchUser(id) async{
    startLoading();
    final DocumentSnapshot<Map<String, dynamic>> snapshots =
    await FirebaseFirestore.instance.collection('users').doc(id).get();
      final data = snapshots.data();
      this.uid = data?['uid'];
      this.name = data?['name'];
      this.usernames = data?['username'];
      this.checkNumber = data?['checkNumber'];
      this.checkerNumber = data?['checkerNumber'];
      this.sub = data?['sub'];
      this.url1 = data?['url1'];
      this.url2 = data?['url2'];
      this.icon = data?['icon'];
      this.private = data?['private'];

    if(private == true){
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final snapshots =
      await FirebaseFirestore.instance
          .collection('users').doc(id)
          .collection('allowMember').doc(uid).snapshots();
      snapshots.listen((snapshot) {
        final data = snapshot.data();
        if(data == null){
          requestUserBool = null;
        }else{
          requestUserBool = data['allowinfo']['bool'];
        }
      });
      notifyListeners();
    }
      checkuser(id,this.private);
    endingLoading();
      notifyListeners();
  }

  void checkuser(id,private) async{
    startLoading();
    final DocumentSnapshot<Map<String, dynamic>> mySnapshots =
    await FirebaseFirestore.instance.collection('users').doc(id).get();
    final mydata = mySnapshots.data();
    this.myCheckNumber = mydata?['checkNumber'] == null ? 0 : mydata?['checkNumber'];
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final QuerySnapshot<Map<String, dynamic>> snapshots =
    await FirebaseFirestore.instance.collection('users').doc(uid).
    collection('check').where('id',arrayContains: id).get();
    List<prewwww>? Prewwww = snapshots.docs.map((DocumentSnapshot document) {
      Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
      final List id = data['id'];
      final number = data['number'];
      followDataCount = id.length;
      followNumber = number;
      list.add({
        id
      });
      return prewwww(
          id
      );
    }).toList();
    this.Prewwww = Prewwww;
    notifyListeners();
      if(idList.contains(id)){
        this.checkbool = true;
      }else{
        this.checkbool = false;
      }

    if(private == true){
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final snapshots =
      await FirebaseFirestore.instance
          .collection('users').doc(id)
          .collection('allowMember').doc(uid).snapshots();
      snapshots.listen((snapshot) {
        final data = snapshot.data();
        if(data == null){
          requestUserBool = null;
        }else{
          requestUserBool = data['allowinfo']['bool'];
        }
      });
      notifyListeners();
    }
      endingLoading();
    notifyListeners();
  }

  Future<void> addcheckuser({id}) async{
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final followSnapshot =
    await FirebaseFirestore.instance.collection('users').doc(uid).
    collection('check').where('full', isEqualTo: false).get();
    List<prewwww>? Prewwww = followSnapshot.docs.map((DocumentSnapshot document) {
      Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
      final List id = data['id'];
      final number = data['number'];
      followDataCount = id.length;
      followNumber = number;
      list.add({
        id
      });
      return prewwww(
          id
      );
    }).toList();
    this.Prewwww = Prewwww;
    if (followDataCount! + 1 <= 5000){
      final doc = FirebaseFirestore.instance
          .collection('users').doc(uid)
          .collection('check').doc('follow-stock$followNumber-$uid');

      await doc.update({
        'id': FieldValue.arrayUnion([id]),
      }
      );
    }



    final mysnapshot =
    await FirebaseFirestore.instance
        .collection('users').doc(uid).get();
    final mydata = mysnapshot.data();
    this.myname = mydata?['name'];
    this.myusername = mydata?['username'];

    final followerSnapshot =
    await FirebaseFirestore.instance.collection('users').doc(id).
    collection('checker').where('full', isEqualTo: false).get();
    List<Follower>? follower = followerSnapshot.docs.map((DocumentSnapshot document) {
      Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
      final List id = data['id'];
      final number = data['number'];
      followerDataCount = id.length;
      followerNumber = number;
      list.add({
        id
      });
      return Follower(
          id
      );
    }).toList();
    this.follower = follower;

    if (followerDataCount! + 1 <= 1000){
      final doc = FirebaseFirestore.instance
          .collection('users').doc(id)
          .collection('checker').doc('follower-stock$followerNumber-$id');

      await doc.update({
        'id': FieldValue.arrayUnion([uid]),
      }
      );
    }else if(followerDataCount! + 1 > 1000){
      final doc = FirebaseFirestore.instance
          .collection('users').doc(id)
          .collection('checker').doc('follower-stock$followerNumber-$id');

      await doc.update({
        'full': true,
      }
      );
      final doc2 = FirebaseFirestore.instance
          .collection('users').doc(id)
          .collection('checker').doc('follower-stock${followerNumber! + 1}-$id');

      await doc2.set({
        'id':[uid],
        'full':false,
        'number':followerNumber! + 1,
      });
    }

    final doc3 = FirebaseFirestore.instance.
    collection('users').doc(uid);
    await doc3.update({
      'checkNumber': FieldValue.increment(1),
    },);


    final doc4 = FirebaseFirestore.instance
        .collection('users').doc(id);
    await doc4.update({
      'checkerNumber': FieldValue.increment(1),
    },);

    notifyListeners();
  }

  Future<void> addAllowRequestUser(id) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snapshot =
    await FirebaseFirestore.instance.collection('users').doc(uid).get();

    final data = snapshot.data();
    inname = data?['name'];
    inusername = data?['username'];
    inicon = data?['icon'];
    final doc = FirebaseFirestore.instance
        .collection('users').doc(id)
        .collection('allowMember').doc(uid);
    await doc.set({
      'allowinfo': {
        'username': inusername,
        'id': uid,
        'bool': false,
      }
    });
  }

  Future<void> deletecheckuser({id}) async{
    final uid = FirebaseAuth.instance.currentUser!.uid;

    FirebaseFirestore.instance
        .collection('users').doc(id)
        .collection('checker').doc(uid).delete();

    final doc2 = FirebaseFirestore.instance.
    collection('users').doc(uid);
    await doc2.update({
      'checkNumber': FieldValue.increment(-1),
    },);

    final doc3 = FirebaseFirestore.instance
        .collection('users').doc(id);
    await doc3.update({
      'checkerNumber': FieldValue.increment(-1),
    },);

    final followSnapshot =
    await FirebaseFirestore.instance.collection('users').doc(uid).
    collection('check').where('id', arrayContains: id).get();
    List<prewwww>? Prewwww = followSnapshot.docs.map((DocumentSnapshot document) {
      Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
      final List id = data['id'];
      final number = data['number'];
      followDataCount = id.length;
      followNumber = number;
      list.add({
        id
      });
      return prewwww(
          id
      );
    }).toList();
    this.Prewwww = Prewwww;

    final doc = FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('check').doc('follow-stock$followNumber-$uid');

    await doc.update({
      'id':FieldValue.arrayRemove([id]),},
    );

    final followerSnapshot =
    await FirebaseFirestore.instance.collection('users').doc(id).
    collection('checker').where('id', arrayContains: uid).get();
    List<Follower>? follower = followerSnapshot.docs.map((DocumentSnapshot document) {
      Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
      final List id = data['id'];
      final number = data['number'];
      followerDataCount = id.length;
      followerNumber = number;
      list.add({
        id
      });
      return Follower(
          id
      );
    }).toList();
    this.follower = follower;

    final doc4 = FirebaseFirestore.instance
        .collection('users').doc(id)
        .collection('checker').doc('follower-stock$followerNumber-$id');

    await doc4.update({
      'id':FieldValue.arrayRemove([uid]),},
    );

  }
  Future deleteBool(id) async{
    final myId = FirebaseAuth.instance.currentUser!.uid;
    await FirebaseFirestore.instance
        .collection('users').doc(id)
        .collection('allowMember').doc(myId).delete();
  }

}