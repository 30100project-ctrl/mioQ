import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/answer/answer_fin_page.dart';
import 'package:qganizer/answer/edit/answer_owner_check_page.dart';
import 'package:qganizer/answer/owner/owner_answer_page.dart';
import 'package:qganizer/answer/owner_answer_fin_page.dart';
import 'package:qganizer/que/owner_que_subscribe_page.dart';
import 'package:qganizer/rank/rank_make_select_page.dart';
import 'package:qganizer/room/owner/limit/room_owner_limit_page.dart';
import 'package:qganizer/room/owner/spread/room_owner_spread_page.dart';
import 'package:qganizer/room/room_my_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import '../answer/owner/owner_check_page.dart';
import '../que/que_subscribe_page.dart';
import '../stock/stock_event_page.dart';

class RoomMyPage extends StatefulWidget {
  const RoomMyPage ({
    super.key,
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
  State<RoomMyPage> createState() => _RoomMyPageState();
}

class _RoomMyPageState extends State<RoomMyPage> with WidgetsBindingObserver {

  final owner = true;
  final uid = FirebaseAuth.instance.currentUser!.uid;

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    return ChangeNotifierProvider<RoomMyModel>(
      create:(_) => RoomMyModel(id: widget.id)..initializeData(),
      child: Consumer<RoomMyModel>(
          builder:  (context, model, child) {
            if (model.isLoading && model.list.isEmpty) {
              return Container(
                color: Colors.white,
                child: const Center(child: CircularProgressIndicator()),
              );
            }

            if (model.delete == true) {
              return _buildRoomDeletedView(context, _width, _height);
            }

            // データ更新用コールバック
            final reloadCallback = () => model.initializeData();

            return Stack(
              children: [
                DefaultTabController(
                  length: 3,
                  child: Scaffold(
                    appBar: AppBar(
                      iconTheme: const IconThemeData(color: Colors.white),
                      backgroundColor: const Color.fromRGBO(131, 6, 255, 1),
                      title: Text(
                        model.roomname ?? '読み込み中...',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontFamily: 'Murecho',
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
                                    SizedBox(height: _height * 0.01),
                                    const Text(
                                      '主催者',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontFamily: 'Murecho'),
                                    ),
                                    GestureDetector(
                                      child: SizedBox(
                                        height: 90,
                                        width: 90,
                                        child: widget.icon != '' && widget.icon != null
                                            ? CircleAvatar(
                                          radius: 40,
                                          backgroundColor: Colors.white,
                                          backgroundImage: NetworkImage('${widget.icon}'),
                                        )
                                            : const Icon(Icons.account_circle, color: Colors.grey, size: 90),
                                      ),
                                      onTap: () {},
                                    ),
                                    SizedBox(height: _height * 0.02),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 20),
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          model.roomsub ?? '',
                                          style: const TextStyle(
                                            fontFamily: 'Murecho',
                                            fontWeight: FontWeight.w400,
                                            fontSize: 18,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: _height * 0.02),
                                    Visibility(
                                      visible: model.rankname != null,
                                      child: RankEvent(
                                        pushId: widget.pushId,
                                        myid: uid,
                                        roomid: widget.id,
                                        rankid: '${model.rankid}',
                                        plan: '${model.rankplan}',
                                        rankname: '${model.rankname}',
                                        onPressed: () => reloadCallback(),
                                      ),
                                    ),
                                    ElevatedButton(
                                      onPressed: () async {
                                        await Navigator.of(context).push(
                                            MaterialPageRoute(
                                              settings: model.plan == 'リミットプラン'
                                                  ? const RouteSettings(name: '/RoomOwnerLimitPage')
                                                  : const RouteSettings(name: '/RoomOwnerSpreadPage'),
                                              builder: (context) => model.plan == 'リミットプラン'
                                                  ? RoomOwnerLimitPage(
                                                  pushId: widget.pushId,
                                                  id: widget.id,
                                                  roomname: '${model.roomname}',
                                                  roomsub: '${model.roomsub}',
                                                  roompassword: '${model.roompassword}',
                                                  openlimit: '${model.openlimit}',
                                                  plan: '${model.plan}',
                                                  queCount: model.queCount,
                                                  queLimit: model.queLimit,
                                                  peopleCount: model.peopleCount,
                                                  peopleLimit: model.peopleLimit,
                                                  cap: model.cap)
                                                  : RoomOwnerSpreadPage(
                                                  pushId: widget.pushId,
                                                  id: widget.id,
                                                  roomname: '${model.roomname}',
                                                  roomsub: '${model.roomsub}',
                                                  roompassword: '${model.roompassword}',
                                                  openlimit: '${model.openlimit}',
                                                  plan: '${model.plan}',
                                                  queCount: model.queCount,
                                                  queLimit: model.queLimit,
                                                  peopleCount: model.peopleCount,
                                                  peopleLimit: model.peopleLimit,
                                                  cap: model.cap),
                                            ));
                                        reloadCallback();
                                      },
                                      style: PurpleButtonStyle(_width * 0.95, _height * 0.07),
                                      child: Murecho('利用状況を確認、編集する', 25),
                                    ),
                                    SizedBox(height: _height * 0.02),
                                    Visibility(
                                      visible: model.queListNullCheck == true,
                                      child: Center(
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            SizedBox(height: _height * 0.1),
                                            const Text(
                                              '右下のアイコンから\nイベントを作成しましょう',
                                              textAlign: TextAlign.center,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: Colors.black38,
                                                fontFamily: 'Murecho',
                                                fontWeight: FontWeight.w600,
                                                fontSize: 15,
                                              ),
                                            ),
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
                      body: RefreshIndicator(
                        onRefresh: () async => await model.initializeData(),
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: Column(
                            children: [
                              ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: model.list.length,
                                  itemBuilder: (BuildContext context, int index) {
                                    var item = model.list[index];
                                    return Column(
                                      children: [
                                        _buildEventItem(item, model, reloadCallback),
                                        SizedBox(height: _height * 0.02),
                                      ],
                                    );
                                  }
                              ),
                              Visibility(
                                visible: model.dataCount != model.list.length && model.list.isNotEmpty && model.dataCount != null,
                                child: TextButton(
                                  onPressed: () => model.fetchReQueList(widget.id),
                                  child: const Text(
                                    'さらに読み込む',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: 'Murecho',
                                      fontWeight: FontWeight.w400,
                                      fontSize: 20,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: _height * 0.1)
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // FloatingActionButtons
                Positioned(
                  right: _width * 0.02,
                  bottom: _height * 0.1,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FloatingActionButton(
                        backgroundColor: const Color.fromRGBO(190, 2, 255, 1),
                        heroTag: 'rank',
                        onPressed: () async {
                          await pushScreen<dynamic>(
                            context,
                            screen: RankMakeSelectPage(
                                roomname: model.roomname,
                                openlimit: model.openlimit,
                                roomid: widget.id),
                            withNavBar: false,
                          );
                          reloadCallback();
                        },
                        child: const Icon(Icons.emoji_events_outlined, color: Colors.white),
                      ),
                      SizedBox(width: _width * 0.02),
                      FloatingActionButton(
                        backgroundColor: const Color.fromRGBO(36, 7, 255, 1),
                        heroTag: 'add',
                        onPressed: () async {
                          await showDialog<void>(
                              context: context,
                              builder: (context) {
                                return QueMakeSelectDialog(
                                  pushId: widget.pushId,
                                  openlimit: model.openlimit,
                                  icon: '${widget.icon}',
                                  queCount: model.queCount,
                                  queLimit: model.queLimit,
                                  roomname: model.roomname,
                                  id: widget.id,
                                  queList: [],
                                );
                              });
                          reloadCallback();
                        },
                        child: const Icon(Icons.add, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                if(model.isLoading && model.list.isEmpty)
                  Container(
                    color: Colors.black.withOpacity(0.3),
                    child: const Center(child: CircularProgressIndicator()),
                  ),
              ],
            );
          }
      ),
    );
  }

  Widget _buildEventItem(Map<String, dynamic> item, RoomMyModel model, VoidCallback reloadCallback) {
    final nowtime = DateTime.now();
    final endTime = (item['endTime'] as Timestamp?)?.toDate();
    final startTime = (item['startTime'] as Timestamp?)?.toDate();

    if (startTime != null && endTime != null && !startTime.isAtSameMomentAs(endTime)) {
      if (endTime.isAfter(nowtime)) {
        return item['newOrNow'] == 'now'
            ? _buildQNowEventItem(item, model, reloadCallback)
            : _buildQNewEventItem(item, model, reloadCallback);
      } else {
        return item['fin'] != true
            ? _buildQFinAnswerEventItem(item, model, reloadCallback)
            : _buildQFinEventItem(item, model, reloadCallback);
      }
    } else {
      if (item['finhand'] != true) {
        return item['newOrNow'] == 'now'
            ? _buildQNowEventItem(item, model, reloadCallback)
            : _buildQNewEventItem(item, model, reloadCallback);
      } else {
        return item['fin'] != true
            ? _buildQFinAnswerEventItem(item, model, reloadCallback)
            : _buildQFinEventItem(item, model, reloadCallback);
      }
    }
  }

  Widget _buildRoomDeletedView(BuildContext context, double width, double height) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color.fromRGBO(131, 6, 255, 1),
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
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
              style: BlackButtonStyle(width * 0.45, height * 0.07),
              onPressed: () {
                if (Navigator.canPop(context)) Navigator.of(context).pop();
              },
              child: Murecho('戻る', 20),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQNowEventItem(Map<String, dynamic> item, RoomMyModel model, VoidCallback reloadCallback) {
    return QNowOwnerEvent(
      icon: item['icon'],
      peopleLimit: item['peopleLimit'],
      peopleCount: item['peopleCount'],
      myid: uid,
      roomid: widget.id,
      queid: item['id'],
      title: item['title'],
      sub: item['sub'],
      startTime: item['startTime'],
      timeLimit: item['endTime'],
      finhand: item['finhand'],
      qCount: item['queCount'],
      onPressed: () async {
        // ★修正点：戻り値を待機
        final success = await Navigator.of(context).push<bool>(
            MaterialPageRoute(
              settings: const RouteSettings(name: '/AnswerOwnerCheckPage'),
              builder: (context) => AnswerOwnerCheckPage(
                queCount: item['queCount'],
                title: item['title'],
                sub: item['sub'],
                startTime:item['startTime'],
                timeLimit: item['endTime'],
                peopleLimit: item['peopleLimit'],
                peopleCount: item['peopleCount'],
                myid: uid,
                roomid: widget.id,
                queid: item['id'],
                finhand: item['finhand'],
                quepassword: item['quepassword'],),
            ));
        // successがtrueでもそうでなくても、戻ってきたらリロードして最新状態を反映
        reloadCallback();
      },
      ownerOnPressed: () async {
        await Navigator.of(context).push(
            MaterialPageRoute(
              settings: const RouteSettings(name: '/OwnerCheckPage'),
              builder: (context) => OwnerCheckPage(
                peopleLimit: item['peopleLimit'],
                peopleCount: item['peopleCount'],
                myid: uid,
                roomid: widget.id,
                queid: item['id'],
                title: item['title'],
                sub: item['sub'],
                startTime: item['startTime'],
                timeLimit: item['endTime'],
                finhand: item['finhand'],
                myname: widget.myname,
              ),
            ));
        reloadCallback();
      },
      date: item['date'],
      fin: item['fin'],);
  }

  Widget _buildQNewEventItem(Map<String, dynamic> item, RoomMyModel model, VoidCallback reloadCallback) {
    return QNewOwnerEvent(
      now: model.now,
      icon: item['icon'],
      ownerBool: true,
      peopleLimit: item['peopleLimit'],
      peopleCount: item['peopleCount'],
      myid: uid,
      roomid: widget.id,
      queid: item['id'],
      title: item['title'],
      startTime: item['startTime'],
      timeLimit: item['endTime'],
      finhand: item['finhand'],
      qCount: item['queCount'],
      onPressed: () async {
        // ★修正点：OwnerQueSubscribePage からのバトンを受け取る
        final success = await Navigator.of(context).push<bool>(
            MaterialPageRoute(
              settings: const RouteSettings(name: '/OwnerQueSubscribePage'),
              builder: (context) => OwnerQueSubscribePage(
                title: item['title'],
                sub: item['sub'],
                queCount: item['queCount'],
                startTime: item['startTime'],
                timeLimit: item['endTime'],
                peopleLimit: item['peopleLimit'] ?? 0,
                peopleCount: item['peopleCount'],
                myid: uid,
                roomid: widget.id,
                queid: item['id'],
                quepassword: item['quepassword'],
                delete: item['delete'],
              ),
            ));
        // 回答が完了して戻ってきた際、即座にリストを更新する
        reloadCallback();
      },
      ownerOnPressed:() async {
        await Navigator.of(context).push(
            MaterialPageRoute(
              settings: const RouteSettings(name: '/OwnerCheckPage'),
              builder: (context) => OwnerCheckPage(
                peopleLimit: item['peopleLimit'],
                peopleCount: item['peopleCount'],
                myid: uid,
                roomid: widget.id,
                queid: item['id'],
                title: item['title'],
                sub: item['sub'],
                startTime: item['startTime'],
                timeLimit: item['endTime'],
                finhand: item['finhand'],
                myname: widget.myname,
              ),
            ));
        reloadCallback();
      },
      sub: item['sub'],
      date: item['date'],
      fin: item['fin'],);
  }

  Widget _buildQFinAnswerEventItem(Map<String, dynamic> item, RoomMyModel model, VoidCallback reloadCallback) {
    return QFinAnswerOwnerEvent(
      icon: item['icon'],
      peopleLimit: item['peopleLimit'],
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
      date: item['date'],
      fin: item['fin'],
      cancel: item['cancel'],
      ownerOnPressed1: () async {
        await Navigator.of(context).push(
            MaterialPageRoute(
              settings: const RouteSettings(name: '/OwnerAnswerPage'),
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
        reloadCallback();
      },
      ownerOnPressed2: () async {
        await Navigator.of(context).push(
            MaterialPageRoute(
              settings: const RouteSettings(name: '/OwnerCheckPage'),
              builder: (context) => OwnerCheckPage(
                peopleLimit: item['peopleLimit'],
                peopleCount: item['peopleCount'],
                myid: uid,
                roomid: widget.id,
                queid: item['id'],
                title: item['title'],
                sub: item['sub'],
                startTime: item['startTime'],
                timeLimit: item['endTime'],
                finhand: item['finhand'],
                myname: widget.myname,
              ),
            ));
        reloadCallback();
      },
    );
  }

  Widget _buildQFinEventItem(Map<String, dynamic> item, RoomMyModel model, VoidCallback reloadCallback) {
    return QFinOwnerEvent(
      icon: item['icon'],
      peopleLimit: item['peopleLimit'],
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
      timeset: item['timeset'],
      date: item['date'],
      fin: item['fin'],
      onPressed1: () async {
        await Navigator.of(context).push(
            MaterialPageRoute(
              settings: const RouteSettings(name: '/OwnerCheckPage'),
              builder: (context) => OwnerCheckPage(
                peopleLimit: item['peopleLimit'],
                peopleCount: item['peopleCount'],
                myid: uid,
                roomid: widget.id,
                queid: item['id'],
                title: item['title'],
                sub: item['sub'],
                startTime: item['startTime'],
                timeLimit: item['endTime'],
                finhand: item['finhand'],
                myname: widget.myname,
              ),
            ));
        reloadCallback();
      },
      onPressed2: () async{
        await Navigator.of(context).push(
            MaterialPageRoute(
              settings: const RouteSettings(name: '/OwnerAnswerFinPage'),
              builder: (context) => OwnerAnswerFinPage(
                myid: uid,
                roomid: widget.id,
                queid: item['id'],
                title: item['title'],
                sub: item['sub'],
                timeLimit: item['endTime'],
                timeset: item['timeset'],
                startTime: item['startTime'],
              ),
            ));
        reloadCallback();
      },);
  }
}

