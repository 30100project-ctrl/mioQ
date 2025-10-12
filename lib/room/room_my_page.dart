import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/answer/answer_fin_page.dart';
import 'package:qganizer/answer/edit/answer_check_page.dart';
import 'package:qganizer/answer/owner/owner_answer_page.dart';
import 'package:qganizer/rank/rank_make_select_page.dart';
import 'package:qganizer/room/owner/limit/room_owner_limit_page.dart';
import 'package:qganizer/room/owner/spread/room_owner_spread_page.dart';
import 'package:qganizer/room/room_my_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import '../answer/owner/owner_check_page.dart';
import '../que/que_subscribe_page.dart';
import '../stock/stock_event_page.dart';

class RoomMyPage extends StatefulWidget {
  RoomMyPage ({
    required this.pushId,
    required this.icon,
    required this.id,
    required this.myname,
  });
  final int pushId;
  final String? icon;
  final String id;
  final String? myname;
  @override
  State<RoomMyPage> createState() => _RoomMyPageState(
    pushId: pushId,
    icon: icon,
    id: id,
      myname: myname,
  );
}

class _RoomMyPageState extends State<RoomMyPage> {

  _RoomMyPageState ({
    required this.pushId,
    required this.icon,
    required this.id,
    required this.myname,
  });
  final int pushId;
  final String? icon;
  final String id;
  final String? myname;

  final owner = true;
  final uid = FirebaseAuth.instance.currentUser!.uid;

