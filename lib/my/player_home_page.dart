// player_home_page.dart (完全復元版)

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/my/player_check_page.dart';
import 'package:qganizer/my/player_checker_page.dart';
import 'package:qganizer/my/player_home_model.dart';
import 'package:qganizer/room/room_players_page.dart';
import 'package:qganizer/setting_page.dart';
import 'package:url_launcher/url_launcher.dart';

import '../stock/stock_event_page.dart';

class PlayerHomePage extends StatefulWidget {
  PlayerHomePage({
    required this.pushId,
    required this.id,
    required this.idList,
  });
  final int pushId;
  final String? id;
  final List? idList;

  @override
  State<PlayerHomePage> createState() => _PlayerHomePageState(
    pushId: pushId,
    id: id,
    idList: idList,
  );
}

class _PlayerHomePageState extends State<PlayerHomePage> {
  _PlayerHomePageState({
    required this.pushId,
    required this.id,
    required this.idList,
  });
  final int pushId;
  final String? id;
  final List? idList;

  @override
  Widget build(BuildContext context) {
    double _width = MediaQuery.of(context).size.width;
    double _height = MediaQuery.of(context).size.height;

    return ChangeNotifierProvider<PlayerHomeModel>(
      create: (_) => PlayerHomeModel(id: id)..initializeData(),
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          body: Consumer<PlayerHomeModel>(
            builder: (context, model, child) {
              return Stack(
                children: [
                  NestedScrollView(
                    headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
                      return <Widget>[
                        SliverAppBar(
                          automaticallyImplyLeading: false,
                          leading: IconButton(
                            onPressed: () => Navigator.of(context).pop(idList),
                            icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
                          ),
                          expandedHeight: _height * 0.25,
                          pinned: false,
                          iconTheme: const IconThemeData(size: 40),
                          backgroundColor: Colors.white,
                          actions: [
                            IconButton(
                              icon: const Icon(Icons.notifications, color: Colors.black),
                              onPressed: () {
                                if (model.isLoading) return;
                                pushScreen<dynamic>(
                                  context,
                                  screen: SettingPage(pushId: pushId),
                                  withNavBar: false,
                                );
                              },
                            )
                          ],
                          flexibleSpace: FlexibleSpaceBar(
                            title: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Flexible(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Text(
                                          '${model.name}',
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontFamily: 'Murecho',
                                            fontWeight: FontWeight.w400,
                                            fontSize: 12,
                                            color: Colors.black,
                                          ),
                                        ),
                                        Text(
                                          '${model.username}',
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontFamily: 'Murecho',
                                            fontWeight: FontWeight.w400,
                                            fontSize: 9,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (model.private == true)
                                    const Padding(
                                      padding: EdgeInsets.only(left: 4, bottom: 2),
                                      child: Icon(Icons.lock, color: Colors.black, size: 10),
                                    )
                                ],
                              ),
                            ),
                            background: Padding(
                              padding: EdgeInsets.only(bottom: _height * 0.08),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: <Widget>[
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 20),
                                    child: GestureDetector(
                                      child: SizedBox(
                                        height: 80,
                                        width: 80,
                                        child: model.icon != '' && model.icon != null
                                            ? CircleAvatar(
                                          radius: 40,
                                          backgroundColor: Colors.white,
                                          backgroundImage: NetworkImage('${model.icon!}'),
                                        )
                                            : const Icon(Icons.account_circle, color: Colors.grey, size: 80),
                                      ),
                                      onTap: () {},
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            centerTitle: true,
                          ),
                        ),
                        _headerSection(
                          pushId: pushId,
                          id: id,
                          idList: idList!,
                        ),
                      ];
                    },
                    body: Visibility(
                      visible: (model.private == false) ||
                          (model.private == true && model.requestUserBool == true) ||
                          model.checkbool == true,
                      child: Center(
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: model.list.isEmpty ? 1 : model.list.length,
                                itemBuilder: (BuildContext context, int index) {
                                  if (model.list.isEmpty) {
                                    return Container(
                                      height: 100,
                                      alignment: Alignment.center,
                                      child: model.isLoading
                                          ? const CircularProgressIndicator()
                                          : const Text('イベントを追加しましょう', style: TextStyle(fontFamily: 'Murecho')),
                                    );
                                  }

                                  var item = model.list[index];
                                  return Column(
                                    children: [
                                      item['openlimit'] == 'allow'
                                          ? AllowRoomEvent(
                                        requestRoomBool: item['requestRoomBool'] as bool?,
                                        icon: model.icon,
                                        userid: '$id',
                                        roomid: item['id'],
                                        title: item['roomname'],
                                        plan: item['plan'],
                                        mode: item['openlimit'],
                                        onPressed: () async {
                                          if (model.isLoading) return;
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              settings: const RouteSettings(name: '/RoomPlayersPage'),
                                              builder: (context) => RoomPlayersPage(
                                                icon: '${model.icon}',
                                                homeid: id,
                                                roomid: item['id'],
                                                myname: model.name,
                                              ),
                                            ),
                                          );
                                        },
                                      )
                                          : item['openlimit'] == 'password'
                                          ? PasswordRoomEvent(
                                        requestRoomBool: item['requestRoomBool'] as bool?,
                                        icon: model.icon,
                                        userid: '$id',
                                        roomid: item['id'],
                                        title: item['roomname'],
                                        plan: item['plan'],
                                        mode: item['openlimit'],
                                        onPressed: () async {
                                          if (model.isLoading) return;
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              settings: const RouteSettings(name: '/RoomPlayerPsage'),
                                              builder: (context) => RoomPlayersPage(
                                                icon: '${model.icon}',
                                                homeid: id,
                                                roomid: item['id'],
                                                myname: model.name,
                                              ),
                                            ),
                                          );
                                        },
                                        dialogOnPressed: () async {
                                          if (model.isLoading) return null;
                                          final bool? passwordWasCorrect = await showDialog<bool>(
                                            context: context,
                                            barrierDismissible: false,
                                            builder: (context) => RoomEventLockDialog(
                                              roomid: item['id'],
                                              id: '$id',
                                              icon: model.icon,
                                            ),
                                          );
                                          if (passwordWasCorrect == true) {
                                            await model.fetchRoomList();
                                          }
                                          return passwordWasCorrect;
                                        },
                                        explain: item['roomsub'],
                                      )
                                          : RoomEvent(
                                        icon: '${model.icon}',
                                        plan: item['plan'],
                                        title: item['roomname'],
                                        explain: item['roomsub'],
                                        mode: item['openlimit'],
                                        pushId: pushId,
                                        onPressed: () async {
                                          if (model.isLoading) return;
                                          if (item['openlimit'] == '') {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                settings: const RouteSettings(name: '/RoomPlayersPage'),
                                                builder: (context) => RoomPlayersPage(
                                                  icon: '${model.icon}',
                                                  homeid: id,
                                                  roomid: item['id'],
                                                  myname: model.name,
                                                ),
                                              ),
                                            ).then((value) => model.fetchUser());
                                          } else if (item['openlimit'] == 'allow') {
                                            final bool? info = await showDialog<bool>(
                                              context: context,
                                              builder: (_) => RoomEventFriendDialog(myid: model.myuid, roomid: item['id'], id: id),
                                            );
                                            if (info == true) model.fetchUser();
                                          } else if (item['openlimit'] == 'password') {
                                            final bool? info = await showDialog<bool>(
                                              context: context,
                                              builder: (_) => RoomEventLockDialog(icon: model.icon, roomid: item['id'], id: id!),
                                            );
                                            if (info == true) await model.fetchRoomList();
                                          }
                                        },
                                      ),
                                      SizedBox(height: _height * 0.02),
                                    ],
                                  );
                                },
                              ),
                              Visibility(
                                visible: model.dataCount != model.list.length && model.list.isNotEmpty,
                                child: Column(
                                  children: [
                                    TextButton(
                                      onPressed: () {
                                        if (model.isLoading) return;
                                        model.fetchReRoomList();
                                      },
                                      child: const Text(
                                        'さらに読み込む',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 20),
                                      ),
                                    ),
                                    SizedBox(height: _height * 0.02),
                                  ],
                                ),
                              ),
                              SizedBox(height: _height * 0.1),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (model.isLoading)
                    Container(
                      constraints: const BoxConstraints.expand(),
                      color: Colors.grey.withOpacity(0.5),
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                  Visibility(
                    visible: model.deleteAcount == true,
                    child: Container(
                      height: _height,
                      width: _width,
                      color: Colors.white,
                      child: const Center(
                        child: Text(
                          'アカウントが存在しません',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.black38, fontFamily: 'Murecho', fontWeight: FontWeight.w600, fontSize: 15),
                        ),
                      ),
                    ),
                  ),
                  if (model.isError)
                    Positioned.fill(
                      child: Container(
                        color: Colors.black54,
                        child: Center(
                          child: AlertDialog(
                            title: const Text("通信エラー"),
                            content: const Text("通信に失敗しました。再試行してください。"),
                            actions: [
                              TextButton(
                                onPressed: () => model.initializeData(),
                                child: const Text("再試行"),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _headerSection extends StatelessWidget {
  _headerSection({
    required this.pushId,
    required this.id,
    required this.idList,
  });

  final int pushId;
  final String? id;
  final List idList;

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    return Consumer<PlayerHomeModel>(
      builder: (context, model, child) {
        bool isCurrentlyChecked = model.checkbool == true;
        bool isApproved = model.requestUserBool == true;
        bool isRequesting = model.requestUserBool == false;

        return SliverList(
          delegate: SliverChildListDelegate(
            [
              Column(
                children: [
                  Visibility(
                    visible: model.checkbool != null,
                    child: ElevatedButton(
                      child: Align(
                        alignment: const Alignment(0, -0.2),
                        child: Text(
                          textAlign: TextAlign.center,
                          model.checkbool == false && (model.myCheckNumber ?? 0) > 5000
                              ? 'これ以上はチェックできません'
                              : (isCurrentlyChecked || isApproved) ? 'checked' :
                          model.private == true && model.requestUserBool == null ? 'チェックを申請' :
                          isRequesting ? '申請を解除' : 'check',
                          style: TextStyle(
                            fontFamily: 'Murecho',
                            fontWeight: FontWeight.w700,
                            fontSize: model.checkbool == false && (model.myCheckNumber ?? 0) > 5000 ? 17 : 25,
                          ),
                        ),
                      ),
                      onPressed: (model.checkbool == false && (model.myCheckNumber ?? 0) > 5000) || model.isLoading
                          ? null
                          : () async {
                        await model.handleCheckAction(idList);
                      },
                      style: ElevatedButton.styleFrom(
                        fixedSize: Size(_width * 0.7, _height * 0.075),
                        elevation: 9,
                        foregroundColor: (isCurrentlyChecked || isRequesting || isApproved) ? const Color.fromRGBO(190, 2, 255, 1) : Colors.white,
                        backgroundColor: (isCurrentlyChecked || isRequesting || isApproved) ? Colors.white : const Color.fromRGBO(190, 2, 255, 1),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(width: _width * 0.1),
                        TextButton(
                          child: Text(
                            '${model.checkNumber}\ncheck',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 25, color: Colors.black),
                          ),
                          onPressed: () {
                            if (model.isLoading) return;
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                settings: const RouteSettings(name: '/PlayerCheckPage'),
                                builder: (context) => PlayerCheckPage(pushId: pushId, myuid: id),
                              ),
                            );
                          },
                        ),
                        Expanded(child: Container()),
                        TextButton(
                          child: Text(
                            '${model.checkerNumber}\nchecker',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 25, color: Colors.black),
                          ),
                          onPressed: () {
                            if (model.isLoading) return;
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                settings: const RouteSettings(name: '/PlayerCheckerPage'),
                                builder: (context) => PlayerCheckerPage(pushId: pushId, myuid: id),
                              ),
                            );
                          },
                        ),
                        SizedBox(width: _width * 0.1),
                      ],
                    ),
                  ),
                  SizedBox(height: _height * 0.02),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    model.lock == true && model.requestUserBool != true && model.checkbool == false
                        ? 'このアカウントは鍵アカウントです。閲覧するにはユーザーの許可が必要です。'
                        : model.sub == null || model.sub == ''
                        ? '自己紹介文が入力されていません。'
                        : '${model.sub}',
                    style: const TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 15),
                  ),
                ),
              ),
              // URL表示部分は model から取得して一貫性を維持（以下、URL表示ロジック継続...）
              _buildUrlSection(model.url1, "URL1"),
              _buildUrlSection(model.url2, "URL2"),
            ],
          ),
        );
      },
    );
  }

  Widget _buildUrlSection(String? url, String label) {
    if (url == null || url == '') return const SizedBox.shrink();
    return Row(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text('$label：', style: const TextStyle(fontFamily: 'Murecho', fontSize: 15)),
        ),
        Expanded(
          child: TextButton(
            onPressed: () async {
              await launchUrl(Uri.parse(url));
            },
            child: Text(
              url.contains('x.com') ? 'Xへ移動' : url.contains('youtube.com') ? 'YouTubeへ移動' : url.contains('instagram.com') ? 'Instagramへ移動' : 'リンクへ移動',
              style: const TextStyle(fontFamily: 'Murecho', color: Color.fromRGBO(190, 2, 255, 1)),
            ),
          ),
        ),
      ],
    );
  }
}