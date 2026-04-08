import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/room/make/room_make_check_iimodel.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';

class RoomMakeCheckPage extends StatelessWidget {
  RoomMakeCheckPage({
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
    required this.private,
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

  final bool? private;


  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<RoomMakeCheckModel>(
      create: (_) => RoomMakeCheckModel(),
      child: Scaffold(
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
                color: Colors.white
            ),
          ),
          centerTitle: true,
        ),
        body: Consumer<RoomMakeCheckModel>(
          builder: (context, model, child) {
            return Stack(
              children: [
                SingleChildScrollView(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        SizedBox(
                          height: _height * 0.02,
                        ),
                        //テキスト　ルームプラン
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Container(
                            width: double.infinity,
                            child: Text(
                              textAlign: TextAlign.left,
                              'ルームプラン',
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 20,
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Container(
                            width: double.infinity,
                            child: Text(
                              textAlign: TextAlign.center,
                              '$plan',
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
                        //テキスト　リミットプラン
                        Visibility(
                          visible: plan == 'リミットプラン',
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                child: Container(
                                  width: double.infinity,
                                  child: Text(
                                    textAlign: TextAlign.left,
                                    '参加人数',
                                    style: TextStyle(
                                      fontFamily: 'Murecho',//カスタムフォント
                                      fontWeight: FontWeight.w400,
                                      fontSize: 20,
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                child: Container(
                                  width: double.infinity,
                                  child: Text(
                                    textAlign: TextAlign.left,
                                    '$peopleCount',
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
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                child: Container(
                                  width: double.infinity,
                                  child: Text(
                                    textAlign: TextAlign.left,
                                    '問題数',
                                    style: TextStyle(
                                      fontFamily: 'Murecho',//カスタムフォント
                                      fontWeight: FontWeight.w400,
                                      fontSize: 20,
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                child: Container(
                                  width: double.infinity,
                                  child: Text(
                                    textAlign: TextAlign.left,
                                    '$queCount',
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
                              // Padding(
                              //   padding: const EdgeInsets.symmetric(horizontal: 8.0),
                              //   child: Container(
                              //     width: double.infinity,
                              //     child: Text(
                              //       textAlign: TextAlign.left,
                              //       '支払い金額',
                              //       style: TextStyle(
                              //         fontFamily: 'Murecho',//カスタムフォント
                              //         fontWeight: FontWeight.w400,
                              //         fontSize: 20,
                              //       ),
                              //     ),
                              //   ),
                              // ),
                              // Padding(
                              //   padding: const EdgeInsets.symmetric(horizontal: 8.0),
                              //   child: Container(
                              //     width: double.infinity,
                              //     child: Text(
                              //       textAlign: TextAlign.left,
                              //       '$cap',
                              //       style: TextStyle(
                              //         fontFamily: 'Murecho',//カスタムフォント
                              //         fontWeight: FontWeight.w400,
                              //         fontSize: 20,
                              //       ),
                              //     ),
                              //   ),
                              // ),
                              // SizedBox(
                              //   height: _height * 0.02,
                              // ),
                            ],
                          ),
                        ),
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
                        //テキスト　入室を制限する
                        Visibility(
                          visible: openlimit != '',
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8.0),
                            child: Container(
                              width: double.infinity,
                              child: Text(
                                textAlign: TextAlign.left,
                                '入室を制限する',
                                style: TextStyle(
                                  fontFamily: 'Murecho',//カスタムフォント
                                  fontWeight: FontWeight.w400,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                          ),
                        ),
                        //テキスト
                        Visibility(
                          visible: openlimit != '',
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8.0),
                            child: Container(
                              width: double.infinity,
                              child: Text(
                                textAlign: TextAlign.left,
                                openlimit == 'allow' ?
                                '許可したプレイヤーのみ入室可' :
                                    '合言葉を入力する',
                                style: TextStyle(
                                  fontFamily: 'Murecho',//カスタムフォント
                                  fontWeight: FontWeight.w400,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Visibility(
                          visible: openlimit != '',
                          child: SizedBox(
                            height: _height * 0.02,
                          ),
                        ),
                        //テキスト
                        Visibility(
                          visible: openlimit == 'password',
                          child: Padding(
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
                        ),
                        //テキスト
                        Visibility(
                          visible: openlimit == 'password',
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8.0),
                            child: Container(
                              width: double.infinity,
                              child: Text(
                                textAlign: TextAlign.center,
                                '$roompassword',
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
                          height: _height * 0.17,
                        ),
                      ],
                    ),
                  ),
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
                                child: Murecho('作成する', 20)
                            ),
                            onPressed: () {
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
                              model.private = private;

                              showDialog<void>(
                                  context: context,
                                  builder: (_) {
                                    return RoomMakeDialog(
                                      roomname: roomname,
                                      roomsub: roomsub,
                                      roompassword: roompassword,
                                      openmode: openmode,
                                      openlimit: openlimit,
                                      playerPoint: playerPoint,
                                      playerRank: playerRank,
                                      plan: plan,
                                      queCount: queCount,
                                      peopleCount: peopleCount,
                                      cap:cap,
                                    );
                                  });
                            },
                            style: PurpleButtonStyle(_width * 0.45, _height * 0.07)
                        ),
                        SizedBox(
                          width: _width * 0.02,
                        ),
                      ],
                    ),
                    SizedBox(
                      height: _height * 0.05,
                    )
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