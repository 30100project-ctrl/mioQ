import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/login/login_check_model.dart';
import 'package:qganizer/login/login_send_page.dart';
import 'package:qganizer/stock/stock_button_page.dart';

class LoginCheckPage extends StatefulWidget {
  LoginCheckPage({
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
  State<LoginCheckPage> createState() => _LoginCheckPageState(
    password:password,
    name:name,
    email:email,
    username: username,
    selectedTimeZoneId: selectedTimeZoneId,
  );
}

class _LoginCheckPageState extends State<LoginCheckPage> {

  _LoginCheckPageState({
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

  String tokenText = 'トークンはまだありません';

  final fcm = FirebaseMessaging.instance;


  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<LoginCheckModel>(
      create: (_) => LoginCheckModel(),
      child: Scaffold(
        appBar:AppBar(
          automaticallyImplyLeading: false,
          elevation: 0,
          backgroundColor: Colors.transparent,
          title: //キューガナイザーのロゴ
          Container(
            width: _width * 0.15,
            height: _height * 0.1,
            child: Image.asset('images/qganizer_logo_simple.png',
              fit: BoxFit.contain,
            ),
          ),
          centerTitle: true,
        ),
        body: Consumer<LoginCheckModel>(
          builder: (context, model, child) {
            return Center(
              child: SingleChildScrollView( // スクロール可能にするために SingleChildScrollView を追加
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    //ユーザーネーム
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          textAlign: TextAlign.center,
                          'まだアカウントの作成は行われていません。\n'
                              '以下の登録内容でよろしければ、\n'
                              '仮登録完了ボタンを押してください。\n'
                              'アカウント認証のため、入力されたメールアドレスに\n'
                              '確認用のメールが送信されます。',
                          style: TextStyle(
                            fontFamily: 'Murecho',//カスタムフォント
                            fontWeight: FontWeight.w300,
                            fontSize: 15,
                          ),
                        ),
                        SizedBox(
                          height: _height * 0.05,
                        ),
                        Row(
                          children: [
                            SizedBox(
                              width: _width * 0.025,
                            ),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                textAlign: TextAlign.right,
                                'ユーザーネーム',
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
                        Row(
                          children: [
                            SizedBox(
                              width: _width * 0.025,
                            ),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                textAlign: TextAlign.right,
                                name,
                                style: TextStyle(
                                  fontFamily: 'Murecho',//カスタムフォント
                                  fontWeight: FontWeight.w400,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(
                      height: _height * 0.03,
                    ),
                    //gmail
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
                                'gmail',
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
                        Row(
                          children: [
                            SizedBox(
                              width: _width * 0.025,
                            ),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                textAlign: TextAlign.right,
                                email,
                                style: TextStyle(
                                  fontFamily: 'Murecho',//カスタムフォント
                                  fontWeight: FontWeight.w400,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(
                      height: _height * 0.03,
                    ),
                    //ID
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
                                'ID',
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
                        Row(
                          children: [
                            SizedBox(
                              width: _width * 0.025,
                            ),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                textAlign: TextAlign.right,
                                username,
                                style: TextStyle(
                                  fontFamily: 'Murecho',//カスタムフォント
                                  fontWeight: FontWeight.w400,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(
                      height: _height * 0.03,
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
                        Row(
                          children: [
                            SizedBox(
                              width: _width * 0.025,
                            ),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                textAlign: TextAlign.right,
                                password,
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
                      ],
                    ),
                    SizedBox(
                      height: _height * 0.03,
                    ),

                    // ★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★
                    // ★★★ ここからが追加されたコードです ★★★
                    // ★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★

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
                                'タイムゾーン',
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
                        Row(
                          children: [
                            SizedBox(
                              width: _width * 0.025,
                            ),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                textAlign: TextAlign.right,
                                selectedTimeZoneId, // ここで受け取ったIDを表示
                                style: TextStyle(
                                  fontFamily: 'Murecho',//カスタムフォント
                                  fontWeight: FontWeight.w400,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    // ★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★
                    // ★★★ 追加コードはここまでです ★★★
                    // ★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★★

                    SizedBox(
                      height: _height * 0.03,
                    ),
                    //２つバージョン
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton(
                            child:Align(
                                alignment: Alignment(0, -0.2),
                                child: Murecho('戻る', 20)
                            ),
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                            style: BlackButtonStyle(_width * 0.45 , _height * 0.07)
                        ),
                        SizedBox(
                          width: _width * 0.02,
                        ),
                        ElevatedButton(
                          child:model.isLoading
                              ? CircularProgressIndicator( // 処理中ならインジケーターを表示
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          )
                              : Align(
                            alignment: Alignment(0, -0.2),
                            child: Murecho('仮登録する', 20), // Murechoはカスタムウィジェットと仮定
                          ),
                          onPressed:  model.isLoading
                              ? null // 処理中ならボタンを無効化（タップできなくする）
                              :() async {
                            // 画面遷移の前にメールアドレスが入力されているかなどのバリデーションをここで行うことを推奨
                            if (email.isEmpty) { // email変数が利用可能であると仮定
                              // メールアドレスが無効な場合のエラー表示
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  backgroundColor: Colors.red,
                                  content: Text('有効なメールアドレスを入力してください。'),
                                ),
                              );
                              return; // メールアドレスが無効なら処理を中断
                            }

                            model.startLoading(); // modelはあなたの状態管理クラスと仮定

                            try {
                              // modelのプロパティ設定 (これは既存のロジックのまま)
                              model.name = name; // name, email, username, password変数が利用可能であると仮定
                              model.email = email;
                              model.username = username;
                              model.password = password;
                              model.selectedTimeZoneId = selectedTimeZoneId;

                              // Firebase Functionsの呼び出し
                              final HttpsCallable callable = FirebaseFunctions.instanceFor(region: 'asia-northeast1') // Functionsのリージョンを指定
                                  .httpsCallable(
                                  'requestEmailVerification', // 作成したCloud Functionの名前
                                  options: HttpsCallableOptions(
                                    timeout: const Duration(seconds: 30), // タイムアウト設定 (任意)
                                  ));

                              // 関数に渡すデータ (メールアドレス)
                              final HttpsCallableResult result = await callable.call<Map<String, dynamic>>(
                                <String, dynamic>{
                                  'email': email, // ユーザーが入力したメールアドレス
                                  // 必要であればreCAPTCHAトークンなどもここに追加
                                },
                              );

                              // 関数の実行結果をログに出力 (デバッグ用)
                              print('Cloud Function result: ${result.data}');

                              // Cloud Functionからのレスポンスに基づいてUIを更新
                              if (result.data?['success'] == true) {
                                // メール送信成功
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    backgroundColor: Colors.green,
                                    content: Text(result.data?['message'] ?? '確認メールを送信しました。受信トレイを確認してください。'),
                                  ),
                                );

                                // メール送信成功後に画面遷移 (既存のロジック)
                                bool? a = await pushScreen<dynamic>( // pushScreenはカスタム関数と仮定
                                  context,
                                  screen: LoginSendPage( // LoginSendPageはカスタムウィジェットと仮定
                                    password: password,
                                    name: name,
                                    email: email,
                                    username: username,
                                    // ★注意: 次の画面にもタイムゾーンを渡す必要があります
                                    selectedTimeZoneId: selectedTimeZoneId,
                                  ),
                                  withNavBar: false,
                                );

                                if (a == true) {
                                  model.deleteAccount(); // modelはあなたの状態管理クラスと仮定
                                  a = null;
                                }
                              } else {
                                // Cloud Function側でエラーまたは既に検証済みなどの場合
                                final String errorMessage = result.data?['message'] ?? 'メール送信リクエストに失敗しました。';
                                final String? errorCode = result.data?['code'];
                                print('Cloud Function returned error: $errorMessage (code: $errorCode)');
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    backgroundColor: Colors.orange, // 状況に応じて色を変える
                                    content: Text(errorMessage),
                                  ),
                                );
                              }
                            } on FirebaseFunctionsException catch (e) {
                              // Firebase Functionsの呼び出し自体に失敗した場合 (ネットワークエラーなど)
                              print('Firebase Functions Exception: ${e.code} - ${e.message}');
                              print('Details: ${e.details}');
                              final snackBar = SnackBar(
                                backgroundColor: Colors.red,
                                content: Text(e.message ?? 'メール送信リクエスト中にエラーが発生しました。'),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(snackBar);
                            } catch (e) {
                              // その他の予期せぬエラー
                              print('An unexpected error occurred: $e');
                              final snackBar = SnackBar(
                                backgroundColor: Colors.red,
                                content: Text('予期せぬエラーが発生しました: ${e.toString()}'),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(snackBar);
                            } finally {
                              model.endingLoading(); // modelはあなたの状態管理クラスと仮定
                            }
                          },
                          style: MainColorButtonStyle(_width * 0.45, _height * 0.07), // MainColorButtonStyleはカスタムスタイルと仮定
                        ),
                      ],
                    ),
                    SizedBox(
                      height: _height * 0.02,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}