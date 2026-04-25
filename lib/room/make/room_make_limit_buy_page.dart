import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/room/make/room_make_limit_buy_model.dart';
import 'package:qganizer/room/make/room_make_rule_page.dart';
import 'package:qganizer/stock/stock_button_page.dart';

class RoomMakeLimitBuyPage extends StatefulWidget {

  RoomMakeLimitBuyPage({
    required this.plan,
    required this.private,
  });

  final String plan;
  final bool private;

  @override
  State<RoomMakeLimitBuyPage> createState() => _RoomMakeLimitBuyPageState(
    plan: plan,
    private: private,
  );
}

class _RoomMakeLimitBuyPageState extends State<RoomMakeLimitBuyPage> {

  _RoomMakeLimitBuyPageState({
    required this.plan,
    required this.private,
  });

  final String plan;
  final bool private;

  final formKey = GlobalKey<FormState>();

  @override
  int queCount = 0;
  int peopleCount= 0;
  int mult = 0 ;

  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    final _people = TextEditingController();
    return ChangeNotifierProvider<RoomMakeLimitBuyModel>(
      create: (_) => RoomMakeLimitBuyModel(),
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Color.fromRGBO(131, 6, 255, 1),
          title: Text(
            textAlign: TextAlign.center,
            'ルームの規模を選択',
            style: TextStyle(
              fontFamily: 'Murecho',//カスタムフォント
              fontWeight: FontWeight.w400,
              fontSize: 20,
                color: Colors.white
            ),
          ),
          centerTitle: true,
        ),
        body: Form(
          key: formKey,
          child: Center(
            child:Consumer<RoomMakeLimitBuyModel>(
              builder: (context, model, child) {
                return Stack(
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        //テキスト　この部屋で作れる問題数
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Container(
                            width: double.infinity,
                            child: Text(
                              '作成可能なクイズ数',
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 20,
                              ),
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            SizedBox(
                              width: _width * 0.02,
                            ),
                            //テキスト　問題数
                            Text(
                              'クイズ数',
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 18,
                              ),
                            ),
                            Expanded(child: SizedBox()),
                            //テキストボックス　
                            SizedBox(
                              width: _width * 0.45,
                              child:
                              TextFormField(
                                validator: (text){
                                  if(text == null || text.isEmpty){
                                    return '問題数が入力されていません'; // エラーメッセージとして表示される
                                  }
                                  if(text.length >2){
                                    return '上限を超えています';;
                                  }
                                },
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp( r'[0-9]')//英数字、@、_、.、-のみ入力可にする
                                  ),
                                ],
                                onChanged: (text){
                                  setState(() {
                                    text == '' ?
                                    queCount = 0 :
                                    queCount = int.parse(text);
                                    mult = queCount * peopleCount;
                                  });
                                },
                                cursorColor:Color.fromRGBO(131, 6, 255, 1),
                                maxLength: 2,
                                controller: model.queController,
                                decoration: InputDecoration(
                                  focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                        color: Color.fromRGBO(131, 6, 255, 1)
                                    ),
                                  ),
                                  hintText: '半角英数字のみ',
                                  hintStyle: TextStyle(
                                    color: Colors.black38,
                                  ),
                                  border: OutlineInputBorder(),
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
                        //１つの問題に回答できる人数
                        Padding(
                          padding:EdgeInsets.symmetric(horizontal: 8.0),
                          child: Container(
                            width: double.infinity,
                            child: Text(
                              textAlign: TextAlign.left,
                              '１つのイベントに回答可能な人数',
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 20,
                              ),
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            SizedBox(
                              width: _width * 0.02,
                            ),
                            Text(
                              textAlign: TextAlign.right,
                              '人数',
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 18,
                              ),
                            ),
                            Expanded(child: SizedBox()),
                            //テキストボックス　
                            SizedBox(
                              width: _width * 0.45,
                              child:
                              TextFormField(
                                validator: (text){
                                  if(text == null || text.isEmpty){
                                    return '人数が入力されていません'; // エラーメッセージとして表示される
                                  }
                                  if(text.length >2){
                                    return '上限を超えています';
                                  }
                                },
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp( r'[0-9]')//英数字、@、_、.、-のみ入力可にする
                                  ),
                                ],
                                onChanged: (text){
                                  setState(() {
                                    text == '' ?
                                    peopleCount = 0 :
                                    peopleCount = int.parse(text);
                                    mult = queCount * peopleCount;
                                  });
                                },
                                cursorColor:Color.fromRGBO(131, 6, 255, 1),
                                maxLength: 2,
                                controller: model.peopleController,
                                decoration: InputDecoration(
                                  focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                      color: Color.fromRGBO(131, 6, 255, 1)
                                    ),
                                  ),
                                  hintText: '半角英数字のみ',
                                  hintStyle: TextStyle(
                                    color: Colors.black38,
                                  ),
                                  border: OutlineInputBorder(),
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
                        //お支払い金額
                        Row(
                          children: [
                            //テキスト　お支払い金額
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                'クイズ数×人数（500以下）',
                                style: TextStyle(
                                  fontFamily: 'Murecho',//カスタムフォント
                                  fontWeight: FontWeight.w400,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                            Expanded(child: SizedBox()),
                            //テキスト　入力した数値から出た金額
                            Padding(
                              padding:EdgeInsets.all(8.0),
                              child: Text(
                                '$mult',
                                style: TextStyle(
                                  fontFamily: 'Murecho',//カスタムフォント
                                  fontWeight: FontWeight.w400,
                                  fontSize: 20,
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
                        //ダブルパープルボタン　戻る、次へ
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
                                    child: Murecho('次へ', 20)
                                ),
                                onPressed:0 < mult && mult <= 500 ?  () async {
                                  if (formKey.currentState!.validate()) {
                                    Navigator.of(context).push(
                                        MaterialPageRoute(
                                          settings: RouteSettings(name: '/RoomMakeRulePage'),
                                          builder: (context) =>
                                              RoomMakeRulePage(
                                                plan: plan,
                                                cap: mult,
                                                queCount: queCount,
                                                peopleCount: peopleCount,
                                                private: private,

                                          ),
                                        ));
                                  }
                                } : null,
                                style: PurpleButtonStyle(_width * 0.45, _height * 0.07)
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                );
              }
            ),
          ),
        ),
      ),
    );
  }
}