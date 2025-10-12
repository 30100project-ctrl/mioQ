import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/room/owner/limit/room_owner_buy_edit_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';

class RoomOwnerBuyEditPage extends StatefulWidget {

  RoomOwnerBuyEditPage({
    required this.id,
    required this.peopleCount,
    required this.queCount,
  });

  String? id;
  int? peopleCount;
  int? queCount;

  @override
  State<RoomOwnerBuyEditPage> createState() => _RoomOwnerBuyEditPageState(
    id: id,
    newPeopleCount: peopleCount,
    peopleCount: peopleCount,
    newQueCount: queCount,
    queCount: queCount,
  );
}

class _RoomOwnerBuyEditPageState extends State<RoomOwnerBuyEditPage> {

  _RoomOwnerBuyEditPageState({
    required this.id,
    required this.newPeopleCount,
    required this.peopleCount,
    required this.newQueCount,
    required this.queCount,
  });

  String? id;
  int? newPeopleCount;
  int? peopleCount;
  int? newQueCount;
  int? queCount;

  final formKey = GlobalKey<FormState>();

  @override
  int mult = 0 ;
  int newMult = 0;

  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    mult = peopleCount! * queCount!;
    newMult = newPeopleCount! * newQueCount! - mult;
    return ChangeNotifierProvider<RoomOwnerBuyEditModel>(
      create: (_) => RoomOwnerBuyEditModel(
          id,
          queCount, newQueCount,
          peopleCount, newPeopleCount),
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
              color: Colors.white,
            ),
          ),
          centerTitle: true,
        ),
        body: Form(
          key: formKey,
          child: Center(
            child:Consumer<RoomOwnerBuyEditModel>(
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
                                'この部屋に作成できる問題数',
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
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '変更前の問題数',
                                    style: TextStyle(
                                      fontFamily: 'Murecho',//カスタムフォント
                                      fontWeight: FontWeight.w400,
                                      fontSize: 18,
                                    ),
                                  ),
                                  Text(
                                    '$queCount',
                                    style: TextStyle(
                                      fontFamily: 'Murecho',//カスタムフォント
                                      fontWeight: FontWeight.w400,
                                      fontSize: 18,
                                    ),
                                  ),
                                  SizedBox(height: _height * 0.055,),
                                ],
                              ),
                              Expanded(child: SizedBox()),
                              //テキストボックス　
                              SizedBox(
                                width: _width * 0.45,
                                child:
                                TextFormField(
                                  validator: (text){
                                    if(text == null || text.isEmpty){
                                      return '入力してください'; // エラーメッセージとして表示される
                                    }else if(int.parse(text) < queCount!){
                                      return '変更前より\n'
                                          '小さくできません';
                                    };
                                  },
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                        RegExp( r'[0-9]')//英数字、@、_、.、-のみ入力可にする
                                    ),
                                  ],
                                  onChanged: (text){
                                    setState(() {
                                      text == '' ?
                                      newQueCount = 0 :
                                      newQueCount = int.parse(text);
                                      mult = newQueCount! * newPeopleCount!;
                                    });
                                  },
                                  cursorColor:Color.fromRGBO(131, 6, 255, 1),
                                  maxLength: 4,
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
                                '１つの問題に回答可能な人数',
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
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '変更前の人数',
                                    style: TextStyle(
                                      fontFamily: 'Murecho',//カスタムフォント
                                      fontWeight: FontWeight.w400,
                                      fontSize: 18,
                                    ),
                                  ),
                                  Text(
                                    '$peopleCount',
                                    style: TextStyle(
                                      fontFamily: 'Murecho',//カスタムフォント
                                      fontWeight: FontWeight.w400,
                                      fontSize: 18,
                                    ),
                                  ),
                                  SizedBox(height: _height * 0.055,),
                                ],
                              ),
                              Expanded(child: SizedBox()),
                              //テキストボックス　
                              SizedBox(
                                width: _width * 0.45,
                                child:
                                TextFormField(
                                  validator: (text){
                                    if(text == null || text.isEmpty){
                                      return '入力してください'; // エラーメッセージとして表示される
                                    }else if(int.parse(text) < peopleCount!){
                                      return '変更前より\n'
                                          '小さくできません';
                                    };
                                  },
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                        RegExp( r'[0-9]')//英数字、@、_、.、-のみ入力可にする
                                    ),
                                  ],
                                  onChanged: (text){
                                    setState(() {
                                      text == '' ?
                                      newPeopleCount = 0 :
                                      newPeopleCount = int.parse(text);
                                    mult = newQueCount! * newPeopleCount!;
                                    });
                                  },
                                  cursorColor:Color.fromRGBO(131, 6, 255, 1),
                                  maxLength: 4,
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
                                  'お支払い金額',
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
                                  newMult < 0 ? '0' : '$newMult',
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
                                        child: Murecho('キャンセル', 20)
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
                                      if(formKey.currentState!.validate()){
                                        showDialog<void>(
                                            context: context,
                                            builder: (_) {
                                              return
                                                RoomOwnerBuyEditDialog(
                                                  id: id,
                                                  queCount: queCount,
                                                  newQueCount: newQueCount,
                                                  peopleCount: peopleCount,
                                                  newPeopleCount: newPeopleCount,
                                                );
                                            });
                                      }
                                    },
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