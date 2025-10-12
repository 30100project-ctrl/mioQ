
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/my/my_home_page.dart';
import 'package:qganizer/my/player_home_page.dart';
import 'package:qganizer/search/search_home_page.dart';
import 'package:qganizer/stock/stock_button_page.dart';

import 'my_allow_model.dart';

class MyAllowPage extends StatefulWidget {

  MyAllowPage({
    required this.pushId,
  });
  int pushId;

  @override
  State<MyAllowPage> createState() => _RoomOwnerAllowPageState();
}

class _RoomOwnerAllowPageState extends State<MyAllowPage> {
  final myuid = FirebaseAuth.instance.currentUser!.uid;
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<MyAllowModel>(
      create: (_) => MyAllowModel()..fetchUser(),
      child: Scaffold(
          appBar: AppBar(
            leading: TextButton(
              child: Icon(
                Icons.arrow_back_ios,
                color: Colors.white,),
              onPressed: () => Navigator.of(context).pop(),
            ),
            backgroundColor: Color.fromRGBO(190, 2, 255, 1),
            title: Text(
              textAlign: TextAlign.center,
              'チェック申請一覧',
              style: TextStyle(
                fontFamily: 'Murecho',//カスタムフォント
                fontWeight: FontWeight.w400,
                fontSize: 20,
                color: Colors.white,
              ),
            ),
            centerTitle: true,
          ),
          body: Consumer<MyAllowModel>(
              builder: (context, model, child) {
                return Stack(
                  children: [
                    SingleChildScrollView(
                      child: Column(
                        children: [
                          ListView.builder(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemCount: model.list.length,
                              itemBuilder: (BuildContext context, int index) {
                                var item = model.list[index];
                                if (model.list.isEmpty){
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
                                        child: Text('キューを追加しましょう'),
                                      ),
                                    );
                                  }
                                }
                                return Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 5),
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            settings: item['id'] == myuid ?
                                            RouteSettings(name: '/MyHomePage') :
                                            RouteSettings(name: '/PlayerHomePage'),
                                            builder: (context) =>
                                            item['id'] == myuid ?
                                            MyHomePage(pushId: widget.pushId,) :
                                            PlayerHomePage(pushId: widget.pushId,id:item['id'], idList: [],),
                                          )
                                      );
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 2.0),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          //アイコンの円
                                          Column(
                                            children: [
                                              SizedBox(
                                                height: 50,
                                                width: 50,
                                                child:
                                                '${item['icon']}' != '' &&'${item['icon']}' != null ?
                                                CircleAvatar(
                                                  radius: 40,
                                                  backgroundColor: Colors.white,
                                                  backgroundImage: NetworkImage('${item['icon']}'),
                                                ) :
                                                Icon(
                                                  Icons.account_circle,
                                                  color: Colors.grey,
                                                  size:55,
                                                ),
                                              ),
                                            ],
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
                                          Expanded(child: SizedBox()),
                                          Row(
                                            children: [
                                              ElevatedButton(
                                                  child:Align(
                                                      alignment: Alignment(0, -0.2),
                                                      child: Murecho('削除', 15)),
                                                  onPressed: () {
                                                    setState(() {
                                                      model.deleteBool(item['id'],item['bool']);
                                                      model.list.removeAt(index);
                                                      model.dataCount = model.list.length;
                                                    });
                                                  },
                                                  style: BlackButtonStyle(_width * 0.2 , _height * 0.03)
                                              ),
                                              SizedBox(
                                                width: _width * 0.02,
                                              ),
                                              item['bool'] == false ?
                                              ElevatedButton(
                                                  onPressed: () async {
                                                    setState(() {
                                                      model.chengebool(true, item['id']);
                                                      item['bool'] = true;
                                                    });
                                                  },
                                                  child: Align(
                                                      alignment: Alignment(0, -0.2),
                                                      child: Murecho('許可', 15)
                                                  ),
                                                  style: MainColorButtonStyle(_width * 0.2, _height * 0.03)
                                              ):
                                              ElevatedButton(
                                                  onPressed: () async {
                                                    setState(() {
                                                      model.chengebool(false, item['id']);
                                                      item['bool'] = false;
                                                    });
                                                  },
                                                  child: Align(
                                                      alignment: Alignment(0, -0.2),
                                                      child: Murecho('解除', 15)
                                                  ),
                                                  style: MainColorReverseButtonStyle(_width * 0.2, _height * 0.03)
                                              )
                                            ],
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
                          Visibility(
                            visible:model.dataCount != model.list.length &&  model.list.isNotEmpty,
                            child: Column(
                              children: [
                                TextButton(
                                  onPressed:(){
                                    setState(() {
                                      model.fetchReDataList();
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
                        ],
                      ),
                    ),
                    Visibility(
                      visible: model.allowListNullCheck == true,
                      child: Center(
                        child:
                        Container(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                'チェック申請はありません',
                                style: const TextStyle(
                                  color: Colors.black38,
                                  fontFamily: 'Murecho',//カスタムフォント
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                              ),
                              SizedBox(
                                height: _height * 0.1,
                              )
                            ],
                          ),
                        ),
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
                );
              }
          )
      ),
    );
  }
}