import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/answer/answer_fin_page.dart';
import 'package:qganizer/answer/edit/answer_check_page.dart';
import 'package:qganizer/que/que_subscribe_page.dart';
import 'package:qganizer/room/room_players_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';


class RoomPlayersPage extends StatefulWidget {
  RoomPlayersPage({
    required this.icon,
    required this.homeid,
    required this.roomid,
    required this.myname,
  });
  final String? icon;
  final String? homeid;
  final String? roomid;
  final String? myname;

  @override
  State<RoomPlayersPage> createState() => _RoomPlayersPageState(
    icon: icon,
    homeid: homeid,
    roomid: roomid,
    myname:myname,
  );
}

class _RoomPlayersPageState extends State<RoomPlayersPage> {
  _RoomPlayersPageState({
    required this.icon,
    required this.homeid,
    required this.roomid,
    required this.myname,
  });
  final String? icon;
  final String? homeid;
  final String? roomid;
  final String? myname;


  DateTime nowtime = DateTime.now();
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<RoomPlayersModel>(
      create:(_) => RoomPlayersModel(
          homeid: homeid, roomid: roomid)..initializeData(),
      child: Consumer<RoomPlayersModel>(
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

            final reloadCallback = () {
              setState(() {
                model.getNowTime();
                model.startLimitCount = 4;
                model.reFetchListBool = true;
                model.list.clear();
                model.initializeData();
              });
            };

            return Stack(
              children: [
                Stack(
                  children: [
                    DefaultTabController(
                      length: 3,
                      child: Scaffold(
                        appBar: AppBar(
                          iconTheme: IconThemeData(color: Colors.white),
                          backgroundColor: Color.fromRGBO(131, 6, 255, 1),
                          title: Text(
                            textAlign: TextAlign.center,
                            '${model.roomname}',
                            style: TextStyle(
                              fontFamily: 'Murecho',//カスタムフォント
                              fontWeight: FontWeight.w400,
                              fontSize: 20,
                              color: Colors.white,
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
                                        //主催者
                                        Text(
                                          textAlign: TextAlign.center,
                                          '主催者',
                                          style: TextStyle(
                                            fontFamily: 'Murecho',//カスタムフォント
                                            fontWeight: FontWeight.w400,
                                            fontSize: 15,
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
                                                fontSize: 15,
                                              ),
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          height: _height * 0.02,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ];
                          },
                          body:
                          Center(
                              child: SingleChildScrollView(
                                child: Stack(
                                  children: [
                                    Column(
                                      children: [
                                        ListView.builder(
                                            shrinkWrap: true,
                                            physics: NeverScrollableScrollPhysics(),
                                            itemCount: model.list.length,
                                            itemBuilder: (BuildContext context, int index) {
                                              var item = model.list[index];
                                              if (model.list.isEmpty) {
                                                if (model.isLoading) {
                                                  return Container(
                                                    color: Colors.white,
                                                    child: const Center(child: CircularProgressIndicator()),
                                                  );
                                                } else {
                                                  return Container(
                                                    color: Colors.white,
                                                    child: const Center(child: Text('イベントを作成しましょう')),
                                                  );
                                                }
                                              }else if(model.queListNullCheck == true){
                                                return Center(
                                                  child:
                                                  Column(
                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                    children: [
                                                      Text(
                                                        overflow: TextOverflow.ellipsis,
                                                        textAlign: TextAlign.center,
                                                        '${'右下のアイコンから\nイベントを作成しましょう'}',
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
                                                  _buildEventItem(item, model, reloadCallback),
                                                  SizedBox(height: _height * 0.02,)
                                                ],
                                              );
                                            }
                                        ),
                                        Visibility(
                                          visible:model.dataCount != model.list.length
                                              && model.dataCount != null && model.list.isNotEmpty,
                                          child: Column(
                                            children: [
                                              TextButton(
                                                onPressed:(){
                                                  setState(() {
                                                    model.fetchReQueList();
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
                                    Visibility(
                                      visible: model.queListNullCheck == true,
                                      child: Center(
                                        child:
                                        Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              overflow: TextOverflow.ellipsis,
                                              textAlign: TextAlign.center,
                                              '${'作成されたイベントがありません'}',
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
                              )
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
                                      alignment: const Alignment(0, -0.2),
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
                  ],
                ),
                if(model.isLoading)
                  Container(
                    color: Colors.white,
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
              ],
            );
          }
      ),
    );
  }

  Widget _buildEventItem(Map<String, dynamic> item, RoomPlayersModel model, VoidCallback reloadCallback) {
    final nowtime = DateTime.now();

    if (item['startTime'] != item['endTime']) {
      if (item['endTime'].toDate().isAfter(nowtime)) {
        if (item['newOrNow'] == 'now') {
          return _buildQNowEventItem(item, model, reloadCallback);
        } else {
          return _buildQNewEventItem(item, model, reloadCallback);
        }
      } else {
        if (item['fin'] != true) {
          return _buildQFinAnswerEventItem(item, model, reloadCallback);
        } else {
          return _buildQFinEventItem(item, model, reloadCallback);
        }
      }
    } else {
      if (item['finhand'] != true) {
        if (item['newOrNow'] == 'now') {
          return _buildQNowEventItem(item, model, reloadCallback);
        } else {
          return _buildQNewEventItem(item, model, reloadCallback);
        }
      } else {
        if (item['fin'] != true) {
          return _buildQFinAnswerEventItem(item, model, reloadCallback);
        } else {
          return _buildQFinEventItem(item, model, reloadCallback);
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
            const Text(
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              'このルームは削除されました',
              style: TextStyle(
                color: Colors.black38,
                fontFamily: 'Murecho',
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
            SizedBox(height: height * 0.03),
            ElevatedButton(
              child: Align(
                alignment: const Alignment(0, -0.2),
                child: Murecho('戻る', 20),
              ),
              onPressed: () async {
                if (Navigator.canPop(context)) {
                  Navigator.of(context).pop();
                }
              },
              style: BlackButtonStyle(width * 0.45, height * 0.07),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQNowEventItem(Map<String, dynamic> item, RoomPlayersModel model, VoidCallback reloadCallback) {
    return  QNowEvent(
      icon: item['icon'],
      peopleLimit: item['peopleLimit'],
      peopleCount: item['peopleCount'],
      myid: homeid!,
      roomid: roomid!,
      queid: item['id'],
      title: item['title'],
      sub: item['sub'],
      startTime:item['startTime'],
      timeLimit: item['endTime'],
      finhand: item['finhand'],
      qCount: item['queCount'],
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
                peopleLimit: item['peopleLimit'],
                peopleCount: item['peopleCount'],
                myid:  homeid!,
                roomid:roomid!,
                queid: item['id'],
                finhand: item['finhand'],
                quepassword: item['quepassword'],),
            ));
        reloadCallback();
      },
      date: item['date'],
      fin: item['fin'],);
  }

  Widget _buildQNewEventItem(Map<String, dynamic> item, RoomPlayersModel model, VoidCallback reloadCallback) {
    return QNewEvent(
      now: model.now,
      icon: item['icon'],
      peopleLimit: item['peopleLimit'],
      peopleCount: item['peopleCount'],
      myid: homeid!,
      roomid:roomid!,
      queid: item['id'],
      title: item['title'],
      startTime: item['startTime'],
      timeLimit: item['endTime'],
      finhand :item['finhand'],
      qCount: item['queCount'],
      onPressed: () async{
        await Navigator.of(context).push(
            MaterialPageRoute(
              settings: RouteSettings(name: '/QueSubscribePage'),
              builder: (context) => QueSubscribePage(
                title:item['title'],
                sub:item['sub'],
                queCount: item['queCount'],
                startTime: item['startTime'],
                timeLimit: item['endTime'],
                peopleLimit: item['peopleLimit'],
                peopleCount: item['peopleCount'],
                myid: homeid!,
                roomid: roomid!,
                queid: item['id'],
                quepassword: item['quepassword'],
                delete: item['delete'],),
            ));
        reloadCallback();
      },
      sub: item['sub'],
      date: item['date'],
      fin: item['fin'],);
  }

  Widget _buildQFinAnswerEventItem(Map<String, dynamic> item, RoomPlayersModel model, VoidCallback reloadCallback) {
    return QFinAnswerEvent(
      icon: item['icon'],
      peopleLimit: item['peopleLimit'],
      peopleCount: item['peopleCount'],
      myid: homeid!,
      roomid: roomid!,
      queid: item['id'],
      title: item['title'],
      sub: item['sub'],
      startTime: item['startTime'],
      timeLimit: item['endTime'],
      openlimit: model.openlimit,
      qCount: item['queCount'],
      finhand: item['finhand'],
      date: item['date'], fin: item['fin'],
      cancel: item['cancel'],
    );
  }

  Widget _buildQFinEventItem(Map<String, dynamic> item, RoomPlayersModel model, VoidCallback reloadCallback) {
    return QFinEvent(
      icon: item['icon'],
      peopleLimit: item['peopleLimit'],
      peopleCount: item['peopleCount'],
      myid: homeid!,
      roomid: roomid!,
      queid: item['id'],
      title: item['title'],
      sub: item['sub'],
      startTime: item['startTime'],
      timeLimit: item['endTime'],
      queCount: item['queCount'],
      finhand: item['finhand'],
      timeset: item['timeset'],
      date: item['date'],
      fin: item['fin'],
      onPressed: () async{
        await Navigator.of(context).push(
            MaterialPageRoute(
              settings: RouteSettings(name: '/ AnswerFinPage'),
              builder: (context) =>  AnswerFinPage(
                myid:homeid!,
                roomid: roomid!,
                queid: item['id'],
                title: item['title'],
                sub: item['sub'],
                timeLimit: item['endTime'],
                timeset: item['timeset'],
                startTime: item['startTime'],
              ),
            )
        );
        reloadCallback();
      },);
  }
}