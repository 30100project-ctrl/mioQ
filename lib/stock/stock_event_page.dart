
// ignore_for_file: must_be_immutable

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/answer/make/answer_make_new_check_model.dart';
import 'package:qganizer/answer/make/answer_make_page.dart';
import 'package:qganizer/answer/make/owner_answer_make_new_check_model.dart';
import 'package:qganizer/answer/owner/owner_check_model.dart';
import 'package:qganizer/answer/owner/owner_check_page.dart';
import 'package:qganizer/login/login_already_page.dart';
import 'package:qganizer/my/player_home_model.dart';
import 'package:qganizer/que/make/que_make_content_page.dart';
import 'package:qganizer/que/make/saves/que_make_save_page.dart';
import 'package:qganizer/rank/rank_make_rule_model.dart';
import 'package:qganizer/rank/rank_page.dart';
import 'package:qganizer/rank/rank_qcheck_model.dart';
import 'package:qganizer/rank/rank_qcheck_page.dart';
import 'package:qganizer/room/make/room_make_check_iimodel.dart';
import 'package:qganizer/room/owner/limit/room_owner_buy_edit_model.dart';
import 'package:qganizer/room/owner/limit/room_owner_lrecheck_model.dart';
import 'package:qganizer/room/room_players_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_model.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../answer/owner/owner_answer_check_model.dart';
import '../que/make/que_make_check_model.dart';
import '../room/room_my_model.dart';

class StockEventPage extends StatelessWidget {
  StockEventPage({
    required this.pushId,
  });

  final int pushId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('イベント見本'),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
            ],
          ),
        ),
      ),
    );
  }
}

//ルームイベント
class RoomEvent extends StatelessWidget {

  const RoomEvent({super.key,
    required this.icon,
    required this.title,
    required this.explain,
    required this.mode,
    required this.plan,
    required this.pushId,
    required this.onPressed,
});

