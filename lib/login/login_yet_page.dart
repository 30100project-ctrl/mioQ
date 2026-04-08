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

class LoginYetPage extends StatefulWidget {
  @override
  State<LoginYetPage> createState() => _LoginYetPageState();
}

class _LoginYetPageState extends State<LoginYetPage> {
  final formKey = GlobalKey<FormState>();
  var announce = '';
  var checkname = '';
  var checkbool = false;
  var checkUid;
  String? uid;

  late final List<String> _timezoneIds;
  bool _isTimezoneInitialized = false;

  @override
  void initState() {
    super.initState();
    // initStateでは同期処理だけを実行
    _timezoneIds = tz.timeZoneDatabase.locations.keys.toList();
  }

  // Consumerの内側から呼び出される初期化メソッド
  void _initializeTimezoneOnce(LoginYetModel model) {
    // 既に初期化済みなら何もしない
    if (_isTimezoneInitialized) return;

    // 非同期処理を実行
    Future(() async {
      String deviceTimezone;
      try {
        deviceTimezone = await FlutterNativeTimezone.getLocalTimezone();
        if (!_timezoneIds.contains(deviceTimezone)) {
          deviceTimezone = 'Asia/Tokyo';
        }
      } catch (e) {
        print('Could not get timezone: $e');
        deviceTimezone = 'Asia/Tokyo';
      }

      // 初期化が完了したことをマーク
      _isTimezoneInitialized = true;

      // モデルに初期値を設定（これによりUIが自動で更新される）
      model.setTimezone(deviceTimezone);
    });
  }

