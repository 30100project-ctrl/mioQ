import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/my/my_home_model.dart';
import 'package:qganizer/room/make/room_make_limit_buy_page.dart';
import 'package:qganizer/room/make/room_make_rule_page.dart';
import 'package:qganizer/room/make/room_make_select_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';

class RoomMakeSelectPage extends StatefulWidget {
  RoomMakeSelectPage({
    required this.private,
  });

  final bool private;


  @override
  State<RoomMakeSelectPage> createState() => _RoomMakeSelectPageState(
    private: private
  );
}

class _RoomMakeSelectPageState extends State<RoomMakeSelectPage> {
  _RoomMakeSelectPageState({
    required this.private,
  });

  final bool private;
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<MyHomeModel>(
      create: (_) => MyHomeModel(),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color.fromRGBO(131, 6, 255, 1),
          title: Text(
            textAlign: TextAlign.center,
            'プランを選択',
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
          child: Consumer<MyHomeModel>(
            builder: (context, model, child) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Text(
                      textAlign: TextAlign.left,
                      '参加人数、問題数が決まっているとき、'
                          'ルームの購入を前もってホストが行うプランです。'
                          'プレイヤーは無料で参加することができます。'
                          '拡張は後からでも行えます。'
                          '小規模なら無料で遊ぶこともできます。',
                      style: TextStyle(
                        fontFamily: 'Murecho',//カスタムフォント
                        fontWeight: FontWeight.w400,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: ()async{
                      model.limitSelect();
                      await Navigator.of(context).push(
                          MaterialPageRoute(
                        settings: RouteSettings(name: '/RoomMakeLimitBuyPage'),
                        builder: (context) => RoomMakeLimitBuyPage(
                            plan: '${model.prePlan}',
                                private:private,
                        ),
                      ));
                      setState(() {
                        model.list.clear();
                        model.fetchRoomList();
                      });
                    },
                    child: Murecho('リミットプラン', 30),
                    style: PurpleButtonStyle
                      (
                        _width * 0.95, _height  * 0.07),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Text(
                      textAlign: TextAlign.left,
                      'プレイヤーに、1問ごとにコインを支払ってもらうプランです。'
                          '参加人数や問題数が決まっていない場合や、'
                          '大規模なルームになる場合でも、'
                          'ホストはノーコストでルームを運営することができます。',
                      style: TextStyle(
                        fontFamily: 'Murecho',//カスタムフォント
                        fontWeight: FontWeight.w400,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      model.spreadSelect();
                      await Navigator.of(context).push(
                          MaterialPageRoute(
                            settings: RouteSettings(
                                name: '/RoomMakeRulePage',
                            ),
                            builder: (context) =>
                                RoomMakeRulePage(
                              plan: '${model.prePlan}',
                              cap: 0,
                              queCount: 0,
                              peopleCount: 0, private: private,
                            ),
                          ));
                      setState(() {
                        model.list.clear();
                        model.fetchRoomList();
                      });
                    },
                    child: Murecho('スプレッドプラン', 30),
                    style: PurpleButtonStyle
                      (
                        _width * 0.95, _height  * 0.07),
                  ),

                ],
              );
            }
          ),
        ),
      ),
    );
  }
}