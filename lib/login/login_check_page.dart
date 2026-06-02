import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/login/login_check_model.dart';
import 'package:qganizer/login/login_send_page.dart';
import 'package:qganizer/stock/stock_button_page.dart';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/login/login_check_model.dart';
import 'package:qganizer/login/login_send_page.dart';
import 'package:qganizer/stock/stock_button_page.dart';

class LoginCheckPage extends StatelessWidget {
  const LoginCheckPage({
    required this.password, required this.name,
    required this.email, required this.username,
    required this.selectedTimeZoneId,
  });

  final String password, name, email, username, selectedTimeZoneId;

  // リトライを促すダイアログ
  void _showErrorDialog(BuildContext context, String message, VoidCallback onRetry) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('送信エラー', style: TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.bold)),
        content: Text(message, style: const TextStyle(fontFamily: 'Murecho')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('キャンセル')),
          TextButton(onPressed: () { Navigator.pop(context); onRetry(); }, child: const Text('再試行する')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double _height = MediaQuery.of(context).size.height;
    final double _width = MediaQuery.of(context).size.width;

    return ChangeNotifierProvider<LoginCheckModel>(
      create: (_) => LoginCheckModel()
        ..name = name..email = email..username = username
        ..password = password..selectedTimeZoneId = selectedTimeZoneId,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          elevation: 0,
          backgroundColor: Colors.transparent,
          title: SizedBox(width: _width * 0.15, height: _height * 0.1, child: Image.asset('images/qganizer_logo_simple.png', fit: BoxFit.contain)),
          centerTitle: true,
        ),
        body: Consumer<LoginCheckModel>(builder: (context, model, child) {
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  const Text('登録内容を確認してください。\n仮登録完了ボタンを押すと、\n確認用のメールが送信されます。',
                      textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w300, fontSize: 15)),
                  SizedBox(height: _height * 0.05),

                  _buildDataRow('ユーザーネーム', name),
                  _buildDataRow('メールアドレス', email),
                  _buildDataRow('ID', username),
                  _buildDataRow('パスワード', password),
                  _buildDataRow('タイムゾーン', selectedTimeZoneId),

                  if (model.isLoading) ...[
                    const SizedBox(height: 20),
                    Text(model.loadingMessage, style: const TextStyle(fontFamily: 'Murecho', color: Colors.blueAccent)),
                  ],

                  SizedBox(height: _height * 0.05),

                  // ★修正ポイント：ボタンを横に並べるRow
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // 1. 戻るボタンをExpandedで包む
                      Expanded(
                        child: ElevatedButton(
                          onPressed: model.isLoading ? null : () => Navigator.pop(context),
                          // 幅を固定値ではなく double.infinity にして Expanded に任せる
                          style: BlackButtonStyle(double.infinity, _height * 0.07),
                          child: Murecho('戻る', 20),
                        ),
                      ),
                      const SizedBox(width: 10), // ボタン同士の隙間
                      // 2. 仮登録ボタンをExpandedで包む
                      Expanded(
                        child: ElevatedButton(
                          onPressed: model.isLoading ? null : () async {
                            final error = await model.requestVerification();
                            if (error != null) {
                              _showErrorDialog(context, error, () async {
                                final errorRetry = await model.requestVerification();
                                if (errorRetry == null) _onSuccess(context);
                              });
                            } else {
                              _onSuccess(context);
                            }
                          },
                          // 幅を固定値ではなく double.infinity にして Expanded に任せる
                          style: MainColorButtonStyle(double.infinity, _height * 0.07),
                          child: model.isLoading
                              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : Murecho('仮登録する', 20),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: _height * 0.05),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  void _onSuccess(BuildContext context) {
    // 現在のBuildContextから、既存のLoginCheckModelインスタンスを取得
    final model = Provider.of<LoginCheckModel>(context, listen: false);

    pushScreen<dynamic>(
      context,
      screen: ChangeNotifierProvider<LoginCheckModel>.value(
        value: model, // ★ ここで既存のModelを次のページに渡す
        child: LoginSendPage(
          password: password,
          name: name,
          email: email,
          username: username,
          selectedTimeZoneId: selectedTimeZoneId,
        ),
      ),
      withNavBar: false,
    );
  }

  Widget _buildDataRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontFamily: 'Murecho', fontSize: 14, color: Colors.grey)),
          const SizedBox(height: 4),
          Row(
            children: [
              const SizedBox(width: 10),
              Expanded(
                child: Text(value, style: const TextStyle(fontFamily: 'Murecho', fontSize: 18, fontWeight: FontWeight.w400)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}