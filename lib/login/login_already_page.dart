import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/login/login_already_model.dart';
import 'package:qganizer/start/start_home_page.dart';
import 'package:qganizer/stock/stock_button_page.dart';

class LoginAlreadyPage extends StatefulWidget {

  @override
  State<LoginAlreadyPage> createState() => _LoginAlreadyPageState();
}

class _LoginAlreadyPageState extends State<LoginAlreadyPage> {
  String announce = '' ;
  bool isDisplay = true;
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<LoginAlreadyModel>(
      create: (_) => LoginAlreadyModel(),
      child: Scaffold(
        body: SingleChildScrollView(
          child: Center(
            child:
            Consumer<LoginAlreadyModel>(
              builder: (context, model, child) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    //キューガナイザーのロゴ
                    Container(
                      width: _width * 0.6,
                      height: _height * 0.4,
                      child: Image.asset('images/qganizer_logo_simple.png',
                        fit: BoxFit.contain,
                      ),
                    ),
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
                                'emailまたはID',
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
                                'パスワード',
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
                            obscureText: isDisplay == true ? true :false,
                            cursorColor: Color.fromRGBO(190, 2, 255, 1),

                            controller: model.passwordController,
                            decoration: InputDecoration(
                              suffixIcon: isDisplay != true
                                  ? IconButton(
                                icon: Icon(
                                  Icons.visibility,
                                  color:  Color.fromRGBO(190, 2, 255, 1),
                                ),
                                onPressed: () {
                                  setState(() {
                                  isDisplay = !isDisplay;
                                  });
                                },
                              )
                                  : IconButton(
                                icon: Icon(
                                  Icons.visibility_off,
                                  color:
                                Color.fromRGBO(190, 2, 255, 1)
                                ),
                                onPressed: () {
                                  setState(() {
                                  isDisplay = !isDisplay;
                                  });
                                },
                              ),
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
                              model.password = text;
                              model.setPassword(text);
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
                      height: _height * 0.03,
                    ),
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
                      onPressed: () async {
                        setState(() { announce = ''; });
                        model.startLoading();

                        try {
                          // ログイン処理を呼び出す
                          await model.login();

                          // loginが例外を投げずに完了したら、それは常に「成功」と見なす
                          print("ログイン処理が完了。ホーム画面へ遷移します。");
                          if (!mounted) return;
                          Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(builder: (context) => StartHomePage()),
                                  (_) => false);
                          model.getToken();

                        } on FirebaseAuthException catch (e) {
                          // ★★★ email-not-verified を特別扱いする ★★★
                          if (e.code == 'email-not-verified') {
                            // メール未検証でもログインは許可し、ホーム画面へ遷移させる
                            print("メールは未検証ですが、ログインを許可します。ホーム画面へ遷移します。");
                            if (!mounted) return;
                            Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(builder: (context) => StartHomePage()),
                                    (_) => false);
                            model.getToken();
                          } else {
                            // それ以外の認証エラー（パスワード間違いなど）は、従来通りエラーメッセージを表示
                            print("UIがFirebaseAuthエラーを捕捉: [${e.code}]");
                            setState(() {
                              if (e.code == 'user-not-found' || e.code == 'wrong-password' || e.code == 'invalid-credential') {
                                announce = 'メールアドレス、またはパスワードが\n間違っています。';
                              } else {
                                announce = 'ログインに失敗しました。\n(${e.code})';
                              }
                            });
                          }
                        } catch (e) {
                          // その他のエラー
                          print("UIが予期せぬエラーを捕捉: $e");
                          setState(() {
                            announce = '予期せぬエラーが発生しました。';
                          });
                        } finally {
                          if(mounted) {
                            model.endingLoading();
                          }
                        }
                      },
                      child: Murecho('ログイン', 30),
                      style: MainColorButtonStyle(
                          _width * 0.95, _height * 0.07),
                    ),
                    SizedBox(
                      height: _height * 0.01,
                    ),
                    //新規登録の方用ボタン
                    Container(
                      alignment: Alignment.center,
                      child: TextButton(
                        child:Align(
                          alignment: Alignment(0, -0.2),
                          child: Text(
                            textAlign: TextAlign.center,
                            '新規登録の方はこちら',
                            style: TextStyle(
                              color: Color.fromRGBO(190, 2, 255, 1),
                              fontFamily: 'Murecho',//カスタムフォント
                              fontWeight: FontWeight.w400,
                              fontSize: 20,
                            ),
                          ),
                        ),
                        onPressed: () {

                          Navigator.of(context).pushNamed("/LoginYetPage");
                        },
                        style: ElevatedButton.styleFrom(
                          fixedSize: Size(
                            _width * 0.9,
                            _height * 0.07,
                          ),
                        ),
                      ),
                    ),
                    Container(
                      alignment: Alignment.center,
                      child: TextButton(
                        child:Align(
                          alignment: Alignment(0, -2),
                          child: Text(
                            textAlign: TextAlign.center,
                            'パスワードを忘れた方はこちら',
                            style: TextStyle(
                              color: Color.fromRGBO(190, 2, 255, 1),
                              fontFamily: 'Murecho',//カスタムフォント
                              fontWeight: FontWeight.w400,
                              fontSize: 20,
                            ),
                          ),
                        ),
                        onPressed: () {

                          Navigator.of(context).pushNamed("/LoginSendResetmailPage");
                        },
                        style: ElevatedButton.styleFrom(
                          fixedSize: Size(
                            _width * 0.9,
                            _height * 0.07,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: _height * 0.02,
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