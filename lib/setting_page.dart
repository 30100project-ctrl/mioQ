import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/demo/push_page.dart';
import 'package:qganizer/lock_bat_page.dart';
import 'package:qganizer/login/login_already_page.dart';
import 'package:qganizer/setting_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';

import 'stock/stock_event_page.dart';

class SettingPage extends StatefulWidget {
  SettingPage({
    required this.pushId,
  });

  final int pushId;

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<SettingModel>(
      create: (_) => SettingModel()..fetchUser(),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color.fromRGBO(190, 2, 255, 1),
          automaticallyImplyLeading: false,
          title: Text(
            textAlign: TextAlign.center,
            '設定',
            style: TextStyle(
              fontFamily: 'Murecho',//カスタムフォント
              fontWeight: FontWeight.w400,
              fontSize: 20,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
        ),
        body: Consumer<SettingModel>(
          builder: (context, model, child) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  SizedBox(
                    height: _height * 0.02,
                  ),
                  ElevatedButton(
                    onPressed:  () async {
                      await pushScreen<dynamic>(
                        context,
                        screen: PushPage(),
                        withNavBar: false,
                      );
                    },
                    child: Murecho('通知設定', 30),
                    style: MainColorReverseButtonStyle(
                        _width * 0.95 , _height * 0.07 ),
                  ),
                  SizedBox(
                    height: _height * 0.02,
                  ),
                  ElevatedButton(
                    onPressed:  () async {
                      final uid = FirebaseAuth.instance.currentUser!.uid;
                      showDialog<void>(
                          context: context,
                          builder: (_) {
                            return AccountDeleteDialog(
                             myid:uid,
                              username:model.username,
                            );
                          });
                    },
                    child: Murecho('アカウント削除', 30),
                    style: MainColorReverseButtonStyle(
                        _width * 0.95 , _height * 0.07 ),
                  ),
                  SizedBox(
                    height: _height * 0.02,
                  ),
                  ElevatedButton(
                    onPressed:  () async {
                      await pushScreen<dynamic>(
                        context,
                        screen: LockBarPage(pushId: widget.pushId,),
                        withNavBar: false,
                      );
                    },
                    child: Murecho('パスワードを変更する', 30),
                    style: MainColorReverseButtonStyle(
                        _width * 0.95 , _height * 0.07 ),
                  ),
                  SizedBox(
                    height: _height * 0.02,
                  ),
                  ElevatedButton(
                    onPressed:  () async {
                      await pushScreen<dynamic>(
                        context,
                        screen: LockBarPage(pushId: widget.pushId,),
                        withNavBar: false,
                      );
                    },
                    child: Murecho('お問い合せ', 30),
                    style: MainColorReverseButtonStyle(
                        _width * 0.95 , _height * 0.07 ),
                  ),
                  SizedBox(
                    height: _height * 0.02,
                  ),
                  ElevatedButton(
                    onPressed:  () async {
                      await pushScreen<dynamic>(
                        context,
                        screen:  LockBarPage(pushId:  widget.pushId,),
                        withNavBar: false,
                      );
                    },
                    child: Murecho('利用規約', 30),
                    style: MainColorReverseButtonStyle(
                        _width * 0.95 , _height * 0.07 ),
                  ),
                  Expanded(
                    child: SizedBox(
                    ),
                  ),
                  ElevatedButton(
                    onPressed: (){
                      model.logout();
                      Navigator.pushAndRemoveUntil(
                          context,
                          new MaterialPageRoute(
                              builder: (context) => new LoginAlreadyPage()),
                              (_) => false);
                    },
                    child: Murecho('ログアウト', 30),
                    style: MainColorButtonStyle(
                        _width * 0.95 , _height * 0.07 ),
                  ),
                  SizedBox(
                    height: _height * 0.02,
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: ElevatedButton(
                        child:Align(
                            alignment: Alignment(0, -0.2),
                            child: Murecho('戻る', 20)
                        ),
                        onPressed: ()async{
                          Navigator.of(context).pop();
                        },
                        style: BlackButtonStyle(_width * 0.95 , _height * 0.07)
                    ),
                  ),
                  SizedBox(
                    height: _height * 0.02,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}