  // ホイールピッカーを表示するダイアログ
  void _showTimezonePicker(BuildContext context, LoginYetModel model) {
    final initialIndex = _timezoneIds.indexOf(model.selectedTimezoneId ?? 'Asia/Tokyo');
    final scrollController = FixedExtentScrollController(initialItem: initialIndex);

    showCupertinoModalPopup<void>(
      context: context,
      builder: (BuildContext context) => Container(
        height: 250,
        padding: const EdgeInsets.only(top: 6.0),
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: SafeArea(
          top: false,
          child: CupertinoPicker(
            magnification: 1.22,
            itemExtent: 32.0,
            scrollController: scrollController,
            onSelectedItemChanged: (int selectedIndex) {
              model.setTimezone(_timezoneIds[selectedIndex]);
            },
            children: List<Widget>.generate(_timezoneIds.length, (int index) {
              return Center(child: Text(_timezoneIds[index], style: TextStyle(fontSize: 16)));
            }),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    return ChangeNotifierProvider<LoginYetModel>(
      create: (_) => LoginYetModel(),
      child: Scaffold(
        appBar: AppBar(
            automaticallyImplyLeading: false,
            elevation: 0,
            backgroundColor: Colors.transparent,
            title: Container(
              width: _width * 0.15,
              height: _height * 0.1,
              child: Image.asset('images/qganizer_logo_simple.png', fit: BoxFit.contain),
            ),
            centerTitle: true),
        body: Center(
          child: Consumer<LoginYetModel>(
            builder: (context, model, child) {

              // ★★★★★★★★★★ これが解決策です ★★★★★★★★★★
              // Consumerの内側（Providerの内側）で、一度だけ初期化処理を呼び出す
              _initializeTimezoneOnce(model);

              return SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      //名前
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Row(
                            children: [
                              SizedBox(width: _width * 0.025),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text('名前',
                                    style: TextStyle(
                                        fontFamily: 'Murecho',
                                        fontWeight: FontWeight.w400,
                                        fontSize: 18)),
                              ),
                            ],
                          ),
                          SizedBox(height: _height * 0.01),
                          StockTextField(
                              height: _height * 0.1,
                              cursorColor: 1,
                              controller: model.usernameController,
                              hintText: '20文字以内で入力',
                              maxlength: 20,
                              errorMassege: 'ユーザーネームを入力してください')
                        ],
                      ),
                      //メールアドレス
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Row(
                            children: [
                              SizedBox(width: _width * 0.025),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text('メールアドレス',
                                    style: TextStyle(
                                        fontFamily: 'Murecho',
                                        fontWeight: FontWeight.w400,
                                        fontSize: 18)),
                              ),
                            ],
                          ),
                          SizedBox(height: _height * 0.01),
                          StockTextField(
                              height: _height * 0.1,
                              cursorColor: 1,
                              controller: model.emailController,
                              hintText: '有効なメールアドレスを入力',
                              maxlength: null,
                              errorMassege: 'メールアドレスを入力してください'),
                        ],
                      ),
                      //ユーザーネーム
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
                                } else if (checkUid == null) {
                                  return '使用可能なユーザーネームか確認してください';
                                } else if (checkUid == true) {
                                  return '使用されていないユーザーネームを入力してください';
                                }
                                return null;
                              },
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]'))
                              ],
                              cursorColor: Color.fromRGBO(190, 2, 255, 1),
                              maxLength: 15,
                              controller: model.idController,
                              onChanged: (text) {
                                setState(() {
                                  model.setUsername(text);
                                });
                              },
                              decoration: InputDecoration(
                                focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(color: Color.fromRGBO(190, 2, 255, 1))),
                                hintText: '6文字以上１５文字以内　半角英数字のみ',
                                hintStyle: TextStyle(color: Colors.black38),
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          Visibility(
                            visible: checkUid == true,
                            child: Column(
                              children: [
                                Align(
                                  alignment: Alignment.center,
                                  child: Text('このユーザーネームは既に使用されています',
                                      style: TextStyle(
                                          fontFamily: 'Murecho',
                                          fontWeight: FontWeight.w400,
                                          fontSize: 13,
                                          color: Colors.red)),
                                ),
                                SizedBox(height: _height * 0.02)
                              ],
                            ),
                          ),
                          Visibility(
                            visible: checkUid == false && checkname != '',
                            child: Column(
                              children: [
                                Align(
                                  alignment: Alignment.center,
                                  child: Text('使用可能なユーザーネームです',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          fontFamily: 'Murecho',
                                          fontWeight: FontWeight.w400,
                                          fontSize: 13,
                                          color: Colors.green)),
                                ),
                                SizedBox(height: _height * 0.02)
                              ],
                            ),
                          ),
                          ElevatedButton(
                            onPressed: model.idController.text == checkname
                                ? null
                                : () async {
                              setState(() {
                                checkname = model.idController.text;
                              });
                              final snapshot = await FirebaseFirestore.instance
                                  .collection('usersList')
                                  .doc(checkname)
                                  .get();
                              if (!snapshot.exists) {
                                setState(() {
                                  checkUid = false;
                                });
                              } else {
                                setState(() {
                                  checkUid = true;
                                });
                              }
                            },
                            child: Murecho('使用可能か確認', 30),
                            style: MainColorButtonStyle(_width * 0.75, _height * 0.07),
                          )
                        ],
                      ),
                      //パスワード
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Row(
                            children: [
                              SizedBox(width: _width * 0.025),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text('パスワード',
                                    style: TextStyle(
                                        fontFamily: 'Murecho',
                                        fontWeight: FontWeight.w400,
                                        fontSize: 18)),
                              ),
                            ],
                          ),
                          SizedBox(height: _height * 0.01),
                          StockPasswordField(
                              cursorColor: 1,
                              controller: model.passwordController,
                              hintText: '英大文字、英小文字、数字の組み合わせで8文字以上',
                              maxlength: 20,
                              regExp: r'[a-zA-Z0-9]',
                              height: _height * 0.1,
                              isDisplay: true),
                        ],
                      ),
                      //パスワードの再入力
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Row(
                            children: [
                              SizedBox(width: _width * 0.025),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text('再度パスワードを入力',
                                    style: TextStyle(
                                        fontFamily: 'Murecho',
                                        fontWeight: FontWeight.w400,
                                        fontSize: 18)),
                              ),
                            ],
                          ),
                          SizedBox(height: _height * 0.01),
                          StockPasswordField(
                              cursorColor: 1,
                              controller: model.rePasswordController,
                              hintText: '英大文字、英小文字、数字の組み合わせで8文字以上',
                              maxlength: 20,
                              regExp: r'[a-zA-Z0-9]',
                              height: _height * 0.1,
                              isDisplay: true),
                        ],
                      ),
                      //アナウンス
                      Visibility(
                        visible: announce != '',
                        child: Align(
                          alignment: Alignment.center,
                          child: Text(announce,
                              style: TextStyle(
                                  fontFamily: 'Murecho',
                                  fontWeight: FontWeight.w400,
                                  fontSize: 13,
                                  color: Colors.red)),
                        ),
                      ),
                      SizedBox(height: _height * 0.02),
                      //----ここがtimezone設定スペース----
                      Column(
                        children: [
                          Row(
                            children: [
                              SizedBox(width: _width * 0.025),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text('タイムゾーン',
                                    style: TextStyle(
                                        fontFamily: 'Murecho',
                                        fontWeight: FontWeight.w400,
                                        fontSize: 18)),
                              ),
                            ],
                          ),
                          SizedBox(height: _height * 0.01),
                          GestureDetector(
                            onTap: () {
                              // 初期化が完了しているか、モデルに値があればピッカーを開く
                              if (model.selectedTimezoneId != null) {
                                _showTimezonePicker(context, model);
                              }
                            },
                            child: Container(
                              width: _width * 0.95,
                              height: _height * 0.07,
                              padding: const EdgeInsets.symmetric(horizontal: 12.0),
                              decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey),
                                  borderRadius: BorderRadius.circular(4.0)),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(model.selectedTimezoneId ?? 'タイムゾーンを読み込み中...',
                                      style: TextStyle(fontSize: 16)),
                                  Icon(Icons.arrow_drop_down, color: Colors.grey),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: _height * 0.02),
                        ],
                      ),
                      //２つバージョン
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton(
                              child:
                              Align(alignment: Alignment(0, -0.2), child: Murecho('戻る', 20)),
                              onPressed: () {
                                Navigator.of(context).pop();
                              },
                              style: BlackButtonStyle(_width * 0.45, _height * 0.07)),
                          SizedBox(width: _width * 0.02),
                          ElevatedButton(
                              child: Align(
                                  alignment: Alignment(0, -0.2), child: Murecho('確認する', 20)),
                              onPressed: () async {
                                if (formKey.currentState?.validate() != true) {
                                  return;
                                }
                                if (model.passwordController.text !=
                                    model.rePasswordController.text) {
                                  setState(() {
                                    announce = 'パスワードが一致しません';
                                  });
                                  return;
                                }
                                if (model.selectedTimezoneId == null) {
                                  setState(() {
                                    announce = 'タイムゾーンの読み込みが完了するまでお待ちください。';
                                  });
                                  return;
                                }

                                setState(() {
                                  announce = '';
                                });
                                model.signup();

                                await pushScreen<dynamic>(
                                  context,
                                  screen: LoginCheckPage(
                                    password: model.passwordController.text,
                                    email: model.emailController.text,
                                    username: model.idController.text,
                                    name: model.usernameController.text,
                                    selectedTimeZoneId: model.selectedTimezoneId!,
                                  ),
                                  withNavBar: false,
                                );
                              },
                              style: MainColorButtonStyle(_width * 0.45, _height * 0.07)),
                        ],
                      ),
                      SizedBox(height: _height * 0.05),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}