  DateTime nowtime = DateTime.now();

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<RoomMyModel>(
        create:(_) =>RoomMyModel(id: id)..initializeData(),
      child: Consumer<RoomMyModel>(
        builder:  (context, model, child) {
          if (model.isLoading && model.list.isEmpty) { // 初期データロード中
            return Container(
              color: Colors.white,
              child: const Center(child: CircularProgressIndicator()),
            );
          }

          // ルーム削除済み表示
          if (model.delete == true) {
            return _buildRoomDeletedView(context, _width, _height);
          }
          return Stack(
            children: [
              Stack(
                children: [
                  DefaultTabController(
                    length: 3,
                    child: Scaffold(
                      appBar:AppBar(
                        iconTheme: IconThemeData(color: Colors.white),
                            backgroundColor: Color.fromRGBO(131, 6, 255, 1),
                            title: Text(
                              textAlign: TextAlign.center,
                              '${model.roomname}',
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 20,
                                  color: Colors.white
                              ),
                            ),
                            centerTitle: true,
                          ),
                      body: NestedScrollView(
                        headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
                          return <Widget>[
                            SliverList(
                              delegate: SliverChildListDelegate(
                                [
                                  Column(
                                    children: [
                                      SizedBox(height: _height * 0.01,),
                                      Text(
                                        textAlign: TextAlign.center,
                                        '主催者',
                                        style: TextStyle(
                                          fontFamily: 'Murecho',//カスタムフォント
                                          // fontWeight: FontWeight.w400,
                                          // fontSize: 15,
                                        ),
                                      ),
                                      //マイページアイコン
                                      GestureDetector(
                                        child: SizedBox(
                                          height: 90,
                                          width: 90,
                                          child:
                                          icon != '' && icon != null ?
                                          CircleAvatar(
                                            radius: 40,
                                            backgroundColor: Colors.white,
                                            backgroundImage: NetworkImage('${icon!}'),
                                          ) :
                                          Icon(
                                            Icons.account_circle,
                                            color: Colors.grey,
                                            size: 90,
                                          ),
                                        ),
                                        onTap: () async {
                                        },
                                      ),
                                      SizedBox(
                                        height: _height * 0.02,
                                      ),
                                      //説明覧
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 20),
                                        child: Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            '${model.roomsub}',
                                            style: TextStyle(
                                              fontFamily: 'Murecho',//カスタムフォント
                                              fontWeight: FontWeight.w400,
                                              fontSize: 18,
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        height: _height * 0.02,
                                      ),
                                      //利用状況を確認する
                                      Visibility(
                                        visible: model.rankname != null,
                                        child: RankEvent(
                                          pushId: pushId,
                                            myid: uid,
                                            roomid: '${widget.id}',
                                            rankid: '${model.rankid}',
                                            plan: '${model.rankplan}',
                                            rankname: '${model.rankname}',
                                        onPressed: (){
                                          _reloadData(model);
                                        },),
                                      ),
                                      ElevatedButton(
                                        onPressed: ()async{
                                          model.plan == 'リミットプラン' ?
                                          await Navigator.of(context).push(
                                              MaterialPageRoute(
                                                settings: RouteSettings(name: '/RoomOwnerLimitPage'),
                                                builder: (context) => RoomOwnerLimitPage(
                                                  pushId: pushId,
                                                    id: id,
                                                    roomname: '${model.roomname}',
                                                    roomsub: '${model.roomsub}',
                                                    roompassword: '${model.roompassword}',
                                                    openlimit:'${model.openlimit}',
                                                    plan:'${model.plan}',
                                                    queCount: model.queCount,
                                                    queLimit: model.queLimit,
                                                    peopleCount: model.peopleCount,
                                                    peopleLimit: model.peopleLimit,
                                                    cap: model.cap)
                                              )):
                                          await Navigator.of(context).push(
                                              MaterialPageRoute(
                                                settings: RouteSettings(name: '/RoomOwnerSpreadPage'),
                                                builder: (context) => RoomOwnerSpreadPage(
                                                  pushId: pushId,
                                                    id: id,
                                                    roomname: '${model.roomname}',
                                                    roomsub: '${model.roomsub}',
                                                    roompassword: '${model.roompassword}',
                                                    openlimit:'${model.openlimit}',
                                                    plan:'${model.plan}',
                                                    queCount: model.queCount,
                                                    queLimit: model.queLimit,
                                                    peopleCount: model.peopleCount,
                                                    peopleLimit: model.peopleLimit,
                                                    cap: model.cap
                                                ),
                                              ));
                                          setState(() {
                                            _reloadData(model);
                                            if(model.roomname == null){
                                              Navigator.of(context).pop();
                                            }
                                          });
                                          },
                                      child: Murecho('利用状況を確認、編集する', 25),
                                      style: PurpleButtonStyle
                                        (
                                          _width * 0.95, _height  * 0.07),
                                    ),
                                      SizedBox(
                                        height: _height * 0.02,
                                      ),
                                      Visibility(
                                        visible: model.queListNullCheck == true,
                                        child: Center(
                                          child:
                                          Column(

                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              SizedBox(
                                                height: _height * 0.3,
                                              ),
                                              Text(
                                                overflow: TextOverflow.ellipsis,
                                                textAlign: TextAlign.center,
                                                '${'右下のアイコンから\nキューを作成しましょう'}',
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
                                ),
                              ],
                            ),
                            ),
                          ];
                        },
                        body:Stack(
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
                                               if (model.list.isEmpty) { // itemCountが0ならそもそもbuilderは呼ばれない
                                                 // ローディング表示などはListViewの外でハンドリングする方が一般的
                                                 if (model.isLoading) { // isLoading は model.isLoading
                                                   return Container(
                                                     color: Colors.white,
                                                     child: const Center(child: CircularProgressIndicator()),
                                                   );
                                                 } else {
                                                   return Container(
                                                     color: Colors.white,
                                                     child: const Center(child: Text('キューを追加しましょう')),
                                                   );
                                                 }
                                               }else if(model.queListNullCheck == true){
                                                 Center(
                                                   child:
                                                   Column(
                                                     mainAxisAlignment: MainAxisAlignment.center,
                                                     children: [
                                                       Text(
                                                         overflow: TextOverflow.ellipsis,
                                                         textAlign: TextAlign.center,
                                                         '${'右下のアイコンから\nキューを作成しましょう'}',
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
                                                 );
                                               }
                                               return Column(
                                                 children: [
                                                   // ★ _buildEventItem に渡すのは item と model のみ
                                                   _buildEventItem(item, model),
                                                   SizedBox(height: _height * 0.02),
                                                 ],
                                               );
                                             }
                                         ),
                                         Visibility(
                                           visible:
                                           model.dataCount != model.list.length
                                               && model.list.isNotEmpty && model.dataCount != null,
                                           child: Column(
                                             children: [
                                               TextButton(
                                                   onPressed:(){
                                                     setState(() {
                                                       model.fetchReQueList(id);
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
                                           height:  _height * 0.1,
                                         )
                                       ],
                                     ),
                                     ),
                                 ],
                               ),
                      ),
                    ),
                  ),
                  Visibility(
                    visible: model.delete == true,
                    child: Container(
                      height: _height,
                      width: _width,
                      color: Colors.white,
                      child: Center(
                        child:
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              '${'このルームは削除されました'}',
                              style: const TextStyle(
                                color: Colors.black38,
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                            ElevatedButton(
                                child:Align(
                                    alignment: Alignment(0, -0.2),
                                    child: Murecho('戻る', 20)
                                ),
                                onPressed: ()async{
                                  Navigator.of(context).pop();
                                },
                                style: BlackButtonStyle(_width * 0.45 , _height * 0.07)
                            ),
                          ],
                        ),
                      ),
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
                              backgroundColor: Color.fromRGBO(190, 2, 255, 1),
                              heroTag:'rank',
                              onPressed: () async {
                                await pushScreen<dynamic>(
                                  context,
                                  screen: RankMakeSelectPage(
                                      roomname: model.roomname,
                                      openlimit: model.openlimit,
                                      roomid: id),
                                  withNavBar: false,
                                );
                                _reloadData(model);
                              },
                              tooltip: 'Increment',
                              child: Icon(
                                Icons.emoji_events_outlined,
                                color: Colors.white,),
                            ),
                          ),
                          SizedBox(
                            width: _width * 0.02,
                          ),
                          Container(
                            child: FloatingActionButton(
                              backgroundColor: Color.fromRGBO(36, 7, 255, 1),
                              heroTag:'add',
                              onPressed: () async {
                                await showDialog<void>(
                                    context: context,
                                    builder: (context) {
                                      return QueMakeSelectDialog(
                                        pushId:pushId,
                                        openlimit: model.openlimit,
                                        icon: '$icon',
                                        queCount: model.queCount,
                                        queLimit: model.queLimit,
                                        roomname: model.roomname,
                                        id: id,
                                        queList: [],
                                      );
                                    });
                                _reloadData(model);
                              },
                              tooltip: 'Increment',
                              child: Icon(Icons.add,
                                color: Colors.white,),
                            ),
                          ),
                          SizedBox(
                            width: _width * 0.02,
                          ),
                        ],
                      ),
                      SizedBox(
                        height: _height * 0.1,
                      )
                    ],
                  ),
                ],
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
      ),
    );
  }
  Widget _buildEventItem(Map<String, dynamic> item,RoomMyModel model) {
    // itemModel は ChangeNotifierProvider で item ごとに作っている model
    // (model.newOrNow を使うため)

    // この nowtime は build メソッドの最初で定義されているものを使うか、
    // itemModel 内で管理するか検討
    final nowtime = DateTime.now();

    // 条件を整理し、可読性を上げる
      if (item['startTime'] != item['endTime']) {
        if (item['endTime'].toDate().isAfter(nowtime)) {
          if (item['newOrNow'] == 'now') { // 'now' や 'new' は定数化推奨
            return _buildQNowEventItem(item, model);
          } else {
            return _buildQNewEventItem(item, model); // _buildQNewEventItem も同様に作成
          }
        } else { // endTime が過去
          if (item['fin'] != true) {
            return _buildQFinAnswerEventItem(item,model); // 同様に作成
          } else {
            return _buildQFinEventItem(item,model); // 同様に作成
          }
        }
      } else { // startTime == endTime (常に開催中、または即時終了のイベント？)
        if (item['finhand'] != true) {
          if (item['newOrNow'] == 'now') {
            return _buildQNowEventItem(item, model);
          } else {
            return _buildQNewEventItem(item, model);
          }
        } else { // finhand == true
          if (item['fin'] != true) {
            return _buildQFinAnswerEventItem(item,model);
          } else {
            return _buildQFinEventItem(item, model);
          }
        }
      }
  }
  Widget _buildRoomDeletedView(BuildContext context, double width, double height) {
    return Container(
      height: height,
      width: width,
      color: Colors.white,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text( // 'このルームは削除されました' は固定文字列なので const を使用可能
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              'このルームは削除されました', // '${}' は不要
              style: TextStyle(
                color: Colors.black38,
                fontFamily: 'Murecho',
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
            SizedBox(height: height * 0.03), // ボタンとの間に少しスペースを設ける
            ElevatedButton(
              child: const Align( // MurechoがconstならAlignもconstにできる
                alignment: Alignment(0, -0.2),
                child: Text( // 'このルームは削除されました' は固定文字列なので const を使用可能
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  'このルームは削除されました', // '${}' は不要
                  style: TextStyle(
                    color: Colors.black38,
                    fontFamily: 'Murecho',
                    fontWeight: FontWeight.w600,
                    fontSize: 20,
                  ),
                ), // Murechoウィジェット
              ),
              onPressed: () async {
                if (Navigator.canPop(context)) { // popできるか確認
                  Navigator.of(context).pop();
                }
              },
              // BlackButtonStyle はカスタムスタイルと思われます。
              // 実際の定義に合わせてください。
              // 例: style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
              style: BlackButtonStyle(width * 0.45, height * 0.07),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildQNowEventItem(Map<String, dynamic> item, RoomMyModel model) {
    return QNowEvent(
      icon: item['icon'],
      peopleLimit: model.peopleLimit,
      peopleCount: item['peopleCount'],
      myid: uid,
      roomid: widget.id,
      queid: item['id'],
      title: item['title'],
      sub: item['sub'],
      startTime:item['startTime'],
      timeLimit: item['endTime'],
      finhand: item['finhand'],
      qCount: item['queCount'],
      owner: true,
      onPressed: () async{
        await Navigator.of(context).push(
            MaterialPageRoute(
              settings: RouteSettings(name: '/AnswerCheckPage'),
              builder: (context) => AnswerCheckPage(
                queCount: item['queCount'],
                title: item['title'],
                sub: item['sub'],
                startTime:item['startTime'],
                timeLimit: item['endTime'],
                peopleLimit: model.peopleLimit,
                peopleCount: item['peopleCount'],
                myid:  uid,
                roomid:widget.id,
                queid: item['id'],
                finhand: item['finhand'],
                quepassword: item['quepassword'],),
            ));
        setState(() {
          model.getNowTime();
          model.startLimitCount = model.list.length;
          model.reFetchListBool = true;
          model.list.clear();
          model.fetchUser();
          model.fetchQueList(id);
        });
      },
      ownerOnPressed: () async {
        await Navigator.of(context).push(
            MaterialPageRoute(
              settings: RouteSettings(name: '/OwnerCheckPage'),
              builder: (context) => OwnerCheckPage(
                peopleLimit: model.peopleLimit!,
                peopleCount: item['peopleCount'],
                myid: uid,
                roomid: widget.id,
                queid: item['id'],
                title: item['title'],
                sub: item['sub'],
                startTime: item['startTime'],
                timeLimit: item['endTime'],
                finhand: item['finhand'],
                myname: myname,
              ),
            ));
        setState(() {
          model.getNowTime();
          model.startLimitCount = model.list.length;
          model.reFetchListBool = true;
          model.list.clear();
          model.fetchUser();
          model.fetchQueList(id);
        });
      },
      date: item['date'],
      fin: item['fin'],);
  }
  Widget _buildQNewEventItem(Map<String, dynamic> item, RoomMyModel model) {
    return QNewEvent(
      now: model.now,
      icon: item['icon'],
      ownerBool: true,
      peopleLimit: model.peopleLimit,
      peopleCount: item['peopleCount'],
      myid: uid,
      roomid:widget.id,
      queid: item['id'],
      title: item['title'],
      startTime: item['startTime'],
      timeLimit: item['endTime'],
      finhand :item['finhand'],
      qCount: item['queCount'],
      onPressed: () async{
        model.list.remove;
        await Navigator.of(context).push(
            MaterialPageRoute(
              settings: RouteSettings(name: '/QueSubscribePage'),
              builder: (context) => QueSubscribePage(
                title:item['title'],
                sub:item['sub'],
                queCount: item['queCount'],
                startTime: item['startTime'],
                timeLimit: item['endTime'],
                peopleLimit: model.peopleLimit!,
                peopleCount: item['peopleCount'],
                myid: uid,
                roomid: widget.id,
                queid: item['id'],
                quepassword: item['quepassword'],
                delete: item['delete'],
              ),
            ));
        setState(() {
          model.getNowTime();
          model.startLimitCount = model.list.length;
          model.reFetchListBool = true;
          model.list.clear();
          model.fetchUser();
          model.fetchQueList(id);
        });
      },
      ownerOnPressed:() async {
        await Navigator.of(context).push(
            MaterialPageRoute(
              settings: RouteSettings(name: '/OwnerCheckPage'),
              builder: (context) => OwnerCheckPage(
                peopleLimit: model.peopleLimit,
                peopleCount: item['peopleCount'],
                myid: uid,
                roomid: widget.id,
                queid: item['id'],
                title: item['title'],
                sub: item['sub'],
                startTime: item['startTime'],
                timeLimit: item['endTime'],
                finhand: item['finhand'],
                myname: myname,
              ),
            ));
        setState(() {
          model.getNowTime();
          model.startLimitCount = model.list.length;
          model.list.clear();
          model.fetchUser();
          model.fetchQueList(id);
        });
      },
      sub: item['sub'],
      date: item['date'],
      fin: item['fin'],);
  }
  Widget _buildQFinAnswerEventItem(Map<String, dynamic> item, RoomMyModel model) {
    return QFinAnswerEvent(
      icon: item['icon'],
      peopleLimit: model.peopleLimit,
      peopleCount: item['peopleCount'],
      myid: uid,
      roomid: widget.id,
      queid: item['id'],
      title: item['title'],
      sub: item['sub'],
      startTime: item['startTime'],
      timeLimit: item['endTime'],
      openlimit: model.openlimit,
      qCount: item['queCount'],
      finhand: item['finhand'],
      owner:  true, date: item['date'], fin: item['fin'],
      cancel: item['cancel'],
      ownerOnPressed1: () async {
        model.list.remove;
        await Navigator.of(context).push(
            MaterialPageRoute(
              settings: RouteSettings(name: '/OwnerAnswerPage'),
              builder: (context) => OwnerAnswerPage(
                title:item['title'],
                queCount: item['queCount'],
                myid: uid,
                roomid: widget.id,
                queid: item['id'],
                cancel: item['cancel'],
                roomname: model.roomname,
                openlimit: model.openlimit,
                myname: widget.myname,
              ),
            ));
        setState(() {
          model.getNowTime();
          model.startLimitCount = model.list.length;
          model.list.clear();
          model.fetchUser();
          model.fetchQueList(id);
        });
      },
      ownerOnPressed2: () async {
        await Navigator.of(context).push(
            MaterialPageRoute(
              settings: RouteSettings(name: '/OwnerCheckPage'),
              builder: (context) => OwnerCheckPage(
                peopleLimit: model.peopleLimit,
                peopleCount: item['peopleCount'],
                myid: uid,
                roomid: widget.id,
                queid: item['id'],
                title: item['title'],
                sub: item['sub'],
                startTime: item['startTime'],
                timeLimit: item['endTime'],
                finhand: item['finhand'],
                myname: myname,
              ),
            ));
        setState(() {
          model.getNowTime();
          model.startLimitCount = model.list.length;
          model.list.clear();
          model.fetchUser();
          model.fetchQueList(id);
        });
      },
    );
  }
  Widget _buildQFinEventItem(Map<String, dynamic> item, RoomMyModel model) {
    return QFinEvent(
      icon: item['icon'],
      peopleLimit: model.peopleLimit!,
      peopleCount: item['peopleCount'],
      myid: uid,
      roomid: widget.id,
      queid: item['id'],
      title: item['title'],
      sub: item['sub'],
      startTime: item['startTime'],
      timeLimit: item['endTime'],
      queCount: item['queCount'],
      finhand: item['finhand'],
      owner: true,
      timeset: item['timeset'],
      date: item['date'],
      fin: item['fin'],
      onPressed1: () async {
        await Navigator.of(context).push(
            MaterialPageRoute(
              settings: RouteSettings(name: '/OwnerCheckPage'),
              builder: (context) => OwnerCheckPage(
                peopleLimit: model.peopleLimit,
                peopleCount: item['peopleCount'],
                myid: uid,
                roomid: widget.id,
                queid: item['id'],
                title: item['title'],
                sub: item['sub'],
                startTime: item['startTime'],
                timeLimit: item['endTime'],
                finhand: item['finhand'],
                myname: myname,
              ),

            ));
        setState(() {
          model.getNowTime();
          model.startLimitCount = model.list.length;
          model.list.clear();
          model.fetchUser();
          model.fetchQueList(id);
        });
      },
      onPressed2: () async{
        await Navigator.of(context).push(
            MaterialPageRoute(
              settings: RouteSettings(name: '/AnswerFinPage'),
              builder: (context) => AnswerFinPage(
                myid: uid,
                roomid: widget.id,
                queid: item['id'],
                title: item['title'],
                sub: item['sub'],
                timeLimit: item['endTime'],
                owner: true,
                timeset: item['timeset'],
                startTime: item['startTime'],
              ),
            ));
        setState(() {
          model.getNowTime();
          model.startLimitCount = model.list.length;
          model.list.clear();
          model.fetchUser();
          model.fetchQueList(id);
        });
      },);
  }

// ページ遷移後のデータ再読み込み処理を共通化
  void _reloadData(RoomMyModel model) {
    // model2 は itemBuilder 内の model なので、適切に渡す必要がある
    // もし model1 と model2 が実質的に同じものを参照しているのであれば、一つで良い
    setState(() {
      model.startLimitCount = model.list.length; // このロジックもmodel内に移せるか検討
      model.reFetchListBool = true;
      model.list.clear();
      model.initializeData();
    });
  }
}

//SliverPersistentHeaderDelegateを継承したTabBarを作る
class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  const _StickyTabBarDelegate({required this.tabBar});

  final TabBar tabBar;

  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
      BuildContext context,
      double shrinkOffset,
      bool overlapsContent,
      ) {
    return Container(
      color: Colors.white,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(_StickyTabBarDelegate oldDelegate) {
    return tabBar != oldDelegate.tabBar;
  }
}