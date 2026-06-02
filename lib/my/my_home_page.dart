
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/my/my_allow_page.dart';
import 'package:qganizer/my/my_check_page.dart';
import 'package:qganizer/my/my_checker_page.dart';
import 'package:qganizer/my/my_home_model.dart';
import 'package:qganizer/my/my_profile_page.dart';
import 'package:qganizer/room/make/room_make_limit_buy_page.dart';
import 'package:qganizer/room/room_my_page.dart';
import 'package:qganizer/room/room_players_page.dart';
import 'package:qganizer/setting_page.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';
import 'package:url_launcher/url_launcher.dart';

class MyHomePage extends StatefulWidget {
  MyHomePage({required this.pushId});
  final int pushId;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  late MyHomeModel _model;

  @override
  void initState() {
    super.initState();
    _model = MyHomeModel();
    _initialFetch();
  }

  // ★ リスクヘッジ：初回取得と再試行ダイアログ
  Future<void> _initialFetch() async {
    try {
      await _model.fetchUser();
    } catch (e) {
      if (mounted) _showRetryDialog();
    }
  }

  void _showRetryDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('通信エラー', style: TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.bold)),
        content: const Text('データの取得に失敗しました。\n電波の良い場所で再度お試しください。', style: TextStyle(fontFamily: 'Murecho')),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _initialFetch();
            },
            child: const Text('再読み込み'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    return ChangeNotifierProvider<MyHomeModel>.value(
      value: _model,
      child: Scaffold(
        body: DefaultTabController(
          length: 2,
          child: Consumer<MyHomeModel>(
            builder: (context, model, child) {
              return Stack(
                children: [
                  NestedScrollView(
                    headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
                      return <Widget>[
                        // SliverAppBar部分のみを抜粋して提示します。この部分を差し替えてください。

                        SliverAppBar(
                          expandedHeight: _height * 0.25,
                          pinned: true,
                          elevation: 0,
                          iconTheme: const IconThemeData(size: 40),
                          backgroundColor: Colors.white,
                          actions: [
                            IconButton(
                              icon: const Icon(Icons.notifications, color: Colors.black),
                              onPressed: model.isLoading ? null : () {
                                pushScreen<dynamic>(
                                  context,
                                  screen: SettingPage(pushId: widget.pushId),
                                  withNavBar: false,
                                );
                              },
                            )
                          ],
                          flexibleSpace: FlexibleSpaceBar(
                            title: Container(
                              alignment: Alignment.center,
                              // ★修正1: 固定の高さを廃止し、最大高さの制限のみにする（SE対策）
                              constraints: BoxConstraints(maxHeight: _height * 0.06),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Flexible(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      mainAxisSize: MainAxisSize.min, // ★修正2: 最小限の高さで配置
                                      children: [
                                        Text(
                                          model.name ?? '---', // ★修正3: nullガードを追加
                                          textAlign: TextAlign.center,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 12, color: Colors.black),
                                        ),
                                        Text(
                                          model.username ?? '---', // ★修正3: nullガードを追加
                                          textAlign: TextAlign.center,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 9, color: Colors.black),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (model.private == true)
                                    const Padding(
                                      padding: EdgeInsets.only(bottom: 2, left: 2),
                                      child: Icon(Icons.lock, color: Colors.black, size: 12),
                                    ),
                                ],
                              ),
                            ),
                            background: Padding(
                              // ★修正4: 固定値 70 を廃止し、画面高さに応じたマージンに（SEでの垂直スペース確保）
                              padding: EdgeInsets.only(bottom: _height * 0.08),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 20),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      crossAxisAlignment: CrossAxisAlignment.center,
                                      children: [
                                        SizedBox(
                                          height: 90, width: 90, // ★サイズを微調整してSEでも収まるように
                                          child: model.icon != '' && model.icon != null
                                              ? CircleAvatar(radius: 40, backgroundColor: Colors.white, backgroundImage: NetworkImage('${model.icon}'))
                                              : const Icon(Icons.account_circle, color: Colors.grey, size: 90),
                                        ),
                                        const Spacer(),
                                        Padding(
                                          padding: const EdgeInsets.only(top: 10),
                                          child: ElevatedButton(
                                            onPressed: model.isLoading ? null : () async {
                                              final bool? info = await Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                    settings: RouteSettings(name: '/MyProfilePage'),
                                                    builder: (context) =>
                                                        MyProfilePage(
                                                          icon: '${model.icon}',
                                                          name: '${model.name}',
                                                          sub: '${model.sub}',
                                                          url1: '${model.url1}',
                                                          url2: '${model.url2}',
                                                          private:model.private!,
                                                        ),
                                                  ));
                                              if(info == true){
                                                setState(() {
                                                  model.list.clear();
                                                  model.playlist.clear();
                                                  model.reFetchListBool = true;
                                                  model.fetchUser();
                                                });
                                              }
                                            },
                                            // ★修正5: ボタンの高さも比率に変更
                                            style: CircleMainColorButtonStyle(_width * 0.3, _height * 0.06),
                                            child: Murecho('編集する', 14),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            centerTitle: true,
                          ),
                        ),
                        SliverList(
                          delegate: SliverChildListDelegate([
                            if (model.private == true)
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                child: ElevatedButton(
                                  onPressed: model.isLoading ? null : () async {
                                    await pushScreen<dynamic>(
                                      context,
                                      screen: MyAllowPage(pushId: widget.pushId),
                                      withNavBar: true,
                                    );
                                  },
                                  style: MainColorButtonStyle(_width * 0.95, _height * 0.05),
                                  child: Murecho('チェック申請を確認', 20),
                                ),
                              ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  TextButton(
                                    onPressed: model.isLoading ? null : () async {
                                      await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          settings: const RouteSettings(name: '/MyCheckPage'),
                                          builder: (BuildContext context) => MyCheckPage(pushId: widget.pushId, myuid: uid),
                                        ),
                                      );
                                      _initialFetch();
                                    },
                                    child: Text(
                                      '${model.checkNumber ?? '---'}\ncheck',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 25, color: Colors.black),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: model.isLoading ? null : () async {
                                      await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          settings: const RouteSettings(name: '/MyCheckerPage'),
                                          builder: (BuildContext context) => MyCheckerPage(pushId: widget.pushId, myuid: uid),
                                        ),
                                      );
                                      _initialFetch();
                                    },
                                    child: Text(
                                      // その少し下の checker数部分
                                      '${model.checkerNumber ?? '---'}\nchecker',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 25, color: Colors.black),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  model.sub == '' || model.sub == null
                                      ? '自己紹介文が入力されていません。\n「編集する」から入力してください。'
                                      : '${model.sub}',
                                  style: const TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 15),
                                ),
                              ),
                            ),
                            // URL1
                            if (model.url1 != null && model.url1 != '')
                              _buildUrlRow('URL1：', model.url1!, model.isLoading),
                            // URL2
                            if (model.url2 != null && model.url2 != '')
                              _buildUrlRow('URL2：', model.url2!, model.isLoading),
                            const SizedBox(height: 10),
                          ]),
                        ),
                        _tabSection(),
                      ];
                    },
                    body: TabBarView(
                      children: [
                        // --- 開催中タブ ---
                        _buildRoomTab(model, widget.pushId),
                        // --- 参加中タブ ---
                        _buildPlaylistTab(model, widget.pushId, uid),
                      ],
                    ),
                  ),
                  // ★ 全面ローディングとフローティングボタンの配置
                  _buildFloatingActionButton(model),
                  if (model.isLoading)
                    Container(
                      color: Colors.white.withOpacity(0.7),
                      child: const Center(child: CircularProgressIndicator(color: Color.fromRGBO(190, 2, 255, 1))),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // ★ 開催中タブのビルド
  Widget _buildRoomTab(MyHomeModel model, int pushId) {
    if (model.roomListNullCheck == true) {
      return _buildEmptyState('右下のアイコンから\nルームを作成しましょう');
    }
    return SingleChildScrollView(
      child: Column(
        children: [
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: model.list.length,
            itemBuilder: (context, index) {
              final item = model.list[index];
              return Column(
                children: [
                  RoomEvent(
                    icon: '${model.icon}',
                    plan: item['plan'],
                    title: item['roomname'],
                    explain: item['roomsub'],
                    mode: item['openlimit'],
                    pushId: pushId,
                    onPressed: model.isLoading ? null : () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          settings: const RouteSettings(name: '/RoomMyPage'),
                          builder: (context) => RoomMyPage(
                            pushId: pushId,
                            icon: '${model.icon}',
                            id: item['id'],
                            myname: model.name,
                          ),
                        ),
                      );
                      _initialFetch();
                    },
                  ),
                  const SizedBox(height: 15),
                ],
              );
            },
          ),
          if (model.dataCount != model.list.length && model.list.isNotEmpty)
            TextButton(
              onPressed: model.isLoading ? null : () async {
                try {
                  await model.fetchReRoomList();
                } catch (e) {
                  _showRetryDialog();
                }
              },
              child: const Text('さらに読み込む', style: TextStyle(fontFamily: 'Murecho', fontSize: 20)),
            ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  // ★ 参加中タブのビルド（N+1問題を解消したデータを使用）
  Widget _buildPlaylistTab(MyHomeModel model, int pushId, String myUid) {
    if (model.playListNullCheck == true) {
      return _buildEmptyState('参加中のルームはありません');
    }
    return SingleChildScrollView(
      child: Column(
        children: [
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: model.playlist.length,
            itemBuilder: (context, index) {
              final item = model.playlist[index];
              // ここではもうProviderを新たに作らず、model.playlistにある展開済みのデータを使います。
              return Column(
                children: [
                  _buildPlayListEvent(item, pushId, myUid, model),
                  const SizedBox(height: 15),
                ],
              );
            },
          ),
          if (model.playListDataCount != model.playlist.length && model.playlist.isNotEmpty)
            TextButton(
              onPressed: model.isLoading ? null : () async {
                try {
                  await model.fetchRePlayLists();
                } catch (e) {
                  _showRetryDialog();
                }
              },
              child: const Text('さらに読み込む', style: TextStyle(fontFamily: 'Murecho', fontSize: 20)),
            ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  // 参加中アイテムの個別出し分け
  Widget _buildPlayListEvent(Map<String, dynamic> item, int pushId, String myUid, MyHomeModel model) {
    final String mode = item['openlimit'];
    final bool isOwner = item['myid'] == myUid;

    VoidCallback? action = model.isLoading ? null : () async {
      if (isOwner) {
        await Navigator.push(context, MaterialPageRoute(
          builder: (context) => RoomMyPage(pushId: pushId, icon: item['icon2'], id: item['roomid'], myname: model.name),
        ));
      } else {
        await Navigator.push(context, MaterialPageRoute(
          builder: (context) => RoomPlayersPage(icon: item['icon2'], homeid: item['myid'], roomid: item['roomid'], myname: model.name),
        ));
      }
      _initialFetch();
    };

    if (mode == 'allow') {
      return PlayListAllowRoomEvent(
        icon: item['icon2'], userid: item['myid'], roomid: item['roomid'], pushId: pushId,
        title: item['roomname'], plan: item['plan'], mode: mode, onPressed: action, ownerBool: false,
      );
    } else if (mode == 'password') {
      return PlayListPasswordRoomEvent(
        icon: item['icon2'], userid: item['myid'], roomid: item['roomid'], pushId: pushId,
        title: item['roomname'], plan: item['plan'], mode: mode, roompassword: item['roompassword'], onPressed: action, ownerBool: false,
      );
    } else {
      return PlayListRoomEvent(
        icon: item['icon2'], title: item['roomname'], plan: item['plan'], mode: mode, explain: item['roomsub'],
        onPressed: action, ownerBool: false,
      );
    }
  }

  Widget _buildUrlRow(String label, String url, bool isLoading) {
    String display = url;
    if (url.contains('x.com')) display = 'Xへ移動';
    else if (url.contains('youtube.com')) display = 'YouTubeへ移動';
    else if (url.contains('instagram.com')) display = 'Instagramへ移動';
    else if (url.contains('tiktok.com')) display = 'TikTokへ移動';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontFamily: 'Murecho', fontSize: 15)),
          Expanded(
            child: TextButton(
              onPressed: isLoading ? null : () async {
                if (await canLaunchUrl(Uri.parse(url))) {
                  await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                }
              },
              child: Text(display, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Murecho', fontSize: 15, color: Color.fromRGBO(190, 2, 255, 1))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String text) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(text, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black38, fontFamily: 'Murecho', fontWeight: FontWeight.w600, fontSize: 15)),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildFloatingActionButton(MyHomeModel model) {
    return Positioned(
      right: 20, bottom: 20,
      child: FloatingActionButton(
        backgroundColor: const Color.fromRGBO(131, 6, 255, 1),
        onPressed: model.isLoading ? null : () async {
          await Navigator.of(context).push(MaterialPageRoute(
            settings: const RouteSettings(name: '/RoomMakeLimitBuyPage'),
            builder: (context) => RoomMakeLimitBuyPage(plan: 'リミットプラン', private: model.private ?? false),
          ));
          _initialFetch();
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

// TabBar部分
Widget _tabSection() {
  return const SliverPersistentHeader(
    pinned: true,
    delegate: _StickyTabBarDelegate(
      tabBar: TabBar(
        indicatorColor: Color.fromRGBO(190, 2, 255, 1),
        labelColor: Colors.black,
        tabs: [Tab(text: '開催中'), Tab(text: '参加中')],
      ),
    ),
  );
}

class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  const _StickyTabBarDelegate({required this.tabBar});
  final TabBar tabBar;
  @override double get minExtent => tabBar.preferredSize.height;
  @override double get maxExtent => tabBar.preferredSize.height;
  @override Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(color: Colors.white, child: tabBar);
  }
  @override bool shouldRebuild(_StickyTabBarDelegate oldDelegate) => tabBar != oldDelegate.tabBar;
}