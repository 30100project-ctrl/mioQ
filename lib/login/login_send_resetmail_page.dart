import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/login/login_send_resetmail_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';
// ※必要に応じてカスタムボタンのimportを追加してください

class LoginSendResetmailPage extends StatefulWidget {
  @override
  State<LoginSendResetmailPage> createState() => _LoginSendResetmailPageState();
}

class _LoginSendResetmailPageState extends State<LoginSendResetmailPage> {
  String announce = '';

  @override
  Widget build(BuildContext context) {
    final double _height = MediaQuery.of(context).size.height;
    final double _width = MediaQuery.of(context).size.width;

    return ChangeNotifierProvider<LoginSendResetmailModel>(
      create: (_) => LoginSendResetmailModel(),
      child: Scaffold(
        body: Center(
          child: Consumer<LoginSendResetmailModel>(
            builder: (context, model, child) {
              return SingleChildScrollView( // キーボード表示時の溢れ防止
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    // email入力部分
                    Column(
                      children: [
                        Row(
                          children: [
                            SizedBox(width: _width * 0.025),
                            // ★修正：長いテキストをFlexibleでラップしてはみ出しを防止
                            const Flexible(
                              child: Text(
                                'パスワードを再設定するアカウントのemail',
                                style: TextStyle(
                                  fontFamily: 'Murecho',
                                  fontWeight: FontWeight.w400,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: _height * 0.01),
                        SizedBox(
                          width: _width * 0.95,
                          child: TextFormField(
                            cursorColor: const Color.fromRGBO(190, 2, 255, 1),
                            controller: model.emailController,
                            decoration: InputDecoration(
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: _width * 0.025,
                                vertical: _height * 0.025,
                              ),
                              focusedBorder: const OutlineInputBorder(
                                borderSide: BorderSide(color: Color.fromRGBO(190, 2, 255, 1)),
                              ),
                              border: const OutlineInputBorder(),
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.deny(RegExp(r'\s')),
                            ],
                          ),
                        ),
                      ],
                    ),

                    // エラーメッセージ表示
                    if (announce.isNotEmpty) ...[
                      SizedBox(height: _height * 0.01),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          announce,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Murecho',
                            fontWeight: FontWeight.w400,
                            fontSize: 16,
                            color: Colors.red,
                          ),
                        ),
                      ),
                    ],

                    SizedBox(height: _height * 0.03),

                    // 送信ボタン（★連打防止：isLoading中はnull）
                    ElevatedButton(
                      onPressed: model.isLoading
                          ? null
                          : () async {
                        setState(() => announce = '');
                        final error = await model.sendResetMail();

                        if (error != null) {
                          setState(() => announce = error);
                        } else {
                          // 成功時
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: const Color.fromRGBO(190, 2, 255, 1),
                              content: Text('${model.emailController.text}様宛に\n再設定メールを送信しました。'),
                            ),
                          );
                          Navigator.of(context).pop();
                        }
                      },
                      style: MainColorButtonStyle(_width * 0.95, _height * 0.07),
                      child: model.isLoading
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : Murecho('再設定用のメールを送信', 20),
                    ),

                    SizedBox(height: _height * 0.01),

                    // 戻るボタン
                    ElevatedButton(
                      onPressed: model.isLoading ? null : () => Navigator.of(context).pop(),
                      style: BlackButtonStyle(_width * 0.95, _height * 0.07),
                      child: Align(
                        alignment: const Alignment(0, -0.2),
                        child: Murecho('戻る', 20),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}