import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/demo/push_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';

class PushPage extends StatefulWidget {
  const PushPage({super.key});

  @override
  State<PushPage> createState() => _PushPageState();
}

class _PushPageState extends State<PushPage> {
  String tokenText = 'トークンはまだありません';

  final fcm = FirebaseMessaging.instance;
  Future getToken() async {
    final token = await fcm.getToken();
    setState(() {
      tokenText = token!;
    });
  }


  @override
  final formKey = GlobalKey<FormState>();

  bool? startTimeFree;
  bool? endTimeFree;


  @override
  Widget build(BuildContext context, ) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Color.fromRGBO(190, 2, 255, 1),
        title: Text(
          textAlign: TextAlign.center,
          '通知設定',
          style: TextStyle(
            fontFamily: 'Murecho',//カスタムフォント
            fontWeight: FontWeight.w400,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body:ChangeNotifierProvider<PushModel>(
        create: (_) => PushModel()..fetchUser(),
        child:
        Consumer<PushModel>(builder: (context,model,child){
          return Form(
            key: formKey,
            child: Stack(
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: <Widget>[
                    //テキストフィールド　キュー作成直後から回答開始
                    Row(
                      children: [
                        SizedBox(
                          width: _width * 0.04,
                        ),
                        Text(
                          textAlign: TextAlign.center,
                          'ルームが作成された時',
                          style: TextStyle(
                            fontFamily: 'Murecho',//カスタムフォント
                            fontWeight: FontWeight.w400,
                            fontSize: 18,
                          ),
                        ),
                        Expanded(
                            child: SizedBox()
                        ),
                        FittedBox(
                          fit:BoxFit.fill,
                          child: IconButton(
                            alignment: Alignment.topLeft,
                            padding: EdgeInsets.zero,
                            onPressed: (){
                              setState(() {
                                if(model.roomMakeBool == false){
                                  model.roomMakeBool = true;
                                }else{
                                  model.roomMakeBool = false;
                                }
                              });
                            },
                            icon:
                            model.roomMakeBool == false ?
                            Icon(
                              Icons.check_box_outline_blank,
                              color: Colors.black26,
                              size: 50,
                            ) :
                            Icon(
                              Icons.check_box,
                              color: Color.fromRGBO(190, 2, 255, 1),
                              size: 50,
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
                    //テキストフィールド　キュー作成直後から回答開始
                    Row(
                      children: [
                        SizedBox(
                          width: _width * 0.04,
                        ),
                        Text(
                          textAlign: TextAlign.center,
                          'ルームへの入室が許可された時',
                          style: TextStyle(
                            fontFamily: 'Murecho',//カスタムフォント
                            fontWeight: FontWeight.w400,
                            fontSize: 18,
                          ),
                        ),
                        Expanded(
                            child: SizedBox()
                        ),
                        FittedBox(
                          fit:BoxFit.fill,
                          child: IconButton(
                            alignment: Alignment.topLeft,
                            padding: EdgeInsets.zero,
                            onPressed: (){
                              setState(() {
                                if(model.roomAllowBool == false){
                                  model.roomAllowBool = true;
                                }else{
                                  model.roomAllowBool = false;
                                }
                              });
                            },
                            icon:
                            model.roomAllowBool == false ?
                            Icon(
                              Icons.check_box_outline_blank,
                              color: Colors.black26,
                              size: 50,
                            ) :
                            Icon(
                              Icons.check_box,
                              color: Color.fromRGBO(190, 2, 255, 1),
                              size: 50,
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
                    //テキストフィールド　キュー作成直後から回答開始
                    Row(
                      children: [
                        SizedBox(
                          width: _width * 0.04,
                        ),
                        Text(
                          textAlign: TextAlign.center,
                          'イベントが発表された時',
                          style: TextStyle(
                            fontFamily: 'Murecho',//カスタムフォント
                            fontWeight: FontWeight.w400,
                            fontSize: 18,
                          ),
                        ),
                        Expanded(
                            child: SizedBox()
                        ),
                        FittedBox(
                          fit:BoxFit.fill,
                          child: IconButton(
                            alignment: Alignment.topLeft,
                            padding: EdgeInsets.zero,
                            onPressed: (){
                              setState(() {
                                if(model.queMakeBool == false){
                                  model.queMakeBool = true;
                                }else{
                                  model.queMakeBool = false;
                                }
                              });
                            },
                            icon:
                            model.queMakeBool == false ?
                            Icon(
                              Icons.check_box_outline_blank,
                              color: Colors.black26,
                              size: 50,
                            ) :
                            Icon(
                              Icons.check_box,
                              color: Color.fromRGBO(190, 2, 255, 1),
                              size: 50,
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
                    //テキストフィールド　キュー作成直後から回答開始
                    Row(
                      children: [
                        SizedBox(
                          width: _width * 0.04,
                        ),
                        Text(
                          textAlign: TextAlign.center,
                          '回答の受付が終了した時',
                          style: TextStyle(
                            fontFamily: 'Murecho',//カスタムフォント
                            fontWeight: FontWeight.w400,
                            fontSize: 18,
                          ),
                        ),
                        Expanded(
                            child: SizedBox()
                        ),
                        FittedBox(
                          fit:BoxFit.fill,
                          child: IconButton(
                            alignment: Alignment.topLeft,
                            padding: EdgeInsets.zero,
                            onPressed: (){
                              setState(() {
                                if(model.queFinishBool == false){
                                  model.queFinishBool = true;
                                }else{
                                  model.queFinishBool = false;
                                }
                              });
                            },
                            icon:
                            model.queFinishBool == false ?
                            Icon(
                              Icons.check_box_outline_blank,
                              color: Colors.black26,
                              size: 50,
                            ) :
                            Icon(
                              Icons.check_box,
                              color: Color.fromRGBO(190, 2, 255, 1),
                              size: 50,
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
                    //テキストフィールド　キュー作成直後から回答開始
                    Row(
                      children: [
                        SizedBox(
                          width: _width * 0.04,
                        ),
                        Text(
                          textAlign: TextAlign.center,
                          '答えが発表された時',
                          style: TextStyle(
                            fontFamily: 'Murecho',//カスタムフォント
                            fontWeight: FontWeight.w400,
                            fontSize: 18,
                          ),
                        ),
                        Expanded(
                            child: SizedBox()
                        ),
                        FittedBox(
                          fit:BoxFit.fill,
                          child: IconButton(
                            alignment: Alignment.topLeft,
                            padding: EdgeInsets.zero,
                            onPressed: (){
                              setState(() {
                                if(model.queAnswerBool == false){
                                  model.queAnswerBool = true;
                                }else{
                                  model.queAnswerBool = false;
                                }
                              });
                            },
                            icon:
                            model.queAnswerBool == false ?
                            Icon(
                              Icons.check_box_outline_blank,
                              color: Colors.black26,
                              size: 50,
                            ) :
                            Icon(
                              Icons.check_box,
                              color: Color.fromRGBO(190, 2, 255, 1),
                              size: 50,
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
                    )
                  ],
                ),
                SizedBox(
                  child: Column(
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
                                  child: Murecho('確認する', 20)
                              ),
                              onPressed: () async {
                                model.startLoading();
                                try{
                                  model.makeNewPushNumber();
                                }finally{
                                  model.endingLoading();
                                  Navigator.of(context).pop();
                                  final snackBar = SnackBar(
                                    backgroundColor: Color.fromRGBO(190, 2, 255, 1),
                                    content: Text('通知設定を変更しました。'),
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(snackBar);
                                }
                              },
                              style: MainColorButtonStyle(_width * 0.45, _height * 0.07)
                          ),
                        ],
                      ),
                      SizedBox(
                        height: _height * 0.05,
                      )
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}