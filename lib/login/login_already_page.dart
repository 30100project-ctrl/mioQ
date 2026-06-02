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
  bool _isProcessing = false; // ★物理ガードフラグ

  BuildContext? _currentDialogContext;

  void _showLoadingDialog() {
    if (_currentDialogContext != null) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (BuildContext dialogContext) {
        _currentDialogContext = dialogContext;
        return const Center(
          child: CircularProgressIndicator(
            color: Color.fromRGBO(190, 2, 255, 1),
          ),
        );
      },
    ).then((_) {
      _currentDialogContext = null;
    });
  }

  void _hideLoadingDialog() {
    if (_currentDialogContext != null && mounted) {
      try {
        Navigator.of(_currentDialogContext!).pop();
      } catch (e) {
        debugPrint("Dialog hide error: $e");
      } finally {
        _currentDialogContext = null;
      }
    }
  }

  @override
  void dispose() {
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
        // ★ キーボードによる画面侵食対策
        resizeToAvoidBottomInset: true,
        body: SingleChildScrollView(
          child: ConstrainedBox(
            // 画面の高さが足りない場合でもスクロール可能にする
            constraints: BoxConstraints(minHeight: _height),
            child: Center(
              child: Consumer<LoginAlreadyModel>(builder: (context, model, child) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Container(
                      width: _width * 0.6,
                      height: _height * 0.35, // 少しだけ縮小してキーボードの隙間を確保
                      child: Image.asset('images/qganizer_logo_simple.png', fit: BoxFit.contain),
                    ),
                    _buildInputField('emailまたはID', model.emailController, (text) => model.setEmail(text), _width, _height, false),
                    SizedBox(height: _height * 0.01),
                    _buildInputField('パスワード', model.passwordController, (text) => model.setPassword(text), _width, _height, true),

                    SizedBox(height: _height * 0.03),
                    Visibility(
                      visible: announce.isNotEmpty,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text(announce, textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 18, color: Colors.red)),
                      ),
                    ),
                    if (announce.isNotEmpty) SizedBox(height: _height * 0.03),

                    ElevatedButton(
                      // ★連打防止：_isProcessing が true なら null を渡してボタン無効化
                      onPressed: _isProcessing ? null : () async {
                        if (!mounted) return;
                        setState(() { announce = ''; _isProcessing = true; });

                        _showLoadingDialog();

                        try {
                          // ★ タイムアウト（15秒）を設定
                          bool isSuccess = await model.login().timeout(const Duration(seconds: 15));

                          if (!isSuccess) throw Exception('auth-error');

                          _hideLoadingDialog();

                          if (mounted) {
                            // FCM取得（裏側で実行、awaitしない）
                            model.getToken();

                            await Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(builder: (context) => StartHomePage()),
                                  (_) => false,
                            );
                          }
                        } catch (e) {
                          _hideLoadingDialog();
                          if (mounted) {
                            setState(() {
                              _isProcessing = false; // 失敗時は入力を受け付けるように戻す
                              if (e is FirebaseAuthException) {
                                if (e.code == 'user-not-found' || e.code == 'wrong-password' ||
                                    e.code == 'invalid-credential' || e.code == 'email-not-verified') {
                                  announce = 'メールアドレス、ID、またはパスワードが\n間違っています。';
                                } else {
                                  announce = 'ログインに失敗しました。\n(${e.code})';
                                }
                              } else {
                                announce = '通信エラーが発生しました。\n電波の良い場所で再度お試しください。';
                              }
                            });
                          }
                        }
                      },
                      child: Murecho('ログイン', 30),
                      style: MainColorButtonStyle(_width * 0.95, _height * 0.07),
                    ),

                    _buildTextButton('新規登録の方はこちら', () => Navigator.of(context).pushNamed("/LoginYetPage"), _width, _height),
                    _buildTextButton('パスワードを忘れた方はこちら', () => Navigator.of(context).pushNamed("/LoginSendResetmailPage"), _width, _height),
                    SizedBox(height: _height * 0.05), // キーボード時のマージン
                  ],
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  // UIパーツの共通化（デザイン維持）
  Widget _buildInputField(String label, TextEditingController controller, Function(String) onChanged, double w, double h, bool isPw) {
    return Column(
      children: [
        Row(children: [SizedBox(width: w * 0.025), Text(label, style: TextStyle(fontFamily: 'Murecho', fontSize: 18))]),
        SizedBox(height: h * 0.01),
        SizedBox(
          width: w * 0.95,
          child: TextFormField(
            obscureText: isPw ? isDisplay : false,
            controller: controller,
            cursorColor: Color.fromRGBO(190, 2, 255, 1),
            decoration: InputDecoration(
              suffixIcon: isPw ? IconButton(
                icon: Icon(isDisplay ? Icons.visibility_off : Icons.visibility, color: Color.fromRGBO(190, 2, 255, 1)),
                onPressed: () => setState(() => isDisplay = !isDisplay),
              ) : null,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(horizontal: w * 0.025, vertical: h * 0.025),
              focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Color.fromRGBO(190, 2, 255, 1))),
              border: OutlineInputBorder(),
            ),
            onChanged: onChanged,
            inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
          ),
        ),
      ],
    );
  }

  Widget _buildTextButton(String text, VoidCallback onPressed, double w, double h) {
    return Container(
      alignment: Alignment.center,
      child: TextButton(
        child: Text(text, style: TextStyle(color: Color.fromRGBO(190, 2, 255, 1), fontFamily: 'Murecho', fontSize: 20)),
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(fixedSize: Size(w * 0.9, h * 0.07)),
      ),
    );
  }
}