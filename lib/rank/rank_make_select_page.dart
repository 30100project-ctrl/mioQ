import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/rank/rank_make_que_page.dart';
import 'package:qganizer/rank/rank_make_select_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';

class RankMakeSelectPage extends StatefulWidget {
  RankMakeSelectPage({
    required this.roomname,
    required this.openlimit,
    required this.roomid,
});
  final String? roomname;
  final String? openlimit;
  final String? roomid;

  @override
  State<RankMakeSelectPage> createState() => _RankMakeSelectPageState();
}

class _RankMakeSelectPageState extends State<RankMakeSelectPage> {
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<RankMakeSelectModel>(
      create: (_) => RankMakeSelectModel(roomid: widget.roomid),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color.fromRGBO(190, 2, 255, 1),
          automaticallyImplyLeading: false,
          title: Text(
            textAlign: TextAlign.center,
            'ランキングの種類選択',
            style: TextStyle(
              fontFamily: 'Murecho',//カスタムフォント
              fontWeight: FontWeight.w400,
              fontSize: 20,
                color: Colors.white
            ),
          ),
          centerTitle: true,
        ),
        body: Consumer<RankMakeSelectModel>(
            builder: (context, model, child) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  //イベント　ルームランキング
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Stack(
                      children: [
                        //コンテナ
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
                              //テキスト　ルームランキング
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
                                        'ルームランキングの発表',
                                        style: TextStyle(
                                          fontFamily: 'Murecho',//カスタムフォント
                                          fontWeight: FontWeight.w500,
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
                              //テキスト　ルームランキングの説明
                              Row(
                                children: [
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Container(
                                        child: Text(
                                          textAlign: TextAlign.left,
                                          'このルームの中で出題されている全ての'
                                              'キューの得点をもとに、ランキング表を作成します。',
                                          style: TextStyle(
                                            fontFamily: 'Murecho',//カスタムフォント
                                            fontWeight: FontWeight.w400,
                                            fontSize: 20,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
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
                                            '作成する',
                                            style: TextStyle(
                                              fontFamily: 'Murecho',//カスタムフォント
                                              fontWeight: FontWeight.w700,
                                              fontSize: 25,
                                            ),
                                          ),
                                        ),
                                        onPressed: () async {
                                          await model.fetchQueList();
                                          await showDialog<void>(
                                              context: context,
                                              builder: (_) {
                                                return RankTitleDialog(
                                                  roomname: widget.roomname,
                                                  openlimit:widget.openlimit,
                                                  queList:model.queList,
                                                  rankplan: 'rrank',
                                                  roomid: widget.roomid,
                                                );
                                              });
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
                  //イベント　キューランキング
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Stack(
                      children: [
                        //コンテナ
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
                              //テキスト　キューランキング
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
                                        'キューランキングの発表',
                                        style: TextStyle(
                                          fontFamily: 'Murecho',//カスタムフォント
                                          fontWeight: FontWeight.w500,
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
                              //テキスト　キューランキングの説明
                              Row(
                                children: [
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Container(
                                        child: Text(
                                          textAlign: TextAlign.left,
                                          '単一、もしくは複数のキューを選択し、それらの得点をもとに'
                                              '、ランキングを作成します。',
                                          style: TextStyle(
                                            fontFamily: 'Murecho',//カスタムフォント
                                            fontWeight: FontWeight.w400,
                                            fontSize: 20,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(
                                height: _height * 0.02,
                              ),
                              //青色のボタン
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
                                            '作成する',
                                            style: TextStyle(
                                              fontFamily: 'Murecho',//カスタムフォント
                                              fontWeight: FontWeight.w700,
                                              fontSize: 25,
                                            ),
                                          ),
                                        ),
                                        onPressed: () async{
                                          await Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                settings: RouteSettings(name: '/RankCheckPage'),
                                                builder: (BuildContext context) =>
                                                    RankMakeQuePage(
                                                      roomname: widget.roomname,
                                                      openlimit:widget.openlimit,
                                                      roomid: widget.roomid,
                                                      rankplan: 'qrank',),
                                              )
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          fixedSize: Size.fromHeight(_height * 0.07),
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
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: _width * 0.02,
                  ),
                  ElevatedButton(
                      child:Align(
                          alignment: Alignment(0, -0.2),
                          child: Murecho('キャンセル', 20)
                      ),
                      onPressed: ()async{
                        Navigator.of(context).pop();
                      },
                      style: BlackButtonStyle(_width * 0.95 , _height * 0.07)
                  ),
                ],
              ),
            );
          }
        ),
      ),
    );
  }
}