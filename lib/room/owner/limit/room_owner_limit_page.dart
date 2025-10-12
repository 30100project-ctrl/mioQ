import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/room/owner/limit/room_owner_buy_edit_page.dart';
import 'package:qganizer/room/owner/limit/room_owner_ledit_page.dart';
import 'package:qganizer/room/owner/room_owner_allow_page.dart';
import 'package:qganizer/room/room_my_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';

import '../../../stock/stock_event_page.dart';

class RoomOwnerLimitPage extends StatefulWidget {
  RoomOwnerLimitPage({
    required this.pushId,
    required this.id,
    required this.roomname,
    required this.roomsub,
    required this.roompassword,
    required this.openlimit,
    required this.plan,
    required this.queCount,
    required this.queLimit,
    required this.peopleCount,
    required this.peopleLimit,
    required this.cap,
  });

  final int pushId;
  final String id;
  final String? roomname;
  final String? roomsub;
  final String? roompassword;

  final String? openlimit;

  final String? plan;
  final int? queCount;
  final int? queLimit;
  final int? peopleCount;
  final int? peopleLimit;
  final int? cap;
  @override
  State<RoomOwnerLimitPage> createState() => _RoomOwnerLimitPageState();
}

class _RoomOwnerLimitPageState extends State<RoomOwnerLimitPage> {

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<RoomMyModel>(
      create: (_) => RoomMyModel(id: widget.id),
      child:  Consumer<RoomMyModel>(
        builder: (context, model, child)  {
          return Scaffold(
            appBar: AppBar(
              leading: TextButton(
                child: Icon(
                  Icons.arrow_back_ios,
                  color: Colors.white,),
                onPressed: () => Navigator.of(context).pop(true),
              ),
              backgroundColor: Color.fromRGBO(131, 6, 255, 1),
              title: Text(
                textAlign: TextAlign.center,
                '状況を確認',
                style: TextStyle(
                  fontFamily: 'Murecho',//カスタムフォント
                  fontWeight: FontWeight.w400,
                  fontSize: 20,
                  color: Colors.white,
                ),
              ),
              centerTitle: true,
            ),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Expanded(
                    child: SingleChildScrollView(
                      child:
                      Column(
                        children: [
                          Visibility(
                            visible: widget.openlimit != '',
                            child: ElevatedButton(
                              onPressed:  () async {
                                final bool? result = await pushScreen<dynamic>(
                                  context,
                                  screen:
                                  RoomOwnerAllowPage(
                                    pushId: widget.pushId,
                                    openlimit: widget.openlimit,
                                      id: widget.id,
                                    roomname: widget.roomname,
                                  ),
                                  withNavBar: true,
                                );
                              },
                              child: Murecho(
                                  widget.openlimit == 'allow' ? '申請許可を承認する' : '参加者を確認する', 30),
                              style: PurpleButtonStyle
                                (
                                  _width * 0.95, _height  * 0.07),
                            ),
                          ),

                          SizedBox(
                            height: _height * 0.02,
                          ),
                          //円グラフ　グラフ　
                          Row(
                            children: [
                              //円グラフ　残りの作れる問題数
                              Container(
                                width: _width * 0.5,
                                height: _height * 0.3,
                                child:
                                Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: <Widget>[
                                        //グラフ
                                        Expanded(
                                          child: PieChart(
                                            PieChartData(
                                              startDegreeOffset: 270,
                                              sections: [
                                                PieChartSectionData(
                                                    color: Color.fromRGBO(131, 6, 255, 1),
                                                    value: widget.queCount! / widget.queLimit! * 100,
                                                    radius: _width * 0.2,
                                                    showTitle: false),
                                                PieChartSectionData(
                                                    color: Colors.white,
                                                    value: (1 - (widget.queCount! / widget.queLimit!)) * 100,
                                                    radius: _width * 0.2,
                                                    showTitle: false),
                                              ],
                                              sectionsSpace: 0,
                                              centerSpaceRadius: 0,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Container(
                                      alignment: Alignment.center,
                                      width: _width * 0.3,
                                      height: _width * 0.3,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          SizedBox(
                                            height: _height * 0.01,
                                          ),
                                          //あなたの順位
                                          Text(
                                            textAlign: TextAlign.center,
                                            '残っている\n問題数',
                                            style: TextStyle(
                                              fontFamily: 'Murecho',//カスタムフォント
                                              fontWeight: FontWeight.w400,
                                              fontSize: 15,
                                            ),
                                          ),
                                          //順位
                                          Container(
                                            width: _width * 0.2,
                                            child: Text(
                                              textAlign: TextAlign.center,
                                              overflow: TextOverflow.ellipsis,
                                              widget.queCount == null ?
                                                  '0' :
                                              widget.queCount! < 1000 ?
                                              '${widget.queCount}' :
                                              '999',
                                              style: TextStyle(
                                                fontFamily: 'Murecho',//カスタムフォント
                                                fontWeight: FontWeight.w400,
                                                fontSize: 35,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              //円グラフ　最大回答人数
                              Container(
                                width: _width * 0.5,
                                height: _height * 0.3,
                                child:
                                Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: <Widget>[
                                        //グラフ
                                        Expanded(
                                          child: PieChart(
                                            PieChartData(
                                              startDegreeOffset: 270,
                                              sections: [
                                                PieChartSectionData(
                                                    color: Color.fromRGBO(131, 6, 255, 1),
                                                    value: widget.peopleCount! / widget.peopleLimit! * 100,
                                                    radius: _width * 0.2,
                                                    showTitle: false),
                                                PieChartSectionData(
                                                    color: Colors.white,
                                                    value: (1 - widget.peopleCount! / widget.peopleLimit!) * 100,
                                                    radius: _width * 0.2,
                                                    showTitle: false),
                                              ],
                                              sectionsSpace: 0,
                                              centerSpaceRadius: 0,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Container(
                                      alignment: Alignment.center,
                                      width: _width * 0.3,
                                      height: _width * 0.3,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          SizedBox(
                                            height: _height * 0.01,
                                          ),
                                          //あなたの順位
                                          Text(
                                            textAlign: TextAlign.center,
                                            'ルームの\n最大回答人数',
                                            style: TextStyle(
                                              fontFamily: 'Murecho',//カスタムフォント
                                              fontWeight: FontWeight.w400,
                                              fontSize: 15,
                                            ),
                                          ),
                                          //順位
                                          Container(
                                            width: _width * 0.2,
                                            child: Text(
                                              textAlign: TextAlign.center,
                                              overflow: TextOverflow.ellipsis,
                                                widget.peopleCount == null ?
                                                '0' :
                                                widget.peopleCount! < 1000 ?
                                                '${widget.peopleCount}' :
                                                '9999以上',
                                              style: TextStyle(
                                                fontFamily: 'Murecho',//カスタムフォント
                                                fontWeight: FontWeight.w400,
                                                fontSize: 35,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          // ElevatedButton(
                          //   onPressed: () async{
                          //     await Navigator.of(context).push(
                          //         MaterialPageRoute(
                          //             settings: RouteSettings(name: '/RoomOwnerBuyEditPage'),
                          //             builder: (context) => RoomOwnerBuyEditPage(
                          //               id: widget.id,
                          //               peopleCount: widget.peopleCount,
                          //               queCount: widget.queCount,
                          //             ),
                          //         ));
                          //     setState(() {
                          //       model.fetchUser();
                          //     });
                          //   },
                          //   child: Murecho('拡張する', 30),
                          //   style: PurpleButtonStyle
                          //     (
                          //       _width * 0.95, _height  * 0.07),
                          // ),
                          //コンテナ　タイトル　期限　回答人数
                          Padding(
                            padding: const EdgeInsets.all(15.0),
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Colors.black26,
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              //テキスト　タイトル　期限　回答人数
                              child: Padding(
                                padding: const EdgeInsets.all(5.0),
                                child: Column(
                                  children: [
                                    //テキスト　ルームプラン リミットプラン
                                    Row(
                                      children: [
                                        //テキスト　ルームプラン
                                        Container(
                                          child: Text(
                                            textAlign: TextAlign.left,
                                            'ルームプラン: ',
                                            style: TextStyle(
                                              fontFamily: 'Murecho',//カスタムフォント
                                              fontWeight: FontWeight.w400,
                                              fontSize: 20,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: SizedBox(
                                          ),
                                        ),
                                        //テキスト　リミットプラン
                                        Container(
                                          child: Text(
                                            textAlign: TextAlign.right,
                                            'リミットプラン',
                                            style: TextStyle(
                                              fontFamily: 'Murecho',//カスタムフォント
                                              fontWeight: FontWeight.w400,
                                              fontSize: 20,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(
                                       height: _height * 0.02,
                                    ),
                                    //テキスト　部屋の名前 サカナクションの部屋
                                    Column(
                                      children: [
                                        //テキスト　部屋の名前
                                        Container(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            'タイトル: ',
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
                                        //テキスト　サカナクションの部屋
                                        Container(
                                          alignment: Alignment.center,
                                          child: Text(
                                            '${widget.roomname}',
                                            style: TextStyle(
                                              fontFamily: 'Murecho',//カスタムフォント
                                              fontWeight: FontWeight.w400,
                                              fontSize: 17,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(
                                      height: _height * 0.02,
                                    ),
                                    //テキスト　部屋の説明
                                    Container(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        '説明: ',
                                        style: TextStyle(
                                          fontFamily: 'Murecho',//カスタムフォント
                                          fontWeight: FontWeight.w400,
                                          fontSize: 20,
                                        ),
                                      ),
                                    ),
                                    //テキスト　サカナクションの部屋の説明
                                    Container(
                                      alignment: Alignment.topLeft,
                                      child: Text(
                                        widget.roomsub == '' ? 'なし' :
                                        '${widget.roomsub}',
                                        style: TextStyle(
                                          fontFamily: 'Murecho',//カスタムフォント
                                          fontWeight: FontWeight.w300,
                                          fontSize: 20,
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      height: _height * 0.02,
                                    ),
                                    Visibility(
                                      visible: widget.openlimit == 'allow' || widget.openlimit == 'password',
                                      child: Column(
                                        children: [
                                          //テキスト　部屋の説明
                                          Container(
                                            width: double.infinity,
                                            child: Text(
                                              textAlign: TextAlign.left,
                                              '入室条件:',
                                              style: TextStyle(
                                                fontFamily: 'Murecho',//カスタムフォント
                                                fontWeight: FontWeight.w400,
                                                fontSize: 20,
                                              ),
                                            ),
                                          ),
                                          //テキスト　サカナクションの部屋の説明
                                          Container(
                                            width: double.infinity,
                                            child: Text(
                                              textAlign: TextAlign.left,
                                              '${widget.openlimit == 'allow' ? '許可制' :'合言葉入力制'}',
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
                                        ],
                                      ),
                                    ),
                                    Visibility(
                                      visible: widget.openlimit == 'password',
                                      child: Column(
                                        children: [
                                          //テキスト　部屋の説明
                                          Container(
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
                                          //テキスト　サカナクションの部屋の説明
                                          Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                            child: Container(
                                              width: double.infinity,
                                              child: Text(
                                                textAlign: TextAlign.left,
                                                '${widget.roompassword}',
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
                                  ],
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            height: _height * 0.02,
                          ),
                          ElevatedButton(
                            onPressed: ()async{
                              await showDialog<void>(
                                  context: context,
                                  builder: (_) {
                                    return
                                      RoomRemoveDialog(
                                          id: widget.id,
                                          roomname: widget.roomname,
                                          roomsub: widget.roomsub,
                                          roompassword: widget.roompassword,
                                          openlimit: widget.openlimit,);
                                  });
                            },
                            child: Murecho('削除する', 30),
                            style: PurpleButtonStyle
                              (
                                _width * 0.95, _height  * 0.07),
                          ),
                          SizedBox(
                            height: _height * 0.02,
                          ),
                          ElevatedButton(
                            onPressed: () async{
                              await Navigator.of(context).push(
                                  MaterialPageRoute(
                                    settings: RouteSettings(name: '/RoomOwnerLeditPage'),
                                    builder: (context) => RoomOwnerLeditPage(
                                      id: widget.id,
                                      roomname: '${widget.roomname}',
                                      roomsub: '${widget.roomsub}',
                                      roompassword: '${widget.roompassword}',
                                      openlimit: '${widget.openlimit}',
                                    ),
                                  ));
                            },
                            child: Murecho('編集する', 30),
                            style: PurpleButtonStyle
                              (
                                _width * 0.95, _height  * 0.07),
                          ),
                          SizedBox(
                            height: _height * 0.1,
                          )
                        ],
                      ),
                    ),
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