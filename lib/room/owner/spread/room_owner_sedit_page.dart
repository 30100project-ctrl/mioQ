import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/room/owner/limit/room_owner_lrecheck_page.dart';
import 'package:qganizer/room/owner/spread/room_owner_sedit_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';

class RoomOwnerSeditPage extends StatefulWidget {

  RoomOwnerSeditPage({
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
  // ignore: no_logic_in_create_state
  State<RoomOwnerSeditPage> createState() => _RoomOwnerSeditPageState(
    id: id,
    roomname: roomname,
    roomsub: roomsub,
    roompassword: roompassword,
    openlimit: openlimit,
  );
}

class _RoomOwnerSeditPageState extends State<RoomOwnerSeditPage> {
  _RoomOwnerSeditPageState({
    required this.id,
    required this.roomname,
    required this.roomsub,
    required this.roompassword,
    required this.openlimit,
  });

  String? id;
  String? roomname;
  String? roomsub;
  String? roompassword;

  String? openlimit;

  bool roomin = false;
  bool roomFriendin = false;
  bool roomLockin = false;

  final formKey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery
        .of(context)
        .size
        .height;
    double _width = MediaQuery
        .of(context)
        .size
        .width;

    if(openlimit == ''){
      roomin = false;
    }else if(openlimit == 'allow'){
      roomFriendin = true;
      roomin = true;
    }else if(openlimit == 'password'){
      roomLockin = true;
      roomin = true;
    }

    return ChangeNotifierProvider<RoomOwnerSeditModel>(
      create: (_) => RoomOwnerSeditModel(roomname, roomsub, roompassword),
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Color.fromRGBO(131, 6, 255, 1),
          title: Text(
            textAlign: TextAlign.center,
            '内容の編集',
            style: TextStyle(
              fontFamily: 'Murecho', //カスタムフォント
              fontWeight: FontWeight.w400,
              fontSize: 20,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
        ),
        body: Form(
          key: formKey,
          child: Consumer<RoomOwnerSeditModel>(
              builder: (context, model, child) {
                return Center(
                  child: Stack(
                    children: [
                      SingleChildScrollView(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            //テキストフィールド　部屋の名前
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Row(
                                  children: [
                                    SizedBox(
                                      width: _width * 0.025,
                                    ),
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        textAlign: TextAlign.right,
                                        'ルームタイトル(必須)',
                                        style: TextStyle(
                                          fontFamily: 'Murecho', //カスタムフォント
                                          fontWeight: FontWeight.w400,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(
                                  height: _height * 0.01,
                                ),
                                SizedBox(
                                  width: _width * 0.95,
                                  child: TextFormField(
                                    validator: (text) {
                                      if (text == null || text.isEmpty) {
                                        return '部屋の名前を入力してください'; // エラーメッセージとして表示される
                                      }
                                      if(text.length > 50){
                                        return '上限を超えています';;
                                      }
                                    },
                                    onChanged: (text) {
                                      setState(() {
                                        model.setName(text);
                                      });
                                    },
                                    cursorColor: Color.fromRGBO(131, 6, 255, 1),
                                    maxLength: 50,
                                    controller: model.roomnameController,
                                    decoration: InputDecoration(
                                      focusedBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                            color: Color.fromRGBO(131, 6, 255, 1)
                                        ),
                                      ),
                                      hintText: '50字以内で入力',
                                      hintStyle: TextStyle(
                                        color: Colors.black38,
                                      ),
                                      border: OutlineInputBorder(),
                                    ),
                                    inputFormatters: [
                                      FilteringTextInputFormatter.deny(
                                        RegExp(r'\s'),
                                        //英数字、@、_、.、-のみ入力可にする
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(
                              height: _height * 0.02,
                            ),
                            //テキストフィールド　部屋の説明
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Row(
                                  children: [
                                    SizedBox(
                                      width: _width * 0.025,
                                    ),
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        textAlign: TextAlign.right,
                                        '説明(必須)',
                                        style: TextStyle(
                                          fontFamily: 'Murecho', //カスタムフォント
                                          fontWeight: FontWeight.w400,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(
                                  height: _height * 0.01,
                                ),
                                SizedBox(
                                  width: _width * 0.95,
                                  child: TextFormField(
                                    controller: model.roomsubController,
                                    textAlignVertical: TextAlignVertical.top,
                                    validator: (text) {
                                      if (text == null || text.isEmpty) {
                                        return 'ルームについての説明を入力してください'; // エラーメッセージとして表示される
                                      }
                                      if(text.length > 200){
                                        return '上限を超えています';;
                                      }
                                    },
                                    onChanged: (text) {
                                      setState(() {
                                        model.setName(text);
                                      });
                                    },
                                    cursorColor: Color.fromRGBO(131, 6, 255, 1),
                                    keyboardType: TextInputType.multiline,
                                    maxLines: null,
                                    maxLength: 200,
                                    decoration: InputDecoration(
                                      focusedBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                            color: Color.fromRGBO(131, 6, 255, 1)
                                        ),
                                      ),
                                      hintText: '200文字以内で入力。改行可能',
                                      hintStyle: TextStyle(
                                        color: Colors.black38,
                                      ),
                                      border: OutlineInputBorder(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(
                              height: _height * 0.02,
                            ),
                            //チェックボックス　入室を制限する
                            Row(
                              children: [
                                SizedBox(
                                  width: _width * 0.02,
                                ),
                                Text(
                                  textAlign: TextAlign.center,
                                  '入室を制限する',
                                  style: TextStyle(
                                    fontFamily: 'Murecho', //カスタムフォント
                                    fontWeight: FontWeight.w400,
                                    fontSize: 18,
                                  ),
                                ),
                                Expanded(
                                    child: SizedBox()
                                ),
                                FittedBox(
                                  fit: BoxFit.fill,
                                  child: IconButton(
                                    alignment: Alignment.topLeft,
                                    padding: EdgeInsets.zero,
                                    onPressed: () {
                                      setState(() {
                                        if (roomin == false) {
                                          roomin = true;
                                          openlimit = 'allow';
                                          roomFriendin = true;
                                          roomLockin = false;
                                        } else if (roomin == true) {
                                          openlimit = '';
                                          roomin = false;
                                          roomFriendin = false;
                                          roomLockin = false;
                                        }
                                      });
                                    },
                                    icon:
                                    roomin == false ?
                                    Icon(
                                      Icons.check_box_outline_blank,
                                      color: Colors.black26,
                                      size: 50,
                                    ) :
                                    Icon(
                                      Icons.check_box,
                                      color: Color.fromRGBO(131, 6, 255, 1),
                                      size: 50,
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: _width * 0.02,
                                ),
                              ],
                            ),
                            //チェックボックス　許可したプレイヤーのみ入室可
                            Visibility(
                              visible: roomin,
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: _width * 0.08,
                                  ),
                                  Text(
                                    textAlign: TextAlign.center,
                                    '許可したプレイヤーのみ入室可',
                                    style: TextStyle(
                                      fontFamily: 'Murecho', //カスタムフォント
                                      fontWeight: FontWeight.w400,
                                      fontSize: 18,
                                    ),
                                  ),
                                  Expanded(
                                      child: SizedBox()
                                  ),
                                  FittedBox(
                                    fit: BoxFit.fill,
                                    child: IconButton(
                                      alignment: Alignment.topLeft,
                                      padding: EdgeInsets.zero,
                                      onPressed: () {
                                        setState(() {
                                          if (roomFriendin == false) {
                                            openlimit = 'allow';
                                            roomFriendin = true;
                                            roomLockin = false;
                                          }
                                        });
                                      },
                                      icon:
                                      roomFriendin == false ?
                                      Icon(
                                        Icons.check_box_outline_blank,
                                        color: Colors.black26,
                                        size: 50,
                                      ) :
                                      Icon(
                                        Icons.check_box,
                                        color: Color.fromRGBO(131, 6, 255, 1),
                                        size: 50,
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: _width * 0.02,
                                  ),
                                ],
                              ),
                            ),
                            //チェックボックス　合言葉を入力する
                            Visibility(
                              visible: roomin,
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: _width * 0.08,
                                  ),
                                  Text(
                                    textAlign: TextAlign.center,
                                    '合言葉を入力する',
                                    style: TextStyle(
                                      fontFamily: 'Murecho', //カスタムフォント
                                      fontWeight: FontWeight.w400,
                                      fontSize: 18,
                                    ),
                                  ),
                                  Expanded(
                                      child: SizedBox()
                                  ),
                                  FittedBox(
                                    fit: BoxFit.fill,
                                    child: IconButton(
                                      alignment: Alignment.topLeft,
                                      padding: EdgeInsets.zero,
                                      onPressed: () {
                                        setState(() {
                                          if (roomLockin == false) {
                                            openlimit = 'password';
                                            roomLockin = true;
                                            roomFriendin = false;
                                          }
                                        });
                                      },
                                      icon:
                                      roomLockin == false ?
                                      Icon(
                                        Icons.check_box_outline_blank,
                                        color: Colors.black26,
                                        size: 50,
                                      ) :
                                      Icon(
                                        Icons.check_box,
                                        color: Color.fromRGBO(131, 6, 255, 1),
                                        size: 50,
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: _width * 0.02,
                                  ),
                                ],
                              ),
                            ),
                            //テキストフィールド　合言葉
                            Visibility(
                              visible: roomin == true && roomLockin == true,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Row(
                                    children: [
                                      SizedBox(
                                        width: _width * 0.025,
                                      ),
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          textAlign: TextAlign.right,
                                          '合言葉',
                                          style: TextStyle(
                                            fontFamily: 'Murecho', //カスタムフォント
                                            fontWeight: FontWeight.w400,
                                            fontSize: 18,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(
                                    height: _height * 0.01,
                                  ),
                                  SizedBox(
                                    width: _width * 0.95,
                                    child: TextFormField(
                                      validator: (text) {
                                        if (roomLockin == true &&
                                            (text == null || text.isEmpty)) {
                                          return '合言葉を入力してください'; // エラーメッセージとして表示される
                                        }
                                        if(text!.length > 20){
                                          return '上限を超えています';;
                                        }
                                      },
                                      onChanged: (text) {
                                        setState(() {
                                          model.setRoompassword(text);
                                        });
                                      },
                                      cursorColor: Color.fromRGBO(131, 6, 255, 1),
                                      maxLength: 20,
                                      controller: model.roompasswordController,
                                      decoration: InputDecoration(
                                        focusedBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                              color: Color.fromRGBO(131, 6, 255, 1)
                                          ),
                                        ),
                                        hintText: '20字以内で入力',
                                        hintStyle: TextStyle(
                                          color: Colors.black38,
                                        ),
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              height: _height * 0.17,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          Expanded(child: SizedBox()),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ElevatedButton(
                                  child: Align(
                                      alignment: Alignment(0, -0.2),
                                      child: Murecho('戻る', 20)
                                  ),
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                  },
                                  style: BlackButtonStyle(
                                      _width * 0.45, _height * 0.07)
                              ),
                              SizedBox(
                                width: _width * 0.02,
                              ),
                              ElevatedButton(
                                  child: Align(
                                      alignment: Alignment(0, -0.2),
                                      child: Murecho('確認する', 20)
                                  ),
                                  onPressed: () async {
                                    if(formKey.currentState!.validate()){
                                      model.roomInfoPreSet();
                                      await Navigator.of(context).push(
                                          MaterialPageRoute(
                                            settings: RouteSettings(name: '/RoomOwnerLrecheckPage'),
                                            builder: (context) =>
                                                RoomOwnerLrecheckPage(
                                                  id: id,
                                                  roomname: '${model.roomname}',
                                                  roomsub: '${model.roomsub}',
                                                  roompassword: '${
                                                      roomin == true &&
                                                          openlimit == 'password' ?
                                                      model.roompassword : ''}',
                                                  openlimit: openlimit,
                                                ),
                                          ));
                                    }
                                  },
                                  style: PurpleButtonStyle(
                                      _width * 0.45, _height * 0.07)
                              ),
                            ],
                          ),
                          SizedBox(
                            height: _height * 0.05,
                          ),
                        ],
                      )
                    ],
                  ),
                );
              }
          ),
        ),
      ),
    );
  }
}