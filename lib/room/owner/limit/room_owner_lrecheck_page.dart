import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/room/owner/limit/room_owner_lrecheck_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';

class RoomOwnerLrecheckPage extends StatefulWidget {
  RoomOwnerLrecheckPage({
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
  State<RoomOwnerLrecheckPage> createState() => _RoomOwnerLrecheckPageState(
      id: id,
      roomname: roomname,
      roomsub: roomsub,
      roompassword: roompassword,
      openlimit: openlimit,
  );
}

class _RoomOwnerLrecheckPageState extends State<RoomOwnerLrecheckPage> {
  _RoomOwnerLrecheckPageState({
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
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Color.fromRGBO(131, 6, 255, 1),
        title: Text(
          textAlign: TextAlign.center,
          '内容の確認',
          style: TextStyle(
            fontFamily: 'Murecho',//カスタムフォント
            fontWeight: FontWeight.w400,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: ChangeNotifierProvider<RoomOwnerLrecheckModel>(
        create: (_) => RoomOwnerLrecheckModel(),
        child: Consumer<RoomOwnerLrecheckModel>(
          builder: (context, model, child){
            return Stack(
              children:[
                SingleChildScrollView(
                  child: Column(children: [
                    SizedBox(
                    height: _height * 0.02,
                  ),
                    Column(
                    children: <Widget>[
                      //テキスト　部屋の名前
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Container(
                          width: double.infinity,
                          child: Text(
                            textAlign: TextAlign.left,
                            'ルームタイトル',
                            style: TextStyle(
                              fontFamily: 'Murecho',//カスタムフォント
                              fontWeight: FontWeight.w400,
                              fontSize: 20,
                            ),
                          ),
                        ),
                      ),
                      //テキスト　サカナクションの部屋
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Container(
                          width: double.infinity,
                          child: Text(
                            textAlign: TextAlign.left,
                            '$roomname',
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
                      //テキスト　部屋の説明
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Container(
                          width: double.infinity,
                          child: Text(
                            textAlign: TextAlign.left,
                            '説明',
                            style: TextStyle(
                              fontFamily: 'Murecho',//カスタムフォント
                              fontWeight: FontWeight.w400,
                              fontSize: 20,
                            ),
                          ),
                        ),
                      ),
                      //テキスト　サカナクションの部屋の説明
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Container(
                          width: double.infinity,
                          child: Text(
                            textAlign: TextAlign.left,
                            '$roomsub',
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
                      Visibility(
                        visible: openlimit == 'allow' || openlimit == 'password',
                        child: Column(
                          children: [
                            //テキスト　部屋の説明
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0),
                              child: Container(
                                width: double.infinity,
                                child: Text(
                                  textAlign: TextAlign.left,
                                  '入室条件',
                                  style: TextStyle(
                                    fontFamily: 'Murecho',//カスタムフォント
                                    fontWeight: FontWeight.w400,
                                    fontSize: 20,
                                  ),
                                ),
                              ),
                            ),
                            //テキスト　サカナクションの部屋の説明
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0),
                              child: Container(
                                width: double.infinity,
                                child: Text(
                                  textAlign: TextAlign.left,
                                  '${openlimit == 'allow' ? '許可制' :'合言葉入力制'}',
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
                      ),
                      Visibility(
                        visible: openlimit == 'password',
                        child: Column(
                          children: [
                            //テキスト　部屋の説明
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0),
                              child: Container(
                                width: double.infinity,
                                child: Text(
                                  textAlign: TextAlign.left,
                                  '合言葉',
                                  style: TextStyle(
                                    fontFamily: 'Murecho',//カスタムフォント
                                    fontWeight: FontWeight.w400,
                                    fontSize: 20,
                                  ),
                                ),
                              ),
                            ),
                            //テキスト　サカナクションの部屋の説明
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0),
                              child: Container(
                                width: double.infinity,
                                child: Text(
                                  textAlign: TextAlign.left,
                                  '$roompassword',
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
                      ),
                      SizedBox(
                        height: _height * 0.17,
                      ),
                    ],
                  ),
                  ],),
                ),
                Column(
                  children: [
                    Expanded(child: SizedBox()),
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
                            style: BlackButtonStyle(_width * 0.45 , _height * 0.07)
                        ),
                        SizedBox(
                          width: _width * 0.02,
                        ),
                        ElevatedButton(
                            child:Align(
                                alignment: Alignment(0, -0.2),
                                child: Murecho('更新する', 20)
                            ),
                            onPressed: (){
                              showDialog<void>(
                                  context: context,
                                  builder: (_) {
                                    return
                                      RoomLimitEditDialog(
                                        id: id,
                                        roomname: roomname,
                                        roomsub: roomsub,
                                        roompassword: roompassword,
                                        openlimit: openlimit,);
                                  });
                            },
                            style: PurpleButtonStyle(_width * 0.45, _height * 0.07)
                        ),
                      ],
                    ),
                    SizedBox(
                      height: _height * 0.05,
                    ),
                  ],
                )
              ],
            );
          }
        ),
      ),
    );
  }
}