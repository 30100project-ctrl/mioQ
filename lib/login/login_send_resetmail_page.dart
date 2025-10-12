import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/lock_bat_page.dart';
import 'package:qganizer/login/login_already_model.dart';
import 'package:qganizer/login/login_send_resetmail_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';

class LoginSendResetmailPage extends StatefulWidget {

  @override
  State<LoginSendResetmailPage> createState() => _LoginSendResetmailPageState();
}

class _LoginSendResetmailPageState extends State<LoginSendResetmailPage> {
  String announce = '' ;
  bool isDisplay = true;
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<LoginSendResetmailModel>(
      create: (_) => LoginSendResetmailModel(),
      child: Scaffold(
        body: Center(
          child:
          Consumer<LoginSendResetmailModel>(
              builder: (context, model, child) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    //gmailとID
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Row(
                          children: [
                            SizedBox(
                              width: _width * 0.025,
                            ),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                textAlign: TextAlign.right,
                                'パスワードを再設定するアカウントのemail',
                                style: TextStyle(
                                  fontFamily: 'Murecho',//カスタムフォント
                                  fontWeight: FontWeight.w400,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: _height * 0.01,
                        ),
                        SizedBox(
                          width: _width * 0.95,
                          child: TextFormField(
                            cursorColor: Color.fromRGBO(190, 2, 255, 1),
                            controller: model.emailController,
                            decoration: InputDecoration(
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: _width * 0.025,
                                vertical: _height * 0.025,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: Color.fromRGBO(190, 2, 255, 1),
                                ),
                              ),
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (text){
                              model.email = text;
                              model.setEmail(text);
                            },
                            inputFormatters: [
                              FilteringTextInputFormatter.deny(
                                RegExp(r'\s'),
                                //英数字、@、_、.、-のみ入力可にする
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: _height * 0.01,
                    ),
                    //パスワード
                    Visibility(
                      visible: announce != '',
                      child: Column(
                        children: [
                          Text(
                            textAlign: TextAlign.center,
                            announce,
                            style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 18,
                                color: Colors.red
                            ),
                          ),
                          SizedBox(
                            height: _height * 0.03,
                          ),
                        ],
                      ),
                    ),
                    //ログインボタン
                    ElevatedButton(
                      onPressed:model.email == null ? null :() async {
                        model.startLoading();
                        try{
                          await model.sendResetMail();
                        }catch(e){announce = 'メールアドレス、\nまたはパスワードが間違っています';
                        }finally{
                          model.endingLoading();
                          final snackBar = SnackBar(
                            backgroundColor: Color.fromRGBO(190, 2, 255, 1),
                            content: Text('${model.email}様宛に\n確認メールを再送信しました。'),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(snackBar);
                        }
                      },
                      child: Murecho('再設定用のメールを送信', 20),
                      style: MainColorButtonStyle(
                          _width * 0.95, _height * 0.07),
                    ),
                    SizedBox(
                      height: _height * 0.01,
                    ),
                    ElevatedButton(
                        child:Align(
                            alignment: Alignment(0, -0.2),
                            child: Murecho('戻る', 20)
                        ),
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        style: BlackButtonStyle(_width * 0.92 , _height * 0.07)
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