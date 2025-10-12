
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/login/login_check_page.dart';
import 'package:qganizer/login/login_yet_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_text_page.dart';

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
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<LoginYetModel>(
      create: (_) => LoginYetModel(),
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
        body: Center(
          child: Consumer<LoginYetModel>(
            builder: (context, model, child) {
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
                              SizedBox(
                                width: _width * 0.025,
                              ),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  textAlign: TextAlign.right,
                                  '名前',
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
                          StockTextField(
                              height: _height * 0.1,
                              cursorColor: 1,
                              controller: model.usernameController,
                              hintText: '20文字以内で入力',
                              maxlength: 20,
                              errorMassege: 'ユーザーネームを入力してください',
                          )
                        ],
                      ),
                      //メールアドレス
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
                                  'メールアドレス',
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
                          StockTextField(
                              height: _height * 0.1,
                              cursorColor: 1,
                              controller: model.emailController,
                              hintText: '有効なメールアドレスを入力',
                              maxlength: null,
                              errorMassege: 'メールアドレスを入力してください',
                          ),
                        ],
                      ),
                      //ユーザーネーム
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
                          SizedBox(
                            width: _width * 0.95,
                            child: TextFormField(
                              validator: (value){
                                if(value == null || value.isEmpty){
                                  return ''; // エラーメッセージとして表示される
                                }else if (value.length < 6){
                                  return '6文字以上で入力してください';
                                }else if(checkUid == null){
                                  return '使用可能なユーザーネームか確認してください';
                                }else if(checkUid == true){
                                  return '使用されていないユーザーネームを入力してください';
                                }
                              },
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'[a-zA-Z0-9]')//英数字、@、_、.、-のみ入力可にする
                                ),
                              ],
                              cursorColor: Color.fromRGBO(190, 2, 255, 1),
                              maxLength: 15,
                              controller: model.idController,
                              onChanged: (text){
                                setState(() {
                                  model.setUsername(text);
                                });
                              },
                              decoration: InputDecoration(
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    color: Color.fromRGBO(190, 2, 255, 1),
                                  ),
                                ),
                                hintText: '6文字以上１５文字以内　半角英数字のみ',
                                hintStyle: TextStyle(
                                  color: Colors.black38,
                                ),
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
                                  child: Text(
                                    'このユーザーネームは既に使用されています',
                                    style: TextStyle(
                                      fontFamily: 'Murecho',//カスタムフォント
                                      fontWeight: FontWeight.w400,
                                      fontSize: 13,
                                      color: Colors.red,
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  height: _height * 0.02,
                                )
                              ],
                            ),
                          ),
                          Visibility(
                            visible: checkUid == false,
                            child: Column(
                              children: [
                                Align(
                                  alignment: Alignment.center,
                                  child: Text(
                                    textAlign: TextAlign.center,
                                    '使用可能なユーザーネームです',
                                    style: TextStyle(
                                      fontFamily: 'Murecho',//カスタムフォント
                                      fontWeight: FontWeight.w400,
                                      fontSize: 13,
                                      color: Colors.green,
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  height: _height * 0.02,
                                )
                              ],
                            ),
                          ),
                          ElevatedButton(
                            onPressed:model.idController.text == checkname ?
                              null :
                                  () async {
                            setState(() {
                              checkname = model.idController.text;
                            });
                            final snapshot = await FirebaseFirestore.instance
                                .collection('usersList').doc(checkname).get();
                            final data = snapshot.data();
                            this.uid = data?['uid'];
                            if(this.uid == null){
                              setState(() {
                                checkUid = false;
                              });
                            }else{
                              setState(() {
                                checkUid = true;
                              });
                            }
                          },
                            child: Murecho('使用可能か確認', 30),
                            style: MainColorButtonStyle(
                              _width * 0.75, _height * 0.07),
                          )

                        ],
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
                          StockPasswordField(
                              cursorColor: 1,
                              controller: model.passwordController,
                              hintText: '英大文字、英小文字、数字の組み合わせで8文字以上',
                              maxlength: 20,
                              regExp: r'[a-zA-Z0-9]',
                              height: _height * 0.1,
                              isDisplay: true,),
                        ],
                      ),
                      //パスワードの再入力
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
                                  '再度パスワードを入力',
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
                          StockPasswordField(
                              cursorColor: 1,
                              controller: model.rePasswordController,
                              hintText: '英大文字、英小文字、数字の組み合わせで8文字以上',
                              maxlength: 20,
                              regExp: r'[a-zA-Z0-9]',
                              height: _height * 0.1,
                              isDisplay: true,
                          ),
                        ],
                      ),//アナウンぅ
                      Visibility(
                        visible: announce != '',
                        child: Align(
                          alignment: Alignment.center,
                          child: Text(
                            announce,
                            style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 13,
                                color: Colors.red,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: _height * 0.02,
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
                              child:Align(
                                  alignment: Alignment(0, -0.2),
                                  child: Murecho('確認する', 20)
                              ),
                              onPressed:() async {
                                formKey.currentState?.validate();
                                model.signup();
                                if(
                                formKey.currentState?.validate() == true &&
                                    model.password == model.repassword){
                                  setState(() {
                                    announce = '';
                                  });
                                  await pushScreen<dynamic>(
                                context,
                                screen: LoginCheckPage(
                                password: '${model.password}',
                                email: '${model.email}',
                                username: '$checkname',
                                name: '${model.name}'),
                                withNavBar: false,
                                );
                                }else if (model.password != model.repassword ){
                                  setState(() {
                                    announce = 'パスワードが一致しません';
                                  });
                                }
                              },
                              style: MainColorButtonStyle(_width * 0.45, _height * 0.07)
                          ),
                        ],
                      ),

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