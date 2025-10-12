
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/my/my_profile_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';
class MyProfilePage extends StatefulWidget {
  MyProfilePage({
    required this.icon,
    required this.name,
    required this.sub,
    required this.url1,
    required this.url2,
    required this.private,
  });

  final String? icon;
  final String name;
  final String sub;
  final String url1;
  final String url2;
  bool private;

  @override
  State<MyProfilePage> createState() => _MyProfilePageState();
}

class _MyProfilePageState extends State<MyProfilePage> {
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<MyProfileModel>(
      create: (_) => MyProfileModel(
        widget.icon,
        widget.name,
        widget.sub,
        widget.url1,
        widget.url2,
        widget.private,
      )..fetchUser(),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color.fromRGBO(190, 2, 255, 1),
          automaticallyImplyLeading: false,
          title: Text(
            textAlign: TextAlign.center,
            'プロフィールを編集する',
            style: TextStyle(
              fontFamily: 'Murecho',//カスタムフォント
              fontWeight: FontWeight.w400,
              fontSize: 20,
                color: Colors.white,
            ),
          ),
          centerTitle: true,
        ),
        body: Consumer<MyProfileModel>(
          builder: (context, model, child){
            return Stack(
              children: [
                Center(
                  child: SingleChildScrollView(
                    child: Form(
                      key: formKey,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          SizedBox(
                            height: _height * 0.02,
                          ),
                          //マイページアイコン
                          GestureDetector(
                            child: SizedBox(
                              height: 100,
                              width: 100,
                              child: model.imageFile != null ?
                              CircleAvatar(
                                radius: 40,
                                backgroundColor: Colors.white,
                                backgroundImage: FileImage(model.imageFile!),
                              ) :
                                  model.icon != '' && model.icon != null ?
                                  CircleAvatar(
                                    radius: 40,
                                    backgroundColor: Colors.white,
                                    backgroundImage: NetworkImage('${model.icon!}'),
                                  ) :
                              Icon(
                                Icons.account_circle,
                                color: Colors.grey,
                                size: 120,
                              ),
                            ),
                            onTap: () async {
                              await model.pickImage();
                            },
                          ),
                          SizedBox(
                            height: _height * 0.02,
                          ),
                          Align(
                            alignment: Alignment.center,
                            child: Text(
                              'タップして画像を編集する',
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 18,
                              ),
                            ),
                          ),
                          SizedBox(
                            height: _height * 0.02,
                          ),
                          Row(
                            children: [
                              SizedBox(
                                width: _width * 0.02,
                              ),
                              Text(
                                textAlign: TextAlign.center,
                                '鍵アカウントにする',
                                style: TextStyle(
                                  fontFamily: 'Murecho',//カスタムフォント
                                  fontWeight: FontWeight.w400,
                                  fontSize: 18,
                                ),
                              ),
                              Expanded(
                                  child: SizedBox()
                              ),
                              FittedBox(
                                fit:BoxFit.fill,
                                child: IconButton(
                                  alignment: Alignment.topLeft,
                                  padding: EdgeInsets.zero,
                                  onPressed: (){
                                    setState(() {
                                      if(widget.private == false) {
                                        widget.private = true;
                                      }else if(widget.private == true){
                                        widget.private = false;
                                      }
                                    });
                                  },
                                  icon:
                                  widget.private == false ?
                                  Icon(
                                    Icons.check_box_outline_blank,
                                    color: Colors.black26,
                                    size: 50,
                                  ) :
                                  Icon(
                                    Icons.check_box,
                                    color: Color.fromRGBO(190, 2, 255, 1),
                                    size: 50,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: _width * 0.02,
                              ),
                            ],
                          ),
                          SizedBox(
                            width: _width * 0.02,
                          ),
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
                                      '名前(必須)',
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
                                  inputFormatters: [
                                    FilteringTextInputFormatter.deny(
                                      RegExp(r'\s'),
                                      //英数字、@、_、.、-のみ入力可にする
                                    ),
                                  ],
                                  onChanged: (text){
                                    model.name = text;
                                    model.setName(text);
                                  },
                                  validator: (value){
                                    if (value == null || value.isEmpty) {
                                      return '名前を入力してください';
                                    }
                                    if(value.length > 20){
                                      return '文字数の上限を超えています';
                                    }
                                  },
                                  cursorColor: Color.fromRGBO(190, 2, 255, 1),
                                  maxLength: 20,
                                  controller: model.nameController,
                                  decoration: InputDecoration(
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Color.fromRGBO(190, 2, 255, 1),
                                      ),
                                    ),
                                    hintText: '20文字以内で入力してください。',
                                    hintStyle: TextStyle(
                                      color: Colors.black38,
                                    ),
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          //説明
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
                                      '自己紹介文',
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
                                    if(value != null && value.length > 200){
                                      return '文字数の上限を超えています';
                                    }
                                  },
                                  onChanged: (text){
                                    model.sub = text;
                                    model.setSub(text);
                                  },
                                  cursorColor: Color.fromRGBO(190, 2, 255, 1),
                                  keyboardType: TextInputType.multiline,
                                  maxLines: null,
                                  maxLength: 200,
                                  controller: model.subController,
                                  decoration: InputDecoration(
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Color.fromRGBO(190, 2, 255, 1),
                                      ),
                                    ),
                                    hintText: '200文字以内で入力してください。',
                                    hintStyle: TextStyle(
                                      color: Colors.black38,
                                    ),
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          //URL1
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
                                      'URL1',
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
                                  inputFormatters: [
                                    FilteringTextInputFormatter.deny(
                                      RegExp(r'\s'),
                                      //英数字、@、_、.、-のみ入力可にする
                                    ),
                                  ],
                                  onChanged: (text){
                                    model.url1 = text;
                                    model.setUrl1(text);
                                  },
                                  validator: (value){
                                    if(value != null && value.length > 100){
                                      return '文字数の上限を超えています';
                                    }
                                    if(
                                    model.url1 != null &&
                                        model.url1 != ''&&
                                        model.url1!.contains('https://') == false){
                                      return '有効なurlを入力してください';
                                    }
                                  },
                                  cursorColor: Color.fromRGBO(190, 2, 255, 1),
                                  maxLength: 100,
                                  controller: model.url1Controller,
                                  decoration: InputDecoration(
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Color.fromRGBO(190, 2, 255, 1),
                                      ),
                                    ),
                                    hintStyle: TextStyle(
                                      color: Colors.black38,
                                    ),
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          //URL2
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
                                      'URL2',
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
                                  inputFormatters: [
                                    FilteringTextInputFormatter.deny(
                                      RegExp(r'\s'),
                                      //英数字、@、_、.、-のみ入力可にする
                                    ),
                                  ],
                                  validator: (value){
                                    if(value != null && value.length > 100){
                                      return '文字数の上限を超えています';
                                    }
                                    if(
                                    model.url2 != null &&
                                        model.url2 != ''&&
                                        model.url2!.contains('https://') == false){
                                      return '有効なurlを入力してください';
                                    }
                                  },
                                  onChanged: (text){
                                    model.url2 = text;
                                    model.setUrl2(text);
                                  },
                                  cursorColor: Color.fromRGBO(190, 2, 255, 1),
                                  maxLength: 100,
                                  controller: model.url2Controller,
                                  decoration: InputDecoration(
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Color.fromRGBO(190, 2, 255, 1),
                                      ),
                                    ),
                                    hintStyle: TextStyle(
                                      color: Colors.black38,
                                    ),
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(
                            height: _height * 0.02,
                          ),
                          //キャンセル、編集のボタン
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ElevatedButton(
                                  child:Align(
                                      alignment: Alignment(0, -0.2),
                                      child: Murecho('キャンセル', 20)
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
                                      child: Murecho('編集する', 20)
                                  ),
                                  onPressed: () async{
                                    if(formKey.currentState?.validate() == false){
                                      null;
                                    }else{
                                      model.startLoading();
                                      try{
                                        await model.updateProfile(widget.private);
                                      }finally{
                                        model.endingLoading();
                                        final snackBar = SnackBar(
                                          backgroundColor: Color.fromRGBO(190, 2, 255, 1),
                                          content: Text('プロフィールを編集しました'),
                                        );
                                        ScaffoldMessenger.of(context).showSnackBar(snackBar);
                                      }
                                      Navigator.of(context).pop(true);
                                    }
                                  },
                                  style: MainColorButtonStyle(_width * 0.45, _height * 0.07)
                              ),
                            ],
                          ),

                          SizedBox(
                            height: _height * 0.02,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if(model.isLoading)
                  Container(
                    color: Colors.grey,
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}