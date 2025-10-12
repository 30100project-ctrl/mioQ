import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/my/my_home_page.dart';
import 'package:qganizer/my/player_home_page.dart';
import 'package:qganizer/search/search_home_model.dart';
import '../stock/stock_button_page.dart';

class SearchHomePage extends StatefulWidget {
  SearchHomePage({
    required this.pushId,
  });

  final int pushId;

  @override
  State<SearchHomePage> createState() => _SearchHomePageState();
}

class _SearchHomePageState extends State<SearchHomePage> {
  final formKey = GlobalKey<FormState>();
  var announce = '';
  var checkname = '';
  var checkUid;
  String? uid;
  String myuid = FirebaseAuth.instance.currentUser!.uid;
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<SearchHomeModel>(
      create: (_) => SearchHomeModel()..preFetchUser(),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color.fromRGBO(190, 2, 255, 1),
          title: Text(
            textAlign: TextAlign.center,
            '検索',
            style: TextStyle(
              fontFamily: 'Murecho',//カスタムフォント
              fontWeight: FontWeight.w400,
              fontSize: 20,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
        ),
        body: Consumer<SearchHomeModel>(
          builder: (context, model, child) {
            return Form(
              child: Center(
                child: Column(
                  children: <Widget>[
                    SizedBox(
                      height: _height * 0.01,
                    ),
                    SizedBox(
                      width: _width * 0.95,
                      child: TextFormField(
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
                          hintText: 'ユーザーネームを全文検索',
                          hintStyle: TextStyle(
                            color: Colors.black38,
                          ),
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: model.idController.text == checkname ? null: () async {
                          setState(() {
                            checkname = model.idController.text;
                          });
                          final snapshot = await FirebaseFirestore.instance
                              .collection('usersList').doc(checkname).get();
                          final data = snapshot.data();
                          this.uid = data?['uid'];
                          model.fetchUser(uid);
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
                      child: Murecho('検索', 30),
                      style: MainColorButtonStyle(
                          _width * 0.7 , _height * 0.07 ),
                    ),
                    Visibility(
                      visible: model.idController.text.isNotEmpty && checkUid == false,
                        child:Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Center(
                                child: Text(
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  '見つかりません',
                                  style: const TextStyle(
                                    color: Colors.black38,
                                    fontFamily: 'Murecho',//カスタムフォント
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              SizedBox(height: _height * 0.1,)
                            ],
                          ),
                        ),
                    ),
                    Visibility(
                    visible: uid != null && model.isLoading == false,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child:
                            Column(
                              children: [
                                ElevatedButton(
                                  onPressed: () async {
                                    final idList = await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          settings: uid == myuid ?
                                          RouteSettings(name: '/MyHomePage') :
                                          RouteSettings(name: '/PlayerHomePage'),
                                          builder: (context) =>
                                          uid == myuid ?
                                              MyHomePage(pushId: widget.pushId,) :
                                              PlayerHomePage(pushId:widget.pushId,id:uid,idList: model.idList,),
                                        )
                                    );
                                    if(idList != null){
                                        model.idList = idList;
                                        model.checkuser(uid,model.private);
                                    }
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        //アイコンの円
                                        SizedBox(
                                          height: 50,
                                          width: 50,
                                          child:
                                          model.icon != '' && model.icon != null ?
                                          CircleAvatar(
                                            radius: 40,
                                            backgroundColor: Colors.white,
                                            backgroundImage: NetworkImage('${model.icon!}'),
                                          ) :
                                          Icon(
                                            Icons.account_circle,
                                            color: Colors.grey,
                                            size: 60,
                                          ),
                                        ),
                                        SizedBox(
                                          width: _width * 0.02,
                                        ),
                                        //テキスト　ネーム　アイディー
                                        Container(
                                          width: _width * 0.3,
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                overflow: TextOverflow.ellipsis,
                                                textAlign: TextAlign.left,
                                                '${model.name}',
                                                style: TextStyle(
                                                  fontFamily: 'Murecho',//カスタムフォント
                                                  fontWeight: FontWeight.w400,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                overflow: TextOverflow.ellipsis,
                                                textAlign: TextAlign.left,
                                                '${model.usernames}',
                                                style: TextStyle(
                                                  fontFamily: 'Murecho',//カスタムフォント
                                                  fontWeight: FontWeight.w400,
                                                  fontSize: 15,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Expanded(
                                          child: SizedBox(
                                          ),
                                        ),
                                        //ボタン　チェック
                                        Visibility(
                                          visible: uid != myuid,
                                          child: ElevatedButton(
                                            child:Align(
                                              alignment: Alignment(0, -0.2),
                                              child: Text(
                                                textAlign: TextAlign.center,
                                                model.checkbool == false && model.myCheckNumber! > 5000  ? 'これ以上はチェックできません' :
                                                model.private == true && model.checkbool == true ? 'checked' :
                                                model.private == true && model.requestUserBool == null ? 'チェック申請' :
                                                model.private == true && model.requestUserBool == false ? '申請を解除' :
                                                model.private == true && model.requestUserBool == true? 'checked' :
                                                model.checkbool == false ? 'check' : 'checked',
                                                style: TextStyle(
                                                  fontFamily: 'Murecho',//カスタムフォント
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                            onPressed: model.checkbool == false && model.myCheckNumber! > 5000 ? null : (){
                                              if(model.checkbool == false){
                                                if(model.private == true && model.requestUserBool == null){
                                                  setState(() {
                                                    model.followNumber = null;
                                                    model.requestUserBool = false;
                                                    model.addAllowRequestUser(uid);
                                                    print('1');
                                                  });
                                                }else if(model.private == false){
                                                  setState(() {
                                                    model.checkbool = true;
                                                    model.idList.add(model.uid);
                                                    model.addcheckuser(id: model.uid);
                                                    print('2');
                                                  });
                                                }else if(model.requestUserBool == false){
                                                  setState(() {
                                                    model.deleteBool(model.uid);
                                                    model.requestUserBool = null;
                                                    print('3');
                                                  });
                                                }
                                              }else if(model.checkbool == true){
                                                if(model.private == true){
                                                  setState(() {
                                                    model.deleteBool(model.uid);
                                                    model.idList.remove(model.uid);
                                                    model.deletecheckuser(id:model.uid);
                                                    model.requestUserBool = null;
                                                    model.checkbool = false;
                                                    model.followNumber = null;
                                                    print('4');
                                                  });
                                                }else{
                                                  setState(() {
                                                    model.requestUserBool = null;
                                                    model.checkbool = false;
                                                    model.followNumber = null;
                                                    model.idList.remove(model.uid);
                                                    model.deletecheckuser(id:model.uid);
                                                    print('5');
                                                  });
                                                }
                                              }
                                            },
                                            style: ElevatedButton.styleFrom(
                                              fixedSize: Size(
                                                _width * 0.3,
                                                _height * 0.04,
                                              ),
                                              elevation: 9,
                                              foregroundColor: model.checkbool == true ?
                                              Color.fromRGBO(190, 2, 255, 1):
                                              Colors.white, // 文字色変更

                                              backgroundColor: model.checkbool == true ?
                                              Colors.white:
                                              Color.fromRGBO(190, 2, 255, 1), // 背景色変更
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(15), // 角丸設定
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    elevation: 9,
                                    foregroundColor: Colors.black, // 文字色変更
                                    backgroundColor: Colors.white, // 背景色変更
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15), // 角丸設定
                                    ),
                                  ),
                                ),
                              ],
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
        ),
      ),
    );
  }
}