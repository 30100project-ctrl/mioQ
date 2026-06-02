import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:qganizer/login/login_check_model.dart';
import 'package:qganizer/start/start_home_page.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'dart:async';
import 'package:provider/provider.dart';

class LoginSendPage extends StatefulWidget {
  const LoginSendPage({
    super.key,
    required this.password, required this.name,
    required this.email, required this.username,
    required this.selectedTimeZoneId,
  });

  final String password, name, email, username, selectedTimeZoneId;

  @override
  State<LoginSendPage> createState() => _LoginSendPageState();
}

class _LoginSendPageState extends State<LoginSendPage> with WidgetsBindingObserver {
  String announce = '';
  int _resendTimer = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkVerificationAutomatically();
    }
  }

  Future<void> _checkVerificationAutomatically() async {
    final model = context.read<LoginCheckModel>();
    if (model.isLoading) return;

    final doc = await FirebaseFirestore.instance
        .collection('verifiedEmails').doc(widget.email).get();

    if (doc.exists && doc.data()?['verified'] == true) {
      _handleSignIn();
    }
  }

  // ★ タイマーをFunctionsの制限（60秒）に合わせる
  void _startTimer() {
    _timer?.cancel(); // 既存のタイマーがあればキャンセル
    setState(() => _resendTimer = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_resendTimer == 0) {
        t.cancel();
      } else {
        setState(() => _resendTimer--);
      }
    });
  }

  Future<void> _handleSignIn() async {
    final model = context.read<LoginCheckModel>();
    model.email = widget.email;
    model.password = widget.password;
    model.name = widget.name;
    model.username = widget.username;
    model.selectedTimeZoneId = widget.selectedTimeZoneId;

    try {
      final doc = await FirebaseFirestore.instance
          .collection('verifiedEmails').doc(widget.email).get()
          .timeout(const Duration(seconds: 10));

      if (doc.exists && doc.data()?['verified'] == true) {
        bool success = await model.signIn();
        if (success && mounted) {
          Navigator.pushAndRemoveUntil(
              context, MaterialPageRoute(builder: (context) => StartHomePage()), (_) => false);
        }
      } else {
        setState(() => announce = 'メールの承認がまだ確認できません。\n受信トレイをご確認ください。');
      }
    } catch (e) {
      setState(() => announce = '通信エラーが発生しました。\n電波の良い場所で再度お試しください。');
    }
  }

  @override
  Widget build(BuildContext context) {
    final double _height = MediaQuery.of(context).size.height;
    final model = context.watch<LoginCheckModel>();

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              SizedBox(
                width: 200, height: 150,
                child: Image.asset('images/qganizer_logo_simple.png', fit: BoxFit.contain),
              ),
              const Text('仮登録完了', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, fontFamily: 'Murecho')),
              const SizedBox(height: 20),
              Text(
                '${widget.email} 様宛に\n確認メールを送信しました。\nメール内のリンクをクリックして\n認証を完了してください。',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, fontFamily: 'Murecho'),
              ),
              const SizedBox(height: 30),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: MainColorButtonStyle(double.infinity, _height * 0.07),
                      onPressed: (model.isLoading || _resendTimer > 0) ? null : () async {
                        final error = await model.requestVerification();

                        // ★ 判定ロジックの改善
                        if (error == null) {
                          // 完全な成功
                          _startTimer();
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('メールを再送信しました。')));
                          setState(() => announce = '');
                        } else if (error.contains('お待ちください')) {
                          // サーバー側制限（救済ロジック）に触れた場合
                          _startTimer(); // タイマーを開始して連打を防ぐ
                          setState(() => announce = error);
                        } else {
                          // それ以外（インデックスエラーや通信エラー）
                          setState(() => announce = error);
                        }
                      },
                      child: Text(_resendTimer > 0 ? '再送まで($_resendTimer)' : '再送信',
                          style: const TextStyle(fontFamily: 'Murecho', fontSize: 18)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: MainColorButtonStyle(double.infinity, _height * 0.07),
                      onPressed: model.isLoading ? null : _handleSignIn,
                      child: model.isLoading
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white))
                          : Murecho('認証完了', 18),
                    ),
                  ),
                ],
              ),

              if (announce.isNotEmpty) ...[
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(announce, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red, fontFamily: 'Murecho', fontSize: 14)),
                ),
              ],

              const SizedBox(height: 40),
              ElevatedButton(
                style: BlackButtonStyle(double.infinity, _height * 0.07),
                onPressed: model.isLoading ? null : () => Navigator.pop(context),
                child: Murecho('修正する（戻る）', 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}