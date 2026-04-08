import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/login/login_check_model.dart';
import 'package:qganizer/start/start_home_page.dart';
import 'package:qganizer/stock/stock_button_page.dart';

class LoginSendPage extends StatefulWidget {
  LoginSendPage({
    required this.password,
    required this.name,
    required this.email,
    required this.username,
    required this.selectedTimeZoneId,
  });

  final String password;
  final String name;
  final String email;
  final String username;
  final String selectedTimeZoneId;

  @override
  State<LoginSendPage> createState() => _LoginSendPageState();
}

class _LoginSendPageState extends State<LoginSendPage> {
String announce = '' ;
bool _isProcessing = false;
final LoginCheckModel _model = LoginCheckModel();
  @override
  Widget build(BuildContext context) {

    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
        return Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                //キューガナイザーのロゴ
                Container(
                  width: _width * 0.6,
                  height: _height * 0.3,
                  child: Image.asset('images/qganizer_logo_simple.png',
                    fit: BoxFit.contain,
                  ),
                ),
                SizedBox(
                  height: _height * 0.01,
                ),
                //仮登録完了通知
                 Flexible(
                     child: Container(
                       height: _height * 0.20,
                       width: _width * 0.75,
                       child: Text(
                           textAlign: TextAlign.center,
                           '仮登録完了です。本登録は完了していません。'
                               '${widget.email}様宛に'
                               '確認用のメールを送信致しましたので、'
                               'ご確認ください。メールが届かない場合、迷惑メールをご確認いただき、'
                               'それでも確認できない場合は再送信を行ってください。',
                         style: TextStyle(
                           fontSize: 18,
                         ),
                       ),
                     ),
                 ),
                SizedBox(
                  height: _height * 0.02,
                ),
                //再入力、再送信ボタン
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // 「再送信」ボタンの修正
                    ElevatedButton(
                        child: _isProcessing
                            ? CircularProgressIndicator(color: Colors.white)
                            : Murecho('再送信', 20),
                        onPressed: _isProcessing ? null : () async {
                          setState(() { _isProcessing = true; });
                          try {
                            _model.email = widget.email; // modelにemailを設定
                            await _model.reSendEmail(); //修正したreSendEmailを呼ぶ

                            final snackBar = SnackBar(
                              backgroundColor: Color.fromRGBO(190, 2, 255, 1),
                              content: Text('${widget.email}様宛に\n確認メールを再送信しました。'),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(snackBar);

                          } catch (e) {
                            // エラーハンドリング
                          } finally {
                            setState(() { _isProcessing = false; });
                          }
                        },
                        style: MainColorButtonStyle(_width * 0.45, _height * 0.07)
                    ),
                    SizedBox(width: _width * 0.02),

                    // 「ホーム画面へ」ボタン (ロジックは正しいので変更なし)
                    ElevatedButton(
                      child: _isProcessing
                          ? CircularProgressIndicator(color: Colors.white)
                          : Murecho('ホーム画面', 20),
                      onPressed: _isProcessing ? null : () async {
                        setState(() {
                          _isProcessing = true;
                          announce = '';
                        });

                        // State内の_modelインスタンスを使用
                        _model.name = widget.name;
                        _model.username = widget.username;
                        _model.email = widget.email;
                        _model.password = widget.password;
                        _model.selectedTimeZoneId = widget.selectedTimeZoneId;

                        try {
                          final doc = await FirebaseFirestore.instance.collection('verifiedEmails').doc(widget.email).get();
                          if (doc.exists && doc.data()?['verified'] == true) {
                            print("Firestoreで検証済みを確認。アカウントを作成します。");
                            bool success = await _model.signIn();
                            if (success) {
                              Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => StartHomePage()), (_) => false);
                            } else {
                              setState(() { announce = 'アカウント作成に失敗しました。\nこのメールアドレスは既に使用されている可能性があります。'; });
                            }
                          } else {
                            print("Firestoreで未検証を確認。");
                            setState(() { announce = 'メールの確認が完了していません。\n受信トレイのリンクをクリックしてください。'; });
                          }
                        } catch (e) {
                          print("エラー: $e");
                          setState(() { announce = 'エラーが発生しました。'; });
                        } finally {
                          setState(() {
                            _isProcessing = false;
                          });
                        }
                      },
                      style: MainColorButtonStyle(_width * 0.45, _height * 0.07),
                    ),
                  ],
                ),
                SizedBox(
                  height: _height * 0.02,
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
                ElevatedButton(
                    child:Align(
                        alignment: Alignment(0, -0.2),
                        child: Murecho('戻る', 20)
                    ),
                    onPressed: () {
                      Navigator.of(context).pop(true);
                    },
                    style: BlackButtonStyle(_width * 0.92 , _height * 0.07)
                ),
                SizedBox(
                  height: _height * 0.02,
                ),
              ],
            ),
          ),
        );
  }
}