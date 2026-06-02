import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_timezone/flutter_native_timezone.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/login/login_check_page.dart';
import 'package:qganizer/login/login_yet_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_text_page.dart';
import 'package:timezone/timezone.dart' as tz;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_native_timezone/flutter_native_timezone.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:qganizer/login/login_yet_model.dart';
import 'package:qganizer/login/login_check_page.dart';

class LoginYetPage extends StatefulWidget {
  @override
  State<LoginYetPage> createState() => _LoginYetPageState();
}

class _LoginYetPageState extends State<LoginYetPage> {
  final formKey = GlobalKey<FormState>();
  late final List<String> _timezoneIds;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _timezoneIds = tz.timeZoneDatabase.locations.keys.toList();
  }

  // 再試行ダイアログ
  void _showRetryDialog(BuildContext context, String message, VoidCallback onRetry) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Murecho('通信エラー', 18),
        content: Text(message, style: const TextStyle(fontFamily: 'Murecho')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('キャンセル')),
          TextButton(onPressed: () { Navigator.pop(context); onRetry(); }, child: const Text('再試行')),
        ],
      ),
    );
  }

  void _initializeOnce(LoginYetModel model) {
    if (_isInitialized) return;
    _isInitialized = true;
    Future(() async {
      await model.fetchToken();
      String deviceTimezone;
      try {
        deviceTimezone = await FlutterNativeTimezone.getLocalTimezone();
        if (!_timezoneIds.contains(deviceTimezone)) deviceTimezone = 'Asia/Tokyo';
      } catch (e) {
        deviceTimezone = 'Asia/Tokyo';
      }
      model.setTimezone(deviceTimezone);
    });
  }

  void _showTimezonePicker(BuildContext context, LoginYetModel model) {
    final initialIndex = _timezoneIds.indexOf(model.selectedTimezoneId ?? 'Asia/Tokyo');
    showCupertinoModalPopup<void>(
      context: context,
      builder: (context) => Container(
        height: 250, color: CupertinoColors.systemBackground.resolveFrom(context),
        child: SafeArea(top: false, child: CupertinoPicker(
          magnification: 1.22, itemExtent: 32.0,
          scrollController: FixedExtentScrollController(initialItem: initialIndex),
          onSelectedItemChanged: (index) => model.setTimezone(_timezoneIds[index]),
          children: _timezoneIds.map((id) => Center(child: Text(id, style: const TextStyle(fontSize: 16)))).toList(),
        )),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final _height = MediaQuery.of(context).size.height;
    final _width = MediaQuery.of(context).size.width;

    return ChangeNotifierProvider<LoginYetModel>(
      create: (_) => LoginYetModel(),
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false, elevation: 0, backgroundColor: Colors.transparent,
          title: SizedBox(width: _width * 0.15, height: _height * 0.1, child: Image.asset('images/qganizer_logo_simple.png', fit: BoxFit.contain)),
          centerTitle: true,
        ),
        body: Consumer<LoginYetModel>(builder: (context, model, child) {
          _initializeOnce(model);
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Form(
              key: formKey,
              child: Column(
                children: [
                  _buildInputLabel('名前', _width),
                  StockTextField(height: _height * 0.1, cursorColor: 1, controller: model.usernameController, hintText: '20文字以内で入力', maxlength: 20, errorMassege: '名前を入力してください'),

                  _buildInputLabel('メールアドレス', _width),
                  StockTextField(height: _height * 0.1, cursorColor: 1, controller: model.emailController, hintText: '有効なメールアドレスを入力', maxlength: null, errorMassege: 'メールアドレスを入力してください'),

                  // --- ユーザーネーム入力・確認セクション 全文 ---

                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Row(
                        children: [
                          SizedBox(width: _width * 0.025),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text('ユーザーネーム',
                                style: TextStyle(
                                    fontFamily: 'Murecho',
                                    fontWeight: FontWeight.w400,
                                    fontSize: 18)),
                          ),
                        ],
                      ),
                      SizedBox(height: _height * 0.01),
                      SizedBox(
                        width: _width * 0.95,
                        child: TextFormField(
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return '';
                            } else if (value.length < 6) {
                              return '6文字以上で入力してください';
                            }
                            // モデル内の最新のチェック状態を確認
                            if (model.lastCheckedName != value) {
                              return '使用可能なユーザーネームか確認してください';
                            } else if (model.isUsernameAvailable == false) {
                              return '使用されていないユーザーネームを入力してください';
                            }
                            return null;
                          },
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]'))
                          ],
                          cursorColor: const Color.fromRGBO(190, 2, 255, 1),
                          maxLength: 15,
                          controller: model.idController,
                          onChanged: (text) {
                            // 入力が変わったことをモデルに通知し、ボタンを有効化
                            model.onUsernameChanged(text);
                          },
                          decoration: InputDecoration(
                            focusedBorder: const OutlineInputBorder(
                                borderSide: BorderSide(color: Color.fromRGBO(190, 2, 255, 1))),
                            hintText: '6文字以上１５文字以内　半角英数字のみ',
                            hintStyle: const TextStyle(color: Colors.black38),
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ),
                      Visibility(
                        visible: model.lastCheckedName == model.idController.text && model.checkUid == true,
                        child: Column(
                          children: [
                            const Align(
                              alignment: Alignment.center,
                              child: Text('このユーザーネームは既に使用されています',
                                  style: TextStyle(fontFamily: 'Murecho', fontSize: 13, color: Colors.red)),
                            ),
                            SizedBox(height: _height * 0.02)
                          ],
                        ),
                      ),

// 成功表示：使用可能（checkUidがfalse かつ チェック済み）
                      Visibility(
                        visible: model.lastCheckedName == model.idController.text && model.checkUid == false && model.lastCheckedName != '',
                        child: Column(
                          children: [
                            const Align(
                              alignment: Alignment.center,
                              child: Text('使用可能なユーザーネームです',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontFamily: 'Murecho', fontSize: 13, color: Colors.green)),
                            ),
                            SizedBox(height: _height * 0.02)
                          ],
                        ),
                      ),

                      ElevatedButton(
                        // 「今の入力が前回のチェック結果と違う」時だけボタンを押せるようにする
                        // これにより、結果が出た直後の「無意味な連打」は防がれ、1文字でも変えれば即座に復活します
                        onPressed: (model.isLoading || model.idController.text == model.lastCheckedName)
                            ? null
                            : () async {
                          final error = await model.checkUsernameDuplicate();
                          if (error != null) {
                            _showRetryDialog(context, error, () => model.checkUsernameDuplicate());
                          }
                        },
                        style: MainColorButtonStyle(_width * 0.75, _height * 0.07),
                        child: model.isLoading
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : Murecho('使用可能か確認', 30),
                      )
                    ],
                  ),

                  _buildInputLabel('パスワード', _width),
                  StockPasswordField(cursorColor: 1, controller: model.passwordController, hintText: '8文字以上', maxlength: 20, regExp: r'[a-zA-Z0-9]', height: _height * 0.1, isDisplay: true),

                  _buildInputLabel('再度パスワードを入力', _width),
                  StockPasswordField(cursorColor: 1, controller: model.rePasswordController, hintText: '8文字以上', maxlength: 20, regExp: r'[a-zA-Z0-9]', height: _height * 0.1, isDisplay: true),

                  _buildInputLabel('タイムゾーン', _width),
                  GestureDetector(
                    onTap: () => _showTimezonePicker(context, model),
                    child: Container(
                      width: _width * 0.95, height: _height * 0.07,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(4)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(child: Text(model.selectedTimezoneId ?? '読み込み中...', style: const TextStyle(fontSize: 16), overflow: TextOverflow.ellipsis)),
                          const Icon(Icons.arrow_drop_down, color: Colors.grey),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 下部ボタンRow（Expanded補強版）
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: BlackButtonStyle(double.infinity, _height * 0.07),
                          child: Murecho('戻る', 20),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: (model.isLoading || model.selectedTimezoneId == null) ? null : () async {
                            if (formKey.currentState?.validate() != true) return;
                            if (!model.isPasswordMatched()) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('パスワードが一致しません')));
                              return;
                            }
                            await model.signup(); // 内部データを確定
                            pushScreen<dynamic>(context, screen: LoginCheckPage(
                              password: model.passwordController.text,
                              email: model.emailController.text,
                              username: model.idController.text,
                              name: model.usernameController.text,
                              selectedTimeZoneId: model.selectedTimezoneId!,
                            ), withNavBar: false);
                          },
                          style: MainColorButtonStyle(double.infinity, _height * 0.07),
                          child: Murecho('確認する', 20),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  // ラベル用の共通メソッド（はみ出し防止）
  Widget _buildInputLabel(String label, double width) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(width: width * 0.025),
          Flexible(child: Text(label, style: const TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 18))),
        ],
      ),
    );
  }
}