import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/room/owner/room_owner_allow_page.dart';
import 'package:qganizer/room/owner/spread/room_owner_sedit_page.dart';
import 'package:qganizer/room/room_my_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';

class RoomOwnerSpreadPage extends StatefulWidget {

  RoomOwnerSpreadPage({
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
  State<RoomOwnerSpreadPage> createState() => _RoomOwnerSpreadPageState(
      id: id,
      roomname: roomname,
      roomsub: roomsub,
      roompassword: roompassword,
      openlimit: openlimit,
      plan: plan,
      queCount: queCount,
      queLimit: queLimit,
      peopleCount: peopleCount,
      peopleLimit: peopleLimit,
      cap: cap,
  );
}

class _RoomOwnerSpreadPageState extends State<RoomOwnerSpreadPage> {

  _RoomOwnerSpreadPageState({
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
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<RoomMyModel>.value(
      value:RoomMyModel(id: id)..fetchUser(),
      child: Consumer<RoomMyModel>(
          builder: (context, model, child) {
            return Scaffold(
            appBar: AppBar(
              leading: TextButton(
                child: Icon(
                  Icons.arrow_back_ios,
                  color: Colors.white,),
                onPressed: () => Navigator.of(context).pop(true),
              ),
              backgroundColor: Color.fromRGBO(131, 6, 255, 1),
              automaticallyImplyLeading: true,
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
                          //テキスト　参加人数　問題数
                          Container(
                            width: _width * 0.9,
                            child: Row(
                              children: [
                                //参加人数
                                Container(
                                  width: _width * 0.45,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        height: _height * 0.01,
                                      ),
                                      //参加人数
                                      Text(
                                        textAlign: TextAlign.center,
                                        '1問当たりの\n平均回答人数',
                                        style: TextStyle(
                                          fontFamily: 'Murecho',//カスタムフォント
                                          fontWeight: FontWeight.w400,
                                          fontSize: 20,
                                        ),
                                      ),
                                      //人
                                      Row(
                                        children: [
                                          Container(
                                            width: _width * 0.35,
                                            child: Text(
                                              textAlign: TextAlign.center,
                                              overflow: TextOverflow.ellipsis,
                                              '${peopleCount! / queCount! * -1}',
                                              style: TextStyle(
                                                fontFamily: 'Murecho',//カスタムフォント
                                                fontWeight: FontWeight.w400,
                                                fontSize: 25,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            textAlign: TextAlign.center,
                                            '人',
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
                                ),
                                Expanded(
                                  child: SizedBox(
                                  ),
                                ),
                                //問題数
                                Container(
                                  width: _width * 0.45,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        height: _height * 0.01,
                                      ),
                                      //あなたの順位
                                      Text(
                                        textAlign: TextAlign.center,
                                        '問題数\n ',
                                        style: TextStyle(
                                          fontFamily: 'Murecho',//カスタムフォント
                                          fontWeight: FontWeight.w400,
                                          fontSize: 20,
                                        ),
                                      ),
                                      //順位
                                      Row(
                                        children: [
                                          Container(
                                            width: _width * 0.35,
                                            child: Text(
                                              textAlign: TextAlign.center,
                                              overflow: TextOverflow.ellipsis,
                                              '${queCount! * -1}',
                                              style: TextStyle(
                                                fontFamily: 'Murecho',//カスタムフォント
                                                fontWeight: FontWeight.w400,
                                                fontSize: 25,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            textAlign: TextAlign.center,
                                            '問',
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
                                ),
                              ],
                            ),
                          ),
                          Visibility(
                            visible: openlimit != '',
                            child: ElevatedButton(
                              onPressed: () async {
                                await pushScreen<dynamic>(
                                context,
                                screen: RoomOwnerAllowPage(
                                  pushId: widget.pushId,
                                  openlimit: widget.openlimit,
                                    id: id,
                                roomname: roomname,),
                                withNavBar: true,
                                );
                              },
                              child: Murecho(widget.openlimit == 'allow' ? '申請許可を承認する' : '参加者を確認する', 30),
                              style: PurpleButtonStyle
                                (
                                  _width * 0.95, _height  * 0.07),
                            ),
                          ),
                          SizedBox(
                            height: _height * 0.02,
                          ),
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
                                padding: const EdgeInsets.all(20.0),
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
                                            'スプレッドプラン',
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
                                        //テキスト　サカナクションの部屋
                                        Container(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            '$roomname',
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
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        roomsub == '' ? 'なし' :
                                        '$roomsub',
                                        style: TextStyle(
                                          fontFamily: 'Murecho',//カスタムフォント
                                          fontWeight: FontWeight.w400,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      height: _height * 0.02,
                                    ),
                                    //テキスト　部屋の公開方法
                                    Visibility(
                                      visible: openlimit == 'allow' || openlimit == 'password',
                                      child: Column(
                                        children: [
                                          Container(
                                            alignment: Alignment.centerLeft,
                                            child: Text(
                                              textAlign: TextAlign.left,
                                              '入室条件:\n'
                                                  '${openlimit == 'allow' ? '許可制' :'合言葉入力制'}',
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
                                              '合言葉:',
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
                                              '${widget.roompassword}',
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
                                    settings: RouteSettings(name: '/RoomOwnerSeditPage'),
                                    builder: (context) =>
                                        RoomOwnerSeditPage(
                                      id: id,
                                      roomname: '$roomname',
                                      roomsub: '$roomsub',
                                      roompassword: '$roompassword',
                                      openlimit: '$openlimit',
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