import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/my/my_checker_model.dart';
import 'package:qganizer/my/my_home_page.dart';

import 'player_home_page.dart';

class MyCheckerPage extends StatefulWidget {
  MyCheckerPage({
    required this.pushId,
    required this.myuid,
  });

  final int pushId;
  final String? myuid;

  @override
  State<MyCheckerPage> createState() => _MyCheckerPageState(
    pushId: pushId,myuid: myuid,
  );
}

class _MyCheckerPageState extends State<MyCheckerPage> {
  _MyCheckerPageState({
    required this.pushId,
    required this.myuid,
  });

  final int pushId;
  final String? myuid;
  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<MyCheckerModel>(
      create: (_) => MyCheckerModel(id: myuid)..fetchUser(),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color.fromRGBO(190, 2, 255, 1),
          title: Text('チェッカー一覧',
            style: TextStyle(
              color: Colors.white,
            ),
          ),
          centerTitle: true,
        ),
        body: Center(
          child: Consumer<MyCheckerModel>(
              builder:  (context, model, child) {
                return Scaffold(
                  body: Stack(
                    children: [
                      Scaffold(
                        body: Stack(
                          children: [
                            SingleChildScrollView(
                                child:
                                Column(
                                  children: [
                                    ListView.builder(
                                        shrinkWrap: true,
                                        physics: NeverScrollableScrollPhysics(),
                                        itemCount: model.list.length,
                                        itemBuilder: (BuildContext context, int index) {
                                          var item = model.list[index];
                                          if ( model.list == null ||  model.list.isEmpty){
                                            if(model.isLoading){
                                              return Container(
                                                color: Colors.white,
                                                child: Center(
                                                  child: CircularProgressIndicator(),
                                                ),
                                              );
                                            }else{
                                              return Container(
                                                color: Colors.white,
                                                child: Center(
                                                  child: Text('イベントを追加しましょう'),
                                                ),
                                              );
                                            }
                                          }
                                          return ChangeNotifierProvider<MyCheckerModel>(
                                            create: (_) => MyCheckerModel(id: myuid),
                                            child: Consumer<MyCheckerModel>(
                                                builder: (context, model2, child) {
                                                  return Padding(
                                                    padding: const EdgeInsets.all(8.0),
                                                    child: ElevatedButton(
                                                      onPressed: () async {
                                                        await Navigator.push(
                                                            context,
                                                            MaterialPageRoute(
                                                              settings: item['id'] == uid ?
                                                              RouteSettings(name: '/MyHomePage') :
                                                              RouteSettings(name: '/PlayerHomePage'),
                                                              builder: (context) =>
                                                              item['id'] == uid ?
                                                              MyHomePage(pushId: pushId,) :
                                                              PlayerHomePage(pushId:pushId,id:item['id'],idList: [],),
                                                            )
                                                        );
                                                        setState(() {
                                                          model.deleteList();
                                                          model.dataCount = 0;
                                                          model.checkerListNullCheck = null;
                                                          model.idList.clear();
                                                          model.fetchUser();
                                                        });
                                                      },
                                                      child: Padding(
                                                        padding: const EdgeInsets.all(8.0),
                                                        child: Row(
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                          children: [
                                                            //アイコンの円
                                                            GestureDetector(
                                                              child: SizedBox(
                                                                height: 60,
                                                                width: 60,
                                                                child:
                                                                item['icon'] != '' && item['icon'] != null ?
                                                                CircleAvatar(
                                                                  radius: 40,
                                                                  backgroundColor: Colors.white,
                                                                  backgroundImage: NetworkImage('${ item['icon']}'),
                                                                ) :
                                                                Icon(
                                                                  Icons.account_circle,
                                                                  color: Colors.grey,
                                                                  size: 60,
                                                                ),
                                                              ),
                                                              onTap: () async {
                                                              },
                                                            ),
                                                            SizedBox(
                                                              width: _width * 0.02,
                                                            ),
                                                            //テキスト　ネーム　アイディー
                                                            Container(
                                                              width: _width * 0.6,
                                                              child: Column(
                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                children: [
                                                                  Text(
                                                                    overflow: TextOverflow.ellipsis,
                                                                    textAlign: TextAlign.left,
                                                                    '${item['name']}',
                                                                    style: TextStyle(
                                                                      fontFamily: 'Murecho',//カスタムフォント
                                                                      fontWeight: FontWeight.w400,
                                                                      fontSize: 15,
                                                                    ),
                                                                  ),
                                                                  Text(
                                                                    overflow: TextOverflow.ellipsis,
                                                                    textAlign: TextAlign.left,
                                                                    '${item['username']}',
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
                                                  );
                                                }
                                            ),
                                          );
                                        }
                                    ),
                                    Visibility(
                                      visible:model.dataCount != model.list.length && model.list.isNotEmpty,
                                      child: Column(
                                        children: [
                                          TextButton(
                                            onPressed:(){
                                              setState(() {
                                                model.fetchReUSerList();
                                              });
                                            },
                                            child: Text(
                                              textAlign: TextAlign.center,
                                              'さらに読み込む',
                                              style: TextStyle(
                                                fontFamily: 'Murecho',//カスタムフォント
                                                fontWeight: FontWeight.w400,
                                                fontSize: 20,
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            height: _height * 0.02,
                                          )
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      height: _height * 0.1,
                                    )
                                  ],
                                ),
                            ),
                            Visibility(
                              visible: model.checkerListNullCheck == true,
                              child: Center(
                                child:
                                    myuid == uid ?
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      'まだあなたをチェックしている人はいません',
                                      style: const TextStyle(
                                        color: Colors.black38,
                                        fontFamily: 'Murecho',//カスタムフォント
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15,
                                      ),
                                    ),
                                    SizedBox(
                                      height: _height * 0.09,
                                    )
                                  ],
                                ) :
                                    Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.center,
                                          'まだ誰にもチェックされていません',
                                          style: const TextStyle(
                                            color: Colors.black38,
                                            fontFamily: 'Murecho',//カスタムフォント
                                            fontWeight: FontWeight.w600,
                                            fontSize: 15,
                                          ),
                                        ),
                                        SizedBox(
                                          height: _height * 0.09,
                                        )
                                      ],
                                    ) ,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if(model.isLoading)
                        Container(
                          color: Colors.white,
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
                    ],
                  ),
                );
              }
          ),
        ),
      ),
    );
  }
}