  final String icon;
  final String title;
  final String explain;
  final String mode;
  final String plan;
  final int pushId;
  final onPressed;

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return Container(
      child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: _width * 0.02,
                ),
                GestureDetector(
                  child: SizedBox(
                    height: 60,
                    width: 60,
                    child:
                    icon != '' && icon != null ?
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.white,
                      backgroundImage: '$icon'.isNotEmpty
                          ? NetworkImage('$icon')
                          : null,
                    ) :
                    Icon(
                      Icons.account_circle,
                      color: Colors.grey,
                      size: 60,
                    ),
                  ),
                  onTap: () async {
                  },
                ),
                SizedBox(
                  width: _width * 0.02,
                ),
                //イベント内容
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Color.fromRGBO(131, 6, 255, 1),
                        width: 3,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child:Column(
                      children: [
                        SizedBox(
                          height: _height * 0.03,
                        ),
                        //ルームタイトル
                        Row(
                          children: [
                            SizedBox(
                              width: _width * 0.02,
                            ),
                            Expanded(
                              child: Container(
                                alignment: Alignment.topCenter,
                                child: Text(
                                  title,
                                  style: TextStyle(
                                    fontFamily: 'Murecho',//カスタムフォント
                                    fontWeight: FontWeight.w400,
                                    fontSize: 30,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: _width * 0.02,
                            ),
                          ],
                        ),
                        SizedBox(
                          height: _height * 0.01,
                        ),
                        //プラン
                        Row(
                          children: [
                            SizedBox(
                              width: _width * 0.02,
                            ),
                            Expanded(
                              child: Container(
                                alignment: Alignment.topCenter,
                                child: Text(
                                  'プラン: $plan',
                                  style: TextStyle(
                                    fontFamily: 'Murecho',//カスタムフォント
                                    fontWeight: FontWeight.w400,
                                    fontSize: 20,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: _width * 0.02,
                            ),
                          ],
                        ),
                        SizedBox(
                          height: _height * 0.02,
                        ),

                        Column(
                            children: [
                              //プラン
                              Row(
                                children: [
                                  SizedBox(
                                    width: _width * 0.02,
                                  ),
                                  Expanded(
                                    child: Container(
                                      alignment: Alignment.topCenter,
                                      child: Text(
                                        mode == 'password' ? '入室条件:合言葉を入力' :
                                        mode == 'allow' ? '入室条件:許可制' :
                                        '入室条件:なし',
                                        style: TextStyle(
                                          fontFamily: 'Murecho',//カスタムフォント
                                          fontWeight: FontWeight.w400,
                                          fontSize: 20,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: _width * 0.02,
                                  ),
                                ],
                              ),
                              SizedBox(
                                height: _height * 0.02,
                              ),
                            ],
                          ),
                        SizedBox(
                          height: _height * 0.01,
                        ),
                        //濃い紫色のボタン
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton(
                              child:Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: _width * 0.1,
                                  ),
                                  Text(
                                      '入室する',
                                    style: TextStyle(
                                      fontFamily: 'Murecho',//カスタムフォント
                                      fontWeight: FontWeight.w700,
                                      fontSize: 25,
                                    ),
                                  ),
                                  SizedBox(
                                    width: _width * 0.1,
                                  ),
                                ],
                              ),
                              onPressed: onPressed,
                              style: ElevatedButton.styleFrom(
                                fixedSize: Size.fromHeight(_height * 0.07),
                                elevation: 9,
                                foregroundColor: Colors.white, // 文字色変更
                                backgroundColor: Color.fromRGBO(131, 6, 255, 1), // 背景色変更
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15), // 角丸設定
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: _height * 0.02,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  width: _width * 0.02,
                ),
              ],
            ),
            SizedBox(
              height: _height * 0.02,
            ),
          ],
        ),
    );
  }
}
//ルームイベント
class PlayListRoomEvent extends StatelessWidget {

  const PlayListRoomEvent({super.key,
    required this.icon,
    required this.title,
    required this.explain,
    required this.mode,
    required this.plan,
    required this.onPressed,
    required this.ownerBool,
  });

  final String? icon;
  final String title;
  final String explain;
  final String mode;
  final String plan;
  final onPressed;
  final bool ownerBool;


  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return Container(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: _width * 0.02,
              ),
              GestureDetector(
                child: SizedBox(
                  height: 60,
                  width: 60,
                  child:
                  icon != '' && icon != null ?
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white,
                    backgroundImage: '$icon'.isNotEmpty
                        ? NetworkImage('$icon')
                        : null,
                  ) :
                  Icon(
                    Icons.account_circle,
                    color: Colors.grey,
                    size: 60,
                  ),
                ),
                onTap: () async {
                },
              ),
              SizedBox(
                width: _width * 0.02,
              ),
              //イベント内容
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Color.fromRGBO(131, 6, 255, 1),
                      width: 3,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child:Column(
                    children: [
                      SizedBox(
                        height: _height * 0.03,
                      ),
                      //ルームタイトル
                      Row(
                        children: [
                          SizedBox(
                            width: _width * 0.02,
                          ),
                          Expanded(
                            child: Container(
                              alignment: Alignment.topCenter,
                              child: Text(
                                title,
                                style: TextStyle(
                                  fontFamily: 'Murecho',//カスタムフォント
                                  fontWeight: FontWeight.w400,
                                  fontSize: 30,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: _width * 0.02,
                          ),
                        ],
                      ),
                      SizedBox(
                        height: _height * 0.01,
                      ),
                      //プラン
                      Row(
                        children: [
                          SizedBox(
                            width: _width * 0.02,
                          ),
                          Expanded(
                            child: Container(
                              alignment: Alignment.topCenter,
                              child: Text(
                                'プラン: $plan',
                                style: TextStyle(
                                  fontFamily: 'Murecho',//カスタムフォント
                                  fontWeight: FontWeight.w400,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: _width * 0.02,
                          ),
                        ],
                      ),
                      SizedBox(
                        height: _height * 0.02,
                      ),
                      Visibility(
                        visible: ownerBool == true,
                        child: Column(
                          children: [
                            //プラン
                            Row(
                              children: [
                                SizedBox(
                                  width: _width * 0.02,
                                ),
                                Expanded(
                                  child: Container(
                                    alignment: Alignment.topCenter,
                                    child: Text(
                                      mode == 'password' ? '入室条件:合言葉を入力' :
                                      mode == 'allow' ? '入室条件:許可制' :
                                      '入室条件:なし',
                                      style: TextStyle(
                                        fontFamily: 'Murecho',//カスタムフォント
                                        fontWeight: FontWeight.w400,
                                        fontSize: 20,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: _width * 0.02,
                                ),
                              ],
                            ),
                            SizedBox(
                              height: _height * 0.02,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        ownerBool == true ? '' :
                        mode == 'password' ?  '入室には合言葉が必要です' :
                        '',
                        style: TextStyle(
                          fontFamily: 'Murecho',//カスタムフォント
                          fontWeight: FontWeight.w300,
                          fontSize: 20,
                        ),
                      ),
                      SizedBox(
                        height: _height * 0.01,
                      ),
                      //濃い紫色のボタン
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton(
                            child:Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: _width * 0.1,
                                ),
                                Text(
                                  ownerBool == true ? '入室する' :
                                  mode == 'password' ?  '合言葉を入力する' :
                                  '入室する',
                                  style: TextStyle(
                                    fontFamily: 'Murecho',//カスタムフォント
                                    fontWeight: FontWeight.w700,
                                    fontSize: 25,
                                  ),
                                ),
                                SizedBox(
                                  width: _width * 0.1,
                                ),
                              ],
                            ),
                            onPressed: onPressed,
                            style: ElevatedButton.styleFrom(
                              fixedSize: Size.fromHeight(_height * 0.07),
                              elevation: 9,
                              foregroundColor: Colors.white, // 文字色変更
                              backgroundColor: Color.fromRGBO(131, 6, 255, 1), // 背景色変更
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15), // 角丸設定
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: _height * 0.02,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: _width * 0.02,
              ),
            ],
          ),
          SizedBox(
            height: _height * 0.02,
          ),
        ],
      ),
    );
  }
}
//ルームイベント
class AllowRoomEvent extends StatefulWidget {

  AllowRoomEvent({
    required this.icon,
    required this.userid,
    required this.roomid,
    required this.title,
    required this.plan,
    required this.mode,
    required this.onPressed,
    required this.requestRoomBool,
  });

  final String? icon;
  final String userid;
  final String roomid;
  final String title;
  final String plan;
  final String mode;
  final onPressed;
  final bool? requestRoomBool;

  @override
  State<AllowRoomEvent> createState() => _AllowRoomEventState();
}
class _AllowRoomEventState extends State<AllowRoomEvent> {
  // このローカルステートは、ユーザーが「入室を申請」ボタンを押した直後のUIフィードバック用
  bool _localRequestSentJustNow = false;

  @override
  void initState() {
    super.initState();
  }

  Future<void> _handleRequestRoom(BuildContext context) async {
    if (_localRequestSentJustNow || widget.requestRoomBool != null) return;

    final myuid = FirebaseAuth.instance.currentUser?.uid;
    if (myuid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ログインしていません。')),
      );
      return;
    }

    final model = Provider.of<PlayerHomeModel>(context, listen: false);
    setState(() {
      _localRequestSentJustNow = true; // UIを「申請中」に即時変更
    });
    try {
      await model.addAllowRoomRequestUser(myuid, widget.roomid, widget.userid);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('申請に失敗しました: ${e.toString()}')),
        );
        setState(() {
          _localRequestSentJustNow = false; // エラーならUIを元に戻す
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final myuid = FirebaseAuth.instance.currentUser!.uid;
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    String buttonTextKey; // ボタンテキストのキー（多言語対応や状態管理用）
    VoidCallback? currentOnPressedAction;
    bool isButtonEnabled;
    IconData? buttonIconData;

if (widget.requestRoomBool == true) { // 既に許可済み
      buttonTextKey = 'enter_room'; // "入室する"
      currentOnPressedAction = widget.onPressed;
      isButtonEnabled = true;
    } else if (_localRequestSentJustNow || widget.requestRoomBool == false) { // ローカルで申請直後 or 親から申請中/拒否状態
      buttonTextKey = 'request_pending'; // "申請中"
      currentOnPressedAction = null; // 押せない
      isButtonEnabled = false;
      buttonIconData = Icons.hourglass_empty; // 例: 砂時計アイコン
    } else { // widget.requestRoomBool == null (未申請状態)
      buttonTextKey = 'request_entry'; // "入室を申請"
      currentOnPressedAction = () => _handleRequestRoom(context);
      isButtonEnabled = true;
      buttonIconData = Icons.people; // 元のコードの 'allow' に対応するアイコン
    }

    // ボタンのテキストを決定 (実際のアプリでは i18n ライブラリなどを使う)
    Map<String, String> buttonTexts = {
      'enter_room': '入室する',
      'request_pending': '申請中',
      'request_entry': '入室を申請',
    };
    final String actualButtonText = buttonTexts[buttonTextKey] ?? 'エラー';

    return  Consumer<PlayerHomeModel>(
          builder: (context, model, child) {
            return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: _width * 0.02,
                  ),
                  GestureDetector(
                    child: SizedBox(
                      height: 60,
                      width: 60,
                      child:
                      widget.icon != '' && widget.icon != null ?
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.white,
                        backgroundImage: NetworkImage('${widget.icon!}'),
                      ) :
                      Icon(
                        Icons.account_circle,
                        color: Colors.grey,
                        size: 60,
                      ),
                    ),
                    onTap: () async {
                    },
                  ),
                  SizedBox(
                    width: _width * 0.02,
                  ),
                  //イベント内容
                  Expanded(
                    child: Stack(
                      children: [ //イベント枠
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Color.fromRGBO(131, 6, 255, 1),
                              width: 3,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child:Column(
                            children: [
                              SizedBox(
                                height: _height * 0.03,
                              ),
                              //ルームタイトル
                              Row(
                                children: [
                                  SizedBox(
                                    width: _width * 0.02,
                                  ),
                                  Expanded(
                                    child: Container(
                                      alignment: Alignment.topCenter,
                                      child: Text(
                                        '${widget.title}',
                                        style: TextStyle(
                                          fontFamily: 'Murecho',//カスタムフォント
                                          fontWeight: FontWeight.w400,
                                          fontSize: 30,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: _width * 0.02,
                                  ),
                                ],
                              ),
                              SizedBox(
                                height: _height * 0.01,
                              ),
                              //プラン
                              Row(
                                children: [
                                  SizedBox(
                                    width: _width * 0.02,
                                  ),
                                  Expanded(
                                    child: Container(
                                      alignment: Alignment.topCenter,
                                      child: Text(
                                        'プラン: ${widget.plan}',
                                        style: TextStyle(
                                          fontFamily: 'Murecho',//カスタムフォント
                                          fontWeight: FontWeight.w400,
                                          fontSize: 20,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: _width * 0.02,
                                  ),
                                ],
                              ),
                              SizedBox(
                                height: _height * 0.02,
                              ),
                              Text(
                              '許可された人のみ入室可能です',
                                style: TextStyle(
                                  fontFamily: 'Murecho',//カスタムフォント
                                  fontWeight: FontWeight.w300,
                                  fontSize: 20,
                                ),
                              ),
                              SizedBox(
                                height: _height * 0.01,
                              ),
                              //濃い紫色のボタン
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  ElevatedButton(
                                    onPressed:
                                    isButtonEnabled ? currentOnPressedAction : null,
                                    style: PurpleButtonStyle(_width * 0.6, _height * 0.07),
                                    child:
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center, // Rowの幅をコンテンツに合わせる
                                      children: [
                                        if (buttonIconData != null && widget.requestRoomBool != true ) // 許可済みやオーナーの場合はアイコン非表示
                                          Padding(
                                            padding: const EdgeInsets.only(right: 8.0),
                                            child: Icon(
                                              buttonIconData,
                                              size: 24, // アイコンサイズ調整
                                              // 色はボタンのforegroundColorに依存するので指定不要
                                            ),
                                          ),
                                        Flexible( // テキストが長い場合に備えてFlexibleでラップ
                                          child: Text(
                                            actualButtonText,
                                            overflow: TextOverflow.ellipsis, // はみ出たら省略
                                            style: TextStyle(
                                              fontFamily: 'Murecho',//カスタムフォント
                                              fontWeight: FontWeight.w700,
                                              fontSize: 25,
                                            ),// スタイルはElevatedButtonのstyleで設定済み
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(
                                height: _height * 0.02,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: _width * 0.02,
                  ),
                ],
              ),
              SizedBox(
                height: _height * 0.02,
              ),
            ],
            );
        }
      );
  }
}

class PlayListAllowRoomEvent extends StatefulWidget {

   PlayListAllowRoomEvent({
    required this.icon,
    required this.userid,
    required this.roomid,
     required this.pushId,
    required this.title,
    required this.plan,
    required this.mode,
    required this.onPressed,
    required this.ownerBool,
  });

  final String? icon;
  final String userid;
  final String roomid;
  final int pushId;
  final String title;
  final String plan;
  final String mode;
  final onPressed;
  final bool ownerBool;

  @override
  State<PlayListAllowRoomEvent> createState() => _PlayListAllowRoomEventState();
}
class _PlayListAllowRoomEventState extends State<PlayListAllowRoomEvent> {

  @override
  Widget build(BuildContext context) {
    final myuid = FirebaseAuth.instance.currentUser!.uid;
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<PlayerHomeModel>(
      create: (_) => PlayerHomeModel(
        id: widget.userid,)..allowRoomRequestFetch(widget.roomid),
      child: Consumer<PlayerHomeModel>(
          builder: (context, model, child) {
            return Visibility(
              visible: model.requestRoomBool == true,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: _width * 0.02,
                      ),
                      GestureDetector(
                        child: SizedBox(
                          height: 60,
                          width: 60,
                          child:
                          widget.icon != '' && widget.icon != null ?
                          CircleAvatar(
                            radius: 40,
                            backgroundColor: Colors.white,
                            backgroundImage: NetworkImage('${widget.icon!}'),
                          ) :
                          Icon(
                            Icons.account_circle,
                            color: Colors.grey,
                            size: 60,
                          ),
                        ),
                        onTap: () async {
                        },
                      ),
                      SizedBox(
                        width: _width * 0.02,
                      ),
                      //イベント内容
                      Expanded(
                        child: Stack(
                          children: [ //イベント枠
                            Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Color.fromRGBO(131, 6, 255, 1),
                                  width: 3,
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child:Column(
                                children: [
                                  SizedBox(
                                    height: _height * 0.03,
                                  ),
                                  //ルームタイトル
                                  Row(
                                    children: [
                                      SizedBox(
                                        width: _width * 0.02,
                                      ),
                                      Expanded(
                                        child: Container(
                                          alignment: Alignment.topCenter,
                                          child: Text(
                                            '${widget.title}',
                                            style: TextStyle(
                                              fontFamily: 'Murecho',//カスタムフォント
                                              fontWeight: FontWeight.w400,
                                              fontSize: 30,
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        width: _width * 0.02,
                                      ),
                                    ],
                                  ),
                                  SizedBox(
                                    height: _height * 0.01,
                                  ),
                                  //プラン
                                  Row(
                                    children: [
                                      SizedBox(
                                        width: _width * 0.02,
                                      ),
                                      Expanded(
                                        child: Container(
                                          alignment: Alignment.topCenter,
                                          child: Text(
                                            'プラン: ${widget.plan}',
                                            style: TextStyle(
                                              fontFamily: 'Murecho',//カスタムフォント
                                              fontWeight: FontWeight.w400,
                                              fontSize: 20,
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        width: _width * 0.02,
                                      ),
                                    ],
                                  ),
                                  SizedBox(
                                    height: _height * 0.02,
                                  ),
                                  Text(
                                    '許可された人のみ入室可能です',
                                    style: TextStyle(
                                      fontFamily: 'Murecho',//カスタムフォント
                                      fontWeight: FontWeight.w300,
                                      fontSize: 20,
                                    ),
                                  ),
                                  SizedBox(
                                    height: _height * 0.01,
                                  ),
                                  //濃い紫色のボタン
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      ElevatedButton(
                                        onPressed:
                                        model.isLoading == true ? null :
                                        model.requestRoomBool == false ? null :
                                        model.requestRoomBool == null ?
                                            ()async{
                                          model.addAllowRoomRequestUser(myuid, widget.roomid, widget.userid);
                                          setState(() {
                                            model.fetchRoomList();
                                            model.allowRoomRequestFetch(widget.roomid);
                                          });
                                        } : widget.onPressed,
                                        style: PurpleButtonStyle(_width * 0.6, _height * 0.07),
                                        child:
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            SizedBox(
                                              width: _width * 0.02,
                                            ),
                                            //鍵アイコン
                                            Visibility(
                                              visible: model.requestRoomBool != true,
                                              child: Icon(
                                                widget.ownerBool == true ? null :
                                                widget.mode == 'allow' ? Icons.people :
                                                widget.mode == 'password' ?  Icons.lock : null,
                                                color: Colors.white,
                                                size:40,
                                              ),
                                            ),
                                            Text(
                                              model.isLoading == true ? '準備中' :
                                              widget.ownerBool == true ? '入室する' :
                                              model.requestRoomBool == null ? '入室を申請' :
                                              model.requestRoomBool == false ?  '申請中' :
                                              '入室する',
                                              style: TextStyle(
                                                fontFamily: 'Murecho',//カスタムフォント
                                                fontWeight: FontWeight.w700,
                                                fontSize: 25,
                                              ),
                                            ),
                                            SizedBox(
                                              width: _width * 0.02,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(
                                    height: _height * 0.02,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: _width * 0.02,
                      ),
                    ],
                  ),
                  SizedBox(
                    height: _height * 0.02,
                  ),
                ],
              ),
            );
          }
      ),
    );
  }
}


class PasswordRoomEvent extends StatefulWidget {
  const PasswordRoomEvent({
    super.key,
    this.icon,
    required this.userid,
    required this.roomid,
    required this.title,
    required this.plan,
    required this.explain,
    required this.mode,
    this.requestRoomBool, // 初期状態: null (未認証), false (認証試みたが失敗/過去に失敗), true (認証済)
    required this.onPressed, // 「入室する」際のコールバック
    required this.dialogOnPressed,
  });

  final String? icon;
  final String userid;
  final String roomid;
  final String title;
  final String plan;
  final String explain;
  final String mode;
  final bool? requestRoomBool;
  final VoidCallback onPressed;
  final Future<bool?> Function() dialogOnPressed;

  @override
  State<PasswordRoomEvent> createState() => _PasswordRoomEventState();
}
class _PasswordRoomEventState extends State<PasswordRoomEvent> {
  // ローカル状態でパスワード認証済みかを管理
  bool _localPasswordAuthenticated = false;

  @override
  void initState() {
    super.initState();
    // 初期状態で既に認証済みなら、ローカル状態も同期
    if (widget.requestRoomBool == true) {
      _localPasswordAuthenticated = true;
    }
  }

  // 親ウィジェットから渡される requestRoomBool が変化した際にローカル状態を同期
  @override
  void didUpdateWidget(covariant PasswordRoomEvent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.requestRoomBool != oldWidget.requestRoomBool) {
      if (widget.requestRoomBool == true) {
        _localPasswordAuthenticated = true;
      }
      // widget.requestRoomBool が false や null になった場合のローカル状態の扱いは要件による
      // ここでは、一度認証されたらローカルでは認証済みを維持するが、
      // 厳密にはwidget.requestRoomBoolがfalseになったら_localPasswordAuthenticatedもfalseにすべきかもしれない
    }
  }

  Future<void> _handleDialogInteraction() async {
    // ダイアログを表示し、認証結果を受け取る
    final bool? isAuthenticated = await widget.dialogOnPressed();
    if (isAuthenticated == true) {
      if (mounted) {
        setState(() {
          _localPasswordAuthenticated = true;
        });
      }
    }
    // isAuthenticated が false や null の場合の処理はここには書かない
    // (ダイアログ側でエラー表示などを行う想定)
  }

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    // ボタンのテキストと onPressed を決定するロジック
    String buttonText;
    VoidCallback? currentOnPressed;

    if (_localPasswordAuthenticated || widget.requestRoomBool == true) { // ローカルで認証済み or 親から認証済み
      buttonText = '入室する';
      currentOnPressed = widget.onPressed;
    } else { // 未認証 (widget.requestRoomBool が null or false、かつ _localPasswordAuthenticated が false)
      buttonText = '合言葉を入力';
      currentOnPressed = _handleDialogInteraction; // ダイアログ表示処理を呼び出す
    }
    // 元の onPressed のロジック:
    // widget.requestRoomBool == false ? null : // 認証失敗時は押せない (このロジックは新しい状態管理では不要になるかも)
    // widget.requestRoomBool == null ? widget.dialogOnPressed : widget.onPressed,

    // widget.requestRoomBool == false の場合にボタンを非活性化するロジックは、
    // _localPasswordAuthenticated と組み合わせるか、要件に応じて調整が必要です。
    // 例えば、「認証に一度失敗したら、しばらく入力不可にする」などの場合は別途状態管理が必要。
    // ここではシンプルに「認証されていなければダイアログを出す」としています。

    return Container(
      // UI構造は変更しない
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: _width * 0.02,
              ),
              GestureDetector(
                child: SizedBox(
                  height: 60,
                  width: 60,
                  child:
                  widget.icon != '' && widget.icon != null ?
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white,
                    backgroundImage: NetworkImage('${widget.icon!}'),
                  ) :
                  Icon(
                    Icons.account_circle,
                    color: Colors.grey,
                    size: 60,
                  ),
                ),
                onTap: () async {
                },
              ),
              SizedBox(
                width: _width * 0.02,
              ),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Color.fromRGBO(131, 6, 255, 1),
                      width: 3,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        height: _height * 0.03,
                      ),
                      Row(
                        children: [
                          SizedBox(
                            width: _width * 0.02,
                          ),
                          Expanded(
                            child: Container(
                              alignment: Alignment.topCenter,
                              child: Text(
                                widget.title,
                                style: TextStyle(
                                  fontFamily: 'Murecho',
                                  fontWeight: FontWeight.w400,
                                  fontSize: 30,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: _width * 0.02,
                          ),
                        ],
                      ),
                      Visibility(
                        // このVisibilityの条件は元のまま
                        visible: _localPasswordAuthenticated || widget.requestRoomBool == true,
                        child: Row(
                          children: [
                            SizedBox(
                              width: _width * 0.02,
                            ),
                            Expanded(
                              child: Container(
                                alignment: Alignment.topCenter,
                                child: Text(
                                  '${widget.explain}',
                                  style: TextStyle(
                                    fontFamily: 'Murecho',
                                    fontWeight: FontWeight.w300,
                                    fontSize: 20,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: _width * 0.02,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: _height * 0.02,
                      ),
                      Text(
                        '入室には合言葉が必要です',
                        style: TextStyle(
                          fontFamily: 'Murecho',
                          fontWeight: FontWeight.w300,
                          fontSize: 20,
                        ),
                      ),
                      SizedBox(
                        height: _height * 0.01,
                      ),

                      //濃い紫色のボタン
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton(
                            // currentOnPressed を使用
                            onPressed: currentOnPressed,
                            // PurpleButtonStyle は外部定義と仮定
                            style: PurpleButtonStyle(_width * 0.6, _height * 0.07),
                            child:Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                //鍵アイコンの表示条件
                                // オーナーでなく、かつ、ローカルでも親からも認証されていない場合
                                Visibility(
                                  visible:  !(_localPasswordAuthenticated || widget.requestRoomBool == true) && widget.mode == 'password',
                                  child: Padding( // アイコンとテキストの間にスペース
                                    padding: const EdgeInsets.only(right: 8.0),
                                    child: Icon(
                                      Icons.lock,
                                      color: Colors.white,
                                      size: 24, // 元の40から少し調整（テキストサイズとのバランス）
                                    ),
                                  ),
                                ),
                                Text(
                                  // buttonText を使用
                                  buttonText,
                                  style: TextStyle(
                                    fontFamily: 'Murecho',
                                    fontWeight: FontWeight.w700,
                                    fontSize: 25, // UI変更なしのため維持
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: _height * 0.02,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: _width * 0.02,
              ),
            ],
          ),
          SizedBox(
            height: _height * 0.02,
          ),
        ],
      ),
    );
  }
}
class PlayListPasswordRoomEvent extends StatefulWidget {

  const PlayListPasswordRoomEvent({super.key,
    required this.icon,
    required this.roompassword,
    required this.userid,
    required this.roomid,
    required this.pushId,
    required this.title,
    required this.plan,
    required this.mode,
    required this.onPressed,
    required this.ownerBool,
  });

  final String? icon;
  final String roompassword;
  final String userid;
  final String roomid;
  final int pushId;
  final String title;
  final String plan;
  final String mode;
  final onPressed;
  final bool ownerBool;

  @override
  State<PlayListPasswordRoomEvent> createState() => _PlayListPasswordRoomEventState();
}
class _PlayListPasswordRoomEventState extends State<PlayListPasswordRoomEvent> {
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<PlayerHomeModel>(
      create: (_) => PlayerHomeModel(
        id: widget.userid,)..allowRoomRequestFetch(widget.roomid),
      child: Consumer<PlayerHomeModel>(
          builder: (context, model, child) {
            return Container(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: _width * 0.02,
                      ),
                      GestureDetector(
                        child: SizedBox(
                          height: 60,
                          width: 60,
                          child:
                          widget.icon != '' && widget.icon != null ?
                          CircleAvatar(
                            radius: 40,
                            backgroundColor: Colors.white,
                            backgroundImage: NetworkImage('${widget.icon!}'),
                          ) :
                          Icon(
                            Icons.account_circle,
                            color: Colors.grey,
                            size: 60,
                          ),
                        ),
                        onTap: () async {
                        },
                      ),
                      SizedBox(
                        width: _width * 0.02,
                      ),
                      //イベント内容
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Color.fromRGBO(131, 6, 255, 1),
                              width: 3,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child:Column(
                            children: [
                              SizedBox(
                                height: _height * 0.03,
                              ),
                              //ルームタイトル
                              Row(
                                children: [
                                  SizedBox(
                                    width: _width * 0.02,
                                  ),
                                  Expanded(
                                    child: Container(
                                      alignment: Alignment.topCenter,
                                      child: Text(
                                        widget.title,
                                        style: TextStyle(
                                          fontFamily: 'Murecho',//カスタムフォント
                                          fontWeight: FontWeight.w400,
                                          fontSize: 30,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: _width * 0.02,
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  SizedBox(
                                    width: _width * 0.02,
                                  ),
                                  Expanded(
                                    child: Container(
                                      alignment: Alignment.topCenter,
                                      child: Text(
                                        'プラン: ${widget.plan}',
                                        style: TextStyle(
                                          fontFamily: 'Murecho',//カスタムフォント
                                          fontWeight: FontWeight.w400,
                                          fontSize: 20,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: _width * 0.02,
                                  ),
                                ],
                              ),
                              SizedBox(
                                height: _height * 0.02,
                              ),
                              Text(
                                widget.ownerBool == true ? '' :
                                widget.mode == 'password' ?  '入室には合言葉が必要です' :
                                '',
                                style: TextStyle(
                                  fontFamily: 'Murecho',//カスタムフォント
                                  fontWeight: FontWeight.w300,
                                  fontSize: 20,
                                ),
                              ),
                              SizedBox(
                                height: _height * 0.01,
                              ),
                              //濃い紫色のボタン
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  ElevatedButton(
                                    child:Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        //鍵アイコン
                                        Visibility(
                                          visible: widget.ownerBool != true && model.requestRoomBool != true,
                                          child: Icon(
                                            widget.ownerBool == true ? null :
                                            widget.mode == 'password' ?  Icons.lock : null,
                                            color: Colors.white,
                                            size:40,
                                          ),
                                        ),
                                        Text(
                                          model.isLoading == true ? '準備中' :
                                          widget.ownerBool == true ? '入室する' :
                                          model.requestRoomBool == null ? '合言葉を入力' :
                                          model.requestRoomBool == false ?  '合言葉を入力' :
                                          '入室する',
                                          style: TextStyle(
                                            fontFamily: 'Murecho',//カスタムフォント
                                            fontWeight: FontWeight.w700,
                                            fontSize: 25,
                                          ),
                                        ),
                                      ],
                                    ),
                                    onPressed:
                                    model.isLoading == true ? null :
                                    model.requestRoomBool == false ? null :
                                    model.requestRoomBool == null ?
                                        () async{
                                      showDialog<void>(
                                          context: context,
                                          builder: (_) {
                                            return RoomEventLockDialog(
                                                roomid: widget.roomid,
                                                id: widget.userid, icon: widget.icon,
                                            );
                                          });
                                    }
                                        : widget.onPressed,
                                    style: PurpleButtonStyle(_width * 0.6, _height * 0.07),
                                  ),
                                ],
                              ),
                              SizedBox(
                                height: _height * 0.02,
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        width: _width * 0.02,
                      ),
                    ],
                  ),
                  SizedBox(
                    height: _height * 0.02,
                  ),
                ],
              ),
            );
          }
      ),
    );
  }
}

//ルームチョイスイベント
class RoomChoiceEvent extends StatelessWidget {

  const RoomChoiceEvent({super.key,
    required this.plan,
    required this.qcount,
    required this.title,
    required this.explain,
    required this.mode,
    required this.routemake,
    required this.routego,
  });

  final String plan;
  final String qcount;
  final String title;
  final String explain;
  final String mode;
  final String routemake;
  final routego;


  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return Container(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: _width * 0.02,
              ),
              //アイコンの円
              Column(
                children: [
                  Container(
                    width: 65,
                    height: 65,
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(
                    height: _height * 0.03,
                  ),
                  //鍵アイコン
                  Icon(
                    mode == 'friend' ? Icons.people :
                    mode == 'lock' ?  Icons.lock : null,
                    color: Colors.black,
                    size:60,
                  ),
                ],
              ),
              SizedBox(
                width: _width * 0.02,
              ),
              //イベント内容
              Expanded(
                child: Stack(
                  children: [
                    //イベント枠
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Color.fromRGBO(131, 6, 255, 1),
                          width: 3,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child:Column(
                        children: [
                          SizedBox(
                            height: _height * 0.01,
                          ),
                          //ルームタイトル
                          Row(
                            children: [
                              SizedBox(
                                width: _width * 0.02,
                              ),
                              Expanded(
                                child: Container(
                                  alignment: Alignment.topCenter,
                                  child: Text(
                                    textAlign: TextAlign.left,
                                    title,
                                    style: TextStyle(
                                      fontFamily: 'Murecho',//カスタムフォント
                                      fontWeight: FontWeight.w400,
                                      fontSize: 30,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: _height * 0.02,
                              ),
                            ],
                          ),
                          SizedBox(
                            height: _height * 0.02,
                          ),
                          //ルーム内容
                          Row(
                            children: [
                              SizedBox(
                                width: _width * 0.04,
                              ),
                              Expanded(
                                child: Container(
                                  child: Text(
                                    textAlign: TextAlign.left,
                                    explain,
                                    style: TextStyle(
                                      fontFamily: 'Murecho',//カスタムフォント
                                      fontWeight: FontWeight.w400,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: _width * 0.04,
                              ),
                            ],
                          ),
                          SizedBox(
                            height: _height * 0.02,
                          ),
                          //ルームプラン
                          Row(
                            children: [
                              SizedBox(
                                width: _width * 0.04,
                              ),
                              Expanded(
                                child: Container(
                                  child: Text(
                                    textAlign: TextAlign.left,
                                    'ルームプラン',
                                    style: TextStyle(
                                      fontFamily: 'Murecho',//カスタムフォント
                                      fontWeight: FontWeight.w400,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: _width * 0.04,
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              SizedBox(
                                width: _width * 0.04,
                              ),
                              Expanded(
                                child: Container(
                                  child: Text(
                                    textAlign: TextAlign.center,
                                    plan,
                                    style: TextStyle(
                                      fontFamily: 'Murecho',//カスタムフォント
                                      fontWeight: FontWeight.w400,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: _width * 0.04,
                              ),
                            ],
                          ),
                          SizedBox(
                            height: _height * 0.02,
                          ),
                          //作成できるキュー数
                          Visibility(
                            visible: plan == 'スプレッドプラン',
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    SizedBox(
                                      width: _width * 0.04,
                                    ),
                                    Expanded(
                                      child: Container(
                                        child: Text(
                                          textAlign: TextAlign.left,
                                          '作成できるキュー数',
                                          style: TextStyle(
                                            fontFamily: 'Murecho',//カスタムフォント
                                            fontWeight: FontWeight.w400,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: _width * 0.04,
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    SizedBox(
                                      width: _width * 0.04,
                                    ),
                                    Expanded(
                                      child: Container(
                                        child: Text(
                                          textAlign: TextAlign.center,
                                          qcount,
                                          style: TextStyle(
                                            fontFamily: 'Murecho',//カスタムフォント
                                            fontWeight: FontWeight.w400,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: _width * 0.04,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: _height * 0.02,
                          ),
                          //濃い紫色のボタン
                          Row(
                            children: [
                              SizedBox(
                                width: _width * 0.02,
                              ),
                              Expanded(
                                child: Container(
                                  alignment: Alignment.center,
                                  child: ElevatedButton(
                                    child:Align(
                                      alignment: Alignment(0, -0.2),
                                      child: Text(
                                        textAlign: TextAlign.center,
                                        '選択する',
                                        style: TextStyle(
                                          fontFamily: 'Murecho',//カスタムフォント
                                          fontWeight: FontWeight.w700,
                                          fontSize: 25,
                                        ),
                                      ),
                                    ),
                                    onPressed: () {

                                        Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              settings: RouteSettings(name: routemake),
                                              builder: (BuildContext context) => routego,
                                            )
                                        );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      fixedSize: Size.fromHeight(_height * 0.07),
                                      elevation: 9,
                                      foregroundColor: Colors.white, // 文字色変更
                                      backgroundColor: Color.fromRGBO(131, 6, 255, 1), // 背景色変更
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(15), // 角丸設定
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: _width * 0.02,
                              ),
                            ],
                          ),
                          SizedBox(
                            height: _height * 0.02,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: _width * 0.02,
              ),
            ],
          ),
          SizedBox(
            height: _height * 0.02,
          ),
        ],
      ),
    );
  }
}
//キューセレクトイベント
class QSelectEvent extends StatefulWidget{

  const QSelectEvent({super.key,
    required this.myid,
    required this.roomid,
    required this.queid,
    required this.title,
    required this.sub,
    required this.mode,
    required this.startTime,
    required this.timeLimit,
    required this.qCount,
    required this.onPressed,
  });

  final String myid;
  final String roomid;
  final String queid;
  final String title;
  final String sub;
  final String mode;
  final Timestamp? startTime;
  final Timestamp? timeLimit;
  final int? qCount;
  final onPressed;

  @override
  State<QSelectEvent> createState() => _QSelectEventState();
}
class _QSelectEventState extends State<QSelectEvent> {
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    final e = widget.timeLimit?.toDate();
    DateTime nowtime = DateTime.now();
            return Container(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Color.fromRGBO(36, 7, 255, 1),
                          width: 3,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child:Column(
                        children: [
                          SizedBox(
                            height: _height * 0.01,
                          ),
                          //キュー
                          Column(
                            children: [
                              //キュータイトル
                              Row(
                                children: [
                                  SizedBox(
                                    width: _width * 0.02,
                                  ),
                                  Expanded(
                                    child: Container(
                                      alignment: Alignment.topCenter,
                                      child: Text(
                                        textAlign: TextAlign.left,
                                        widget.title,
                                        style: TextStyle(
                                          fontFamily: 'Murecho',//カスタムフォント
                                          fontWeight: FontWeight.w400,
                                          fontSize: 20,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    height: _height * 0.02,
                                  ),
                                ],
                              ),
                              SizedBox(
                                height: _height * 0.02,
                              ),
                              //キュー内容
                              Row(
                                children: [
                                  SizedBox(
                                    width: _width * 0.04,
                                  ),
                                  //キュー内容
                                  Expanded(
                                    child: Container(
                                      child:Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          //回答期限、回答人数
                                          Container(
                                            child: Column(
                                              children: [
                                                Text(
                                                  textAlign: TextAlign.left,
                                                  '回答期限',
                                                  style: TextStyle(
                                                    fontFamily: 'Murecho',//カスタムフォント
                                                    fontWeight: FontWeight.w400,
                                                    fontSize: 20,
                                                  ),
                                                ),
                                                Text(
                                                  textAlign: TextAlign.left,
                                                  '${e?.year}/${e?.month}/${e?.day} ${e?.hour}:${e?.minute}',
                                                  style: TextStyle(
                                                    fontFamily: 'Murecho',//カスタムフォント
                                                    fontWeight: FontWeight.w400,
                                                    fontSize: 20,
                                                  ),
                                                ),
                                                SizedBox(
                                                  height: _height * 0.01,
                                                ),
                                              ],
                                            ),
                                          ),
                                          //残り問題数
                                          Expanded(
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.end,
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    overflow: TextOverflow.ellipsis,
                                                    textAlign: TextAlign.center,
                                                    '${widget.qCount}',
                                                    style: TextStyle(
                                                      fontFamily: 'Murecho',//カスタムフォント
                                                      fontWeight: FontWeight.w300,
                                                      fontSize: 70,
                                                    ),
                                                  ),
                                                ),
                                                SizedBox(
                                                  width: _width * 0.04,
                                                ),
                                                Column(
                                                  children: [
                                                    SizedBox(
                                                      height: _height * 0.04,
                                                    ),
                                                    Text(
                                                      '問',
                                                      style: TextStyle(
                                                        fontFamily: 'Murecho',//カスタムフォント
                                                        fontWeight: FontWeight.w300,
                                                        fontSize: 30,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                SizedBox(
                                                  width: _width * 0.04,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),

                                ],
                              ),
                            ],
                          ),
                          SizedBox(
                            height: _height * 0.02,
                          ),
                          Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  ElevatedButton(
                                      child:Align(
                                          alignment: Alignment(0, -0.2),
                                          child: Murecho('削除', 20)
                                      ),
                                      onPressed: () {
                                        showDialog<void>(
                                            context: context,
                                            builder: (_) {
                                              return
                                                QueSaveRemoveDialog(
                                                  myid: widget.myid,
                                                  roomid: widget.roomid,
                                                  queid: widget.queid,
                                                  title: widget.title,
                                                  sub: widget.sub,
                                                );
                                            });
                                      },
                                      style: BlackButtonStyle(_width * 0.45 , _height * 0.07)
                                  ),
                                  SizedBox(
                                    width: _width * 0.02,
                                  ),
                                  ElevatedButton(
                                    child:Align(
                                      alignment: Alignment(0, -0.2),
                                      child: Text(
                                        textAlign: TextAlign.center,
                                        '詳細の確認、作成',
                                        style: TextStyle(
                                          fontFamily: 'Murecho',//カスタムフォント
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                    onPressed: widget.onPressed,
                                    style: ElevatedButton.styleFrom(
                                      fixedSize: Size(
                                        _width * 0.45,
                                        _height * 0.07,
                                      ),
                                      elevation: 9,
                                      foregroundColor: Colors.white, // 文字色変更
                                      backgroundColor: Color.fromRGBO(36, 7, 255, 1), // 背景色変更
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(15), // 角丸設定
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(
                                width: _width * 0.02,
                              ),
                            ],
                          ),
                          SizedBox(
                            height: _height * 0.02,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    width: _width * 0.02,
                  ),
                  SizedBox(
                    height: _height * 0.02,
                  ),
                ],
              ),
            );
          }
  }
//キューイベント(new)
class QNewEvent extends StatefulWidget{

  const QNewEvent({super.key,
    required this.now,
    required this.icon,
    required this.myid,
    required this.roomid,
    required this.queid,
    required this.title,
    required this.startTime,
    required this.timeLimit,
    required this.qCount,
    required this.peopleLimit,
    required this.peopleCount,
    required this.finhand,
    required this.onPressed,
    required this.sub,
    required this.date,
    required this.fin,
  });

  final Timestamp? now;
  final String? icon;
  final String myid;
  final String roomid;
  final String queid;
  final String title;
  final Timestamp? startTime;
  final Timestamp? timeLimit;
  final int? qCount;
  final int? peopleLimit;
  final int? peopleCount;
  final bool? finhand;
  final onPressed;
  final String sub;
  final Timestamp? date;
  final bool? fin;

  @override
  State<QNewEvent> createState() => _QNewEventState();
}
class _QNewEventState extends State<QNewEvent> {
  @override
  Widget build(BuildContext context) {

    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    // --- Null安全対策 ---
    final e = widget.timeLimit?.toDate();
    final s = widget.startTime?.toDate();
    DateTime? now = widget.now?.toDate();
    DateTime nowtime = DateTime.now();

    // isAfterを評価する前に、's'と'now'の両方がnullでないことを確認
    final bool isStartTimeInTheFuture = s != null && now != null && s.isAfter(now);
    // --- Null安全対策 終了 ---

    return ChangeNotifierProvider<StockEventModel>(
      create:(_) => StockEventModel(
          myid:widget.myid,roomid: widget.roomid,queid: widget.queid)
        ..NowCheck(),
      child: Consumer<StockEventModel>(
          builder: (context, model, child) {
            // --- Null安全対策 ---
            bool isTimeValid = e != null && e.isAfter(nowtime);
            return Visibility(
                visible:
                model.myNowBool != true &&
                    (widget.startTime == widget.timeLimit || isTimeValid) && widget.finhand == false,
                // --- Null安全対策 終了 ---
                child:
                Container(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: _width * 0.02,
                          ),
                          //アイコンの円
                          Column(
                            children: [
                              SizedBox(
                                height: 65,
                                width: 65,
                                child:
                                widget.icon != '' && widget.icon != null ?
                                CircleAvatar(
                                  radius: 40,
                                  backgroundColor: Colors.white,
                                  backgroundImage: NetworkImage('${widget.icon!}'),
                                ) :
                                Icon(
                                  Icons.account_circle,
                                  color: Colors.grey,
                                  size: 65,
                                ),
                              ),
                              SizedBox(
                                height: _height * 0.03,
                              ),
                            ],
                          ),
                          SizedBox(
                            width: _width * 0.02,
                          ),
                          //イベント内容
                          Expanded(
                            child: Stack(
                              children: [
                                //キューの内容
                                Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: Color.fromRGBO(36, 7, 255, 1),
                                      width: 3,
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child:Column(
                                    children: [
                                      SizedBox(
                                        height: _height * 0.01,
                                      ),
                                      //キュー
                                      Column(
                                        children: [
                                          //キュータイトル
                                          Row(
                                            children: [
                                              SizedBox(
                                                width: _width * 0.02,
                                              ),
                                              Expanded(
                                                child: Container(
                                                  alignment: Alignment.topCenter,
                                                  child: Text(
                                                    textAlign: TextAlign.left,
                                                    widget.title,
                                                    style: TextStyle(
                                                      fontFamily: 'Murecho',//カスタムフォント
                                                      fontWeight: FontWeight.w400,
                                                      fontSize: 20,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              SizedBox(
                                                height: _height * 0.02,
                                              ),
                                            ],
                                          ),
                                          SizedBox(
                                            height: _height * 0.02,
                                          ),
                                          //キュー内容
                                          Padding(
                                            padding: const EdgeInsets.all(4.0),
                                            child: Row(
                                              children: [
                                                //キュー内容
                                                Expanded(
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      border: Border.all(
                                                        color: Colors.grey,
                                                        width: 1,
                                                      ),
                                                      borderRadius: BorderRadius.circular(20),
                                                    ),
                                                    child:Padding(
                                                      padding: const EdgeInsets.all(8.0),
                                                      child: Row(
                                                        mainAxisAlignment: MainAxisAlignment.center,
                                                        children: [
                                                          //回答期限、回答人数
                                                          Container(
                                                            child: Column(
                                                              children: [
                                                                Text(
                                                                  textAlign: TextAlign.left,
                                                                  '回答期限',
                                                                  style: TextStyle(
                                                                    fontFamily: 'Murecho',//カスタムフォント
                                                                    fontWeight: FontWeight.w400,
                                                                    fontSize: 20,
                                                                  ),
                                                                ),
                                                                Text(
                                                                  textAlign: TextAlign.left,
                                                                  widget.timeLimit == widget.startTime ?
                                                                  '指定なし' :
                                                                  e != null ? '${e.year}/${e.month}/${e.day} ${e.hour.toString().padLeft(2, '0')}:${e.minute.toString().padLeft(2, '0')}' : '取得中...',
                                                                  style: TextStyle(
                                                                    fontFamily: 'Murecho',//カスタムフォント
                                                                    fontWeight: FontWeight.w400,
                                                                    fontSize: 20,
                                                                  ),
                                                                ),
                                                                SizedBox(
                                                                  height: _height * 0.01,
                                                                ),
                                                                Text(
                                                                  textAlign: TextAlign.left,
                                                                  '回答人数',
                                                                  style: TextStyle(
                                                                    fontFamily: 'Murecho',//カスタムフォント
                                                                    fontWeight: FontWeight.w400,
                                                                    fontSize: 20,
                                                                  ),
                                                                ),
                                                                Text(
                                                                  textAlign: TextAlign.left,
                                                                  widget.peopleLimit == 0 ?
                                                                  '${widget.peopleCount ?? 0}人' :
                                                                  '${widget.peopleCount ?? 0}/${widget.peopleLimit}人',
                                                                  style: TextStyle(
                                                                    fontFamily: 'Murecho',//カスタムフォント
                                                                    fontWeight: FontWeight.w400,
                                                                    fontSize: 20,
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                          //問題数
                                                          Expanded(
                                                            child: Row(
                                                              mainAxisAlignment: MainAxisAlignment.end,
                                                              children: [
                                                                Flexible(
                                                                  child: Text(
                                                                    overflow: TextOverflow.ellipsis,
                                                                    textAlign: TextAlign.center,
                                                                    '${widget.qCount ?? ''}',
                                                                    style: TextStyle(
                                                                      fontFamily: 'Murecho',//カスタムフォント
                                                                      fontWeight: FontWeight.w300,
                                                                      fontSize: 70,
                                                                    ),
                                                                  ),
                                                                ),
                                                                SizedBox(
                                                                  width: _width * 0.04,
                                                                ),
                                                                Column(
                                                                  children: [
                                                                    SizedBox(
                                                                      height: _height * 0.04,
                                                                    ),
                                                                    Text(
                                                                      '問',
                                                                      style: TextStyle(
                                                                        fontFamily: 'Murecho',//カスタムフォント
                                                                        fontWeight: FontWeight.w300,
                                                                        fontSize: 30,
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          //new att fin
                                          Padding(
                                            padding: const EdgeInsets.all(4.0),
                                            child: Row(
                                              children: [
                                                //キュー内容
                                                Expanded(
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      border: Border.all(
                                                        color: Colors.grey,
                                                        width: 1,
                                                      ),
                                                      borderRadius: BorderRadius.circular(15),
                                                    ),
                                                    child:Padding(
                                                      padding: const EdgeInsets.all(8.0),
                                                      child: Row(
                                                        mainAxisAlignment: MainAxisAlignment.center,
                                                        children: [
                                                          //回答期限、回答人数
                                                          Row(
                                                            children: [
                                                              Text(
                                                                textAlign: TextAlign.left,
                                                                'New',
                                                                style: TextStyle(
                                                                  fontFamily: 'Murecho',//カスタムフォント
                                                                  fontWeight: FontWeight.w500,
                                                                  fontSize: 25,
                                                                  color: Color.fromRGBO(36, 7, 255, 1),
                                                                ),
                                                              ),
                                                              SizedBox(
                                                                  width: _width * 0.1
                                                              ),
                                                              Text(
                                                                textAlign: TextAlign.left,
                                                                'Att',
                                                                style: TextStyle(
                                                                  fontFamily: 'Murecho',//カスタムフォント
                                                                  fontWeight: FontWeight.w400,
                                                                  fontSize: 20,
                                                                  color: Colors.grey,
                                                                ),
                                                              ),
                                                              SizedBox(
                                                                width: _width * 0.1,
                                                              ),
                                                              Text(
                                                                textAlign: TextAlign.left,
                                                                'Fin',
                                                                style: TextStyle(
                                                                  fontFamily: 'Murecho',//カスタムフォント
                                                                  fontWeight: FontWeight.w400,
                                                                  fontSize: 20,
                                                                  color: Colors.grey,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(
                                        height: _height * 0.02,
                                      ),
                                      //濃い青色のボタン
                                      Container(
                                        alignment: Alignment.center,
                                        child: ElevatedButton(
                                          child:Align(
                                            alignment: Alignment(0, -0.2),
                                            child: Text(
                                              textAlign: TextAlign.center,
                                              // --- Null安全対策 ---
                                              (widget.peopleLimit != 0 && widget.peopleLimit != null && widget.peopleCount != null && widget.peopleCount! >= widget.peopleLimit!) ?
                                              '定員に達しました' :
                                              isStartTimeInTheFuture ?
                                              '${s?.year}/${s?.month}/${s?.day} ${s?.hour.toString().padLeft(2, '0')}:${s?.minute.toString().padLeft(2, '0')}\n回答開始' :
                                              '詳細を確認、回答',
                                              // --- Null安全対策 終了 ---
                                              style: TextStyle(
                                                fontFamily: 'Murecho',//カスタムフォント
                                                fontWeight: FontWeight.w700,
                                                fontSize: 25,
                                              ),
                                            ),
                                          ),
                                          // --- Null安全対策 ---
                                          onPressed:
                                          (widget.peopleLimit != 0 && widget.peopleLimit != null && widget.peopleCount != null && widget.peopleCount! >= widget.peopleLimit!) || isStartTimeInTheFuture
                                              ? null : widget.onPressed,
                                          // --- Null安全対策 終了 ---
                                          style: ElevatedButton.styleFrom(
                                            fixedSize:isStartTimeInTheFuture ?
                                            Size(
                                              _width * 0.73,
                                              _height * 0.07,
                                            ) :
                                            Size(
                                              _width * 0.73,
                                              _height * 0.07,
                                            ),
                                            elevation: 9,
                                            foregroundColor: Colors.white, // 文字色変更
                                            backgroundColor: Color.fromRGBO(36, 7, 255, 1), // 背景色変更
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(15), // 角丸設定
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        height: _height * 0.02,
                                      ),
                                      Text(
                                        textAlign: TextAlign.left,
                                        // --- Null安全対策 ---
                                        widget.date != null ?
                                        '更新日：'
                                            '${widget.date!.toDate().year}/'
                                            '${widget.date!.toDate().month}/'
                                            '${widget.date!.toDate().day}　'
                                            '${widget.date!.toDate().hour.toString().padLeft(2, '0')}:'
                                            '${widget.date!.toDate().minute.toString().padLeft(2, '0')}' : '',
                                        // --- Null安全対策 終了 ---
                                        style: TextStyle(
                                          fontFamily: 'Murecho',//カスタムフォント
                                          fontWeight: FontWeight.w400,
                                          fontSize: 20,
                                        ),
                                      ),
                                      SizedBox(
                                        height: _height * 0.02,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: _width * 0.02,
                          ),
                        ],
                      ),
                    ],
                  ),
                )
            );
          }
      ),
    );
  }
}

class QNewOwnerEvent extends StatefulWidget{

  const QNewOwnerEvent({super.key,
    required this.now,
    required this.icon,
    required this.ownerBool,
    required this.myid,
    required this.roomid,
    required this.queid,
    required this.title,
    required this.startTime,
    required this.timeLimit,
    required this.qCount,
    required this.peopleLimit,
    required this.peopleCount,
    required this.finhand,
    required this.onPressed,
    required this.ownerOnPressed,
    required this.sub,
    required this.date,
    required this.fin,
  });

  final Timestamp? now;
  final String? icon;
  final bool ownerBool;
  final String myid;
  final String roomid;
  final String queid;
  final String title;
  final Timestamp? startTime;
  final Timestamp? timeLimit;
  final int? qCount;
  final int? peopleLimit;
  final int? peopleCount;
  final bool? finhand;
  final onPressed;
  final ownerOnPressed;
  final String sub;
  final Timestamp? date;
  final bool? fin;

  @override
  State<QNewOwnerEvent> createState() => _QNewOwnerEventState();
}
class _QNewOwnerEventState extends State<QNewOwnerEvent> {
  @override
  Widget build(BuildContext context) {

    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    // --- Null安全対策 ---
    final e = widget.timeLimit?.toDate();
    final s = widget.startTime?.toDate();
    DateTime nowtime = DateTime.now();

    final bool isStartTimeInTheFuture = s != null && s.isAfter(nowtime);
    // --- Null安全対策 終了 ---
          return Visibility(
              visible: (widget.startTime == widget.timeLimit || (e != null && e.isAfter(nowtime))) && widget.finhand == false,
              child:
              Container(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: _width * 0.02,
                        ),
                        //アイコンの円
                        Column(
                          children: [
                            SizedBox(
                              height: 65,
                              width: 65,
                              child:
                              widget.icon != '' && widget.icon != null ?
                              CircleAvatar(
                                radius: 40,
                                backgroundColor: Colors.white,
                                backgroundImage: NetworkImage('${widget.icon!}'),
                              ) :
                              Icon(
                                Icons.account_circle,
                                color: Colors.grey,
                                size: 65,
                              ),
                            ),
                            SizedBox(
                              height: _height * 0.03,
                            ),
                          ],
                        ),
                        SizedBox(
                          width: _width * 0.02,
                        ),
                        //イベント内容
                        Expanded(
                          child: Stack(
                            children: [
                              //キューの内容
                              Container(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: Color.fromRGBO(36, 7, 255, 1),
                                    width: 3,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child:Column(
                                  children: [
                                    SizedBox(
                                      height: _height * 0.01,
                                    ),
                                    //キュー
                                    Column(
                                      children: [
                                        //キュータイトル
                                        Row(
                                          children: [
                                            SizedBox(
                                              width: _width * 0.02,
                                            ),
                                            Expanded(
                                              child: Container(
                                                alignment: Alignment.topCenter,
                                                child: Text(
                                                  textAlign: TextAlign.left,
                                                  widget.title,
                                                  style: TextStyle(
                                                    fontFamily: 'Murecho',//カスタムフォント
                                                    fontWeight: FontWeight.w400,
                                                    fontSize: 20,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            SizedBox(
                                              height: _height * 0.02,
                                            ),
                                          ],
                                        ),
                                        SizedBox(
                                          height: _height * 0.02,
                                        ),
                                        //キュー内容
                                        Padding(
                                          padding: const EdgeInsets.all(4.0),
                                          child: Row(
                                            children: [
                                              //キュー内容
                                              Expanded(
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    border: Border.all(
                                                      color: Colors.grey,
                                                      width: 1,
                                                    ),
                                                    borderRadius: BorderRadius.circular(20),
                                                  ),
                                                  child:Padding(
                                                    padding: const EdgeInsets.all(8.0),
                                                    child: Row(
                                                      mainAxisAlignment: MainAxisAlignment.center,
                                                      children: [
                                                        //回答期限、回答人数
                                                        Container(
                                                          child: Column(
                                                            children: [
                                                              Text(
                                                                textAlign: TextAlign.left,
                                                                '回答期限',
                                                                style: TextStyle(
                                                                  fontFamily: 'Murecho',//カスタムフォント
                                                                  fontWeight: FontWeight.w400,
                                                                  fontSize: 20,
                                                                ),
                                                              ),
                                                              Text(
                                                                textAlign: TextAlign.left,
                                                                widget.timeLimit == widget.startTime ?
                                                                '指定なし' :
                                                                e != null ? '${e.year}/${e.month}/${e.day} ${e.hour.toString().padLeft(2, '0')}:${e.minute.toString().padLeft(2, '0')}' : '取得中...',
                                                                style: TextStyle(
                                                                  fontFamily: 'Murecho',//カスタムフォント
                                                                  fontWeight: FontWeight.w400,
                                                                  fontSize: 20,
                                                                ),
                                                              ),
                                                              SizedBox(
                                                                height: _height * 0.01,
                                                              ),
                                                              Text(
                                                                textAlign: TextAlign.left,
                                                                '回答人数',
                                                                style: TextStyle(
                                                                  fontFamily: 'Murecho',//カスタムフォント
                                                                  fontWeight: FontWeight.w400,
                                                                  fontSize: 20,
                                                                ),
                                                              ),
                                                              Text(
                                                                textAlign: TextAlign.left,
                                                                widget.peopleLimit == 0 ?
                                                                '${widget.peopleCount ?? 0}人' :
                                                                '${widget.peopleCount ?? 0}/${widget.peopleLimit}人',
                                                                style: TextStyle(
                                                                  fontFamily: 'Murecho',//カスタムフォント
                                                                  fontWeight: FontWeight.w400,
                                                                  fontSize: 20,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        //問題数
                                                        Expanded(
                                                          child: Row(
                                                            mainAxisAlignment: MainAxisAlignment.end,
                                                            children: [
                                                              Flexible(
                                                                child: Text(
                                                                  overflow: TextOverflow.ellipsis,
                                                                  textAlign: TextAlign.center,
                                                                  '${widget.qCount ?? ''}',
                                                                  style: TextStyle(
                                                                    fontFamily: 'Murecho',//カスタムフォント
                                                                    fontWeight: FontWeight.w300,
                                                                    fontSize: 70,
                                                                  ),
                                                                ),
                                                              ),
                                                              SizedBox(
                                                                width: _width * 0.04,
                                                              ),
                                                              Column(
                                                                children: [
                                                                  SizedBox(
                                                                    height: _height * 0.04,
                                                                  ),
                                                                  Text(
                                                                    '問',
                                                                    style: TextStyle(
                                                                      fontFamily: 'Murecho',//カスタムフォント
                                                                      fontWeight: FontWeight.w300,
                                                                      fontSize: 30,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        //new att fin
                                        Padding(
                                          padding: const EdgeInsets.all(4.0),
                                          child: Row(
                                            children: [
                                              //キュー内容
                                              Expanded(
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    border: Border.all(
                                                      color: Colors.grey,
                                                      width: 1,
                                                    ),
                                                    borderRadius: BorderRadius.circular(15),
                                                  ),
                                                  child:Padding(
                                                    padding: const EdgeInsets.all(8.0),
                                                    child: Row(
                                                      mainAxisAlignment: MainAxisAlignment.center,
                                                      children: [
                                                        //回答期限、回答人数
                                                        Row(
                                                          children: [
                                                            Text(
                                                              textAlign: TextAlign.left,
                                                              'New',
                                                              style: TextStyle(
                                                                fontFamily: 'Murecho',//カスタムフォント
                                                                fontWeight: FontWeight.w500,
                                                                fontSize: 25,
                                                                color: Color.fromRGBO(36, 7, 255, 1),
                                                              ),
                                                            ),
                                                            SizedBox(
                                                                width: _width * 0.1
                                                            ),
                                                            Text(
                                                              textAlign: TextAlign.left,
                                                              'Att',
                                                              style: TextStyle(
                                                                fontFamily: 'Murecho',//カスタムフォント
                                                                fontWeight: FontWeight.w400,
                                                                fontSize: 20,
                                                                color: Colors.grey,
                                                              ),
                                                            ),
                                                            SizedBox(
                                                              width: _width * 0.1,
                                                            ),
                                                            Text(
                                                              textAlign: TextAlign.left,
                                                              'Fin',
                                                              style: TextStyle(
                                                                fontFamily: 'Murecho',//カスタムフォント
                                                                fontWeight: FontWeight.w400,
                                                                fontSize: 20,
                                                                color: Colors.grey,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(
                                      height: _height * 0.02,
                                    ),
                                    //濃い青色のボタン
                                    Container(
                                      alignment: Alignment.center,
                                      child: ElevatedButton(
                                        child:Align(
                                          alignment: Alignment(0, -0.2),
                                          child: Text(
                                            textAlign: TextAlign.center,
                                            // --- Null安全対策 ---
                                            (widget.peopleLimit != 0 && widget.peopleLimit != null && widget.peopleCount != null && widget.peopleCount! >= widget.peopleLimit!) ?
                                            '定員に達しました' :
                                            isStartTimeInTheFuture ?
                                            '${s?.year}/${s?.month}/${s?.day} ${s?.hour.toString().padLeft(2, '0')}:${s?.minute.toString().padLeft(2, '0')}\n回答開始' :
                                            '詳細を確認、回答',
                                            // --- Null安全対策 終了 ---
                                            style: TextStyle(
                                              fontFamily: 'Murecho',//カスタムフォント
                                              fontWeight: FontWeight.w700,
                                              fontSize: 25,
                                            ),
                                          ),
                                        ),
                                        // --- Null安全対策 ---
                                        onPressed:
                                        (widget.peopleLimit != 0 && widget.peopleLimit != null && widget.peopleCount != null && widget.peopleCount! >= widget.peopleLimit!) || isStartTimeInTheFuture
                                            ? null : widget.onPressed,
                                        // --- Null安全対策 終了 ---
                                        style: ElevatedButton.styleFrom(
                                          fixedSize:isStartTimeInTheFuture ?
                                          Size(
                                            _width * 0.73,
                                            _height * 0.07,
                                          ) :
                                          Size(
                                            _width * 0.73,
                                            _height * 0.07,
                                          ),
                                          elevation: 9,
                                          foregroundColor: Colors.white, // 文字色変更
                                          backgroundColor: Color.fromRGBO(36, 7, 255, 1), // 背景色変更
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(15), // 角丸設定
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      height: _height * 0.02,
                                    ),
                                    SizedBox(
                                      width: _width * 0.02,
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child:
                                      ElevatedButton(
                                          child:Align(
                                              alignment: Alignment(0, -0.2),
                                              child: Murecho('回答状況を確認、削除', 20)
                                          ),
                                          onPressed: widget.ownerOnPressed,
                                          style: BlueReverseButtonStyle(_width * 0.95 , _height * 0.07)
                                      ),
                                    ),
                                    Text(
                                      textAlign: TextAlign.left,
                                      // --- Null安全対策 ---
                                      widget.date != null ?
                                      '更新日：'
                                          '${widget.date!.toDate().year}/'
                                          '${widget.date!.toDate().month}/'
                                          '${widget.date!.toDate().day}　'
                                          '${widget.date!.toDate().hour.toString().padLeft(2, '0')}:'
                                          '${widget.date!.toDate().minute.toString().padLeft(2, '0')}' : '',
                                      // --- Null安全対策 終了 ---
                                      style: TextStyle(
                                        fontFamily: 'Murecho',//カスタムフォント
                                        fontWeight: FontWeight.w400,
                                        fontSize: 20,
                                      ),
                                    ),
                                    SizedBox(
                                      height: _height * 0.02,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: _width * 0.02,
                        ),
                      ],
                    ),
                  ],
                ),
              )
          );

  }
}


class QNewPreEvent extends StatefulWidget{

  const QNewPreEvent({super.key,
    required this.icon,
    required this.ownerBool,
    required this.myid,
    required this.roomid,
    required this.queid,
    required this.title,
    required this.startTime,
    required this.timeLimit,
    required this.qCount,
    required this.peopleLimit,
    required this.peopleCount,
    required this.finhand,
    required this.onPressed,
    required this.sub,
    required this.fin,
    required this.myname,
  });

  final String? icon;
  final bool ownerBool;
  final String myid;
  final String roomid;
  final String queid;
  final String title;
  final DateTime? startTime;
  final DateTime? timeLimit;
  final int? qCount;
  final int peopleLimit;
  final int peopleCount;
  final bool? finhand;
  final onPressed;
  final String sub;
  final bool? fin;
  final String? myname;

  @override
  State<QNewPreEvent> createState() => _QNewPreEventState();
}
class _QNewPreEventState extends State<QNewPreEvent> {
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    DateTime nowtime = DateTime.now();
    Timestamp timeLimit = Timestamp.fromDate(widget.timeLimit!);
    Timestamp startTime = Timestamp.fromDate(widget.startTime!);
    final e = widget.timeLimit;
    final s = widget.startTime;
    return ChangeNotifierProvider<StockEventModel>.value(
      value: StockEventModel(
          myid:widget.myid,roomid: widget.roomid,queid: widget.queid)
        ..NowCheck(),
      child: Consumer<StockEventModel>(
          builder: (context, model, child) {
          return Visibility(
            visible:
            model.myNowBool != true &&
                (widget.startTime == widget.timeLimit ||
                    e!.isAfter(nowtime) == true) && widget.finhand == false,
            child:
            Container(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: _width * 0.02,
                      ),
                      //アイコンの円
                      Column(
                        children: [
                          SizedBox(
                            height: 65,
                            width: 65,
                            child:
                            widget.icon != '' && widget.icon != null ?
                            CircleAvatar(
                              radius: 40,
                              backgroundColor: Colors.white,
                              backgroundImage: NetworkImage('${widget.icon!}'),
                            ) :
                            Icon(
                              Icons.account_circle,
                              color: Colors.grey,
                              size: 65,
                            ),
                          ),
                          SizedBox(
                            height: _height * 0.03,
                          ),
                        ],
                      ),
                      SizedBox(
                        width: _width * 0.02,
                      ),
                      //イベント内容
                      Expanded(
                        child: Stack(
                          children: [
                            //キューの内容
                            Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Color.fromRGBO(36, 7, 255, 1),
                                  width: 3,
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child:Column(
                                children: [
                                  SizedBox(
                                    height: _height * 0.01,
                                  ),
                                  //キュー
                                  Column(
                                    children: [
                                      //キュータイトル
                                      Row(
                                        children: [
                                          SizedBox(
                                            width: _width * 0.02,
                                          ),
                                          Expanded(
                                            child: Container(
                                              alignment: Alignment.topCenter,
                                              child: Text(
                                                textAlign: TextAlign.left,
                                                widget.title,
                                                style: TextStyle(
                                                  fontFamily: 'Murecho',//カスタムフォント
                                                  fontWeight: FontWeight.w400,
                                                  fontSize: 20,
                                                ),
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            height: _height * 0.02,
                                          ),
                                        ],
                                      ),
                                      SizedBox(
                                        height: _height * 0.02,
                                      ),
                                      //キュー内容
                                      Row(
                                        children: [
                                          SizedBox(
                                            width: _width * 0.04,
                                          ),
                                          //キュー内容
                                          Expanded(
                                            child: Container(
                                              child:Row(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  //回答期限、回答人数
                                                  Container(
                                                    child: Column(
                                                      children: [
                                                        Text(
                                                          textAlign: TextAlign.left,
                                                          '回答期限',
                                                          style: TextStyle(
                                                            fontFamily: 'Murecho',//カスタムフォント
                                                            fontWeight: FontWeight.w400,
                                                            fontSize: 20,
                                                          ),
                                                        ),
                                                        Text(
                                                          textAlign: TextAlign.left,
                                                          widget.timeLimit == widget.startTime ?
                                                          '指定なし' :
                                                          '${e!.year}/${e.month}/${e.day} ${e.hour}:${e.minute}',
                                                          style: TextStyle(
                                                            fontFamily: 'Murecho',//カスタムフォント
                                                            fontWeight: FontWeight.w400,
                                                            fontSize: 20,
                                                          ),
                                                        ),
                                                        SizedBox(
                                                          height: _height * 0.01,
                                                        ),
                                                        Text(
                                                          textAlign: TextAlign.left,
                                                          '回答人数',
                                                          style: TextStyle(
                                                            fontFamily: 'Murecho',//カスタムフォント
                                                            fontWeight: FontWeight.w400,
                                                            fontSize: 20,
                                                          ),
                                                        ),
                                                        Text(
                                                          textAlign: TextAlign.left,
                                                          widget.peopleLimit == 0 ?
                                                          '${widget.peopleCount}人' :
                                                          '${widget.peopleCount}/${widget.peopleLimit}人',
                                                          style: TextStyle(
                                                            fontFamily: 'Murecho',//カスタムフォント
                                                            fontWeight: FontWeight.w400,
                                                            fontSize: 20,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  //問題数
                                                  Expanded(
                                                    child: Row(
                                                      mainAxisAlignment: MainAxisAlignment.end,
                                                      children: [
                                                        Flexible(
                                                          child: Text(
                                                            overflow: TextOverflow.ellipsis,
                                                            textAlign: TextAlign.center,
                                                            '${widget.qCount}',
                                                            style: TextStyle(
                                                              fontFamily: 'Murecho',//カスタムフォント
                                                              fontWeight: FontWeight.w300,
                                                              fontSize: 70,
                                                            ),
                                                          ),
                                                        ),
                                                        SizedBox(
                                                          width: _width * 0.04,
                                                        ),
                                                        Column(
                                                          children: [
                                                            SizedBox(
                                                              height: _height * 0.04,
                                                            ),
                                                            Text(
                                                              '問',
                                                              style: TextStyle(
                                                                fontFamily: 'Murecho',//カスタムフォント
                                                                fontWeight: FontWeight.w300,
                                                                fontSize: 30,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                        SizedBox(
                                                          width: _width * 0.04,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),

                                        ],
                                      ),
                                    ],
                                  ),
                                  SizedBox(
                                    height: _height * 0.02,
                                  ),
                                  //濃い青色のボタン
                                  Container(
                                    alignment: Alignment.center,
                                    child: ElevatedButton(
                                      child:Align(
                                        alignment: Alignment(0, -0.2),
                                        child: Text(
                                          textAlign: TextAlign.center,
                                          widget.peopleLimit != 0 ?
                                          widget.peopleCount >= widget.peopleLimit ?
                                          '定員に達しました' :
                                          s?.isAfter(nowtime) == true ?
                                          '${s?.year}/${s?.month}/${s?.day} ${s?.hour}:${s?.minute}\n回答開始' :
                                          '詳細を確認、回答':
                                          '詳細を確認、回答',
                                          style: TextStyle(
                                            fontFamily: 'Murecho',//カスタムフォント
                                            fontWeight: FontWeight.w700,
                                            fontSize: 25,
                                          ),
                                        ),
                                      ),
                                      onPressed:
                                          widget.peopleLimit != 0 ?
                                      widget.peopleCount >= widget.peopleLimit
                                          || s?.isAfter(nowtime) == true ?
                                          null :
                                      widget.onPressed : widget.onPressed,
                                      style: ElevatedButton.styleFrom(
                                        fixedSize:s?.isAfter(nowtime) == true ?
                                        Size(
                                          _width * 0.75,
                                          _height * 0.06,
                                        ) :
                                        Size(
                                          _width * 0.75,
                                          _height * 0.06,
                                        ),
                                        elevation: 9,
                                        foregroundColor: Colors.white, // 文字色変更
                                        backgroundColor: Color.fromRGBO(36, 7, 255, 1), // 背景色変更
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(15), // 角丸設定
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    height: _height * 0.02,
                                  ),
                                  SizedBox(
                                    width: _width * 0.02,
                                  ),
                                  Visibility(
                                    visible: widget.ownerBool == true,
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child:
                                      ElevatedButton(
                                          child:Align(
                                              alignment: Alignment(0, -0.2),
                                              child: Murecho('回答状況を確認、削除', 20)
                                          ),
                                          onPressed: () async {
                                            await pushScreen<dynamic>(
                                              context,
                                              screen: OwnerCheckPage(
                                                peopleLimit: widget.peopleLimit,
                                                peopleCount: widget.peopleCount,
                                                myid: widget.myid,
                                                roomid: widget.roomid,
                                                queid: widget.queid,
                                                title: widget.title,
                                                sub: widget.sub,
                                                startTime: startTime,
                                                timeLimit: timeLimit,
                                                finhand: widget.finhand,
                                                myname: widget.myname,
                                              ),
                                              withNavBar: false,
                                            );
                                          },
                                          style: BlueReverseButtonStyle(_width * 0.95 , _height * 0.07)
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: _width * 0.02,
                      ),
                    ],
                  ),
                  SizedBox(
                    height: _height * 0.02,
                  ),
                ],
              ),
            )
          );
        }
      ),
    );
  }
}


class QNowEvent extends StatefulWidget{

  const QNowEvent({super.key,
    required this.icon,
    required this.peopleLimit,
    required this.peopleCount,
    required this.myid,
    required this.roomid,
    required this.queid,
    required this.title,
    required this.sub,
    required this.startTime,
    required this.timeLimit,
    required this.qCount,
    required this.finhand,
    required this.onPressed,
    required this.date,
    required this.fin,
  });

  final String? icon;
  final int? peopleLimit;
  final int? peopleCount;
  final String myid;
  final String roomid;
  final String queid;
  final String title;
  final String sub;
  final Timestamp? startTime;
  final Timestamp? timeLimit;
  final int? qCount;
  final bool? finhand;
  final onPressed;
  final Timestamp? date;
  final bool? fin;

  @override
  State<QNowEvent> createState() => _QNowEventState();
}
class _QNowEventState extends State<QNowEvent> {
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    // --- Null安全対策 ---
    final e = widget.timeLimit?.toDate();
    DateTime nowtime = DateTime.now();
    // --- Null安全対策 終了 ---

    return ChangeNotifierProvider<StockEventModel>.value(
      value: StockEventModel(
          myid: widget.myid,
          roomid: widget.roomid,
          queid: widget.queid)..NewCheck(
          widget.finhand),
      child: Consumer<StockEventModel>(
          builder: (context, model, child) {
            // --- Null安全対策 ---
            bool isTimeValid = e != null && e.isAfter(nowtime);
            return Visibility(
              visible:
              model.myNewBool != true &&
                  (widget.startTime == widget.timeLimit || isTimeValid) && widget.finhand == false,
              // --- Null安全対策 終了 ---
              child: Container(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: _width * 0.02,
                        ),
                        //アイコンの円
                        Column(
                          children: [
                            SizedBox(
                              height: 65,
                              width: 65,
                              child:
                              widget.icon != '' && widget.icon != null ?
                              CircleAvatar(
                                radius: 40,
                                backgroundColor: Colors.white,
                                backgroundImage: NetworkImage('${widget.icon!}'),
                              ) :
                              Icon(
                                Icons.account_circle,
                                color: Colors.grey,
                                size: 65,
                              ),
                            ),
                            SizedBox(
                              height: _height * 0.03,
                            ),
                          ],
                        ),
                        SizedBox(
                          width: _width * 0.02,
                        ),
                        //イベント内容
                        Expanded(
                          child: Stack(
                            children: [
                              //イベント枠
                              Container(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: Color.fromRGBO(36, 7, 255, 1),
                                    width: 3,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child:Column(
                                  children: [
                                    SizedBox(
                                      height: _height * 0.01,
                                    ),
                                    //キュー
                                    Column(
                                      children: [
                                        //キュータイトル
                                        Row(
                                          children: [
                                            SizedBox(
                                              width: _width * 0.02,
                                            ),
                                            Expanded(
                                              child: Container(
                                                alignment: Alignment.topCenter,
                                                child: Text(
                                                  textAlign: TextAlign.left,
                                                  widget.title,
                                                  style: TextStyle(
                                                    fontFamily: 'Murecho',//カスタムフォント
                                                    fontWeight: FontWeight.w400,
                                                    fontSize: 20,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            SizedBox(
                                              height: _height * 0.02,
                                            ),
                                          ],
                                        ),
                                        SizedBox(
                                          height: _height * 0.02,
                                        ),
                                        //キュー内容
                                        Padding(
                                          padding: const EdgeInsets.all(4.0),
                                          child: Row(
                                            children: [
                                              //キュー内容
                                              Expanded(
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    border: Border.all(
                                                      color: Colors.grey,
                                                      width: 1,
                                                    ),
                                                    borderRadius: BorderRadius.circular(20),
                                                  ),
                                                  child:Padding(
                                                    padding: const EdgeInsets.all(8.0),
                                                    child: Row(
                                                      mainAxisAlignment: MainAxisAlignment.center,
                                                      children: [
                                                        //回答期限、回答人数
                                                        Container(
                                                          child: Column(
                                                            children: [
                                                              Text(
                                                                textAlign: TextAlign.left,
                                                                '回答期限',
                                                                style: TextStyle(
                                                                  fontFamily: 'Murecho',//カスタムフォント
                                                                  fontWeight: FontWeight.w400,
                                                                  fontSize: 20,
                                                                ),
                                                              ),
                                                              Text(
                                                                textAlign: TextAlign.left,
                                                                widget.timeLimit == widget.startTime ?
                                                                '指定なし' :
                                                                e != null ? '${e.year}/${e.month}/${e.day} ${e.hour.toString().padLeft(2, '0')}:${e.minute.toString().padLeft(2, '0')}' : '取得中...',
                                                                style: TextStyle(
                                                                  fontFamily: 'Murecho',//カスタムフォント
                                                                  fontWeight: FontWeight.w400,
                                                                  fontSize: 20,
                                                                ),
                                                              ),
                                                              SizedBox(
                                                                height: _height * 0.01,
                                                              ),
                                                              Text(
                                                                textAlign: TextAlign.left,
                                                                '回答人数',
                                                                style: TextStyle(
                                                                  fontFamily: 'Murecho',//カスタムフォント
                                                                  fontWeight: FontWeight.w400,
                                                                  fontSize: 20,
                                                                ),
                                                              ),
                                                              Text(
                                                                textAlign: TextAlign.left,
                                                                widget.peopleLimit == 0 ?
                                                                '${widget.peopleCount ?? 0}人' :
                                                                '${widget.peopleCount ?? 0}/${widget.peopleLimit}人',
                                                                style: TextStyle(
                                                                  fontFamily: 'Murecho',//カスタムフォント
                                                                  fontWeight: FontWeight.w400,
                                                                  fontSize: 20,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        //問題数
                                                        Expanded(
                                                          child: Row(
                                                            mainAxisAlignment: MainAxisAlignment.end,
                                                            children: [
                                                              Flexible(
                                                                child: Text(
                                                                  overflow: TextOverflow.ellipsis,
                                                                  textAlign: TextAlign.center,
                                                                  '${widget.qCount ?? ''}',
                                                                  style: TextStyle(
                                                                    fontFamily: 'Murecho',//カスタムフォント
                                                                    fontWeight: FontWeight.w300,
                                                                    fontSize: 70,
                                                                  ),
                                                                ),
                                                              ),
                                                              SizedBox(
                                                                width: _width * 0.04,
                                                              ),
                                                              Column(
                                                                children: [
                                                                  SizedBox(
                                                                    height: _height * 0.04,
                                                                  ),
                                                                  Text(
                                                                    '問',
                                                                    style: TextStyle(
                                                                      fontFamily: 'Murecho',//カスタムフォント
                                                                      fontWeight: FontWeight.w300,
                                                                      fontSize: 30,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        //new att fin
                                        Padding(
                                          padding: const EdgeInsets.all(4.0),
                                          child: Row(
                                            children: [
                                              //キュー内容
                                              Expanded(
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    border: Border.all(
                                                      color: Colors.grey,
                                                      width: 1,
                                                    ),
                                                    borderRadius: BorderRadius.circular(15),
                                                  ),
                                                  child:Padding(
                                                    padding: const EdgeInsets.all(8.0),
                                                    child: Row(
                                                      mainAxisAlignment: MainAxisAlignment.center,
                                                      children: [
                                                        //回答期限、回答人数
                                                        Row(
                                                          children: [
                                                            Text(
                                                              textAlign: TextAlign.left,
                                                              'New',
                                                              style: TextStyle(
                                                                fontFamily: 'Murecho',//カスタムフォント
                                                                fontWeight: FontWeight.w400,
                                                                fontSize: 20,
                                                                color: Colors.grey,
                                                              ),
                                                            ),
                                                            SizedBox(
                                                                width: _width * 0.1
                                                            ),
                                                            Text(
                                                              textAlign: TextAlign.left,
                                                              'Att',
                                                              style: TextStyle(
                                                                fontFamily: 'Murecho',//カスタムフォント
                                                                fontWeight: FontWeight.w500,
                                                                fontSize: 25,
                                                                color: Color.fromRGBO(36, 7, 255, 1),
                                                              ),
                                                            ),
                                                            SizedBox(
                                                              width: _width * 0.1,
                                                            ),
                                                            Text(
                                                              textAlign: TextAlign.left,
                                                              'Fin',
                                                              style: TextStyle(
                                                                fontFamily: 'Murecho',//カスタムフォント
                                                                fontWeight: FontWeight.w400,
                                                                fontSize: 20,
                                                                color: Colors.grey,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    Column(
                                      children: [
                                        //濃い青色のボタン
                                        Column(
                                          children: [
                                            Container(
                                              alignment: Alignment.center,
                                              child: ElevatedButton(
                                                child:Align(
                                                  alignment: Alignment(0, -0.2),
                                                  child: Text(
                                                    textAlign: TextAlign.center,
                                                    '回答の確認、編集',
                                                    style: TextStyle(
                                                      fontFamily: 'Murecho',//カスタムフォント
                                                      fontWeight: FontWeight.w700,
                                                      fontSize: 25,
                                                    ),
                                                  ),
                                                ),
                                                onPressed: widget.onPressed,
                                                style: ElevatedButton.styleFrom(
                                                  fixedSize: Size(
                                                    _width * 0.73,
                                                    _height * 0.07,
                                                  ),
                                                  elevation: 9,
                                                  foregroundColor: Colors.white, // 文字色変更
                                                  backgroundColor: Color.fromRGBO(36, 7, 255, 1), // 背景色変更
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(15), // 角丸設定
                                                  ),
                                                ),
                                              ),
                                            ),
                                            SizedBox(
                                              height: _height * 0.01,
                                            ),
                                            Text(
                                              textAlign: TextAlign.left,
                                              widget.date == null ? '取得中' :
                                              '更新日：'
                                                  '${widget.date!.toDate().year}/'
                                                  '${widget.date!.toDate().month}/'
                                                  '${widget.date!.toDate().day}　'
                                                  '${widget.date!.toDate().hour.toString().padLeft(2, '0')}:'
                                                  '${widget.date!.toDate().minute.toString().padLeft(2, '0')}',
                                              style: TextStyle(
                                                fontFamily: 'Murecho',//カスタムフォント
                                                fontWeight: FontWeight.w400,
                                                fontSize: 20,
                                              ),
                                            ),
                                          ],
                                        ),

                                      ],
                                    ),
                                    SizedBox(
                                      height: _height * 0.02,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: _width * 0.02,
                        ),
                      ],
                    ),
                    SizedBox(
                      height: _height * 0.02,
                    ),
                  ],
                ),
              ),
            );
          }
      ),
    );
  }
}

class QNowOwnerEvent extends StatefulWidget{

  const QNowOwnerEvent({super.key,
    required this.icon,
    required this.peopleLimit,
    required this.peopleCount,
    required this.myid,
    required this.roomid,
    required this.queid,
    required this.title,
    required this.sub,
    required this.startTime,
    required this.timeLimit,
    required this.qCount,
    required this.finhand,
    required this.onPressed,
    required this.ownerOnPressed,
    required this.date,
    required this.fin,
  });

  final String? icon;
  final int? peopleLimit;
  final int? peopleCount;
  final String myid;
  final String roomid;
  final String queid;
  final String title;
  final String sub;
  final Timestamp? startTime;
  final Timestamp? timeLimit;
  final int? qCount;
  final bool? finhand;
  final VoidCallback onPressed;
  final VoidCallback ownerOnPressed;
  final Timestamp? date;
  final bool? fin;

  @override
  State<QNowOwnerEvent> createState() => _QNowOwnerEventState();
}
class _QNowOwnerEventState extends State<QNowOwnerEvent> {
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    final e = widget.timeLimit?.toDate();
    DateTime nowtime = DateTime.now();

    // このウィジェットは、親から渡されたプロパティに基づいてUIを描画するだけのシンプルなものです。
    // そのため、内部でProviderを呼び出す必要はありません。
    // これがあなたの元の、そして正しい設計です。
    return Visibility(
      visible: widget.finhand == false && (widget.startTime == widget.timeLimit || (e != null && e.isAfter(nowtime))),
      child: Container(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: _width * 0.02,
                ),
                //アイコンの円
                Column(
                  children: [
                    SizedBox(
                      height: 65,
                      width: 65,
                      child:
                      widget.icon != '' && widget.icon != null ?
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.white,
                        backgroundImage: NetworkImage('${widget.icon!}'),
                      ) :
                      Icon(
                        Icons.account_circle,
                        color: Colors.grey,
                        size: 65,
                      ),
                    ),
                    SizedBox(
                      height: _height * 0.03,
                    ),
                  ],
                ),
                SizedBox(
                  width: _width * 0.02,
                ),
                //イベント内容
                Expanded(
                  child: Stack(
                    children: [
                      //イベント枠
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Color.fromRGBO(36, 7, 255, 1),
                            width: 3,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child:Column(
                          children: [
                            SizedBox(
                              height: _height * 0.01,
                            ),
                            //キュー
                            Column(
                              children: [
                                //キュータイトル
                                Row(
                                  children: [
                                    SizedBox(
                                      width: _width * 0.02,
                                    ),
                                    Expanded(
                                      child: Container(
                                        alignment: Alignment.topCenter,
                                        child: Text(
                                          textAlign: TextAlign.left,
                                          widget.title,
                                          style: TextStyle(
                                            fontFamily: 'Murecho',//カスタムフォント
                                            fontWeight: FontWeight.w400,
                                            fontSize: 20,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      height: _height * 0.02,
                                    ),
                                  ],
                                ),
                                SizedBox(
                                  height: _height * 0.02,
                                ),
                                //キュー内容
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Row(
                                    children: [
                                      //キュー内容
                                      Expanded(
                                        child: Container(
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: Colors.grey,
                                              width: 1,
                                            ),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child:Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                //回答期限、回答人数
                                                Container(
                                                  child: Column(
                                                    children: [
                                                      Text(
                                                        textAlign: TextAlign.left,
                                                        '回答期限',
                                                        style: TextStyle(
                                                          fontFamily: 'Murecho',//カスタムフォント
                                                          fontWeight: FontWeight.w400,
                                                          fontSize: 20,
                                                        ),
                                                      ),
                                                      Text(
                                                        textAlign: TextAlign.left,
                                                        widget.timeLimit == widget.startTime ?
                                                        '指定なし' :
                                                        e != null ? '${e.year}/${e.month}/${e.day} ${e.hour.toString().padLeft(2, '0')}:${e.minute.toString().padLeft(2, '0')}' : '取得中...',
                                                        style: TextStyle(
                                                          fontFamily: 'Murecho',//カスタムフォント
                                                          fontWeight: FontWeight.w400,
                                                          fontSize: 20,
                                                        ),
                                                      ),
                                                      SizedBox(
                                                        height: _height * 0.01,
                                                      ),
                                                      Text(
                                                        textAlign: TextAlign.left,
                                                        '回答人数',
                                                        style: TextStyle(
                                                          fontFamily: 'Murecho',//カスタムフォント
                                                          fontWeight: FontWeight.w400,
                                                          fontSize: 20,
                                                        ),
                                                      ),
                                                      Text(
                                                        textAlign: TextAlign.left,
                                                        widget.peopleLimit == 0 ?
                                                        '${widget.peopleCount ?? 0}人' :
                                                        '${widget.peopleCount ?? 0}/${widget.peopleLimit}人',
                                                        style: TextStyle(
                                                          fontFamily: 'Murecho',//カスタムフォント
                                                          fontWeight: FontWeight.w400,
                                                          fontSize: 20,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                //問題数
                                                Expanded(
                                                  child: Row(
                                                    mainAxisAlignment: MainAxisAlignment.end,
                                                    children: [
                                                      Flexible(
                                                        child: Text(
                                                          overflow: TextOverflow.ellipsis,
                                                          textAlign: TextAlign.center,
                                                          '${widget.qCount ?? ''}',
                                                          style: TextStyle(
                                                            fontFamily: 'Murecho',//カスタムフォント
                                                            fontWeight: FontWeight.w300,
                                                            fontSize: 70,
                                                          ),
                                                        ),
                                                      ),
                                                      SizedBox(
                                                        width: _width * 0.04,
                                                      ),
                                                      Column(
                                                        children: [
                                                          SizedBox(
                                                            height: _height * 0.04,
                                                          ),
                                                          Text(
                                                            '問',
                                                            style: TextStyle(
                                                              fontFamily: 'Murecho',//カスタムフォント
                                                              fontWeight: FontWeight.w300,
                                                              fontSize: 30,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Container(
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: Colors.grey,
                                              width: 1,
                                            ),
                                            borderRadius: BorderRadius.circular(15),
                                          ),
                                          child:Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Row(
                                                  children: [
                                                    Text(
                                                      textAlign: TextAlign.left,
                                                      'New',
                                                      style: TextStyle(
                                                        fontFamily: 'Murecho',//カスタムフォント
                                                        fontWeight: FontWeight.w400,
                                                        fontSize: 20,
                                                        color: Colors.grey,
                                                      ),
                                                    ),
                                                    SizedBox(
                                                        width: _width * 0.1
                                                    ),
                                                    Text(
                                                      textAlign: TextAlign.left,
                                                      'Att',
                                                      style: TextStyle(
                                                        fontFamily: 'Murecho',//カスタムフォント
                                                        fontWeight: FontWeight.w500,
                                                        fontSize: 25,
                                                        color: Color.fromRGBO(36, 7, 255, 1),
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      width: _width * 0.1,
                                                    ),
                                                    Text(
                                                      textAlign: TextAlign.left,
                                                      'Fin',
                                                      style: TextStyle(
                                                        fontFamily: 'Murecho',//カスタムフォント
                                                        fontWeight: FontWeight.w400,
                                                        fontSize: 20,
                                                        color: Colors.grey,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              children: [
                                Column(
                                  children: [
                                    Container(
                                      alignment: Alignment.center,
                                      child: ElevatedButton(
                                        child:Align(
                                          alignment: Alignment(0, -0.2),
                                          child: Text(
                                            textAlign: TextAlign.center,
                                            '回答の確認、編集',
                                            style: TextStyle(
                                              fontFamily: 'Murecho',//カスタムフォント
                                              fontWeight: FontWeight.w700,
                                              fontSize: 25,
                                            ),
                                          ),
                                        ),
                                        onPressed: widget.onPressed,
                                        style: ElevatedButton.styleFrom(
                                          fixedSize: Size(
                                            _width * 0.73,
                                            _height * 0.07,
                                          ),
                                          elevation: 9,
                                          foregroundColor: Colors.white, // 文字色変更
                                          backgroundColor: Color.fromRGBO(36, 7, 255, 1), // 背景色変更
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(15), // 角丸設定
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      height: _height * 0.01,
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child:
                                      ElevatedButton(
                                          child:Align(
                                              alignment: Alignment(0, -0.2),
                                              child: Murecho('回答状況を確認', 20)
                                          ),
                                          onPressed: widget.ownerOnPressed,
                                          style: BlueReverseButtonStyle(_width * 0.95 , _height * 0.07)
                                      ),
                                    ),
                                    SizedBox(
                                      height: _height * 0.01,
                                    ),
                                    Text(
                                      textAlign: TextAlign.left,
                                      widget.date == null ? '取得中' :
                                      '更新日：'
                                          '${widget.date!.toDate().year}/'
                                          '${widget.date!.toDate().month}/'
                                          '${widget.date!.toDate().day}　'
                                          '${widget.date!.toDate().hour.toString().padLeft(2, '0')}:'
                                          '${widget.date!.toDate().minute.toString().padLeft(2, '0')}',
                                      style: TextStyle(
                                        fontFamily: 'Murecho',//カスタムフォント
                                        fontWeight: FontWeight.w400,
                                        fontSize: 20,
                                      ),
                                    ),
                                  ],
                                ),

                              ],
                            ),
                            SizedBox(
                              height: _height * 0.02,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: _width * 0.02,
                ),
              ],
            ),
            SizedBox(
              height: _height * 0.02,
            ),
          ],
        ),
      ),
    );
  }
}

//キューイベント(fin)
class QFinEvent extends StatefulWidget{

  QFinEvent({super.key,
    required this.icon,
    required this.peopleLimit,
    required this.peopleCount,
    required this.myid,
    required this.roomid,
    required this.queid,

    required this.title,
    required this.sub,
    required this.startTime,
    required this.timeLimit,
    required this.queCount,
    required this.finhand,

    required this.timeset,
    required this.date,
    required this.fin,
    required this.onPressed,
  });

  final String? icon;
  final int? peopleLimit;
  final int? peopleCount;
  final String myid;
  final String roomid;
  final String queid;

  final String title;
  final String sub;
  final Timestamp? startTime;
  final Timestamp? timeLimit;
  final int queCount;
  final bool? finhand;

  final Timestamp? timeset;
  final Timestamp? date;
  final bool? fin;

  final onPressed;

  @override
  State<QFinEvent> createState() => _QFinEventState();
}
class _QFinEventState extends State<QFinEvent> {
  @override
  Widget build(BuildContext context) {

    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    // --- Null安全対策 ---
    final s = widget.timeset?.toDate();
    final e = widget.timeLimit?.toDate();
    DateTime nowtime = DateTime.now();

    bool isResultTimePassed = s != null && s.isBefore(nowtime);
    bool isVisible = (widget.startTime != widget.timeLimit && e != null && e.isBefore(nowtime)) || widget.finhand == true;
    // --- Null安全対策 終了 ---

    return Visibility(
      visible: isVisible,
      child: Container(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: _width * 0.02,
                ),
                //アイコンの円
                SizedBox(
                  height: 65,
                  width: 65,
                  child:
                  widget.icon != '' && widget.icon != null ?
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white,
                    backgroundImage: NetworkImage('${widget.icon!}'),
                  ) :
                  Icon(
                    Icons.account_circle,
                    color: Colors.grey,
                    size: 65,
                  ),
                ),
                SizedBox(
                  width: _width * 0.02,
                ),
                //イベント内容
                Expanded(
                  child: Stack(
                    children: [
                      //イベント枠
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Color.fromRGBO(36, 7, 255, 1),
                            width: 3,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child:Column(
                          children: [
                            SizedBox(
                              height: _height * 0.01,
                            ),
                            //キュー
                            Column(
                              children: [
                                //キュータイトル
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: _width * 0.02,
                                    ),
                                    Expanded(
                                      child: Container(
                                        alignment: Alignment.topCenter,
                                        child: Text(
                                          textAlign: TextAlign.left,
                                          widget.title,
                                          style: TextStyle(
                                            fontFamily: 'Murecho',//カスタムフォント
                                            fontWeight: FontWeight.w400,
                                            fontSize: 20,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: _width * 0.02,
                                    ),
                                  ],
                                ),
                                SizedBox(
                                  height: _height * 0.02,
                                ),
                                //キュー内容
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Row(
                                    children: [
                                      //キュー内容
                                      Expanded(
                                        child: Container(
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: Colors.grey,
                                              width: 1,
                                            ),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child:Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                //回答期限、回答人数
                                                Container(
                                                  child: Column(
                                                    children: [
                                                      Text(
                                                        textAlign: TextAlign.left,
                                                        '回答期限',
                                                        style: TextStyle(
                                                          fontFamily: 'Murecho',//カスタムフォント
                                                          fontWeight: FontWeight.w400,
                                                          fontSize: 20,
                                                        ),
                                                      ),
                                                      Text(
                                                        textAlign: TextAlign.left,
                                                        widget.timeLimit == widget.startTime ?
                                                        '指定なし' :
                                                        e != null ? '${e.year}/${e.month}/${e.day} ${e.hour.toString().padLeft(2, '0')}:${e.minute.toString().padLeft(2, '0')}' : '',
                                                        style: TextStyle(
                                                          fontFamily: 'Murecho',//カスタムフォント
                                                          fontWeight: FontWeight.w400,
                                                          fontSize: 20,
                                                        ),
                                                      ),
                                                      SizedBox(
                                                        height: _height * 0.01,
                                                      ),
                                                      Text(
                                                        textAlign: TextAlign.left,
                                                        '回答人数',
                                                        style: TextStyle(
                                                          fontFamily: 'Murecho',//カスタムフォント
                                                          fontWeight: FontWeight.w400,
                                                          fontSize: 20,
                                                        ),
                                                      ),
                                                      Text(
                                                        textAlign: TextAlign.left,
                                                        widget.peopleLimit == 0 ?
                                                        '${widget.peopleCount ?? 0}人' :
                                                        '${widget.peopleCount ?? 0}/${widget.peopleLimit}人',
                                                        style: TextStyle(
                                                          fontFamily: 'Murecho',//カスタムフォント
                                                          fontWeight: FontWeight.w400,
                                                          fontSize: 20,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                //問題数
                                                Expanded(
                                                  child: Row(
                                                    mainAxisAlignment: MainAxisAlignment.end,
                                                    children: [
                                                      Flexible(
                                                        child: Text(
                                                          overflow: TextOverflow.ellipsis,
                                                          textAlign: TextAlign.center,
                                                          '${widget.queCount}',
                                                          style: TextStyle(
                                                            fontFamily: 'Murecho',//カスタムフォント
                                                            fontWeight: FontWeight.w300,
                                                            fontSize: 70,
                                                          ),
                                                        ),
                                                      ),
                                                      SizedBox(
                                                        width: _width * 0.04,
                                                      ),
                                                      Column(
                                                        children: [
                                                          SizedBox(
                                                            height: _height * 0.04,
                                                          ),
                                                          Text(
                                                            '問',
                                                            style: TextStyle(
                                                              fontFamily: 'Murecho',//カスタムフォント
                                                              fontWeight: FontWeight.w300,
                                                              fontSize: 30,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                //new att fin
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Row(
                                    children: [
                                      //キュー内容
                                      Expanded(
                                        child: Container(
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: Colors.grey,
                                              width: 1,
                                            ),
                                            borderRadius: BorderRadius.circular(15),
                                          ),
                                          child:Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                //回答期限、回答人数
                                                Row(
                                                  children: [
                                                    Text(
                                                      textAlign: TextAlign.left,
                                                      'New',
                                                      style: TextStyle(
                                                        fontFamily: 'Murecho',//カスタムフォント
                                                        fontWeight: FontWeight.w400,
                                                        fontSize: 20,
                                                        color: Colors.grey,
                                                      ),
                                                    ),
                                                    SizedBox(
                                                        width: _width * 0.1
                                                    ),
                                                    Text(
                                                      textAlign: TextAlign.left,
                                                      'Att',
                                                      style: TextStyle(
                                                        fontFamily: 'Murecho',//カスタムフォント
                                                        fontWeight: FontWeight.w400,
                                                        fontSize: 20,
                                                        color: Colors.grey,
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      width: _width * 0.1,
                                                    ),
                                                    Text(
                                                      textAlign: TextAlign.left,
                                                      'Fin',
                                                      style: TextStyle(
                                                        fontFamily: 'Murecho',//カスタムフォント
                                                        fontWeight: FontWeight.w500,
                                                        fontSize: 25,
                                                        color: Color.fromRGBO(36, 7, 255, 1),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(
                              height: _height * 0.02,
                            ),
                            //濃い青色のボタン
                            Row(
                              children: [
                                SizedBox(
                                  width: _width * 0.02,
                                ),
                                Expanded(
                                  child: Container(
                                    alignment: Alignment.center,
                                    child: ElevatedButton(
                                      child: Align(
                                        alignment: Alignment(0, -0.2),
                                        child: Text(
                                          textAlign: TextAlign.center,
                                          // --- Null安全対策 ---
                                          s == null ? '結果を確認' :
                                          isResultTimePassed ? '結果を確認' :
                                          '${s.year}/${s.month}/${s.day}　${s.hour.toString().padLeft(2, '0')}:${s.minute.toString().padLeft(2, '0')}\n発表予定',
                                          // --- Null安全対策 終了 ---
                                          style: TextStyle(
                                            fontFamily: 'Murecho', // カスタムフォント
                                            fontWeight: FontWeight.w700,
                                            fontSize: 23,
                                          ),
                                        ),
                                      ),
                                      // --- ボタンの無効化条件の追加 ---
                                      // 発表予定時刻を過ぎていない（!isResultTimePassed）かつ s が null でない場合は
                                      // widget.fin の状態に関わらず null を返してボタンを無効化します。
                                      onPressed: (s != null && !isResultTimePassed)
                                          ? null
                                          : widget.onPressed,
                                      style: ElevatedButton.styleFrom(
                                        fixedSize: Size(
                                          _width * 1,
                                          _height * 0.07,
                                        ),
                                        elevation: 9,
                                        foregroundColor: Colors.white, // 文字色変更
                                        backgroundColor: Color.fromRGBO(36, 7, 255, 1), // 背景色変更
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(15), // 角丸設定
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: _width * 0.02,
                                ),
                              ],
                            ),
                            SizedBox(
                              height: _height * 0.02,
                            ),

                            Visibility(
                              visible: widget.peopleCount == 0,
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: _width * 0.02,
                                      ),
                                      Expanded(
                                        child: Container(
                                          alignment: Alignment.topCenter,
                                          child: Text(
                                            textAlign: TextAlign.left,
                                            '回答者がいませんでした。',
                                            style: TextStyle(
                                              fontFamily: 'Murecho',//カスタムフォント
                                              fontWeight: FontWeight.w400,
                                              fontSize: 20,
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        width: _width * 0.02,
                                      ),
                                    ],
                                  ),
                                  SizedBox(
                                    height: _height * 0.02,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              height: _height * 0.01,
                            ),
                            Text(
                              textAlign: TextAlign.left,
                              // --- Null安全対策 ---
                              widget.date != null ?
                              '更新日：'
                                  '${widget.date!.toDate().year}/'
                                  '${widget.date!.toDate().month}/'
                                  '${widget.date!.toDate().day}　'
                                  '${widget.date!.toDate().hour.toString().padLeft(2, '0')}:'
                                  '${widget.date!.toDate().minute.toString().padLeft(2, '0')}' : '',
                              // --- Null安全対策 終了 ---
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 20,
                              ),
                            ),
                            SizedBox(
                              height: _height * 0.02,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: _width * 0.02,
                ),
              ],
            ),
            SizedBox(
              height: _height * 0.02,
            ),
          ],
        ),
      ),
    );
  }
}

class QFinOwnerEvent extends StatefulWidget{

  QFinOwnerEvent({super.key,
    required this.icon,
    required this.peopleLimit,
    required this.peopleCount,
    required this.myid,
    required this.roomid,
    required this.queid,

    required this.title,
    required this.sub,
    required this.startTime,
    required this.timeLimit,
    required this.queCount,
    required this.finhand,

    required this.timeset,
    required this.date,
    required this.fin,
    required this.onPressed1,
    required this.onPressed2,
  });

  final String? icon;
  final int? peopleLimit;
  final int? peopleCount;
  final String myid;
  final String roomid;
  final String queid;

  final String title;
  final String sub;
  final Timestamp? startTime;
  final Timestamp? timeLimit;
  final int queCount;
  final bool? finhand;

  final Timestamp? timeset;
  final Timestamp? date;
  final bool? fin;

  final onPressed1;
  final onPressed2;

  @override
  State<QFinOwnerEvent> createState() => _QFinOwnerEventState();
}
class _QFinOwnerEventState extends State<QFinOwnerEvent> {
  @override
  Widget build(BuildContext context) {

    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    // --- Null安全対策 ---
    final s = widget.timeset?.toDate();
    final e = widget.timeLimit?.toDate();
    DateTime nowtime = DateTime.now();

    bool isResultTimePassed = s != null && s.isBefore(nowtime);
    bool isVisible = (widget.startTime != widget.timeLimit && e != null && e.isBefore(nowtime)) || widget.finhand == true;
    // --- Null安全対策 終了 ---

    return Visibility(
      visible: isVisible,
      child: Container(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: _width * 0.02,
                ),
                //アイコンの円
                SizedBox(
                  height: 65,
                  width: 65,
                  child:
                  widget.icon != '' && widget.icon != null ?
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white,
                    backgroundImage: NetworkImage('${widget.icon!}'),
                  ) :
                  Icon(
                    Icons.account_circle,
                    color: Colors.grey,
                    size: 65,
                  ),
                ),
                SizedBox(
                  width: _width * 0.02,
                ),
                //イベント内容
                Expanded(
                  child: Stack(
                    children: [
                      //イベント枠
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Color.fromRGBO(36, 7, 255, 1),
                            width: 3,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child:Column(
                          children: [
                            SizedBox(
                              height: _height * 0.01,
                            ),
                            //キュー
                            Column(
                              children: [
                                //キュータイトル
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: _width * 0.02,
                                    ),
                                    Expanded(
                                      child: Container(
                                        alignment: Alignment.topCenter,
                                        child: Text(
                                          textAlign: TextAlign.left,
                                          widget.title,
                                          style: TextStyle(
                                            fontFamily: 'Murecho',//カスタムフォント
                                            fontWeight: FontWeight.w400,
                                            fontSize: 20,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: _width * 0.02,
                                    ),
                                  ],
                                ),
                                SizedBox(
                                  height: _height * 0.02,
                                ),
                                //キュー内容
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Row(
                                    children: [
                                      //キュー内容
                                      Expanded(
                                        child: Container(
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: Colors.grey,
                                              width: 1,
                                            ),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child:Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                //回答期限、回答人数
                                                Container(
                                                  child: Column(
                                                    children: [
                                                      Text(
                                                        textAlign: TextAlign.left,
                                                        '回答期限',
                                                        style: TextStyle(
                                                          fontFamily: 'Murecho',//カスタムフォント
                                                          fontWeight: FontWeight.w400,
                                                          fontSize: 20,
                                                        ),
                                                      ),
                                                      Text(
                                                        textAlign: TextAlign.left,
                                                        widget.timeLimit == widget.startTime ?
                                                        '指定なし' :
                                                        e != null ? '${e.year}/${e.month}/${e.day} ${e.hour.toString().padLeft(2, '0')}:${e.minute.toString().padLeft(2, '0')}' : '',
                                                        style: TextStyle(
                                                          fontFamily: 'Murecho',//カスタムフォント
                                                          fontWeight: FontWeight.w400,
                                                          fontSize: 20,
                                                        ),
                                                      ),
                                                      SizedBox(
                                                        height: _height * 0.01,
                                                      ),
                                                      Text(
                                                        textAlign: TextAlign.left,
                                                        '回答人数',
                                                        style: TextStyle(
                                                          fontFamily: 'Murecho',//カスタムフォント
                                                          fontWeight: FontWeight.w400,
                                                          fontSize: 20,
                                                        ),
                                                      ),
                                                      Text(
                                                        textAlign: TextAlign.left,
                                                        widget.peopleLimit == 0 ?
                                                        '${widget.peopleCount ?? 0}人' :
                                                        '${widget.peopleCount ?? 0}/${widget.peopleLimit}人',
                                                        style: TextStyle(
                                                          fontFamily: 'Murecho',//カスタムフォント
                                                          fontWeight: FontWeight.w400,
                                                          fontSize: 20,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                //問題数
                                                Expanded(
                                                  child: Row(
                                                    mainAxisAlignment: MainAxisAlignment.end,
                                                    children: [
                                                      Flexible(
                                                        child: Text(
                                                          overflow: TextOverflow.ellipsis,
                                                          textAlign: TextAlign.center,
                                                          '${widget.queCount}',
                                                          style: TextStyle(
                                                            fontFamily: 'Murecho',//カスタムフォント
                                                            fontWeight: FontWeight.w300,
                                                            fontSize: 70,
                                                          ),
                                                        ),
                                                      ),
                                                      SizedBox(
                                                        width: _width * 0.04,
                                                      ),
                                                      Column(
                                                        children: [
                                                          SizedBox(
                                                            height: _height * 0.04,
                                                          ),
                                                          Text(
                                                            '問',
                                                            style: TextStyle(
                                                              fontFamily: 'Murecho',//カスタムフォント
                                                              fontWeight: FontWeight.w300,
                                                              fontSize: 30,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                //new att fin
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Row(
                                    children: [
                                      //キュー内容
                                      Expanded(
                                        child: Container(
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: Colors.grey,
                                              width: 1,
                                            ),
                                            borderRadius: BorderRadius.circular(15),
                                          ),
                                          child:Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                //回答期限、回答人数
                                                Row(
                                                  children: [
                                                    Text(
                                                      textAlign: TextAlign.left,
                                                      'New',
                                                      style: TextStyle(
                                                        fontFamily: 'Murecho',//カスタムフォント
                                                        fontWeight: FontWeight.w400,
                                                        fontSize: 20,
                                                        color: Colors.grey,
                                                      ),
                                                    ),
                                                    SizedBox(
                                                        width: _width * 0.1
                                                    ),
                                                    Text(
                                                      textAlign: TextAlign.left,
                                                      'Att',
                                                      style: TextStyle(
                                                        fontFamily: 'Murecho',//カスタムフォント
                                                        fontWeight: FontWeight.w400,
                                                        fontSize: 20,
                                                        color: Colors.grey,
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      width: _width * 0.1,
                                                    ),
                                                    Text(
                                                      textAlign: TextAlign.left,
                                                      'Fin',
                                                      style: TextStyle(
                                                        fontFamily: 'Murecho',//カスタムフォント
                                                        fontWeight: FontWeight.w500,
                                                        fontSize: 25,
                                                        color: Color.fromRGBO(36, 7, 255, 1),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(
                              height: _height * 0.02,
                            ),
                            //濃い青色のボタン
                            Row(
                              children: [
                                SizedBox(
                                  width: _width * 0.02,
                                ),
                                Expanded(
                                  child: Container(
                                    alignment: Alignment.center,
                                    child: ElevatedButton(
                                      child:Align(
                                        alignment: Alignment(0, -0.2),
                                        child: Text(
                                          textAlign: TextAlign.center,
                                          // --- Null安全対策 ---
                                          s == null ? '結果を確認' :
                                          isResultTimePassed ?  '結果を確認' :
                                          '${s.year}/${s.month}/${s.day}　${s.hour.toString().padLeft(2, '0')}:${s.minute.toString().padLeft(2, '0')}\n発表予定',
                                          // --- Null安全対策 終了 ---
                                          style: TextStyle(
                                            fontFamily: 'Murecho',//カスタムフォント
                                            fontWeight: FontWeight.w700,
                                            fontSize: 24,
                                          ),
                                        ),
                                      ),
                                      // --- Null安全対策 ---
                                      onPressed: (widget.fin == false && s != null && !isResultTimePassed)
                                          ? null
                                          : widget.onPressed2,
                                      // --- Null安全対策 終了 ---
                                      style: ElevatedButton.styleFrom(
                                        fixedSize: Size(
                                          _width * 1,
                                          _height * 0.07,
                                        ),
                                        elevation: 9,
                                        foregroundColor: Colors.white, // 文字色変更
                                        backgroundColor: Color.fromRGBO(36, 7, 255, 1), // 背景色変更
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(15), // 角丸設定
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: _width * 0.02,
                                ),
                              ],
                            ),
                            SizedBox(
                              height: _height * 0.02,
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child:
                              ElevatedButton(
                                  child:Align(
                                      alignment: Alignment(0, -0.2),
                                      child: Murecho('回答状況を確認,削除', 20)
                                  ),
                                  onPressed: widget.onPressed1,
                                  style: BlueReverseButtonStyle(_width * 0.95 , _height * 0.07)
                              ),
                            ),
                            Visibility(
                              visible: widget.peopleCount == 0,
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: _width * 0.02,
                                      ),
                                      Expanded(
                                        child: Container(
                                          alignment: Alignment.topCenter,
                                          child: Text(
                                            textAlign: TextAlign.left,
                                            '回答者がいませんでした。',
                                            style: TextStyle(
                                              fontFamily: 'Murecho',//カスタムフォント
                                              fontWeight: FontWeight.w400,
                                              fontSize: 20,
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        width: _width * 0.02,
                                      ),
                                    ],
                                  ),
                                  SizedBox(
                                    height: _height * 0.02,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              height: _height * 0.01,
                            ),
                            Text(
                              textAlign: TextAlign.left,
                              // --- Null安全対策 ---
                              widget.date != null ?
                              '更新日：'
                                  '${widget.date!.toDate().year}/'
                                  '${widget.date!.toDate().month}/'
                                  '${widget.date!.toDate().day}　'
                                  '${widget.date!.toDate().hour.toString().padLeft(2, '0')}:'
                                  '${widget.date!.toDate().minute.toString().padLeft(2, '0')}' : '',
                              // --- Null安全対策 終了 ---
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 20,
                              ),
                            ),
                            SizedBox(
                              height: _height * 0.02,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: _width * 0.02,
                ),
              ],
            ),
            SizedBox(
              height: _height * 0.02,
            ),
          ],
        ),
      ),
    );
  }
}

//キューメイクセレクトイベント
class QMakeSelectEvent extends StatelessWidget {

  const QMakeSelectEvent({super.key,
    required this.title,
    required this.truePoint,
    required this.falsePoint,
    required this.contentList,
    required this.answer,
  });

  final String title;
  final int? truePoint;
  final int? falsePoint;
  final dynamic contentList; // 型を明示的またはdynamicに
  final String answer;

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    return Container(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              children: [
                SizedBox(
                  height: _height * 0.01,
                ),
                //テキスト タイトル
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    textAlign: TextAlign.left,
                    title,
                    style: TextStyle(
                      fontFamily: 'Murecho',//カスタムフォント
                      fontWeight: FontWeight.w400,
                      fontSize: 20,
                    ),
                  ),
                ),
                SizedBox(
                  height: _height * 0.02,
                ),
                //テキスト　正解不正解ポイント
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      //テキスト　正解ポイント
                      Text(
                        '正解:\n${truePoint}pt',
                        style: TextStyle(
                          fontFamily: 'Murecho',//カスタムフォント
                          fontWeight: FontWeight.w400,
                          fontSize: 20,
                        ),
                      ),
                      Expanded(child: SizedBox()),
                      //テキスト　不正解ポイント
                      Text(
                        '不正解:\n${falsePoint}pt',
                        style: TextStyle(
                          fontFamily: 'Murecho',//カスタムフォント
                          fontWeight: FontWeight.w400,
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: _height * 0.02,
                ),
                //テキスト　問題形式
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Container(
                      child: Text(
                        textAlign: TextAlign.left,
                        '問題形式: 選択問題',
                        style: TextStyle(
                          fontFamily: 'Murecho',//カスタムフォント
                          fontWeight: FontWeight.w400,
                          fontSize: 20,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: _height * 0.02,
                ),
                //リストビュー　選択内容
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: ListView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      // contentListがnullの場合は0を返すように修正
                      itemCount: contentList?.length ?? 0,
                      itemBuilder:(context ,index){
                        return Visibility(
                          visible: index != 0,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Column(
                              children: [
                                Text(
                                  // インデックス参照も安全に行う
                                  '$index' + ': ' + (contentList?[index]?.toString() ?? ''),
                                  style: TextStyle(
                                    fontFamily: 'Murecho',//カスタムフォント
                                    fontWeight: FontWeight.w400,
                                    fontSize: 20,
                                  ),
                                ),
                                SizedBox(
                                  height: _height * 0.005,
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                  ),
                ),
                SizedBox(
                  height: _height * 0.02,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class QAnswerSelectEvent extends StatelessWidget {

  const QAnswerSelectEvent({super.key,
    required this.myid,
    required this.roomid,
    required this.queid,
    required this.contentid,
    required this.title,
    required this.truePoint,
    required this.falsePoint,
    required this.contentList,
    required this.answer,
  });

  final String myid;
  final String roomid;
  final String queid;
  final String contentid;
  final String title;
  final int? truePoint;
  final int? falsePoint;
  final contentList;
  final String answer;


  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<StockEventModel>.value(
      value: StockEventModel(
          myid: myid,
          roomid: roomid,
          queid: queid)..fetchAnswer(contentid),
      child: Consumer<StockEventModel>(
          builder: (context, model, child) {
          return Container(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Column(
                  children: [
                    SizedBox(
                      height: _height * 0.01,
                    ),
                    //テキスト タイトル
                    Row(
                      children: [
                        SizedBox(
                          width: _width * 0.02,
                        ),
                        Expanded(
                          child: Container(
                            alignment: Alignment.topCenter,
                            child: Text(
                              textAlign: TextAlign.left,
                              title,
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 20,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: _height * 0.02,
                        ),
                      ],
                    ),
                    SizedBox(
                      height: _height * 0.02,
                    ),
                    //テキスト　正解不正解ポイント
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          //テキスト　正解ポイント
                          Text(
                            '正解:\n${truePoint}pt',
                            style: TextStyle(
                              fontFamily: 'Murecho',//カスタムフォント
                              fontWeight: FontWeight.w400,
                              fontSize: 20,
                            ),
                          ),
                          Expanded(child: SizedBox()),
                          //テキスト　不正解ポイント
                          Text(
                            '不正解:\n${falsePoint}pt',
                            style: TextStyle(
                              fontFamily: 'Murecho',//カスタムフォント
                              fontWeight: FontWeight.w400,
                              fontSize: 20,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: _height * 0.02,
                    ),
                    //テキスト　問題形式
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Container(
                          child: Text(
                            textAlign: TextAlign.left,
                            '問題形式: 選択問題',
                            style: TextStyle(
                              fontFamily: 'Murecho',//カスタムフォント
                              fontWeight: FontWeight.w400,
                              fontSize: 20,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: _height * 0.02,
                    ),
                    //リストビュー　選択内容
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: contentList.length,
                          itemBuilder:(context ,index){
                            return Visibility(
                              visible: index != 0,
                              child: Text(
                                '$index' + ': ' + contentList[index],
                                style: TextStyle(
                                  fontFamily: 'Murecho',//カスタムフォント
                                  fontWeight: FontWeight.w400,
                                  fontSize: 20,
                                ),
                              ),
                            );
                          }
                      ),
                    ),
                    SizedBox(
                      height: _height * 0.02,
                    ),
                    //テキスト　答え
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Container(
                          child: Text(
                            textAlign: TextAlign.left,
                            'あなたの答え:\n${model.guess}',
                            style: TextStyle(
                              fontFamily: 'Murecho',//カスタムフォント
                              fontWeight: FontWeight.w400,
                              fontSize: 20,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: _height * 0.02,
                    ),

                    Divider(
                      color:  Color.fromRGBO(36, 7, 255, 1),
                      thickness: 2,
                      height: _height * 0.02,
                      indent: 20,
                      endIndent: 20,
                    ),
                    SizedBox(
                      height: _height * 0.02,
                    ),
                  ],
                ),
              ],
            ),
          );
        }
      ),
    );
  }
}

//キューメイクセレクトイベント
class QMakeWordEvent extends StatelessWidget {

  const QMakeWordEvent({super.key,
    required this.count,
    required this.title,
    required this.truePoint,
    required this.falsePoint,
    required this.careful,

    required this.answer,
  });

  final int count;
  final String title;
  final int? truePoint;
  final int? falsePoint;
  final String careful;
  final String answer;


  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return Container(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              children: [
                SizedBox(
                  height: _height * 0.01,
                ),
                //テキスト タイトル
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    textAlign: TextAlign.left,
                    title,
                    style: TextStyle(
                      fontFamily: 'Murecho',//カスタムフォント
                      fontWeight: FontWeight.w400,
                      fontSize: 20,
                    ),
                  ),
                ),
                SizedBox(
                  height: _height * 0.02,
                ),
                //テキスト　正解不正解ポイント
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      //テキスト　正解ポイント
                      Text(
                        '正解:\n${truePoint}pt',
                        style: TextStyle(
                          fontFamily: 'Murecho',//カスタムフォント
                          fontWeight: FontWeight.w400,
                          fontSize: 20,
                        ),
                      ),
                      Expanded(child: SizedBox()),
                      //テキスト　不正解ポイント
                      Text(
                        '不正解:\n${falsePoint}pt',
                        style: TextStyle(
                          fontFamily: 'Murecho',//カスタムフォント
                          fontWeight: FontWeight.w400,
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: _height * 0.02,
                ),
                //テキスト　問題形式
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Container(
                      child: Text(
                        textAlign: TextAlign.left,
                        '問題形式: 記述問題',
                        style: TextStyle(
                          fontFamily: 'Murecho',//カスタムフォント
                          fontWeight: FontWeight.w400,
                          fontSize: 20,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: _height * 0.02,
                ),
                //テキスト 注意
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Container(
                      child: Text(
                        textAlign: TextAlign.left,
                        '注意: ',
                        style: TextStyle(
                          fontFamily: 'Murecho',//カスタムフォント
                          fontWeight: FontWeight.w400,
                          fontSize: 20,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: _height * 0.005,
                ),
                //テキスト 注意
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Container(
                      child: Text(
                        textAlign: TextAlign.left,
                        careful,
                        style: TextStyle(
                          fontFamily: 'Murecho',//カスタムフォント
                          fontWeight: FontWeight.w400,
                          fontSize: 20,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: _height * 0.02,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
class QAnswerWordEvent extends StatelessWidget {

  const QAnswerWordEvent({super.key,
    required this.myid,
    required this.roomid,
    required this.queid,
    required this.contentid,
    required this.title,
    required this.truePoint,
    required this.falsePoint,
    required this.carful,
    required this.answer,
  });

  final String myid;
  final String roomid;
  final String queid;
  final String contentid;
  final String title;
  final int? truePoint;
  final int? falsePoint;
  final String carful;
  final String answer;


  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<StockEventModel>.value(
      value: StockEventModel(
          myid: myid,
          roomid: roomid,
          queid: queid)..fetchAnswer(contentid),
      child: Consumer<StockEventModel>(
          builder: (context, model, child) {
            return Container(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Column(
                    children: [
                      SizedBox(
                        height: _height * 0.01,
                      ),
                      //テキスト タイトル
                      Row(
                        children: [
                          SizedBox(
                            width: _width * 0.02,
                          ),
                          Expanded(
                            child: Container(
                              alignment: Alignment.topCenter,
                              child: Text(
                                textAlign: TextAlign.left,
                                title,
                                style: TextStyle(
                                  fontFamily: 'Murecho',//カスタムフォント
                                  fontWeight: FontWeight.w400,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            height: _height * 0.02,
                          ),
                        ],
                      ),
                      SizedBox(
                        height: _height * 0.02,
                      ),
                      //テキスト　正解不正解ポイント
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            //テキスト　正解ポイント
                            Text(
                              '正解:\n${truePoint}pt',
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 20,
                              ),
                            ),
                            Expanded(child: SizedBox()),
                            //テキスト　不正解ポイント
                            Text(
                              '不正解:\n${falsePoint}pt',
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 20,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: _height * 0.02,
                      ),
                      //テキスト　問題形式
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Container(
                            child: Text(
                              textAlign: TextAlign.left,
                              '問題形式: 選択問題',
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 20,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: _height * 0.02,
                      ),
                      //テキスト　答え
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Container(
                            child: Text(
                              textAlign: TextAlign.left,
                              '回答上の注意:\n$carful',
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 20,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: _height * 0.02,
                      ), //テキスト　答え
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Container(
                            child: Text(
                              textAlign: TextAlign.left,
                              'あなたの答え:\n${model.guess}',
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 20,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: _height * 0.02,
                      ),
                      Divider(
                        color:  Color.fromRGBO(36, 7, 255, 1),
                        thickness: 2,
                        height: _height * 0.02,
                        indent: 20,
                        endIndent: 20,
                      ),
                      SizedBox(
                        height: _height * 0.02,
                      ),
                    ],
                  ),
                ],
              ),
            );
          }
      ),
    );
  }
}

//ランクイベント
class RankEvent extends StatefulWidget{

  RankEvent({
    required this.myid,
    required this.roomid,
    required this.rankid,
    required this.pushId,
    required this.plan,
    required this.rankname,
    required this.onPressed,
  });
  final String? myid;
  final String? roomid;
  final String? rankid;
  final int pushId;
  final String? plan;
  final String? rankname;
  final onPressed;

  @override
  State<RankEvent> createState() => _RankEventState();
}

class _RankEventState extends State<RankEvent> {
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<RoomMyModel>(
      create:(_)=>RoomMyModel(
        id: '${widget.roomid}')..fetchRank(widget.rankid),
      child: Consumer<RoomMyModel>(
        builder: (context, model, child) {
          return Column(
            children: <Widget>[
              Padding(
                padding: EdgeInsets.all(16.0),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: widget.plan == 'ルームランキング' ?
                      Color.fromRGBO(131, 6, 255, 1):
                      Color.fromRGBO(36, 7, 255, 1),
                      width: 3,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child:Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(20
                        ),
                        child: Text(
                          textAlign: TextAlign.center,
                          '${widget.plan}\n"${widget.rankname}"\nが発表されました',
                          style: TextStyle(
                            fontFamily: 'Murecho',//カスタムフォント
                            fontWeight: FontWeight.w400,
                            fontSize: 25,
                          ),
                        ),
                      ),
                      Padding(
                        padding:
                        EdgeInsets.all(8.0),
                        child: ElevatedButton(
                            onPressed:() async {
                             final bool? a = await pushScreen<dynamic>(
                              context,
                              screen: RankPage(
                                pushId: widget.pushId,
                                quelist: model.quelist,
                                myid: widget.myid,
                                roomid: widget.roomid,
                                rankid: widget.rankid,
                                plan: widget.plan,
                                rankname: widget.rankname,
                           ),
                              withNavBar: true,
                              );
                             if(a == true){
                               setState(() {
                                 model.list.clear();
                                 model.fetchUser();
                                 print('a');
                               });
                             }
                            },
                            child: Murecho('詳しく見る', 30),
                            style: MainColorButtonStyle(
                                _width * 0.95 , _height* 0.07 ),
                          )
                      )
                    ],
                  ),
                ),
              ),
            ],
          );
        }
      )
    );
  }
}
//キューアンサーイベント(fin)
class QFinAnswerEvent extends StatefulWidget{

  const QFinAnswerEvent({super.key,
    required this.icon,
    required this.peopleLimit,
    required this.peopleCount,
    required this.myid,
    required this.roomid,
    required this.queid,
    required this.title,
    required this.sub,
    required this.startTime,
    required this.timeLimit,
    required this.openlimit,
    required this.qCount,
    required this.finhand,
    required this.date,
    required this.fin,
    required this.cancel,
  });

  final String? icon;
  final int? peopleLimit;
  final int? peopleCount;
  final String myid;
  final String roomid;
  final String queid;
  final String title;
  final String sub;
  final Timestamp? startTime;
  final Timestamp? timeLimit;
  final String? openlimit;
  final int? qCount;
  final bool? finhand;
  final Timestamp? date;
  final bool? fin;
  final bool? cancel;
  @override
  State<QFinAnswerEvent> createState() => _QFinAnswerEventState();
}
class _QFinAnswerEventState extends State<QFinAnswerEvent> {
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    final e = widget.timeLimit?.toDate();
    DateTime nowtime = DateTime.now();
    return ChangeNotifierProvider<StockEventModel>(
      create:(_) => StockEventModel(
          myid: widget.myid,
          roomid: widget.roomid,
          queid: widget.queid,)..fetchContentinfo(),
      child: Consumer<StockEventModel>(
          builder: (context, model, child) {
          return Visibility(
            visible: widget.startTime != widget.timeLimit ?
            e!.isBefore(nowtime) == true :
            widget.finhand == true,
            child: Container(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: _width * 0.02,
                      ),
                      //アイコンの円
                      SizedBox(
                        height: 65,
                        width: 65,
                        child:
                        widget.icon != '' && widget.icon != null ?
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: Colors.white,
                          backgroundImage: NetworkImage('${widget.icon!}'),
                        ) :
                        Icon(
                          Icons.account_circle,
                          color: Colors.grey,
                          size: 65,
                        ),
                      ),
                      SizedBox(
                        width: _width * 0.02,
                      ),
                      //イベント内容
                      Expanded(
                        child: Stack(
                          children: [
                            //イベント枠
                            Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Color.fromRGBO(36, 7, 255, 1),
                                  width: 3,
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child:Column(
                                children: [
                                  SizedBox(
                                    height: _height * 0.01,
                                  ),
                                  //キュー
                                  Column(
                                    children: [
                                      //キュータイトル
                                      Row(
                                        children: [
                                          SizedBox(
                                            width: _width * 0.02,
                                          ),
                                          Expanded(
                                            child: Container(
                                              alignment: Alignment.topCenter,
                                              child: Text(
                                                textAlign: TextAlign.left,
                                                widget.title,
                                                style: TextStyle(
                                                  fontFamily: 'Murecho',//カスタムフォント
                                                  fontWeight: FontWeight.w400,
                                                  fontSize: 20,
                                                ),
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            height: _height * 0.02,
                                          ),
                                        ],
                                      ),
                                      SizedBox(
                                        height: _height * 0.02,
                                      ),
                                      //キュー内容
                                      Padding(
                                        padding: const EdgeInsets.all(4.0),
                                        child: Row(
                                          children: [
                                            //キュー内容
                                            Expanded(
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  border: Border.all(
                                                    color: Colors.grey,
                                                    width: 1,
                                                  ),
                                                  borderRadius: BorderRadius.circular(20),
                                                ),
                                                child:Padding(
                                                  padding: const EdgeInsets.all(8.0),
                                                  child: Row(
                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                    children: [
                                                      //回答期限、回答人数
                                                      Container(
                                                        child: Column(
                                                          children: [
                                                            Text(
                                                              textAlign: TextAlign.left,
                                                              '回答期限',
                                                              style: TextStyle(
                                                                fontFamily: 'Murecho',//カスタムフォント
                                                                fontWeight: FontWeight.w400,
                                                                fontSize: 20,
                                                              ),
                                                            ),
                                                            Text(
                                                              textAlign: TextAlign.left,
                                                              widget.timeLimit == widget.startTime ?
                                                              '指定なし' :
                                                              '${e!.year}/${e.month}/${e.day} ${e.hour}:${e.minute}',
                                                              style: TextStyle(
                                                                fontFamily: 'Murecho',//カスタムフォント
                                                                fontWeight: FontWeight.w400,
                                                                fontSize: 20,
                                                              ),
                                                            ),
                                                            SizedBox(
                                                              height: _height * 0.01,
                                                            ),
                                                            Text(
                                                              textAlign: TextAlign.left,
                                                              '回答人数',
                                                              style: TextStyle(
                                                                fontFamily: 'Murecho',//カスタムフォント
                                                                fontWeight: FontWeight.w400,
                                                                fontSize: 20,
                                                              ),
                                                            ),
                                                            Text(
                                                              textAlign: TextAlign.left,
                                                              widget.peopleLimit == 0 ?
                                                              '${widget.peopleCount}人' :
                                                              '${widget.peopleCount}/${widget.peopleLimit}人',
                                                              style: TextStyle(
                                                                fontFamily: 'Murecho',//カスタムフォント
                                                                fontWeight: FontWeight.w400,
                                                                fontSize: 20,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      //問題数
                                                      Expanded(
                                                        child: Row(
                                                          mainAxisAlignment: MainAxisAlignment.end,
                                                          children: [
                                                            Flexible(
                                                              child: Text(
                                                                overflow: TextOverflow.ellipsis,
                                                                textAlign: TextAlign.center,
                                                                '${widget.qCount}',
                                                                style: TextStyle(
                                                                  fontFamily: 'Murecho',//カスタムフォント
                                                                  fontWeight: FontWeight.w300,
                                                                  fontSize: 70,
                                                                ),
                                                              ),
                                                            ),
                                                            SizedBox(
                                                              width: _width * 0.04,
                                                            ),
                                                            Column(
                                                              children: [
                                                                SizedBox(
                                                                  height: _height * 0.04,
                                                                ),
                                                                Text(
                                                                  '問',
                                                                  style: TextStyle(
                                                                    fontFamily: 'Murecho',//カスタムフォント
                                                                    fontWeight: FontWeight.w300,
                                                                    fontSize: 30,
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      //new att fin
                                      Padding(
                                        padding: const EdgeInsets.all(4.0),
                                        child: Row(
                                          children: [
                                            //キュー内容
                                            Expanded(
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  border: Border.all(
                                                    color: Colors.grey,
                                                    width: 1,
                                                  ),
                                                  borderRadius: BorderRadius.circular(15),
                                                ),
                                                child:Padding(
                                                  padding: const EdgeInsets.all(8.0),
                                                  child: Row(
                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                    children: [
                                                      //回答期限、回答人数
                                                      Row(
                                                        children: [
                                                          Text(
                                                            textAlign: TextAlign.left,
                                                            'New',
                                                            style: TextStyle(
                                                              fontFamily: 'Murecho',//カスタムフォント
                                                              fontWeight: FontWeight.w400,
                                                              fontSize: 20,
                                                              color: Colors.grey,
                                                            ),
                                                          ),
                                                          SizedBox(
                                                              width: _width * 0.1
                                                          ),
                                                          Text(
                                                            textAlign: TextAlign.left,
                                                            'Att',
                                                            style: TextStyle(
                                                              fontFamily: 'Murecho',//カスタムフォント
                                                              fontWeight: FontWeight.w400,
                                                              fontSize: 20,
                                                              color: Colors.grey,
                                                            ),
                                                          ),
                                                          SizedBox(
                                                            width: _width * 0.1,
                                                          ),
                                                          Text(
                                                            textAlign: TextAlign.left,
                                                            'Fin',
                                                            style: TextStyle(
                                                              fontFamily: 'Murecho',//カスタムフォント
                                                              fontWeight: FontWeight.w500,
                                                              fontSize: 25,
                                                              color: Color.fromRGBO(36, 7, 255, 1),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(
                                    height: _height * 0.02,
                                  ),
                                  //濃い青色のボタン
                                  Column(
                                      children: [
                                        Text(
                                          textAlign: TextAlign.center,
                                          '結果が発表されるまで\nしばらくお待ちください。',
                                          style: TextStyle(
                                            fontFamily: 'Murecho',//カスタムフォント
                                            fontWeight: FontWeight.w400,
                                            fontSize: 20,
                                          ),
                                        ),
                                        SizedBox(
                                          height: _height * 0.02,
                                        ),
                                      ],
                                    ),
                                  Text(
                                    textAlign: TextAlign.left,
                                    '更新日：'
                                        '${widget.date!.toDate().year}/'
                                        '${widget.date!.toDate().month}/'
                                        '${widget.date!.toDate().day}　'
                                        '${widget.date!.toDate().hour}:'
                                        '${widget.date!.toDate().minute}',
                                    style: TextStyle(
                                      fontFamily: 'Murecho',//カスタムフォント
                                      fontWeight: FontWeight.w400,
                                      fontSize: 20,
                                    ),
                                  ),
                                  SizedBox(
                                    height: _height * 0.02,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: _width * 0.02,
                      ),
                    ],
                  ),
                  SizedBox(
                    height: _height * 0.02,
                  ),
                ],
              ),
            ),
          );
        }
      ),
    );
  }
}

class QFinAnswerOwnerEvent extends StatefulWidget{

  const QFinAnswerOwnerEvent({super.key,
    required this.icon,
    required this.peopleLimit,
    required this.peopleCount,
    required this.myid,
    required this.roomid,
    required this.queid,
    required this.title,
    required this.sub,
    required this.startTime,
    required this.timeLimit,
    required this.openlimit,
    required this.qCount,
    required this.finhand,
    required this.ownerOnPressed1,
    required this.ownerOnPressed2,
    required this.date,
    required this.fin,
    required this.cancel,
  });

  final String? icon;
  final int? peopleLimit;
  final int? peopleCount;
  final String myid;
  final String roomid;
  final String queid;
  final String title;
  final String sub;
  final Timestamp? startTime;
  final Timestamp? timeLimit;
  final String? openlimit;
  final int? qCount;
  final bool? finhand;
  final ownerOnPressed1;
  final ownerOnPressed2;
  final Timestamp? date;
  final bool? fin;
  final bool? cancel;
  @override
  State<QFinAnswerOwnerEvent> createState() => _QFinAnswerOwnerEventState();
}
class _QFinAnswerOwnerEventState extends State<QFinAnswerOwnerEvent> {
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    final e = widget.timeLimit?.toDate();
    DateTime nowtime = DateTime.now();
    return ChangeNotifierProvider<StockEventModel>(
      create:(_) => StockEventModel(
        myid: widget.myid,
        roomid: widget.roomid,
        queid: widget.queid,)..fetchContentinfo(),
      child: Consumer<StockEventModel>(
          builder: (context, model, child) {
            return Visibility(
              visible: widget.startTime != widget.timeLimit ?
              e!.isBefore(nowtime) == true :
              widget.finhand == true,
              child: Container(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: _width * 0.02,
                        ),
                        //アイコンの円
                        SizedBox(
                          height: 65,
                          width: 65,
                          child:
                          widget.icon != '' && widget.icon != null ?
                          CircleAvatar(
                            radius: 40,
                            backgroundColor: Colors.white,
                            backgroundImage: NetworkImage('${widget.icon!}'),
                          ) :
                          Icon(
                            Icons.account_circle,
                            color: Colors.grey,
                            size: 65,
                          ),
                        ),
                        SizedBox(
                          width: _width * 0.02,
                        ),
                        //イベント内容
                        Expanded(
                          child: Stack(
                            children: [
                              //イベント枠
                              Container(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: Color.fromRGBO(36, 7, 255, 1),
                                    width: 3,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child:Column(
                                  children: [
                                    SizedBox(
                                      height: _height * 0.01,
                                    ),
                                    //キュー
                                    Column(
                                      children: [
                                        //キュータイトル
                                        Row(
                                          children: [
                                            SizedBox(
                                              width: _width * 0.02,
                                            ),
                                            Expanded(
                                              child: Container(
                                                alignment: Alignment.topCenter,
                                                child: Text(
                                                  textAlign: TextAlign.left,
                                                  widget.title,
                                                  style: TextStyle(
                                                    fontFamily: 'Murecho',//カスタムフォント
                                                    fontWeight: FontWeight.w400,
                                                    fontSize: 20,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            SizedBox(
                                              height: _height * 0.02,
                                            ),
                                          ],
                                        ),
                                        SizedBox(
                                          height: _height * 0.02,
                                        ),
                                        //キュー内容
                                        Padding(
                                          padding: const EdgeInsets.all(4.0),
                                          child: Row(
                                            children: [
                                              //キュー内容
                                              Expanded(
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    border: Border.all(
                                                      color: Colors.grey,
                                                      width: 1,
                                                    ),
                                                    borderRadius: BorderRadius.circular(20),
                                                  ),
                                                  child:Padding(
                                                    padding: const EdgeInsets.all(8.0),
                                                    child: Row(
                                                      mainAxisAlignment: MainAxisAlignment.center,
                                                      children: [
                                                        //回答期限、回答人数
                                                        Container(
                                                          child: Column(
                                                            children: [
                                                              Text(
                                                                textAlign: TextAlign.left,
                                                                '回答期限',
                                                                style: TextStyle(
                                                                  fontFamily: 'Murecho',//カスタムフォント
                                                                  fontWeight: FontWeight.w400,
                                                                  fontSize: 20,
                                                                ),
                                                              ),
                                                              Text(
                                                                textAlign: TextAlign.left,
                                                                widget.timeLimit == widget.startTime ?
                                                                '指定なし' :
                                                                '${e!.year}/${e.month}/${e.day} ${e.hour}:${e.minute}',
                                                                style: TextStyle(
                                                                  fontFamily: 'Murecho',//カスタムフォント
                                                                  fontWeight: FontWeight.w400,
                                                                  fontSize: 20,
                                                                ),
                                                              ),
                                                              SizedBox(
                                                                height: _height * 0.01,
                                                              ),
                                                              Text(
                                                                textAlign: TextAlign.left,
                                                                '回答人数',
                                                                style: TextStyle(
                                                                  fontFamily: 'Murecho',//カスタムフォント
                                                                  fontWeight: FontWeight.w400,
                                                                  fontSize: 20,
                                                                ),
                                                              ),
                                                              Text(
                                                                textAlign: TextAlign.left,
                                                                widget.peopleLimit == 0 ?
                                                                '${widget.peopleCount}人' :
                                                                '${widget.peopleCount}/${widget.peopleLimit}人',
                                                                style: TextStyle(
                                                                  fontFamily: 'Murecho',//カスタムフォント
                                                                  fontWeight: FontWeight.w400,
                                                                  fontSize: 20,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        //問題数
                                                        Expanded(
                                                          child: Row(
                                                            mainAxisAlignment: MainAxisAlignment.end,
                                                            children: [
                                                              Flexible(
                                                                child: Text(
                                                                  overflow: TextOverflow.ellipsis,
                                                                  textAlign: TextAlign.center,
                                                                  '${widget.qCount}',
                                                                  style: TextStyle(
                                                                    fontFamily: 'Murecho',//カスタムフォント
                                                                    fontWeight: FontWeight.w300,
                                                                    fontSize: 70,
                                                                  ),
                                                                ),
                                                              ),
                                                              SizedBox(
                                                                width: _width * 0.04,
                                                              ),
                                                              Column(
                                                                children: [
                                                                  SizedBox(
                                                                    height: _height * 0.04,
                                                                  ),
                                                                  Text(
                                                                    '問',
                                                                    style: TextStyle(
                                                                      fontFamily: 'Murecho',//カスタムフォント
                                                                      fontWeight: FontWeight.w300,
                                                                      fontSize: 30,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        //new att fin
                                        Padding(
                                          padding: const EdgeInsets.all(4.0),
                                          child: Row(
                                            children: [
                                              //キュー内容
                                              Expanded(
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    border: Border.all(
                                                      color: Colors.grey,
                                                      width: 1,
                                                    ),
                                                    borderRadius: BorderRadius.circular(15),
                                                  ),
                                                  child:Padding(
                                                    padding: const EdgeInsets.all(8.0),
                                                    child: Row(
                                                      mainAxisAlignment: MainAxisAlignment.center,
                                                      children: [
                                                        //回答期限、回答人数
                                                        Row(
                                                          children: [
                                                            Text(
                                                              textAlign: TextAlign.left,
                                                              'New',
                                                              style: TextStyle(
                                                                fontFamily: 'Murecho',//カスタムフォント
                                                                fontWeight: FontWeight.w400,
                                                                fontSize: 20,
                                                                color: Colors.grey,
                                                              ),
                                                            ),
                                                            SizedBox(
                                                                width: _width * 0.1
                                                            ),
                                                            Text(
                                                              textAlign: TextAlign.left,
                                                              'Att',
                                                              style: TextStyle(
                                                                fontFamily: 'Murecho',//カスタムフォント
                                                                fontWeight: FontWeight.w400,
                                                                fontSize: 20,
                                                                color: Colors.grey,
                                                              ),
                                                            ),
                                                            SizedBox(
                                                              width: _width * 0.1,
                                                            ),
                                                            Text(
                                                              textAlign: TextAlign.left,
                                                              'Fin',
                                                              style: TextStyle(
                                                                fontFamily: 'Murecho',//カスタムフォント
                                                                fontWeight: FontWeight.w500,
                                                                fontSize: 25,
                                                                color: Color.fromRGBO(36, 7, 255, 1),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(
                                      height: _height * 0.02,
                                    ),
                                    Row(
                                      children: [
                                        SizedBox(
                                          width: _width * 0.02,
                                        ),
                                        Expanded(
                                          child: Container(
                                            alignment: Alignment.center,
                                            child:
                                            ElevatedButton(
                                                child:Align(
                                                    alignment: Alignment(0, -0.2),
                                                    child: Murecho('正解を入力', 20)
                                                ),
                                                onPressed: widget.ownerOnPressed1,
                                                style: BlueReverseButtonStyle(_width * 0.9 , _height * 0.07)
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          width: _width * 0.02,
                                        ),
                                      ],
                                    ),
                                    SizedBox(
                                      width: _width * 0.02,
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child:
                                      ElevatedButton(
                                          child:Align(
                                              alignment: Alignment(0, -0.2),
                                              child: Murecho('回答状況を確認', 20)
                                          ),
                                          onPressed: widget.ownerOnPressed2,
                                          style: BlueReverseButtonStyle(_width * 0.95 , _height * 0.07)
                                      ),
                                    ),
                                    SizedBox(
                                      height: _height * 0.01,
                                    ),
                                    Text(
                                      textAlign: TextAlign.left,
                                      '更新日：'
                                          '${widget.date!.toDate().year}/'
                                          '${widget.date!.toDate().month}/'
                                          '${widget.date!.toDate().day}　'
                                          '${widget.date!.toDate().hour}:'
                                          '${widget.date!.toDate().minute}',
                                      style: TextStyle(
                                        fontFamily: 'Murecho',//カスタムフォント
                                        fontWeight: FontWeight.w400,
                                        fontSize: 20,
                                      ),
                                    ),
                                    SizedBox(
                                      height: _height * 0.02,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: _width * 0.02,
                        ),
                      ],
                    ),
                    SizedBox(
                      height: _height * 0.02,
                    ),
                  ],
                ),
              ),
            );
          }
      ),
    );
  }
}

//ルームフレンドダイアログ
class RoomEventFriendDialog extends StatelessWidget{
  RoomEventFriendDialog({
    required this.myid,
    required this.roomid,
    required this.id,
});
  String? myid;
  String? roomid;
  String? id;
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<PlayerHomeModel>(
      create: (_) => PlayerHomeModel(id: ''),
      child: Consumer<PlayerHomeModel>(
          builder: (context, model, child) {
          return AlertDialog(
            title: Text(
              textAlign: TextAlign.left,
              'このルームに入るには、\nホストの許可が必要です。',
              style: TextStyle(
                fontFamily: 'Murecho',//カスタムフォント
                fontWeight: FontWeight.w400,
                fontSize: 20,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('許可を申請しますか'),
                SizedBox(
                  height: 50,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 20,
                    ),
                    GestureDetector(
                      child: Text(
                        textAlign: TextAlign.left,
                        'いいえ',
                        style: TextStyle(
                          fontFamily: 'Murecho',//カスタムフォント
                          fontWeight: FontWeight.w400,
                          fontSize: 25,
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                      },
                    ),
                    Expanded(
                      child: SizedBox(
                      ),
                    ),
                    GestureDetector(
                      child: Text(
                        textAlign: TextAlign.left,
                        'はい',
                        style: TextStyle(
                          fontFamily: 'Murecho',//カスタムフォント
                          fontWeight: FontWeight.w400,
                          fontSize: 25,
                        ),
                      ),
                      onTap: () {
                        model.addAllowRoomRequestUser(myid, roomid, id);
                        Navigator.of(context).pop(true);
                      },
                    ),
                    SizedBox(
                      width: 20,
                    ),
                  ],
                ),
              ],
            ),
          );
        }
      ),
    );
  }
}
//ルームロックダイアログ
class RoomEventLockDialog extends StatefulWidget{
  RoomEventLockDialog({
    required this.icon,
    required this.roomid,
    required this.id,
  });
  String? icon;
  String roomid;
  String id;

  @override
  State<RoomEventLockDialog> createState() => _RoomEventLockDialogState();
}

class _RoomEventLockDialogState extends State<RoomEventLockDialog> {
  final _formKey = GlobalKey<FormState>();
  String _enteredPassword = '';
  bool _isLoading = false; // ローディング状態を管理する

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    return ChangeNotifierProvider<StockEventModel>(
      create: (_) => StockEventModel(myid: widget.id, roomid: widget.roomid,queid: '',),
      child: Consumer<StockEventModel>(
          builder: (context, model, child) {
          return Form(
            key: _formKey,
            child: AlertDialog(
              title: Center(child:
              Text(
                textAlign: TextAlign.left,
                'パスワードを入力',
                style: TextStyle(
                  fontFamily: 'Murecho',//カスタムフォント
                  fontWeight: FontWeight.w400,
                  fontSize: 20,
                ),
              ),
              ),
              content: SizedBox(
                      width: 400,
                      child: TextFormField(
                        cursorColor: Color.fromRGBO(131, 6, 255, 1),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'パスワードを入力してください';
                          }
                          return null; // 正誤はサーバーで判断するので、ここでは空チェックのみ
                        },
                        onChanged: (value) {
                          _enteredPassword = value;
                        },
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: _width * 0.025,
                            vertical: _height * 0.025,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: Color.fromRGBO(131, 6, 255, 1),
                            ),
                          ),
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
              actions: <Widget>[
                // ローディング中か、ボタンを表示するかを切り替える
                if (_isLoading)
                  const Center(child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: CircularProgressIndicator(),
                  ))
                else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                          child:Align(
                              alignment: Alignment(0, -0.2),
                              child: Murecho('キャンセル', 15)
                          ),
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          style: BlackButtonStyle(_width * 0.3 , _height * 0.07)
                      ),
                      SizedBox(
                        width: _width * 0.02,
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          if (_formKey.currentState?.validate() != true) return;

                          setState(() { _isLoading = true; });

                          // ① モデルのメソッドを呼び出し、その成否(isSuccess)を待つ
                          final isSuccess = await model.checkPasswordWithFunction(
                            ownerId: widget.id,
                            roomId: widget.roomid,
                            guessPassword: _enteredPassword,
                          );

                          if (!context.mounted) return;
                          setState(() { _isLoading = false; });

                          // ② ★★★ isSuccessが'true'の場合のみ、pop(true)を実行する ★★★
                          if (isSuccess) {
                            Navigator.of(context).pop(true);
                          } else {
                            // ③ isSuccessが'false'なら、エラーメッセージを表示する
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('パスワードが違います。')),
                            );
                          }
                        },
                        child: Murecho('Ok', 20),
                        style: PurpleButtonStyle(_width * 0.3, _height * 0.07),
                      ),
                    ],
                  ),
              ],
            ),
          );
        }
      ),
    );
  }
}

//ルームロックダイアログ
class QueEventLockDialog extends StatefulWidget{
  QueEventLockDialog({
    required this.quepassword,
    required this.roomid,
    required this.queid,
    required this.id,
    required this.title,
    required this.sub,
    required this.queCount,
    required this.startTime,
    required this.timeLimit,
    required this.peopleLimit,
    required this.peopleCount,
    required this.delete,
  });
  String quepassword;
  String roomid;
  String queid;
  String id;
  String? title;
  String? sub;
  int? queCount;
  var startTime;
  var timeLimit;
  var peopleLimit;
  var peopleCount;
  final bool? delete;


  @override
  State<QueEventLockDialog> createState() => _QueEventLockDialogState();
}
class _QueEventLockDialogState extends State<QueEventLockDialog> {
  final formKey = GlobalKey<FormState>();
  var guessPassword;
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<RoomPlayersModel>(
      create: (_) => RoomPlayersModel(
        homeid: widget.id,
        roomid: widget.roomid,)..fetchUser(),
      child: Consumer<RoomPlayersModel>(
          builder: (context, model, child) {
            return Form(
              key: formKey,
              child: AlertDialog(
                title: Center(child:
                Text(
                  textAlign: TextAlign.left,
                  '合言葉を入力',
                  style: TextStyle(
                    fontFamily: 'Murecho',//カスタムフォント
                    fontWeight: FontWeight.w400,
                    fontSize: 20,
                  ),
                ),
                ),
                actions: <Widget>[
                  Column(
                    children: [
                      SizedBox(
                        width: 400,
                        child: TextFormField(
                          cursorColor: Color.fromRGBO(36, 7, 255, 1),
                          validator: (value){
                            if(value != widget.quepassword){
                              return '合言葉が違います'; // エラーメッセージとして表示される
                            }},
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: _width * 0.025,
                              vertical: _height * 0.025,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: Color.fromRGBO(36, 7, 255, 1),
                              ),
                            ),
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          formKey.currentState?.validate();
                          if(formKey.currentState?.validate() == true){
                            model.addAllowQueinfo(widget.id,widget.roomid,widget.queid);
                            Navigator.of(context).pop(true);
                          }
                        },
                        child: Murecho('Ok', 30),
                        style: BlueButtonStyle
                          (
                            _width * 0.95, _height  * 0.07),
                      ),

                    ],
                  )
                ],
              ),
            );
          }
      ),
    );
  }
}

//ルームロックダイアログ
class RankTitleDialog extends StatefulWidget{
  RankTitleDialog({
    required this.openlimit,
    required this.queList,
    required this.rankplan,
    required this.roomid,
    required this.roomname,
  });
  final String? roomname;
  final String? openlimit;
  final queList;
  final String? rankplan;
  final String? roomid;

  @override
  State<RankTitleDialog> createState() => _RankTitleDialogState();
}
class _RankTitleDialogState extends State<RankTitleDialog> {
  final formKey = GlobalKey<FormState>();
  var guessPassword;
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider(
      create:(_) => RankMakeRuleModel(),
      child: Consumer<RankMakeRuleModel>(
          builder: (context, model, child) {
            return Form(
              key: formKey,
              child: AlertDialog(
                title: Center(child:
                Text(
                  textAlign: TextAlign.left,
                  'ランキングのタイトルを入力',
                  style: TextStyle(
                    fontFamily: 'Murecho',//カスタムフォント
                    fontWeight: FontWeight.w400,
                    fontSize: 20,
                  ),
                ),
                ),
                actions: <Widget>[
                  Column(
                    children: [
                      SizedBox(
                        width: 400,
                        child: TextFormField(
                          controller: model.ranknameController,
                          cursorColor: Color.fromRGBO(190, 2, 255, 1),
                          validator: (text){
                            if(text == null || text.isEmpty){
                              return 'ランキングタイトルを入力してください'; // エラーメッセージとして表示される
                            }
                            if(text != null && text.length > 50){
                              return '上限を超えています';
                            }
                          },
                          maxLength: 50,
                          inputFormatters: [
                            FilteringTextInputFormatter.deny(
                              RegExp(r'\s'),
                              //英数字、@、_、.、-のみ入力可にする
                            ),
                          ],
                          onChanged: (text){
                            setState(() {
                              model.setName(text);
                            });
                          },
                          decoration: InputDecoration(
                            hintText: '50字以内で入力',
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: _width * 0.025,
                              vertical: _height * 0.025,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: Color.fromRGBO(190, 2, 255, 1)
                              ),
                            ),
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton(
                              child:Align(
                                  alignment: Alignment(0, -0.2),
                                  child: Murecho('戻る', 20)
                              ),
                              onPressed: () {
                                Navigator.of(context).pop();
                              },
                              style: BlackButtonStyle(_width * 0.30 , _height * 0.07)
                          ),
                          SizedBox(
                            width: _width * 0.02,
                          ),
                          ElevatedButton(
                            onPressed: () async {
                              if(formKey.currentState!.validate()){
                                model.roomInfoPreSet();
                                await pushScreen<dynamic>(
                                  context,
                                  screen: RankCheckPage(
                                    roomid: widget.roomid,
                                    queList: widget.queList,
                                    rankname: '${model.rankname}',
                                    rankpassword:'',
                                    openmode: '',
                                    openlimit: widget.openlimit,
                                    playerPoint: '',
                                    playerRank: '',
                                    plan: widget.rankplan == 'qrank' ?
                                    'キューランキング' : 'ルームランキング', roomname: widget.roomname,
                                  ),
                                  withNavBar: false,
                                );
                              }
                            },
                            child: Murecho('確認する', 20),
                            style: MainColorButtonStyle(
                                _width * 0.30,
                                _height  * 0.07),
                          ),
                        ],
                      ),
                    ],
                  )
                ],
              ),
            );
          }
      ),
    );
  }
}

//キューニューフレンドダイアログ
class QNewEventFriendDialog extends StatefulWidget{
  QNewEventFriendDialog({
    required this.myid,
    required this.roomid,
    required this.queid,
});
  String? myid;
  String? roomid;
  String? queid;

  @override
  State<QNewEventFriendDialog> createState() => _QNewEventFriendDialogState();
}

class _QNewEventFriendDialogState extends State<QNewEventFriendDialog> {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RoomPlayersModel>.value(
      value:RoomPlayersModel(homeid: '', roomid: '')..allowQueRequestFetch(widget.myid, widget.roomid, widget.queid),
      child: Consumer<RoomPlayersModel>(
        builder: (context, model, child) {
          return AlertDialog(
            title: Text(
              textAlign: TextAlign.left,
              'このルームに入るには、\nホストの許可が必要です。',
              style: TextStyle(
                fontFamily: 'Murecho',//カスタムフォント
                fontWeight: FontWeight.w400,
                fontSize: 20,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('許可を申請しますか'),
                SizedBox(
                  height: 50,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 20,
                    ),
                    GestureDetector(
                      child: Text(
                        textAlign: TextAlign.left,
                        'いいえ',
                        style: TextStyle(
                          fontFamily: 'Murecho',//カスタムフォント
                          fontWeight: FontWeight.w400,
                          fontSize: 25,
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                      },
                    ),
                    Expanded(
                      child: SizedBox(
                      ),
                    ),
                    GestureDetector(
                      child: Text(
                        textAlign: TextAlign.left,
                        'はい',
                        style: TextStyle(
                          fontFamily: 'Murecho',//カスタムフォント
                          fontWeight: FontWeight.w400,
                          fontSize: 25,
                        ),
                      ),
                      onTap: () {
                        model.addAllowQueRequestUser(widget.myid,widget.roomid,widget.queid);

                        Navigator.pop(context);
                      },
                    ),
                    SizedBox(
                      width: 20,
                    ),
                  ],
                ),
              ],
            ),
          );
        }
      ),
    );
  }
}
//キューニューロックダイアログ
class QNewEventLockDialog extends StatelessWidget{
  const QNewEventLockDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return AlertDialog(
      title: Center(child:
      Text(
        textAlign: TextAlign.left,
        'パスワードを入力',
        style: TextStyle(
          fontFamily: 'Murecho',//カスタムフォント
          fontWeight: FontWeight.w400,
          fontSize: 20,
        ),
      ),
      ),
      actions: <Widget>[
        Column(
          children: [
            SizedBox(
              width: 400,
              child: TextField(
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            SizedBox(
              height: 10,
            ),
            ElevatedButton(
                child:Align(
                    alignment: Alignment(0, -0.2),
                    child: Murecho('OK', 20)
                ),
                onPressed: () async {
                  await pushScreen<dynamic>(
                  context,
                  screen: AnswerMakePage(title: null, timeLimit: null,
                      list: null, roomid: null, queid: null, myid: '', peopleLimit: null, queCount: 0, startTime: null,),
                  withNavBar: false,
                  );
                },
                style: BlueButtonStyle(_width * 0.95 , _height * 0.07)
            ),
          ],
        )
      ],
    );
  }
}

//ルームメイクダイアログ
class RoomMakeDialog extends StatelessWidget{

  RoomMakeDialog({super.key,
    required this.roomname,
    required this.roomsub,
    required this.roompassword,
    required this.openmode,
    required this.openlimit,
    required this.playerPoint,
    required this.playerRank,
    required this.plan,
    required this.queCount,
    required this.peopleCount,
    required this.cap,
  });

  final String? roomname;
  final String? roomsub;
  final String? roompassword;

  final String? openmode;
  final String? openlimit;
  final String? playerPoint;
  final String? playerRank;

  final String? plan;
  final int? queCount;
  final int? peopleCount;
  final int? cap;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RoomMakeCheckModel>(
      create: (_) => RoomMakeCheckModel(),
      child: Consumer<RoomMakeCheckModel>(
          builder: (context, model, child) {
          return Stack(
            children: [
              AlertDialog(
                title: Text(
                  textAlign: TextAlign.center,
                  '一度設定した\nルームプランは\n変更できません。\n'
                      'それ以外は変更可能です。',
                  style: TextStyle(
                    fontFamily: 'Murecho',//カスタムフォント
                    fontWeight: FontWeight.w400,
                    fontSize: 20,
                  ),
                ),
                content: Consumer<RoomMakeCheckModel>(
                  builder: (context, model, child)  {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          textAlign: TextAlign.left,
                          'ルームを作成しますか？',
                          style: TextStyle(
                            fontFamily: 'Murecho',//カスタムフォント
                            fontWeight: FontWeight.w400,
                            fontSize: 20,
                          ),
                        ),
                        SizedBox(
                          height: 50,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 20,
                            ),
                            GestureDetector(
                              child: Text(
                                textAlign: TextAlign.left,
                                'いいえ',
                                style: TextStyle(
                                  fontFamily: 'Murecho',//カスタムフォント
                                  fontWeight: FontWeight.w400,
                                  fontSize: 25,
                                ),
                              ),
                              onTap: () {
                                Navigator.pop(context);
                              },
                            ),
                            Expanded(
                              child: SizedBox(
                              ),
                            ),
                            GestureDetector(
                              child: Text(
                                textAlign: TextAlign.left,
                                'はい',
                                style: TextStyle(
                                  fontFamily: 'Murecho',//カスタムフォント
                                  fontWeight: FontWeight.w400,
                                  fontSize: 25,
                                ),
                              ),
                              onTap: () async {
                                model.startLoading();
                                try{
                                  model.roomname=roomname;
                                  model.roomsub=roomsub;
                                  model.roompassword=roompassword;

                                  model.openmode=openmode;
                                  model.openlimit=openlimit;
                                  model.playerPoint=playerPoint;
                                  model.playerRank=playerRank;

                                  model.plan=plan;
                                  model.queCount=queCount;
                                  model.peopleCount=peopleCount;
                                  model.cap=cap;
                                  await model.makeroom();
                                  await model.makemessage();
                                }finally{
                                  model.endingLoading();
                                  Navigator.popUntil(context, ModalRoute.withName('/MyHomePage'));
                                  final snackBar = SnackBar(
                                    backgroundColor: Color.fromRGBO(131, 6, 255, 1),
                                    content: Text('ルーム：\n$roomname\nを作成しました'),
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(snackBar);
                                }
                              },
                            ),
                            SizedBox(
                              width: 20,
                            ),
                          ],
                        ),
                      ],
                    );
                  }
                ),
              ),
              if(model.isLoading)
                Container(
                  color: Colors.black38,
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
            ],
          );
        }
      ),
    );
  }
}

class AccountDeleteDialog extends StatelessWidget{

  AccountDeleteDialog({super.key,
    required this.myid,
    required this.username,
  });

  final String? myid;
  final String? username;


  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RoomMakeCheckModel>(
      create: (_) => RoomMakeCheckModel(),
      child: Consumer<RoomMakeCheckModel>(
          builder: (context, model, child) {
            return Stack(
              children: [
                AlertDialog(
                  title: Text(
                    textAlign: TextAlign.center,
                    'アカウント削除を実行すると\n'
                        'アカウントに関連したデータは\n全て失われます。\n復元することはできません。',
                    style: TextStyle(
                      fontFamily: 'Murecho',//カスタムフォント
                      fontWeight: FontWeight.w400,
                      fontSize: 20,
                    ),
                  ),
                  content: Consumer<RoomMakeCheckModel>(
                      builder: (context, model, child)  {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              textAlign: TextAlign.left,
                              'アカウント削除を実行しますか',
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 20,
                              ),
                            ),
                            SizedBox(
                              height: 50,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 20,
                                ),
                                GestureDetector(
                                  child: Text(
                                    textAlign: TextAlign.left,
                                    'いいえ',
                                    style: TextStyle(
                                      fontFamily: 'Murecho',//カスタムフォント
                                      fontWeight: FontWeight.w400,
                                      fontSize: 25,
                                    ),
                                  ),
                                  onTap: () {
                                    Navigator.pop(context);
                                  },
                                ),
                                Expanded(
                                  child: SizedBox(
                                  ),
                                ),
                                GestureDetector(
                                  child: Text(
                                    textAlign: TextAlign.left,
                                    'はい',
                                    style: TextStyle(
                                      fontFamily: 'Murecho',//カスタムフォント
                                      fontWeight: FontWeight.w400,
                                      fontSize: 25,
                                    ),
                                  ),
                                  onTap: () async {
                                    model.startLoading();
                                    try{
                                      model.deleteAccount(username!);
                                    }finally{
                                      model.endingLoading();
                                      Navigator.pushAndRemoveUntil(
                                          context,
                                          new MaterialPageRoute(
                                              builder: (context) => new LoginAlreadyPage()),
                                              (_) => false);
                                      final snackBar = SnackBar(
                                        backgroundColor: Color.fromRGBO(131, 6, 255, 1),
                                        content: Text('アカウントを削除しました'),
                                      );
                                      ScaffoldMessenger.of(context).showSnackBar(snackBar);
                                    }
                                  },
                                ),
                                SizedBox(
                                  width: 20,
                                ),
                              ],
                            ),
                          ],
                        );
                      }
                  ),
                ),
                if(model.isLoading)
                  Container(
                    color: Colors.black38,
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
              ],
            );
          }
      ),
    );
  }
}

//ルームリミットエディットダイアログ
class RoomLimitEditDialog extends StatefulWidget{
  RoomLimitEditDialog({super.key,
    required this.id,
    required this.roomname,
    required this.roomsub,
    required this.roompassword,
    required this.openlimit,
  });

  final String? id;
  final String? roomname;
  final String? roomsub;
  final String? roompassword;

  final String? openlimit;
  @override
  State<RoomLimitEditDialog> createState() => _RoomLimitEditDialogState();
}

class _RoomLimitEditDialogState extends State<RoomLimitEditDialog> {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RoomOwnerLrecheckModel>(
      create: (_) => RoomOwnerLrecheckModel(),
      child: Consumer<RoomOwnerLrecheckModel>(
          builder:  (context, model, child) {
            return Stack(
              children: [
                AlertDialog(
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        textAlign: TextAlign.left,
                        'よろしいですか？',
                        style: TextStyle(
                          fontFamily: 'Murecho',//カスタムフォント
                          fontWeight: FontWeight.w400,
                          fontSize: 20,
                        ),
                      ),
                      SizedBox(
                        height: 50,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 20,
                          ),
                          GestureDetector(
                            child: Text(
                              textAlign: TextAlign.left,
                              'いいえ',
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 25,
                              ),
                            ),
                            onTap: () {
                              Navigator.pop(context);
                            },
                          ),
                          Expanded(
                            child: SizedBox(
                            ),
                          ),
                          GestureDetector(
                            child: Text(
                              textAlign: TextAlign.left,
                              'はい',
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 25,
                              ),
                            ),
                            onTap: () async {
                              bool isSuccess = false; // 成功/失敗フラグ

                              try {
                                // 1. Dialogのwidgetから受け取った値をModelのプロパティに設定
                                model.id = widget.id;
                                model.roomname = widget.roomname;
                                model.roomsub = widget.roomsub;
                                model.roompassword = widget.roompassword;
                                model.openlimit = widget.openlimit;

                                // 2. 新しいCloud Functionを呼び出すメソッドを実行
                                isSuccess = await model.updateRoomWithFunction();

                              } finally {

                                // 3. 処理結果に応じてSnackBarのメッセージを切り替え
                                final snackBar = SnackBar(
                                  backgroundColor: isSuccess
                                      ? const Color.fromRGBO(131, 6, 255, 1) // 成功時の色
                                      : Colors.red, // 失敗時の色
                                  content: Text(
                                    isSuccess
                                        ? 'ルーム：\n${widget.roomname}\nを更新しました'
                                        : 'ルームの更新に失敗しました。',
                                  ),
                                );
                                // contextが有効な場合のみSnackBarを表示
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(snackBar);
                                }
                              }

                              // 4. contextが有効な場合のみ画面遷移を実行
                              if (mounted) {
                                Navigator.popUntil(context, ModalRoute.withName('/RoomMyPage'));
                              }
                            },
                          ),
                          SizedBox(
                            width: 20,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if(model.isLoading)
                  Container(
                    color: Colors.black38,
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
              ],
            );

          }
      ),
    );
  }
}
//ルームリムーブダイアログ
class RoomRemoveDialog extends StatefulWidget{
  RoomRemoveDialog({super.key,
    required this.id,
    required this.roomname,
    required this.roomsub,
    required this.roompassword,
    required this.openlimit,
  });

  final String? id;
  final String? roomname;
  final String? roomsub;
  final String? roompassword;

  final String? openlimit;

  @override
  State<RoomRemoveDialog> createState() => _RoomRemoveDialogState();
}

class _RoomRemoveDialogState extends State<RoomRemoveDialog> {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RoomOwnerLrecheckModel>(
      create: (_) => RoomOwnerLrecheckModel(),
      child: Consumer<RoomOwnerLrecheckModel>(
          builder:  (context, model, child) {
            return AlertDialog(
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    textAlign: TextAlign.left,
                    'ルーム名：\n"${widget.roomname}"\nに関連する全てのデータが\n削除されます。'
                        '\n削除しますか?',
                    style: TextStyle(
                      fontFamily: 'Murecho',//カスタムフォント
                      fontWeight: FontWeight.w400,
                      fontSize: 20,
                    ),
                  ),
                  SizedBox(
                    height: 50,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 20,
                      ),
                      GestureDetector(
                        child: Text(
                          textAlign: TextAlign.left,
                          'いいえ',
                          style: TextStyle(
                            fontFamily: 'Murecho',//カスタムフォント
                            fontWeight: FontWeight.w400,
                            fontSize: 25,
                          ),
                        ),
                        onTap: () {
                          Navigator.pop(context);
                        },
                      ),
                      Expanded(
                        child: SizedBox(
                        ),
                      ),
                      GestureDetector(
                        child: Text(
                          textAlign: TextAlign.left,
                          'はい',
                          style: TextStyle(
                            fontFamily: 'Murecho',//カスタムフォント
                            fontWeight: FontWeight.w400,
                            fontSize: 25,
                          ),
                        ),
                        onTap: () async {
                          model.startLoading();
                          try{
                            model.id = widget.id;
                            await model.removeroom();
                          }finally{
                            model.endingLoading();
                            final snackBar = SnackBar(
                              backgroundColor: Color.fromRGBO(131, 6, 255, 1),
                              content: Text('ルーム名：\n${widget.roomname}\nを削除しました'),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(snackBar);
                          }
                          Navigator.popUntil(context, ModalRoute.withName('/MyHomePage'));
                        },
                      ),
                      SizedBox(
                        width: 20,
                      ),
                    ],
                  ),
                ],
              ),
            );
          }
      ),
    );
  }
}

//キューリムーブダイアログ
class QueRemoveDialog extends StatefulWidget{
  QueRemoveDialog({super.key,
    required this.myid,
    required this.roomid,
    required this.queid,
    required this.title,
    required this.sub,
  });

  final String? myid;
  final String? roomid;
  final String? queid;
  final String? title;
  final String? sub;

  @override
  State<QueRemoveDialog> createState() => _QueRemoveDialogState();
}
class _QueRemoveDialogState extends State<QueRemoveDialog> {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<OwnerCheckModel>(
      create: (_) => OwnerCheckModel(
          myid: widget.myid,
          roomid: widget.roomid,
          queid: widget.queid, myname: '', title: ''),
      child: Consumer<OwnerCheckModel>(
          builder:  (context, model, child) {
            return Stack(
              children: [
                AlertDialog(
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        textAlign: TextAlign.left,
                        'キューのテーマ：\n"${widget.title}"\nに関連する全てのデータが\n削除されます。'
                            '\nまたリミットプランの場合、\n作成可能な問題数が\n元に戻ることはありません。'
                            '\n'
                            '\nキューを削除しますか?',
                        style: TextStyle(
                          fontFamily: 'Murecho',//カスタムフォント
                          fontWeight: FontWeight.w400,
                          fontSize: 20,
                        ),
                      ),
                      SizedBox(
                        height: 50,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 20,
                          ),
                          GestureDetector(
                            child: Text(
                              textAlign: TextAlign.left,
                              'いいえ',
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 25,
                              ),
                            ),
                            onTap: () {
                              Navigator.pop(context);
                            },
                          ),
                          Expanded(
                            child: SizedBox(
                            ),
                          ),
                          GestureDetector(
                            child: Text(
                              textAlign: TextAlign.left,
                              'はい',
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 25,
                              ),
                            ),
                            onTap: () async {
                              model.startLoading();
                              try{
                                await model.removeque();
                              }finally{
                                model.endingLoading();
                                final snackBar = SnackBar(
                                  backgroundColor: Color.fromRGBO(36, 7, 255, 1),
                                  content: Text('キューのテーマ：\n${widget.title}\nを削除しました'),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(snackBar);
                              }
                              Navigator.popUntil(context, ModalRoute.withName('/RoomMyPage'));
                            },
                          ),
                          SizedBox(
                            width: 20,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if(model.isLoading)
                  Container(
                    color: Colors.black38,
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
              ],
            );
          }
      ),
    );
  }
}

class QueSaveRemoveDialog extends StatefulWidget{
  QueSaveRemoveDialog({super.key,
    required this.myid,
    required this.roomid,
    required this.queid,
    required this.title,
    required this.sub,
  });

  final String? myid;
  final String? roomid;
  final String? queid;
  final String? title;
  final String? sub;


  @override
  State<QueSaveRemoveDialog> createState() => _QueSaveRemoveDialogState();
}
class _QueSaveRemoveDialogState extends State<QueSaveRemoveDialog> {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<OwnerCheckModel>(
      create: (_) => OwnerCheckModel(
          myid: widget.myid,
          roomid: widget.roomid,
          queid: widget.queid,myname: '', title: ''),
      child: Consumer<OwnerCheckModel>(
          builder:  (context, model, child) {
            return Stack(
              children: [
                AlertDialog(
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        textAlign: TextAlign.left,
                        '保存されているキュー名：\n"${widget.title}"\nに関連する全てのデータが\n削除されます。'
                            '\nまたリミットプランの場合、\n作成可能な問題数が\n元に戻ることはありません。'
                            '\n'
                            '\nキューを削除しますか?',
                        style: TextStyle(
                          fontFamily: 'Murecho',//カスタムフォント
                          fontWeight: FontWeight.w400,
                          fontSize: 20,
                        ),
                      ),
                      SizedBox(
                        height: 50,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 20,
                          ),
                          GestureDetector(
                            child: Text(
                              textAlign: TextAlign.left,
                              'いいえ',
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 25,
                              ),
                            ),
                            onTap: () {
                              Navigator.pop(context);
                            },
                          ),
                          Expanded(
                            child: SizedBox(
                            ),
                          ),
                          GestureDetector(
                            child: Text(
                              textAlign: TextAlign.left,
                              'はい',
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 25,
                              ),
                            ),
                            onTap: () async {
                              model.startLoading();
                              try{
                                await model.saveremoveque();
                              }finally{
                                model.endingLoading();
                                final snackBar = SnackBar(
                                  backgroundColor: Color.fromRGBO(36, 7, 255, 1),
                                  content: Text('保存されているキュー名：\n${widget.title}\nを削除しました'),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(snackBar);
                              }
                              Navigator.popUntil(context, ModalRoute.withName('/RoomMyPage'));
                            },
                          ),
                          SizedBox(
                            width: 20,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if(model.isLoading)
                  Container(
                    color: Colors.black38,
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
              ],
            );
          }
      ),
    );
  }
}

//キューフィンハンドダイアログ
class QueFinhandDialog extends StatefulWidget{
  QueFinhandDialog({super.key,
    required this.myid,
    required this.roomid,
    required this.queid,
    required this.title,
    required this.myname,
  });

  final String? myid;
  final String? roomid;
  final String? queid;
  final String? title;
  final String? myname;

  @override
  State<QueFinhandDialog> createState() => _QueFinhandDialogState();
}
class _QueFinhandDialogState extends State<QueFinhandDialog> {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<OwnerCheckModel>(
      create: (_) => OwnerCheckModel(
          myid: widget.myid,
          roomid: widget.roomid,
          queid: widget.queid,
          myname: widget.myname,
          title: widget.title),
      child: Consumer<OwnerCheckModel>(
          builder:  (context, model, child) {
            return Stack(
              children: [
                AlertDialog(
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        textAlign: TextAlign.left,
                        'キュー：\n"${widget.title}"\nの回答受付を終了します。'
                            '\n'
                            '\nよろしいですか？',
                        style: TextStyle(
                          fontFamily: 'Murecho',//カスタムフォント
                          fontWeight: FontWeight.w400,
                          fontSize: 20,
                        ),
                      ),
                      SizedBox(
                        height: 50,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 20,
                          ),
                          GestureDetector(
                            child: Text(
                              textAlign: TextAlign.left,
                              'いいえ',
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 25,
                              ),
                            ),
                            onTap: () {
                              Navigator.pop(context);
                            },
                          ),
                          Expanded(
                            child: SizedBox(
                            ),
                          ),
                          GestureDetector(
                            child: Text(
                              textAlign: TextAlign.left,
                              'はい',
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 25,
                              ),
                            ),
                            onTap: () async {
                              model.startLoading();
                              model.finishBool = true;
                              try{
                                await model.finhand();
                                await model.makemessage();
                              }finally{
                                await model.endingLoading();
                                model.finishBool = false;
                                final snackBar = SnackBar(
                                  backgroundColor: Color.fromRGBO(36, 7, 255, 1),
                                  content: Text('キュー：\n${widget.title}\nの回答受付を\n終了しました。'),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(snackBar);
                              }
                              Navigator.popUntil(context, ModalRoute.withName('/RoomMyPage'));
                            },
                          ),
                          SizedBox(
                            width: 20,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if(model.isLoading)
                  Container(
                    color: Colors.black38,
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
              ],
            );
          }
      ),
    );
  }
}

//キュータイムセットキャンセルダイアログ
class QueTimesetCancelDialog extends StatefulWidget{
  QueTimesetCancelDialog({super.key,
    required this.myid,
    required this.roomid,
    required this.queid,
    required this.title,
  });

  final String? myid;
  final String? roomid;
  final String? queid;
  final String? title;

  @override
  State<QueTimesetCancelDialog> createState() => _QueTimesetCancelDialogState();
}
class _QueTimesetCancelDialogState extends State<QueTimesetCancelDialog> {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<OwnerAnswerCheckModel>(
      create: (_) => OwnerAnswerCheckModel(
          myid: widget.myid,
          roomid: widget.roomid,
          queid: widget.queid,
          myname: '', title: '',
          roomname: '',
          openlimit: '',
          guessList: null),
      child: Consumer<OwnerAnswerCheckModel>(
          builder:  (context, model, child) {
            return Stack(
              children: [
                AlertDialog(
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        textAlign: TextAlign.left,
                        'キュー名：\n"${widget.title}"\nの答えの発表を\n中止します。'
                            '\n答えは再度入力可能です。'
                        '\n'
                            '\nよろしいですか？',
                        style: TextStyle(
                          fontFamily: 'Murecho',//カスタムフォント
                          fontWeight: FontWeight.w400,
                          fontSize: 20,
                        ),
                      ),
                      SizedBox(
                        height: 50,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 20,
                          ),
                          GestureDetector(
                            child: Text(
                              textAlign: TextAlign.left,
                              'いいえ',
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 25,
                              ),
                            ),
                            onTap: () {
                              Navigator.pop(context);
                            },
                          ),
                          Expanded(
                            child: SizedBox(
                            ),
                          ),
                          GestureDetector(
                            child: Text(
                              textAlign: TextAlign.left,
                              'はい',
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 25,
                              ),
                            ),
                            onTap: () async {
                              model.startLoading();
                              try{
                                await model.timesetCancel(
                                    widget.myid,
                                    widget.roomid,
                                    widget.queid);
                              }finally{
                                model.endingLoading();
                                final snackBar = SnackBar(
                                  backgroundColor: Color.fromRGBO(36, 7, 255, 1),
                                  content: Text('キュー名：\n${widget.title}\nの答えの発表を\n中止しました。'),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(snackBar);
                              }
                              Navigator.popUntil(context, (route) => route.isFirst);
                            },
                          ),
                          SizedBox(
                            width: 20,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if(model.isLoading)
                  Container(
                    color: Colors.black38,
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
              ],
            );
          }
      ),
    );
  }
}

//ルームスプレッドエディットダイアログ
class RoomSpreadEditDialog extends StatelessWidget{
  const RoomSpreadEditDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            textAlign: TextAlign.left,
            'よろしいですか',
            style: TextStyle(
              fontFamily: 'Murecho',//カスタムフォント
              fontWeight: FontWeight.w400,
              fontSize: 20,
            ),
          ),
          SizedBox(
            height: 50,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 20,
              ),
              GestureDetector(
                child: Text(
                  textAlign: TextAlign.left,
                  'いいえ',
                  style: TextStyle(
                    fontFamily: 'Murecho',//カスタムフォント
                    fontWeight: FontWeight.w400,
                    fontSize: 25,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              Expanded(
                child: SizedBox(
                ),
              ),
              GestureDetector(
                child: Text(
                  textAlign: TextAlign.left,
                  'はい',
                  style: TextStyle(
                    fontFamily: 'Murecho',//カスタムフォント
                    fontWeight: FontWeight.w400,
                    fontSize: 25,
                  ),
                ),
                onTap: () {
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
              ),
              SizedBox(
                width: 20,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

//ルームオーナーバイエディットダイアログ
class RoomOwnerBuyEditDialog extends StatelessWidget{
  RoomOwnerBuyEditDialog({super.key,
    required this.id,
    required this.queCount,
    required this.newQueCount,
    required this.peopleCount,
    required this.newPeopleCount,
  });

  final String? id;
  final int? queCount;
  final int? newQueCount;
  final int? peopleCount;
  final int? newPeopleCount;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RoomOwnerBuyEditModel>(
      create: (_) => RoomOwnerBuyEditModel(
          id, queCount, newQueCount, peopleCount, newPeopleCount),
      child: Consumer<RoomOwnerBuyEditModel>(
        builder: (context, model, child) {
          return AlertDialog(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  textAlign: TextAlign.left,
                  '問題数\n'
                      '$newQueCount個\n'
                      '人数\n'
                      '$newPeopleCount人\n'
                      'でよろしいですか',
                  style: TextStyle(
                    fontFamily: 'Murecho',//カスタムフォント
                    fontWeight: FontWeight.w400,
                    fontSize: 20,
                  ),
                ),
                SizedBox(
                  height: 50,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 20,
                    ),
                    GestureDetector(
                      child: Text(
                        textAlign: TextAlign.left,
                        'いいえ',
                        style: TextStyle(
                          fontFamily: 'Murecho',//カスタムフォント
                          fontWeight: FontWeight.w400,
                          fontSize: 25,
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                      },
                    ),
                    Expanded(
                      child: SizedBox(
                      ),
                    ),
                    GestureDetector(
                      child: Text(
                        textAlign: TextAlign.left,
                        'はい',
                        style: TextStyle(
                          fontFamily: 'Murecho',//カスタムフォント
                          fontWeight: FontWeight.w400,
                          fontSize: 25,
                        ),
                      ),
                      onTap: () async {
                        model.startLoading();
                        try{
                          model.id = id;
                          model.newQueCount = newQueCount;
                          model.newPeopleCount = newPeopleCount;
                          await model.extendroom();
                          Navigator.popUntil(context, ModalRoute.withName('/RoomMyPage'));
                        }finally{
                          model.endingLoading();
                          final snackBar = SnackBar(
                            backgroundColor: Color.fromRGBO(131, 6, 255, 1),
                            content: Text('拡張しました'),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(snackBar);
                        }
                      },
                    ),
                    SizedBox(
                      width: 20,
                    ),
                  ],
                ),
              ],
            ),
          );
        }
      ),
    );
  }
}

//ルームセーブダイアログ
class RoomSaveDialog extends StatelessWidget{
  RoomSaveDialog({super.key,
    required this.roomname,
    required this.roomsub,
    required this.roompassword,
    required this.openmode,
    required this.openlimit,
    required this.playerPoint,
    required this.playerRank,
    required this.plan,
    required this.queCount,
    required this.peopleCount,
    required this.cap,
  });

  final String? roomname;
  final String? roomsub;
  final String? roompassword;

  final String? openmode;
  final String? openlimit;
  final String? playerPoint;
  final String? playerRank;

  final String? plan;
  final int? queCount;
  final int? peopleCount;
  final int? cap;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RoomMakeCheckModel>(
      create: (_) => RoomMakeCheckModel(),
      child: AlertDialog(
        title: Text(
          textAlign: TextAlign.center,
          'このルームはまだ\n公開されません。 \n「保存から部屋を作成する」から\n'
              '選んでルームを作成できるようになります。。',
          style: TextStyle(
            fontFamily: 'Murecho',//カスタムフォント
            fontWeight: FontWeight.w400,
            fontSize: 20,
          ),
        ),
        content: Consumer<RoomMakeCheckModel>(
          builder: (context, model, child)  {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  textAlign: TextAlign.left,
                  'ルームを保存しますか？',
                  style: TextStyle(
                    fontFamily: 'Murecho',//カスタムフォント
                    fontWeight: FontWeight.w400,
                    fontSize: 20,
                  ),
                ),
                SizedBox(
                  height: 50,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 20,
                    ),
                    GestureDetector(
                      child: Text(
                        textAlign: TextAlign.left,
                        'いいえ',
                        style: TextStyle(
                          fontFamily: 'Murecho',//カスタムフォント
                          fontWeight: FontWeight.w400,
                          fontSize: 25,
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                      },
                    ),
                    Expanded(
                      child: SizedBox(
                      ),
                    ),
                    GestureDetector(
                      child: Text(
                        textAlign: TextAlign.left,
                        'はい',
                        style: TextStyle(
                          fontFamily: 'Murecho',//カスタムフォント
                          fontWeight: FontWeight.w400,
                          fontSize: 25,
                        ),
                      ),
                      onTap: () async {
                        model.startLoading();
                        try{
                          model.roomname=roomname;
                          model.roomsub=roomsub;
                          model.roompassword=roompassword;

                          model.openmode=openmode;
                          model.openlimit=openlimit;
                          model.playerPoint=playerPoint;
                          model.playerRank=playerRank;

                          model.plan=plan;
                          model.queCount=queCount;
                          model.peopleCount=peopleCount;
                          model.cap=cap;
                          await model.saveroom();
                          Navigator.popUntil(context, (route) => route.isFirst);
                        }catch(e){
                          final snackBar = SnackBar(
                            backgroundColor: Colors.red,
                            content: Text(e.toString()),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(snackBar);
                        }finally{
                          model.endingLoading();
                        }
                        Navigator.popUntil(context, (route) => route.isFirst);
                      },
                    ),
                    SizedBox(
                      width: 20,
                    ),
                  ],
                ),
              ],
            );
          }
        ),
      ),
    );
  }
}

//キューメイクダイアログ
class QueMakeDialog extends StatefulWidget{
  QueMakeDialog({super.key,
    required this.startTimeFree,
    required this.endTimeFree,
    required this.pushId,
    required this.openlimit,
    required this.icon,
    required this.roomname,
    required this.title,
    required this.sub,
    required this.id,
    required this.queList,
    required this.starttime,
    required this.endtime,
    });
  bool? startTimeFree;
  bool? endTimeFree;
  int pushId;
  String? openlimit;
  String? icon;
  String roomname;
  String title;
  String sub;
  String id;
  var queList;
  Timestamp starttime;
  Timestamp? endtime;

  @override
  State<QueMakeDialog> createState() => _QueMakeDialogState();
}

class _QueMakeDialogState extends State<QueMakeDialog> {

  var tokenText = '';
  final fcm = FirebaseMessaging.instance;
  Future getToken() async {
    final token = await fcm.getToken();
    setState(() {
      tokenText = token!;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<QueMakeCheckModel>(
      create: (_) => QueMakeCheckModel(id: widget.id, openlimit: widget.openlimit),
      child: Consumer<QueMakeCheckModel>(
          builder: (context, model, child) {
          return Stack(
            children: [
              AlertDialog(
                title: Text(
                  textAlign: TextAlign.center,
                  '一度設定した  \n問題は編集できません。\n'
                      '削除は可能です。',
                  style: TextStyle(
                    fontFamily: 'Murecho',//カスタムフォント
                    fontWeight: FontWeight.w400,
                    fontSize: 20,
                  ),
                ),
                content: Consumer<QueMakeCheckModel>(
                  builder: (context, model, child) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          textAlign: TextAlign.left,
                          'キューを作成しますか？',
                          style: TextStyle(
                            fontFamily: 'Murecho',//カスタムフォント
                            fontWeight: FontWeight.w400,
                            fontSize: 20,
                          ),
                        ),
                        SizedBox(
                          height: 50,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 20,
                            ),
                            GestureDetector(
                              child: Text(
                                textAlign: TextAlign.left,
                                'いいえ',
                                style: TextStyle(
                                  fontFamily: 'Murecho',//カスタムフォント
                                  fontWeight: FontWeight.w400,
                                  fontSize: 25,
                                ),
                              ),
                              onTap: () {
                                Navigator.pop(context);
                              },
                            ),
                            Expanded(
                              child: SizedBox(
                              ),
                            ),
                            GestureDetector(
                              child: Text(
                                textAlign: TextAlign.left,
                                'はい',
                                style: TextStyle(
                                  fontFamily: 'Murecho',//カスタムフォント
                                  fontWeight: FontWeight.w400,
                                  fontSize: 25,
                                ),
                              ),
                              // onTap: () async {
                              //   model.startLoading();
                              //   try {
                              //     // 1. モデルにWidgetから受け取ったデータをセット
                              //     model.icon = widget.icon;
                              //     model.roomname = widget.roomname;
                              //     model.title = widget.title;
                              //     model.sub = widget.sub;
                              //     model.queList = widget.queList;
                              //     model.starttime = widget.starttime;
                              //     model.endtime = widget.endtime;
                              //     // このfetchUserはmakequeの前にあるので、そのまま残します
                              //     await model.fetchUser();
                              //
                              //     // 2. ★★★ ここでmakequeをcreateQueByFunctionに差し替える ★★★
                              //     final String? newQueId = await model.createQueByFunction();
                              //
                              //     // 3. 成功した場合のみ後続処理を実行
                              //     if (newQueId != null) {
                              //       // 成功したので、後続の通知処理などを実行
                              //       if (widget.startTimeFree == false) {
                              //         await model.deletePushNotification();
                              //         Duration age = widget.starttime.toDate().difference(DateTime.now());
                              //         // ageが負でないことを確認
                              //         if (!age.isNegative) {
                              //           Future.delayed(age, () async {
                              //             await model.checkFinhand(DateTime.now());
                              //             if(model.deleteCheckBool == false){
                              //               if(model.timesetCancelBool == true){
                              //                 model.timesetCancelBool = false;
                              //               }else{
                              //                 await model.deleteCheck();
                              //                 if(model.deleteCheckBool == false){
                              //                   if(widget.openlimit == ''){
                              //                     await model.makemessage();
                              //                   }else{
                              //                     await model.makeAllowmessage(widget.id);
                              //                   }
                              //                   model.timesetCancelBool = false;
                              //                 }
                              //               }
                              //             }
                              //           });
                              //         }
                              //       } else if (widget.startTimeFree == true) {
                              //         if (widget.openlimit == '') {
                              //           await model.makemessage();
                              //         } else {
                              //           await model.makeAllowmessage(widget.id);
                              //         }
                              //       }
                              //     } else {
                              //       // createQueByFunctionがnullを返した場合（失敗した場合）
                              //       // 必要であれば、ここでユーザーにエラーを通知する
                              //       print("キューの作成に失敗し、後続処理はキャンセルされました。");
                              //     }
                              //   } finally {
                              //     model.endingLoading();
                              //     // contextが有効な場合のみ画面遷移・SnackBar表示を行う
                              //     if(mounted) {
                              //       Navigator.pop(context);
                              //       Navigator.popUntil(context, ModalRoute.withName('/RoomMyPage'));
                              //       final snackBar = SnackBar(
                              //         backgroundColor: const Color.fromRGBO(36, 7, 255, 1),
                              //         content: Text('キュー：\n${widget.title}\nを作成しました'),
                              //       );
                              //       ScaffoldMessenger.of(context).showSnackBar(snackBar);
                              //     }
                              //   }
                              // },
                              onTap: () async {
                                model.startLoading();
                                try {
                                  // 1. モデルにWidgetから受け取ったデータをセット
                                  model.icon = widget.icon;
                                  model.roomname = widget.roomname;
                                  model.title = widget.title;
                                  model.sub = widget.sub;
                                  model.queList = widget.queList;
                                  model.starttime = widget.starttime;
                                  model.endtime = widget.endtime;
                                  // このfetchUserはmakequeの前にあるので、そのまま残します
                                  await model.fetchUser();

                                  // 2. ★★★ ここでmakequeをcreateQueByFunctionに差し替える ★★★
                                  final String? newQueId = await model.createQueByFunction();

                                  // 3. 成功した場合のみ後続処理を実行
                                  if (newQueId != null) {
                                    // 成功したので、後続の通知処理などを実行
                                    if (widget.startTimeFree == false) {
                                      await model.deletePushNotification();
                                      Duration age = widget.starttime.toDate().difference(DateTime.now());
                                      // ageが負でないことを確認
                                      if (!age.isNegative) {
                                        Future.delayed(age, () async {
                                          await model.checkFinhand(DateTime.now());
                                          if(model.deleteCheckBool == false){
                                            if(model.timesetCancelBool == true){
                                              model.timesetCancelBool = false;
                                            }else{
                                              await model.deleteCheck();
                                              if(model.deleteCheckBool == false){
                                                if(widget.openlimit == ''){
                                                  await model.makemessage();
                                                }else{
                                                  await model.makeAllowmessage(widget.id);
                                                }
                                                model.timesetCancelBool = false;
                                              }
                                            }
                                          }
                                        });
                                      }
                                    } else if (widget.startTimeFree == true) {
                                      if (widget.openlimit == '') {
                                        await model.makemessage();
                                      } else {
                                        await model.makeAllowmessage(widget.id);
                                      }
                                    }

                                    // ★追加部分：endTimeFreeがfalseの場合の終了通知ロジック
                                    if (widget.endTimeFree == false && widget.endtime != null) {
                                      Duration ageEnd = widget.endtime!.toDate().difference(DateTime.now());
                                      if (!ageEnd.isNegative) {
                                        Future.delayed(ageEnd, () async {
                                          await model.checkFinhand(DateTime.now());
                                          if(model.deleteCheckBool == false){
                                            if(model.timesetCancelBool == true){
                                              model.timesetCancelBool = false;
                                            }else{
                                              await model.deleteCheck();
                                              if(model.deleteCheckBool == false){
                                                if(widget.openlimit == ''){
                                                  // 終了通知として呼び出し
                                                  await model.makemessage(isEndTime: true);
                                                }else{
                                                  // 許可制ルームの場合は現状開始通知のみ（必要であればここに追加）
                                                  await model.makeAllowmessage(widget.id);
                                                }
                                                model.timesetCancelBool = false;
                                              }
                                            }
                                          }
                                        });
                                      }
                                    }
                                  } else {
                                    // createQueByFunctionがnullを返した場合（失敗した場合）
                                    // 必要であれば、ここでユーザーにエラーを通知する
                                    print("キューの作成に失敗し、後続処理はキャンセルされました。");
                                  }
                                } finally {
                                  model.endingLoading();
                                  // contextが有効な場合のみ画面遷移・SnackBar表示を行う
                                  if(mounted) {
                                    Navigator.pop(context);
                                    Navigator.popUntil(context, ModalRoute.withName('/RoomMyPage'));
                                    final snackBar = SnackBar(
                                      backgroundColor: const Color.fromRGBO(36, 7, 255, 1),
                                      content: Text('キュー：\n${widget.title}\nを作成しました'),
                                    );
                                    ScaffoldMessenger.of(context).showSnackBar(snackBar);
                                  }
                                }
                              },
                            ),
                            SizedBox(
                              width: 20,
                            ),
                          ],
                        ),
                      ],
                    );
                  }
                ),
              ),
              if(model.isLoading)
                Container(
                  color: Colors.black38,
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
            ],
          );
        }
      ),
    );
  }
}

//キューメイクダイアログ
class QueSaveMakeDialog extends StatelessWidget{

  QueSaveMakeDialog({super.key,
    required this.openlimit,
    required this.icon,
    required this.roomname,
    required this.title,
    required this.sub,
    required this.roomid,
    required this.queid,
    required this.queList,
    required this.starttime,
    required this.endtime,
    required this.startTimeFree,
    required this.endTimeFree,
  });

  String? openlimit;
  String? icon;
  String roomname;
  String title;
  String sub;
  String roomid;
  String queid;
  var queList;
  Timestamp starttime;
  Timestamp endtime;
  bool startTimeFree;
  bool endTimeFree;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<QueMakeCheckModel>.value(
      value: QueMakeCheckModel(id: roomid, openlimit: openlimit),
      child: Consumer<QueMakeCheckModel>(
          builder: (context, model, child) {
          return Stack(
            children: [
              AlertDialog(
                title: Text(
                  textAlign: TextAlign.center,
                  '一度設定した  \n問題は編集できません。\n'
                      '削除は可能です。',
                  style: TextStyle(
                    fontFamily: 'Murecho',//カスタムフォント
                    fontWeight: FontWeight.w400,
                    fontSize: 20,
                  ),
                ),
                content: Consumer<QueMakeCheckModel>(
                    builder: (context, model, child) {
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            textAlign: TextAlign.left,
                            'キューを作成しますか？',
                            style: TextStyle(
                              fontFamily: 'Murecho',//カスタムフォント
                              fontWeight: FontWeight.w400,
                              fontSize: 20,
                            ),
                          ),
                          SizedBox(
                            height: 50,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 20,
                              ),
                              GestureDetector(
                                child: Text(
                                  textAlign: TextAlign.left,
                                  'いいえ',
                                  style: TextStyle(
                                    fontFamily: 'Murecho',//カスタムフォント
                                    fontWeight: FontWeight.w400,
                                    fontSize: 25,
                                  ),
                                ),
                                onTap: () {
                                  Navigator.pop(context);
                                },
                              ),
                              Expanded(
                                child: SizedBox(
                                ),
                              ),
                              GestureDetector(
                                child: Text(
                                  textAlign: TextAlign.left,
                                  'はい',
                                  style: TextStyle(
                                    fontFamily: 'Murecho',//カスタムフォント
                                    fontWeight: FontWeight.w400,
                                    fontSize: 25,
                                  ),
                                ),
                                onTap: () async{
                                  model.startLoading();
                                  try{
                                    // ---【変更なし】あなたの元のコードのまま。今度こそ、何も変更していません。 ---
                                    model.icon = icon;
                                    model.roomname = roomname;
                                    model.title = title;
                                    sub.isEmpty || sub == null || sub == '' ? model.sub = '' : model.sub = sub;
                                    model.queList = queList;
                                    model.starttime = starttime;
                                    model.endtime = endtime;
                                    await model.fetchUser();

                                    // ★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★
                                    // ★★★ この一行だけを、本当にこの一行だけを変更します ★★★
                                    // ★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★
                                    // 変更前: await model.makeque();
                                    // 変更後:
                                    final String? newQueId = await model.createQueByFunction();

                                    // 呼び出しが成功した（nullでない）場合のみ後続処理を実行
                                    if (newQueId != null) {
                                      // ---【変更なし】あなたの元のコードのまま ---
                                      if(startTimeFree == false){
                                        await model.deletePushNotification();
                                        Duration age = starttime.toDate().difference(DateTime.now());
                                        Future.delayed(age,() async {
                                          await model.checkFinhand(DateTime.now());
                                          if(model.deleteCheckBool == false){
                                            if(model.timesetCancelBool == true){
                                              model.timesetCancelBool = false;
                                            }else{
                                              await model.deleteCheck();
                                              if(model.deleteCheckBool == false){
                                                if(openlimit == ''){
                                                  await model.makemessage();
                                                }else{
                                                  await model.makeAllowmessage(roomid);
                                                }
                                                model.timesetCancelBool = false;
                                              }
                                            }
                                          }
                                        });
                                      }else if(startTimeFree == true){
                                        if(openlimit == ''){
                                          await model.makemessage();
                                        }else{
                                          await model.makeAllowmessage(roomid);
                                        }
                                      }
                                    } else {
                                      // Cloud Functionの呼び出しに失敗した場合
                                      debugPrint("キューの作成に失敗しました。Cloud Functionの呼び出しでエラーが発生しました。");
                                    }
                                  }finally{
                                    // ---【変更なし】あなたの元のコードのまま ---
                                    model.endingLoading();
                                    Navigator.pop(context);
                                    Navigator.popUntil(context, ModalRoute.withName('/RoomMyPage'));
                                    final snackBar = SnackBar(
                                      backgroundColor: Color.fromRGBO(36, 7, 255, 1),
                                      content: Text('キュー：\n$title\nを作成しました'),
                                    );
                                    ScaffoldMessenger.of(context).showSnackBar(snackBar);
                                  }
                                },
                              ),
                              SizedBox(
                                width: 20,
                              ),
                            ],
                          ),
                        ],
                      );
                    }
                ),
              ),
              if(model.isLoading)
                Container(
                  color: Colors.black38,
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
            ],
          );
        }
      ),
    );
  }
}
//キューセーブダイアログ
class QueSaveDialog extends StatelessWidget{
  QueSaveDialog({super.key,
    required this.openlimit,
    required this.icon,
    required this.roomname,
    required this.title,
    required this.sub,
    required this.roomid,
    required this.queid,
    required this.queList,
    required this.starttime,
    required this.endtime,
    required this.starttimefree,
    required this.endtimefree,
  });

  String? openlimit;
  String? icon;
  String roomname;
  String title;
  String sub;
  String roomid;
  String queid;
  var queList;
  Timestamp starttime;
  Timestamp? endtime;
  bool? starttimefree;
  bool? endtimefree;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<QueMakeCheckModel>(
      create: (_) => QueMakeCheckModel(id: roomid, openlimit: openlimit),
      child: Consumer<QueMakeCheckModel>(
          builder: (context, model, child) {
          return Stack(
            children: [
              AlertDialog(
                title: Text(
                  textAlign: TextAlign.center,
                  'このキューはまだ\n公開されません。 \n「保存したキューから作成」\nから選ぶと\n再び編集できます。',
                  style: TextStyle(
                    fontFamily: 'Murecho',//カスタムフォント
                    fontWeight: FontWeight.w400,
                    fontSize: 20,
                  ),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      textAlign: TextAlign.left,
                      'キューを保存しますか？',
                      style: TextStyle(
                        fontFamily: 'Murecho',//カスタムフォント
                        fontWeight: FontWeight.w400,
                        fontSize: 20,
                      ),
                    ),
                    SizedBox(
                      height: 50,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 20,
                        ),
                        GestureDetector(
                          child: Text(
                            textAlign: TextAlign.left,
                            'いいえ',
                            style: TextStyle(
                              fontFamily: 'Murecho',//カスタムフォント
                              fontWeight: FontWeight.w400,
                              fontSize: 25,
                            ),
                          ),
                          onTap: () {
                            Navigator.pop(context);
                          },
                        ),
                        Expanded(
                          child: SizedBox(
                          ),
                        ),
                        GestureDetector(
                          child: Text(
                            textAlign: TextAlign.left,
                            'はい',
                            style: TextStyle(
                              fontFamily: 'Murecho',//カスタムフォント
                              fontWeight: FontWeight.w400,
                              fontSize: 25,
                            ),
                          ),
                          onTap: () async{
                            model.startLoading();
                            try{
                              model.icon = icon;
                              model.roomname = roomname;
                              model.title=title;
                              model.sub=sub;
                              model.queid = queid;
                              model.queList = queList;
                              model.starttime = starttime;
                              model.endtime = endtime;
                              model.starttimefree = starttimefree;
                              model.endtimefree = endtimefree;
                              await model.saveque();
                              Navigator.popUntil(context, ModalRoute.withName('/RoomMyPage'));
                            } finally{
                              model.endingLoading();
                              final snackBar = SnackBar(
                                backgroundColor: Color.fromRGBO(36, 7, 255, 1),
                                content: Text('キュー：\n"$title"\nを保存しました'),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(snackBar);
                            }
                          },
                        ),
                        SizedBox(
                          width: 20,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if(model.isLoading)
                Container(
                  color: Colors.black38,
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
            ],
          );
        }
      ),
    );
  }
}

//キューセーブダイアログ
class QueMakeSelectDialog extends StatefulWidget{


  QueMakeSelectDialog({
    Key? key,
    required this.pushId,
    required this.roomname,
    required this.icon,
    required this.queCount,
    required this.queLimit,
    required this.id,
    required this.queList,
    required this.openlimit,
}): super(key: key);
  int pushId;
  String? openlimit;
  String? roomname;
  String? icon;
  int? queCount;
  int? queLimit;
  String? id;
  var queList;

  @override
  State<QueMakeSelectDialog> createState() => _QueMakeSelectDialogState();
}

class _QueMakeSelectDialogState extends State<QueMakeSelectDialog> {
  @override
  Widget build(BuildContext context) {
            return ChangeNotifierProvider<RoomMyModel>(
              create: (_) => RoomMyModel(id: widget.id!)..fetchUser(),
              child: Consumer<RoomMyModel>(
                  builder: (context, model, child) {
                  return AlertDialog(
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        GestureDetector(
                          child: Text(
                            textAlign: TextAlign.left,
                            '新規作成',
                            style: TextStyle(
                              fontFamily: 'Murecho',//カスタムフォント
                              fontWeight: FontWeight.w300,
                              fontSize: 20,
                            ),
                          ),
                          onTap: () async{
                            await Navigator.of(context).push(MaterialPageRoute(
                              settings: RouteSettings(name: '/QueMakeContentPage'),
                              builder: (context) => QueMakeContentPage(
                                pushId: widget.pushId,
                                openlimit: '${widget.openlimit}',
                                icon: '${widget.icon}',
                                queCount: widget.queCount,
                                queLimit: widget.queLimit,
                                roomname: widget.roomname,
                                id: widget.id,
                                queList: [],),
                            ));},
                        ),
                        SizedBox(
                          height: 20,
                        ),
                        GestureDetector(
                          child: Text(
                            textAlign: TextAlign.center,
                            '保存したキューから作成',
                            style: TextStyle(
                              fontFamily: 'Murecho',//カスタムフォント
                              fontWeight: FontWeight.w300,
                              fontSize: 20,
                            ),
                          ),
                          onTap: () async{
                           await Navigator.of(context).push(MaterialPageRoute(
                              settings: RouteSettings(name: '/QueMakeSavePage'),
                              builder: (context) => QueMakeSavePage(
                                openlimit: widget.openlimit,
                                queCount: widget.queCount,
                                queLimit: widget.queLimit,
                                roomname: widget.roomname,
                                icon: widget.icon,
                                roomid: widget.id, ),
                            ));
                          },
                        ),
                        SizedBox(
                          width: 20,
                        ),
                      ],
                    ),
                  );
                }
              ),
            );
  }
}

class QueAnswerDialog extends StatefulWidget{
  QueAnswerDialog({
    required this.title,
    required this.peopleLimit,
    required this.startTime,
    required this.timeLimit,
    required this.list,
    required this.myid,
    required this.roomid,
    required this.queid,
  });

  String? title;
  int? peopleLimit;
  Timestamp? startTime;
  Timestamp? timeLimit;
  String? myid;
  String? roomid;
  String? queid;
  var list;

  @override
  State<QueAnswerDialog> createState() => _QueAnswerDialogState();
}
class _QueAnswerDialogState extends State<QueAnswerDialog> {
  @override
  Widget build(BuildContext context) {

    return ChangeNotifierProvider<AnswerMakeNewCheckModel>(
      create: (_) => AnswerMakeNewCheckModel(),
      child:  Consumer<AnswerMakeNewCheckModel>(
        builder: (context, model, child)  {
          return Stack(
            children: [
              AlertDialog(
                title: Text(
                  textAlign: TextAlign.center,
                  '回答は回答期限まで\n'
                      '編集できます。',
                  style: TextStyle(
                    fontFamily: 'Murecho',//カスタムフォント
                    fontWeight: FontWeight.w400,
                    fontSize: 20,
                  ),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      textAlign: TextAlign.left,
                      'キュー:\n'
                          '"${widget.title}"\nを回答しますか？',
                      style: TextStyle(
                        fontFamily: 'Murecho',//カスタムフォント
                        fontWeight: FontWeight.w400,
                        fontSize: 20,
                      ),
                    ),
                    SizedBox(
                      height: 50,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 20,
                        ),
                        GestureDetector(
                          child: Text(
                            textAlign: TextAlign.left,
                            'いいえ',
                            style: TextStyle(
                              fontFamily: 'Murecho',//カスタムフォント
                              fontWeight: FontWeight.w400,
                              fontSize: 25,
                            ),
                          ),
                          onTap: () {
                            Navigator.pop(context);
                          },
                        ),
                        Expanded(
                          child: SizedBox(
                          ),
                        ),
                        GestureDetector(
                          child: Text(
                            textAlign: TextAlign.left,
                            'はい',
                            style: TextStyle(
                              fontFamily: 'Murecho',//カスタムフォント
                              fontWeight: FontWeight.w400,
                              fontSize: 25,
                            ),
                          ),
                          // onTap: () async{
                          //   model.myid = widget.myid;
                          //   model.roomid = widget.roomid;
                          //   model.queid = widget.queid;
                          //   model.ownerCheck();
                          //   model.startLoading();
                          //   model.fetchPushId();
                          //   model.gudgefinhand(
                          //       widget.myid,widget.roomid,widget.queid);
                          //   nowtime = DateTime.now();
                          //   if(nowtime.isBefore(e!) == false &&
                          //       widget.startTime != widget.timeLimit ||
                          //       model.finhand == true){
                          //     showDialog<void>(
                          //         context: context,
                          //         barrierDismissible: false,
                          //         builder: (_) {
                          //           return
                          //             FinhandDialog(
                          //             );
                          //         });
                          //   }
                          //   else if(model.delete == true){
                          //     showDialog<void>(
                          //         context: context,
                          //         barrierDismissible: false,
                          //         builder: (_) {
                          //           return
                          //             DeleteDialog(
                          //             );
                          //         });
                          //   }else{
                          //     if(widget.timeLimit == widget.startTime){
                          //       model.startLoading();
                          //       try{
                          //         //ここにモデルに入る何かを入力
                          //         model.peopleLimit = widget.peopleLimit;
                          //         model.guessList = widget.list;
                          //         model.title = widget.title;
                          //         await model.makeanswer(widget.startTime!,
                          //             widget.timeLimit!);
                          //         await model.addplaylist(widget.myid);
                          //       }finally{
                          //         model.endingLoading();
                          //         if(model.owner == true){
                          //           Navigator.popUntil(context, ModalRoute.withName('/RoomMyPage'));
                          //         }else if(model.owner == false){
                          //           Navigator.popUntil(context, ModalRoute.withName('/RoomPlayersPage'));
                          //         }
                          //         final snackBar = SnackBar(
                          //           backgroundColor: Color.fromRGBO(36, 7, 255, 1),
                          //           content: Text('キュー：\n'
                          //               '"${widget.title}"を\n回答しました'),
                          //         );
                          //         ScaffoldMessenger.of(context).showSnackBar(snackBar);
                          //       }
                          //     }else{
                          //       if(nowtime.isBefore(e!) == false){
                          //         showDialog<void>(
                          //             context: context,
                          //             barrierDismissible: false,
                          //             builder: (_) {
                          //               return
                          //                 TimeOverDialog(
                          //                   owner: model.owner,
                          //                 );
                          //             });
                          //       }else if(nowtime.isBefore(e!) == true){
                          //         await model.finalTimeGudge1(widget.timeLimit!);
                          //         if(model.finalGudgeBool == false){
                          //           showDialog<void>(
                          //               context: context,
                          //               barrierDismissible: false,
                          //               builder: (_) {
                          //                 return
                          //                   TimeOverDialog(
                          //                     owner: model.owner,
                          //                   );
                          //               });
                          //         }else{
                          //           model.startLoading();
                          //           try{
                          //             //ここにモデルに入る何かを入力
                          //             model.peopleLimit = widget.peopleLimit;
                          //             model.myid = widget.myid;
                          //             model.roomid = widget.roomid;
                          //             model.queid = widget.queid;
                          //             model.guessList = widget.list;
                          //             model.title = widget.title;
                          //             model.fetchPushId();
                          //             model.makeanswer(widget.startTime!,
                          //                 widget.timeLimit!);
                          //             Duration age = e.difference(DateTime.now());
                          //             Future.delayed(age,() async {
                          //               await model.deleteCheck();
                          //               if(model.deleteCheckBool == false){
                          //                 await model.scheduledNotification2(
                          //                     e.year, e.month, e.day, e.hour, e.minute, widget.title!);
                          //               }
                          //             });
                          //           }finally{
                          //             model.endingLoading();
                          //             if(model.owner == true){
                          //               Navigator.popUntil(context, ModalRoute.withName('/RoomMyPage'));
                          //             }else if(model.owner == false){
                          //               Navigator.popUntil(context, ModalRoute.withName('/RoomPlayersPage'));
                          //             }
                          //             final snackBar = SnackBar(
                          //               backgroundColor: Color.fromRGBO(36, 7, 255, 1),
                          //               content: Text('回答しました'),
                          //             );
                          //             ScaffoldMessenger.of(context).showSnackBar(snackBar);
                          //           }
                          //         }
                          //       }
                          //     }
                          //   }
                          // },]
                          onTap: () async {
                            final dialogContext = context;
                            final model = Provider.of<AnswerMakeNewCheckModel>(context, listen: false);

                            // サーバーにすべての処理を任せる
                            bool success = await model.attemptToAnswerQuiz(
                              context: dialogContext,
                              myid: widget.myid,
                              roomid: widget.roomid,
                              queid: widget.queid,
                              list: widget.list, // ★ 回答データを渡す
                              // peopleLimit, startTime, timeLimitはもはや不要
                            );

                            if (!mounted) return;

                            if (success) {
                              // 成功した場合の処理
                              Navigator.of(dialogContext).pop();
                              Navigator.popUntil(context, ModalRoute.withName('/RoomPlayersPage'));
                              ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    backgroundColor: Color.fromRGBO(36, 7, 255, 1),
                                    content: Text('キュー：「${widget.title}」を回答しました'),
                                  )
                              );
                            }
                            // 失敗した場合は、model内でダイアログが表示される
                          },
                        ),
                        SizedBox(
                          width: 20,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if(model.isLoading)
                Container(
                  color: Colors.black38,
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
            ],
          );
        }
      ),
    );
  }
}
class OwnerQueAnswerDialog extends StatefulWidget{
  OwnerQueAnswerDialog({
    required this.title,
    required this.peopleLimit,
    required this.startTime,
    required this.timeLimit,
    required this.list,
    required this.myid,
    required this.roomid,
    required this.queid,
  });

  String? title;
  int? peopleLimit;
  Timestamp? startTime;
  Timestamp? timeLimit;
  String? myid;
  String? roomid;
  String? queid;
  var list;

  @override
  State<OwnerQueAnswerDialog> createState() => _OwnerQueAnswerDialogState();
}
class _OwnerQueAnswerDialogState extends State<OwnerQueAnswerDialog> {
  @override
  Widget build(BuildContext context) {

    return ChangeNotifierProvider<OwnerAnswerMakeNewCheckModel>(
      create: (_) => OwnerAnswerMakeNewCheckModel(),
      child:  Consumer<OwnerAnswerMakeNewCheckModel>(
          builder: (context, model, child)  {
            return Stack(
              children: [
                AlertDialog(
                  title: Text(
                    textAlign: TextAlign.center,
                    '回答は回答期限まで\n'
                        '編集できます。',
                    style: TextStyle(
                      fontFamily: 'Murecho',//カスタムフォント
                      fontWeight: FontWeight.w400,
                      fontSize: 20,
                    ),
                  ),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        textAlign: TextAlign.left,
                        'キュー:\n'
                            '"${widget.title}"\nを回答しますか？',
                        style: TextStyle(
                          fontFamily: 'Murecho',//カスタムフォント
                          fontWeight: FontWeight.w400,
                          fontSize: 20,
                        ),
                      ),
                      SizedBox(
                        height: 50,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 20,
                          ),
                          GestureDetector(
                            child: Text(
                              textAlign: TextAlign.left,
                              'いいえ',
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 25,
                              ),
                            ),
                            onTap: () {
                              Navigator.pop(context);
                            },
                          ),
                          Expanded(
                            child: SizedBox(
                            ),
                          ),
                          GestureDetector(
                            child: Text(
                              'はい',
                              textAlign: TextAlign.left,
                              style: TextStyle(
                                fontFamily: 'Murecho',
                                fontWeight: FontWeight.w400,
                                fontSize: 25,
                              ),
                            ),
                            onTap: () async {
                              // dialogContextを保持しておく（pop用）
                              final dialogContext = context;
                              final model = Provider.of<OwnerAnswerMakeNewCheckModel>(context, listen: false);

                              // サーバー側で全てのチェックと保存を実行
                              bool success = await model.attemptToAnswerQuiz(
                                context: dialogContext,
                                myid: widget.myid,
                                roomid: widget.roomid,
                                queid: widget.queid,
                                list: widget.list,
                              );

                              if (!mounted) return;

                              if (success) {
                                // 成功した場合のみ、確認ダイアログを閉じ、元のページへ戻る
                                Navigator.of(dialogContext).pop(); // 確認ダイアログを閉じる
                                Navigator.popUntil(context, ModalRoute.withName('/RoomMyPage'));
                                ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      backgroundColor: Color.fromRGBO(36, 7, 255, 1),
                                      content: Text('キュー：「${widget.title}」を回答しました'),
                                    )
                                );
                              }
                              // 失敗した(success == false)場合は、モデル内でエラーダイアログが表示されているので何もしない
                            },
                          ),
                          SizedBox(
                            width: 20,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if(model.isLoading)
                  Container(
                    color: Colors.black38,
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
              ],
            );
          }
      ),
    );
  }
}

class TimeOverDialog extends StatelessWidget{

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AnswerMakeNewCheckModel>.value(
      value: AnswerMakeNewCheckModel(),
      child:  Consumer<AnswerMakeNewCheckModel>(
          builder: (context, model, child)  {
            return AlertDialog(
              title: Text(
                textAlign: TextAlign.center,
                '申し訳ありません。\n回答期限をすぎたため、\n強制終了します。',
                style: TextStyle(
                  fontFamily: 'Murecho',//カスタムフォント
                  fontWeight: FontWeight.w400,
                  fontSize: 20,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 50,
                  ),
                  GestureDetector(
                    child: Text(
                      textAlign: TextAlign.left,
                      '終了する',
                      style: TextStyle(
                        fontFamily: 'Murecho',//カスタムフォント
                        fontWeight: FontWeight.w400,
                        fontSize: 25,
                      ),
                    ),
                    onTap: () async{
                      Navigator.popUntil(context, (route) => route.isFirst);
                    },
                  ),
                ],
              ),
            );
          }
      ),
    );
  }
}
class FinhandDialog extends StatelessWidget{
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AnswerMakeNewCheckModel>.value(
      value: AnswerMakeNewCheckModel(),
      child:  Consumer<AnswerMakeNewCheckModel>(
          builder: (context, model, child)  {
            return AlertDialog(
              title: Text(
                textAlign: TextAlign.center,
                '申し訳ありません。\nキューナーが回答受付を\n終了したか\n回答期限をすぎたため、\n強制終了します。',
                style: TextStyle(
                  fontFamily: 'Murecho',//カスタムフォント
                  fontWeight: FontWeight.w400,
                  fontSize: 20,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 50,
                  ),
                  GestureDetector(
                    child: Text(
                      textAlign: TextAlign.left,
                      '終了する',
                      style: TextStyle(
                        fontFamily: 'Murecho',//カスタムフォント
                        fontWeight: FontWeight.w400,
                        fontSize: 25,
                      ),
                    ),
                    onTap: () async{
                      Navigator.popUntil(context, (route) => route.isFirst);
                    },
                  ),
                ],
              ),
            );
          }
      ),
    );
  }
}
class OwnerTimeOverDialog extends StatelessWidget{

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AnswerMakeNewCheckModel>.value(
      value: AnswerMakeNewCheckModel(),
      child:  Consumer<AnswerMakeNewCheckModel>(
          builder: (context, model, child)  {
            return AlertDialog(
              title: Text(
                textAlign: TextAlign.center,
                '申し訳ありません。\n回答期限をすぎたため、\n強制終了します。',
                style: TextStyle(
                  fontFamily: 'Murecho',//カスタムフォント
                  fontWeight: FontWeight.w400,
                  fontSize: 20,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 50,
                  ),
                  GestureDetector(
                    child: Text(
                      textAlign: TextAlign.left,
                      '終了する',
                      style: TextStyle(
                        fontFamily: 'Murecho',//カスタムフォント
                        fontWeight: FontWeight.w400,
                        fontSize: 25,
                      ),
                    ),
                    onTap: () async{
                      Navigator.popUntil(context, (route) => route.isFirst);
                    },
                  ),
                ],
              ),
            );
          }
      ),
    );
  }
}
class OwnerFinhandDialog extends StatelessWidget{
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AnswerMakeNewCheckModel>.value(
      value: AnswerMakeNewCheckModel(),
      child:  Consumer<AnswerMakeNewCheckModel>(
          builder: (context, model, child)  {
            return AlertDialog(
              title: Text(
                textAlign: TextAlign.center,
                '申し訳ありません。\nキューナーが回答受付を\n終了したか\n回答期限をすぎたため、\n強制終了します。',
                style: TextStyle(
                  fontFamily: 'Murecho',//カスタムフォント
                  fontWeight: FontWeight.w400,
                  fontSize: 20,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 50,
                  ),
                  GestureDetector(
                    child: Text(
                      textAlign: TextAlign.left,
                      '終了する',
                      style: TextStyle(
                        fontFamily: 'Murecho',//カスタムフォント
                        fontWeight: FontWeight.w400,
                        fontSize: 25,
                      ),
                    ),
                    onTap: () async{
                      Navigator.popUntil(context, (route) => route.isFirst);
                    },
                  ),
                ],
              ),
            );
          }
      ),
    );
  }
}

class DeleteDialog extends StatelessWidget{

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AnswerMakeNewCheckModel>.value(
      value: AnswerMakeNewCheckModel(),
      child:  Consumer<AnswerMakeNewCheckModel>(
          builder: (context, model, child)  {
            return AlertDialog(
              title: Text(
                textAlign: TextAlign.center,
                '申し訳ありません。\nキューナーがキューを削除したため、\n強制終了します。',
                style: TextStyle(
                  fontFamily: 'Murecho',//カスタムフォント
                  fontWeight: FontWeight.w400,
                  fontSize: 20,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 50,
                  ),
                  GestureDetector(
                    child: Text(
                      textAlign: TextAlign.left,
                      '終了する',
                      style: TextStyle(
                        fontFamily: 'Murecho',//カスタムフォント
                        fontWeight: FontWeight.w400,
                        fontSize: 25,
                      ),
                    ),
                    onTap: () async{
                      Navigator.popUntil(context, (route) => route.isFirst);
                    },
                  ),
                ],
              ),
            );
          }
      ),
    );
  }
}
class DeleteOwnerDialog extends StatelessWidget{

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AnswerMakeNewCheckModel>.value(
      value: AnswerMakeNewCheckModel(),
      child:  Consumer<AnswerMakeNewCheckModel>(
          builder: (context, model, child)  {
            return AlertDialog(
              title: Text(
                textAlign: TextAlign.center,
                '申し訳ありません。\nキューナーがキューを削除したため、\n強制終了します。',
                style: TextStyle(
                  fontFamily: 'Murecho',//カスタムフォント
                  fontWeight: FontWeight.w400,
                  fontSize: 20,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 50,
                  ),
                  GestureDetector(
                    child: Text(
                      textAlign: TextAlign.left,
                      '終了する',
                      style: TextStyle(
                        fontFamily: 'Murecho',//カスタムフォント
                        fontWeight: FontWeight.w400,
                        fontSize: 25,
                      ),
                    ),
                    onTap: () async {
                      Navigator.popUntil(
                          context, ModalRoute.withName('/RoomMyPage'));
                    }),
                ],
              ),
            );
          }
      ),
    );
  }
}

class RankMakeDialog extends StatelessWidget{
  RankMakeDialog({super.key,
    required this.roomname,
    required this.roomid,
    required this.queList,
    required this.rankname,
    required this.rankpassword,
    required this.openmode,
    required this.openlimit,
    required this.playerPoint,
    required this.playerRank,
    required this.plan,
  });

  final String? roomname;
  final String? roomid;
  final Map queList;

  final String? rankname;
  final String? rankpassword;

  final String? openmode;
  final String? openlimit;
  final String? playerPoint;
  final String? playerRank;

  final String? plan;
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RankCheckModel>(
      create: (_) => RankCheckModel(
        roomname: roomname,
          roomid: roomid,
          queList: queList,
          rankname: rankname,
          rankpassword: rankpassword,
          openmode: openmode,
          openlimit: openlimit,
          playerPoint: playerPoint,
          playerRank: playerRank,
          plan: plan),
      child: Consumer<RankCheckModel>(
          builder: (context, model, child) {
            return Stack(
              children: [
                AlertDialog(
                  title: Text(
                    textAlign: TextAlign.center,
                    'ランキングは、\n'
                        'ルームの上部に表示され、\n'
                        'キューナーであるあなたのみが\n'
                        '確認できます。\n'
                        '以前に作成したランキング\n'
                        'がある場合、それは削除され、\n'
                        '確認できなくなります。\n',
                    style: TextStyle(
                      fontFamily: 'Murecho',//カスタムフォント
                      fontWeight: FontWeight.w400,
                      fontSize: 20,
                    ),
                  ),
                  content: Consumer<RankCheckModel>(
                      builder: (context, model, child) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              textAlign: TextAlign.left,
                              'ランキングを作成しますか？',
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 20,
                              ),
                            ),
                            SizedBox(
                              height: 50,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 20,
                                ),
                                GestureDetector(
                                  child: Text(
                                    textAlign: TextAlign.left,
                                    'いいえ',
                                    style: TextStyle(
                                      fontFamily: 'Murecho',//カスタムフォント
                                      fontWeight: FontWeight.w400,
                                      fontSize: 25,
                                    ),
                                  ),
                                  onTap: () {
                                    Navigator.pop(context);
                                  },
                                ),
                                Expanded(
                                  child: SizedBox(
                                  ),
                                ),
                                GestureDetector(
                                  child: Text(
                                    textAlign: TextAlign.left,
                                    'はい',
                                    style: TextStyle(
                                      fontFamily: 'Murecho',//カスタムフォント
                                      fontWeight: FontWeight.w400,
                                      fontSize: 25,
                                    ),
                                  ),
                                  onTap: ()async{
                                    model.startLoading();
                                    try{
                                      await model.makeNewRank();
                                      await model.makeRankInfo();
                                      await model.makeSuminfo();
                                      Navigator.popUntil(context, ModalRoute.withName('/RoomMyPage'));
                                    }finally{
                                      model.endingLoading();
                                      final snackBar = SnackBar(
                                        backgroundColor: Color.fromRGBO(190, 2, 255, 1),
                                        content: Text('ランキング；\n${model.rankname}\nを発表しました'),
                                      );
                                      ScaffoldMessenger.of(context).showSnackBar(snackBar);
                                    }
                                  },
                                ),
                                SizedBox(
                                  width: 20,
                                ),
                              ],
                            ),
                          ],
                        );
                      }
                  ),
                ),
                if(model.isLoading)
                  Container(
                    color: Colors.black38,
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
              ],
            );
          }
      ),
    );
  }
}

//オーナーアンサーダイアログ
class OwnerAnswerDialog extends StatelessWidget{
  OwnerAnswerDialog({
    required this.openlimit,
    required this.roomname,
    required this.title,
    required this.list,
    required this.myid,
    required this.roomid,
    required this.queid,
    required this.now,
    required this.timeset,
    required this.time,
    required this.cancel,
    required this.myname,});

  String? openlimit;
  String? roomname;
  String? title;
  var list;
  String? myid;
  String? roomid;
  String? queid;
  bool now;
  bool timeset;
  Timestamp? time;
  bool? cancel;
  String? myname;
  @override
  Widget build(BuildContext context) {
    final s = time?.toDate();
    return ChangeNotifierProvider<OwnerAnswerCheckModel>(
      create: (_) => OwnerAnswerCheckModel(
        title: title,
        openlimit: openlimit,
          roomname: roomname,
          myid: myid!,
          queid: queid!,
          roomid: roomid!,
      guessList: list,myname: myname),
      child: Consumer<OwnerAnswerCheckModel>(
          builder: (context, model, child) {
          return Stack(
            children: [
              AlertDialog(
                title: Text(
                  textAlign: TextAlign.center,
                  timeset == false ?
                  'キュー:\n"$title"\nの正解を発表します。\n'
                      '後から正解を編集することは\nできません。' :
                  '${s?.year}/${s?.month}/${s?.day}　${s?.hour}:${s?.minute}\nにキュー:\n"$title"\n'
                      'の正解を発表します。'
                      '\n発表の中止は\n「結果を確認」から\n'
                      '行えます。\n'
                      '発表前にアプリを\n'
                      'アンインストールした場合、\n'
                      '時間指定の通知は送信\n'
                      'できなくなります。',
                  style: TextStyle(
                    fontFamily: 'Murecho',//カスタムフォント
                    fontWeight: FontWeight.w400,
                    fontSize: 20,
                  ),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      textAlign: TextAlign.left,
                      now == true ?
                      '発表しますか?' :
                      timeset == true ?
                      '時間を指定しますか?' :
                      '',
                      style: TextStyle(
                        fontFamily: 'Murecho',//カスタムフォント
                        fontWeight: FontWeight.w400,
                        fontSize: 20,
                      ),
                    ),
                    SizedBox(
                      height: 50,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 20,
                        ),
                        GestureDetector(
                          child: Text(
                            textAlign: TextAlign.left,
                            'いいえ',
                            style: TextStyle(
                              fontFamily: 'Murecho',//カスタムフォント
                              fontWeight: FontWeight.w400,
                              fontSize: 25,
                            ),
                          ),
                          onTap: () {
                            Navigator.pop(context);
                          },
                        ),
                        Expanded(
                          child: SizedBox(
                          ),
                        ),
                        GestureDetector(
                          child: Text(
                            textAlign: TextAlign.left,
                            'はい',
                            style: TextStyle(
                              fontFamily: 'Murecho',//カスタムフォント
                              fontWeight: FontWeight.w400,
                              fontSize: 25,
                            ),
                          ),
                          onTap: ()  async{
                            model.startLoading();
                            try{
                              model.pushBool = true;
                              model.now = now;
                              model.timeest = timeset;
                              model.cancel = cancel;
                              await model.deleteCheck(myid, roomid, queid);
                                if(timeset == true){
                                  model.time = time;
                                  await model.fetchpush(s);
                                  if(model.alreadyBool == false){
                                    await model.deletePushNotification(time);
                                    print('make new deletePushNotification');
                                  }
                                  await model.makeanswer(true);
                                  await model.clearList();
                                  await model.delayedPushNotification(s);
                                }else if(timeset == false){
                                  await model.checkFinhand(myid, roomid, queid,DateTime.now());
                                  print(model.deleteCheckBool);
                                  if(model.deleteCheckBool == false){
                                    await model.makeanswer(false);
                                    await model.clearList();
                                    await model.makemessage(myid,roomid);
                                  }
                                }
                            }catch(e){
                              print(e);
                              final snackBar = SnackBar(
                                backgroundColor: Colors.red,
                                content: Text(e.toString()),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(snackBar);
                            }finally{
                              model.endingLoading();
                              model.pushBool = true;
                              Navigator.popUntil(context, ModalRoute.withName('/RoomMyPage'));
                              final snackBar = SnackBar(
                                backgroundColor: Color.fromRGBO(36, 7, 255, 1),
                                content: Text('キューのテーマ：\n"$title"\nの答えを作成しました'),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(snackBar);
                            }
                          },
                        ),
                        SizedBox(
                          width: 20,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if(model.isLoading)
                Container(
                  color: Colors.black38,
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
            ],
          );
        }
      ),
    );
  }
}




