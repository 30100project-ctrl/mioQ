
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:qganizer/domain/quecontentinfo.dart';
import 'package:qganizer/domain/queinfo.dart';
import 'package:qganizer/domain/quelistinfo.dart';
import 'package:qganizer/domain/yourrankinfo.dart';

class StockEventModel extends ChangeNotifier{

  StockEventModel({
    required this.myid,
    required this.queid,
    required this.roomid,
});
  String myid;
  String queid;
  String roomid;
  bool? isLoading;
  bool? requestBool;

  bool? myNowBool;
  bool? myNewBool;
  bool? queListNullCheck;

  int? startLimitCount;
  int limitCount = 4;
  int? dataCount;

  bool reFetchListBool = false;

  List<QuesInfo>? queinfo;

  var lastDoc;

  Timestamp? date;
  String? guess;
  String? contentid;
  String? title;

  String? newOrNow;
  int rank = 0;

  var stopWatch = Stopwatch();
  List<QueContentInfo>?  quecontentinfo;
  List<QueListInfo>? quelistinfo;

  List editList = [];
  List list = [];
  List lists = [];
  Map quelist = {};

  List<YourRankInfo>? yourrankinfo;

  void stratLoading(){
    isLoading = true;
    stopWatch.start();
  }

  void endingLoading() {
    isLoading = false;
    stopWatch.stop();
  }

  void NowCheck() async{

    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snapshots =
    await FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid)
        .collection('answeredUsers').doc(uid).snapshots();
    snapshots.listen((snapshot) {
      final data = snapshot.data();
        if(data == null){
          myNowBool = false;
        }else{
          myNowBool = true;
        }
    });
    notifyListeners();
  }

  Future<String> determineNewOrNowStatus(String queId, String? openLimit) async {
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
          .doc(myid) // homeid はモデルのプロパティとしてアクセス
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

  Future<void> addAllowQueRequestUser(myid,roomid,queid) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snapshot =
    await FirebaseFirestore.instance.collection('users').doc(uid).get();

    final data = snapshot.data();
    final name = data?['name'];
    final username = data?['username'];
    final icon = data?['icon'];

    final doc = FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid)
        .collection('allowMember').doc(uid);
    await doc.set({
      'allowinfo': {
        'icon': icon,
        'name': name,
        'username': username,
        'id': doc.id,
        'bool': false,
      }
    });
  }

  Future fetchQueList(homeid,roomid) async{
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
      final String newOrNowStatus = await determineNewOrNowStatus(id, openLimit);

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


  void NewCheck(finhand) async{

    final uid = FirebaseAuth.instance.currentUser?.uid;
    final snapshots =
    await FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid)
        .collection('answeredUsers').doc(uid).snapshots();
    snapshots.listen((snapshot) {
      final data = snapshot.data();
        if(data != null){
          myNewBool = false;
        }else{
          myNewBool = true;
        }
    });
    notifyListeners();
  }

  void fetchAnswer(contentid) async{
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snapshots =
    await FirebaseFirestore.instance.collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid).collection('queList').doc(contentid)
        .collection('users').doc(uid).get();
      final data = snapshots.data();
      this.date = data?['makeanswer']['date'];
      this.guess = data?['makeanswer']['guess'];
      this.contentid = data?['makeanswer']['id'];
      this.title = data?['makeanswer']['title'];
      notifyListeners();
  }

  Future addAllowinfo() async {

    final uid = FirebaseAuth.instance.currentUser!.uid;

    final snapshots =
    await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final data = snapshots.data();
    final myusername = data?['username'];
    final doc =
    await FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('allowMember').doc(uid);
    await doc.set({
      'allowinfo': {
        'username': myusername,
        'id': uid,
        'bool': true,
      }
    });
  }

  Future addAllowQueinfo() async {

    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc =
    await FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid)
        .collection('allowMember').doc(uid);
    await doc.set({
      'allowinfo': {
        'id': uid,
        'bool': true,
      }
    });
  }

  Future fetchContentinfo() async{
    final QuerySnapshot snapshot2 =
    await FirebaseFirestore.instance
        .collection('users').doc(myid)
        .collection('hostRoom').doc(roomid)
        .collection('que').doc(queid).collection('queList')
        .orderBy('count').get();

    List<QueContentInfo>? quecontentinfo = snapshot2.docs.map((DocumentSnapshot document) {
      Map<String, dynamic> data = document.data() as Map<String, dynamic>;
      final Map<String, dynamic> makeque =  data['makecontent'];
      final items = makeque['contentList'];
      var map =
      items != null ?
      Map.fromIterable(
        items,
        key: (v) => v.toString(),
        value: (v) => false,
      ):
      null;
      lists.add({
        'date': makeque['date'],
        'id': makeque['id'],
        'type': makeque['type'],
        'title': makeque['title'],
        'truePoint': makeque['truePoint'],
        'falsePoint': makeque['falsePoint'],
        'contentList':map,
        'carful': makeque['carful'],
        'answer': makeque['answer'],
        'vote':0,
        'guess': '',
        'guessBool': false,
      });
      return QueContentInfo(
          makeque['date'],
          makeque['id'],
          makeque['type'],
          makeque['title'],
          makeque['truePoint'],
          makeque['falsePoint'],
          makeque['contentList'],
          makeque['carful'],
          makeque['answer'],
          ''
      );
    }).toList();
    this.quecontentinfo = quecontentinfo;
    notifyListeners();
  }

  final functions = FirebaseFunctions.instanceFor(region: 'asia-northeast1');

  Future<bool> verifyPassword(String ownerId, String roomId, String enteredPassword) async {
    try {
      // 1. 作成したCloud Functionを呼び出す準備
      final HttpsCallable callable = FirebaseFunctions.instance.httpsCallable('checkRoomPassword');

      // 2. 必要な情報をサーバーに送信
      final HttpsCallableResult result = await callable.call(<String, dynamic>{
        'ownerId': ownerId,
        'roomId': roomId,
        'password': enteredPassword, // ユーザーが入力した生のパスワードを送る
      });

      // 3. サーバーからの「採点結果」を受け取る
      if (result.data['result'] == 'success') {
        print("パスワードが一致しました！");
        // ここで画面遷移などの入室処理を行う
        return true;
      } else {
        print("パスワードが違います。");
        return false;
      }
    } on FirebaseFunctionsException catch (e) {
      print("Cloud Functionの呼び出しエラー: ${e.message}");
      return false;
    } catch (e) {
      print("予期せぬエラー: $e");
      return false;
    }
  }
  Future<bool> checkPasswordWithFunction({
    required String ownerId,
    required String roomId,
    required String guessPassword,
  }) async {
    try {
      // Cloud Functionに渡すデータをMap形式で作成
      final data = {
        'ownerId': ownerId,
        'roomId': roomId,
        'guessPassword': guessPassword,
      };

      // Cloud Functionを呼び出し、処理が終わるのを待つ
      await functions.httpsCallable('checkRoomPassword').call(data);

      // ここまでエラーなく到達すれば、認証成功
      return true;

    } on FirebaseFunctionsException catch (e) {
      // Cloud Functionがエラーを返した場合 (例: パスワード間違い)
      print("Cloud Function Error: ${e.code} - ${e.message}");
      return false;
    } catch (e) {
      // その他の予期せぬエラー
      print("An unexpected error occurred: $e");
      return false;
    }
  }
}

