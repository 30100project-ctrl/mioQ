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
  String announce = '';
  bool isDisplay = true;

  // ★ ダイアログのコンテキストを直接保持する変数
  BuildContext? _currentDialogContext;

  // 読み込み中ダイアログを表示
  void _showLoadingDialog() {
    // 既に表示されている場合は重ねない
    if (_currentDialogContext != null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (BuildContext dialogContext) {
        // 表示したダイアログのコンテキストを保存
        _currentDialogContext = dialogContext;
        return const Center(
          child: CircularProgressIndicator(
            color: Color.fromRGBO(190, 2, 255, 1),
          ),
        );
      },
    ).then((_) {
      // ダイアログが何らかの理由（システム等）で閉じられたら変数をクリア
      _currentDialogContext = null;
    });
  }

  // 読み込み中ダイアログを閉じる
  void _hideLoadingDialog() {
    // 保存したコンテキストが存在し、かつ画面がまだ有効な場合のみ閉じる
    if (_currentDialogContext != null) {
      try {
        // 親の context ではなく、保存した dialogContext を使って pop する
        Navigator.of(_currentDialogContext!).pop();
      } catch (e) {
        print("Dialog hide error: $e");
      } finally {
        _currentDialogContext = null;
      }
    }
  }

  @override
  void dispose() {
    // 画面が破棄されるときは確実に閉じる（デバッグ時の不具合対策）
    _hideLoadingDialog();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<LoginAlreadyModel>(
      create: (_) => LoginAlreadyModel(),
      child: Scaffold(
        body: SingleChildScrollView(
          child: Center(
            child: Consumer<LoginAlreadyModel>(builder: (context, model, child) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Container(
                    width: _width * 0.6,
                    height: _height * 0.4,
                    child: Image.asset('images/qganizer_logo_simple.png', fit: BoxFit.contain),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Row(
                        children: [
                          SizedBox(width: _width * 0.025),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text('emailまたはID', style: TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 18)),
                          ),
                        ],
                      ),
                      SizedBox(height: _height * 0.01),
                      SizedBox(
                        width: _width * 0.95,
                        child: TextFormField(
                          cursorColor: Color.fromRGBO(190, 2, 255, 1),
                          controller: model.emailController,
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(horizontal: _width * 0.025, vertical: _height * 0.025),
                            focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Color.fromRGBO(190, 2, 255, 1))),
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (text) {
                            model.setEmail(text);
                          },
                          inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: _height * 0.01),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Row(
                        children: [
                          SizedBox(width: _width * 0.025),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text('パスワード', style: TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 18)),
                          ),
                        ],
                      ),
                      SizedBox(height: _height * 0.01),
                      SizedBox(
                        width: _width * 0.95,
                        child: TextFormField(
                          obscureText: isDisplay,
                          cursorColor: Color.fromRGBO(190, 2, 255, 1),
                          controller: model.passwordController,
                          decoration: InputDecoration(
                            suffixIcon: IconButton(
                              icon: Icon(isDisplay ? Icons.visibility_off : Icons.visibility, color: Color.fromRGBO(190, 2, 255, 1)),
                              onPressed: () => setState(() => isDisplay = !isDisplay),
                            ),
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(horizontal: _width * 0.025, vertical: _height * 0.025),
                            focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Color.fromRGBO(190, 2, 255, 1))),
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (text) {
                            model.setPassword(text);
                          },
                          inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: _height * 0.03),
                  Visibility(
                    visible: announce.isNotEmpty,
                    child: Column(
                      children: [
                        Text(announce, textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 18, color: Colors.red)),
                        SizedBox(height: _height * 0.03),
                      ],
                    ),
                  ),

                  ElevatedButton(
                    onPressed: () async {
                      if (!mounted) return;
                      setState(() { announce = ''; });

                      _showLoadingDialog();

                      try {
                        bool isSuccess = await model.login();

                        if (!isSuccess) {
                          throw Exception('auth-error');
                        }

                        // 成功時：まずダイアログを確実に消す
                        _hideLoadingDialog();

                        if (mounted) {
                          // トークン取得を並列実行
                          model.getToken();

                          // 画面遷移
                          await Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (context) => StartHomePage()),
                                (_) => false,
                          );
                        }

                      } on FirebaseAuthException catch (e) {
                        _hideLoadingDialog();
                        if (mounted) {
                          setState(() {
                            // セキュリティ：未承認も登録なしも同一メッセージにする
                            if (e.code == 'user-not-found' ||
                                e.code == 'wrong-password' ||
                                e.code == 'invalid-credential' ||
                                e.code == 'email-not-verified') {
                              announce = 'メールアドレス、ID、またはパスワードが\n間違っています。';
                            } else {
                              announce = 'ログインに失敗しました。\n(${e.code})';
                            }
                          });
                        }
                      } catch (e) {
                        _hideLoadingDialog();
                        if (mounted) {
                          setState(() {
                            announce = 'メールアドレス、ID、またはパスワードが\n間違っています。';
                          });
                        }
                      }
                    },
                    child: Murecho('ログイン', 30),
                    style: MainColorButtonStyle(_width * 0.95, _height * 0.07),
                  ),

                  Container(
                    alignment: Alignment.center,
                    child: TextButton(
                      child: Text('新規登録の方はこちら', style: TextStyle(color: Color.fromRGBO(190, 2, 255, 1), fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 20)),
                      onPressed: () => Navigator.of(context).pushNamed("/LoginYetPage"),
                      style: ElevatedButton.styleFrom(fixedSize: Size(_width * 0.9, _height * 0.07)),
                    ),
                  ),
                  Container(
                    alignment: Alignment.center,
                    child: TextButton(
                      child: Text('パスワードを忘れた方はこちら', style: TextStyle(color: Color.fromRGBO(190, 2, 255, 1), fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 20)),
                      onPressed: () => Navigator.of(context).pushNamed("/LoginSendResetmailPage"),
                      style: ElevatedButton.styleFrom(fixedSize: Size(_width * 0.9, _height * 0.07)),
                    ),
                  ),
                  SizedBox(height: _height * 0.02),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}