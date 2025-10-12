import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/answer/owner/owner_allow_model.dart';
import 'package:qganizer/my/my_home_page.dart';
import 'package:qganizer/my/player_home_page.dart';
import 'package:qganizer/stock/stock_button_page.dart';

class OwnerAllowPage extends StatefulWidget{

  OwnerAllowPage({
    required this.pushId,
    required this.roomid,
    required this.queid,
  });
  int pushId;
  String? roomid;
  String? queid;

  @override
  State<OwnerAllowPage> createState() => _OwnerAllowPageState(
      pushId: pushId,roomid: roomid, queid: queid);
}

class _OwnerAllowPageState extends State<OwnerAllowPage> {
  _OwnerAllowPageState({
    required this.roomid,
    required this.queid,
    required this.pushId,
  });
  int pushId;
  String? roomid;
  String? queid;
  final myuid = FirebaseAuth.instance.currentUser!.uid;
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<QueAllowModel>(
      create: (_) => QueAllowModel(roomid: roomid, queid: queid)..fetchDataList(),
      child: Scaffold(
          appBar: AppBar(
            iconTheme: IconThemeData(color: Colors.white),
            backgroundColor: Color.fromRGBO(36, 7, 255, 1),
            title: Text(
              textAlign: TextAlign.center,
              '回答許可申請一覧',
              style: TextStyle(
                fontFamily: 'Murecho',//カスタムフォント
                fontWeight: FontWeight.w400,
                fontSize: 20,
                color: Colors.white,
              ),
            ),
            centerTitle: true,
          ),
          body: Consumer<QueAllowModel>(
              builder: (context, model, child) {
                return Stack(
                  children: [
                    Column(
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
                                      child: Text('申請はありません'),
                                    ),
                                  );
                                }
                              }
                              return Padding(
                                padding: const EdgeInsets.all(5.0),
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
                                          MyHomePage(pushId: pushId,) :
                                          PlayerHomePage(pushId:pushId,id:item['id'],idList: [],),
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
                                                    child: Murecho('削除', 15)
                                                ),
                                                onPressed: () {
                                                  setState(() {
                                                    model.dataCount = 0;
                                                    model.allowListNullCheck = null;
                                                    model.deleteBool(item['id']);
                                                    model.deleteList();
                                                    model.fetchDataList();
                                                  });
                                                },
                                                style: BlackButtonStyle(_width * 0.2 , _height * 0.03)
                                            ),
                                            SizedBox(
                                              width: _width * 0.02,
                                            ),
                                            item['requestBool'] == false ?
                                            ElevatedButton(
                                                onPressed: () async {
                                                  setState(() {
                                                    model.chengebool(true, item['id']);
                                                    item['requestBool'] = true;
                                                  });
                                                },
                                                child: Align(
                                                    alignment: Alignment(0, -0.2),
                                                    child: Murecho('許可', 15)
                                                ),
                                                style: BlueButtonStyle(_width * 0.2, _height * 0.03)
                                            ):
                                            ElevatedButton(
                                                onPressed: () async {
                                                  setState(() {
                                                    model.chengebool(false, item['id']);
                                                    item['requestBool'] = false;
                                                  });
                                                },
                                                child: Align(
                                                    alignment: Alignment(0, -0.2),
                                                    child: Murecho('解除', 15)
                                                ),
                                                style: BlueReverseButtonStyle(_width * 0.2, _height * 0.03)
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
                    Visibility(
                      visible: model.allowListNullCheck == true,
                      child: Center(
                        child:
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              '${'回答許可が申請されていません'}',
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
                        ),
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