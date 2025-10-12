import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/my/my_home_page.dart';
import 'package:qganizer/my/player_home_page.dart';
import 'package:qganizer/search/search_home_page.dart';
import 'package:qganizer/setting_page.dart';
import 'package:qganizer/start/start_home_model.dart';

class StartHomePage extends StatefulWidget {
  
  @override
  State<StartHomePage> createState() => _StartHomePageState();

}

class _StartHomePageState extends State<StartHomePage> {
  String myuid = FirebaseAuth.instance.currentUser!.uid;
  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<StartHomeModel>(
      create: (_) => StartHomeModel()..fetchUser(),
      child: Consumer<StartHomeModel>(
        builder:  (context, model, child) {
          return Scaffold(
            appBar: AppBar(
              elevation: 0,
              iconTheme: const IconThemeData(
                  size: 40  //アイコンの大きさ
              ),
              backgroundColor: Colors.white,
              automaticallyImplyLeading: false,
              leading: IconButton(
                icon: const Icon(
                  Icons.settings,
                  color: Colors.black,
                ),
                onPressed:  (){
                  pushScreen<dynamic>(
                    context,
                    screen: SettingPage(pushId: model.pushId!,),
                    withNavBar: false,
                  );
                },
              ),
              title: SizedBox(
                width: width * 0.15,
                height: height * 0.15,
                child: Image.asset('images/qganizer_logo.png',
                  fit: BoxFit.contain,
                ),
              ),
              centerTitle: true,
              actions: [
                IconButton(
                  icon: const Icon(
                    Icons.search,
                    color: Colors.black,
                  ),
                  onPressed: ()async{
                    await Navigator.push(
                        context,
                        MaterialPageRoute(
                          settings: const RouteSettings(name: '/SearchHomePage'),
                          builder: (BuildContext context) => SearchHomePage(
                            pushId: model.pushId!,
                          ),
                        )
                    );
                    model.deleteList();
                    setState(() {
                      model.fetchUserList();
                    });
                  },
                )
              ],
            ),
            body: Stack(
              children: [
                SingleChildScrollView(
                  child:  Column(
                      children: [
                        ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: model.list.length,
                          itemBuilder: (BuildContext context, int index) {
                            var item = model.list[index];
                            return Consumer<StartHomeModel>(
                                builder: (context, model2, child) {
                                return Visibility(
                                   visible: item['date'] != null,
                                  child: Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: ElevatedButton(
                                            onPressed: () async {
                                              await Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    settings: item['id'] == myuid ?
                                                    const RouteSettings(name: '/MyHomePage') :
                                                    const RouteSettings(name: '/PlayerHomePage'),
                                                    builder: (context) =>
                                                    item['id'] == myuid ?
                                                    MyHomePage(pushId: model.pushId!,) :
                                                    PlayerHomePage(pushId: model.pushId!,id:item['id'],idList: [],),
                                                  )
                                              );
                                              setState(() {
                                                model.deleteList();
                                                model.fetchUserList();
                                              });
                                            },
                                            style: ElevatedButton.styleFrom(
                                              elevation: 9,
                                              foregroundColor: Colors.black, // 文字色変更
                                              backgroundColor: Colors.white, // 背景色変更
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(15), // 角丸設定
                                              ),
                                              side:
                                                  BorderSide(
                                                    width: 2.0,
                                                    color:
                                                    item['allow'] == true ?
                                                    item['massegeType'] == 'rank' ?
                                                    Color.fromRGBO(190, 2, 255, 1) :
                                                    Color.fromRGBO(36, 7, 255, 1):
                                                    item['massegeType'] == 'rank' ?
                                                    Color.fromRGBO(190, 2, 255, 1) :
                                                    item['massegeType'] == 'room' ?
                                                    Color.fromRGBO(131, 6, 255, 1):
                                                    Color.fromRGBO(36, 7, 255, 1),
                                                  ),
                                            ),
                                            child: Padding(
                                              padding:const EdgeInsets.symmetric(vertical: 8),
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
                                                        backgroundImage: NetworkImage('${item['icon']}'),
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
                                                    width: width * 0.02,
                                                  ),
                                                  //テキスト　ネーム　アイディー
                                                  SizedBox(
                                                    width: width * 0.6,
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text(
                                                          overflow: TextOverflow.ellipsis,
                                                          textAlign: TextAlign.left,
                                                         '${item['name']}',
                                                          style: const TextStyle(
                                                            fontFamily: 'Murecho',//カスタムフォント
                                                            fontWeight: FontWeight.w400,
                                                            fontSize: 15,
                                                          ),
                                                        ),
                                                        Text(
                                                          overflow: TextOverflow.ellipsis,
                                                          textAlign: TextAlign.left,
                                                          '${item['username']}',
                                                          style: const TextStyle(
                                                            fontFamily: 'Murecho',//カスタムフォント
                                                            fontWeight: FontWeight.w400,
                                                            fontSize: 15,
                                                          ),
                                                        ),
                                                        SizedBox(
                                                          height: height * 0.01,
                                                        ),
                                                        Text(
                                                          textAlign: TextAlign.left,
                                                          '${item['massege'] != null && item['massege'] != '' ? item['massege'] : item['queMassege']}',
                                                          style: const TextStyle(
                                                            fontFamily: 'Murecho',//カスタムフォント
                                                            fontWeight: FontWeight.w400,
                                                            fontSize: 15,
                                                          ),
                                                        ),
                                                        SizedBox(
                                                          height: height * 0.01,
                                                        ),
                                                        Align(
                                                          alignment: Alignment.centerRight,
                                                          child: Text(
                                                            overflow: TextOverflow.ellipsis,
                                                            textAlign: TextAlign.right,
                                                            '${item['date']}更新',
                                                            style: const TextStyle(
                                                              fontFamily: 'Murecho',//カスタムフォント
                                                              fontWeight: FontWeight.w400,
                                                              fontSize: 15,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                );
                              }
                            );
                          }
                          ),
                        Visibility(
                        visible:model.dataCount != model.list.length && model.list != null && model.list.isNotEmpty,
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
                              height: height * 0.02,
                            )
                          ],
                        ),
                      ),
                        SizedBox(
                          height: height * 0.1,
                        )
                      ],

                  ),
                ),
                Column(
                  children: [
                    Expanded(child: SizedBox()),
                    Row(
                      verticalDirection: VerticalDirection.up,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Expanded(child: SizedBox()),
                        Container(
                          child: FloatingActionButton(
                            backgroundColor:Color.fromRGBO(190, 2, 255, 1),
                            heroTag:'add',
                            onPressed: () async {
                              Navigator.of(context).push(MaterialPageRoute(
                                settings: RouteSettings(name: '/MyHomePage'),
                                builder: (context) => MyHomePage(pushId: model.pushId!,),
                              ));
                            },
                            tooltip:'Increment',
                            child:   Icon(
                              Icons.account_circle,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: width * 0.02,
                        ),
                      ],
                    ),
                    SizedBox(
                      height: height * 0.1,
                    )
                  ],
                ),
                Consumer<StartHomeModel>(
                    builder: (context, model2, child) {
                    return Visibility(
                      visible: model2.deleteIdList.isEmpty && model.isLoading != true,
                      child: Center(
                        child:
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              '${'右上のアイコンからユーザーを検索して\nチェックしてみよう'}',
                              style: const TextStyle(
                                color: Colors.black38,
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                            SizedBox(
                              height: height * 0.02,
                            )
                          ],
                        ),
                      ),
                    );
                  }
                )
              ],
            ),
          );
        }
      ),
    );
  }
}