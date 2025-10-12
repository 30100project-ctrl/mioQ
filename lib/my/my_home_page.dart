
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
import 'package:qganizer/notification_helper.dart';
import 'package:qganizer/room/make/room_make_limit_buy_page.dart';
import 'package:qganizer/room/make/room_make_select_page.dart';
import 'package:qganizer/room/room_my_page.dart';
import 'package:qganizer/room/room_players_page.dart';
import 'package:qganizer/setting_page.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';
import 'package:url_launcher/url_launcher.dart';

class MyHomePage extends StatefulWidget {
  MyHomePage({
    required this.pushId,
  });

  final int pushId;

  @override
  State<MyHomePage> createState() => _MyHomePageState(
  );
}

class _MyHomePageState extends State<MyHomePage> {
  final uid = FirebaseAuth.instance.currentUser!.uid;
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    return ChangeNotifierProvider<MyHomeModel>(
      create: (_) => MyHomeModel()..fetchUser(),
      child: Scaffold(
        body: DefaultTabController(
          length: 2,
          child:
          Consumer<MyHomeModel>(
            builder: (context, model, child) {
              return Stack(
                children: [
                  Stack(
                    children: [
                      NestedScrollView(
                        headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
                          return <Widget>[
                            SliverAppBar(
                              expandedHeight: _height * 0.25,
                              pinned: true,
                              iconTheme: IconThemeData(
                                  size: 40  //アイコンの大きさ
                              ),
                              backgroundColor: Colors.white,
                              actions: [
                                IconButton(
                                  icon: Icon(
                                    Icons.notifications,
                                    color: Colors.black,
                                  ),
                                  onPressed: (){
                                    pushScreen<dynamic>(
                                      context,
                                      screen: SettingPage(pushId: widget.pushId!,),
                                      withNavBar: false,
                                    );
                                  },
                                )
                              ],
                              flexibleSpace:
                              FlexibleSpaceBar(
                                title: //名前とID
                                Container(
                                  alignment:Alignment.center,
                                  height: _height * 0.032,
                                  child: Row(
                                    mainAxisAlignment:MainAxisAlignment.center,
                                    children: [
                                      Column(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          //名前
                                          Text(
                                            textAlign: TextAlign.center,
                                            '${model.name}',
                                            style: TextStyle(
                                              fontFamily: 'Murecho',//カスタムフォント
                                              fontWeight: FontWeight.w400,
                                              fontSize: 12,
                                              color: Colors.black,
                                            ),
                                          ),
                                          //ID
                                          Text(
                                            textAlign: TextAlign.center,
                                            '${model.username}',
                                            style: TextStyle(
                                              fontFamily: 'Murecho',//カスタムフォント
                                              fontWeight: FontWeight.w400,
                                              fontSize: 9,
                                              color: Colors.black,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Visibility(
                                        visible: model.private == true,
                                        child:
                                            Icon(
                                              Icons.lock,
                                              color: Colors.black,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                background:
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 70),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: <Widget>[
                                      //アイコンと編集ボタン
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 20),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            //マイページアイコン
                                            GestureDetector(
                                              child: SizedBox(
                                                height: 100,
                                                width: 100,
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
                                                  size: 120,
                                                ),
                                              ),
                                              onTap: () async {
                                              },
                                            ),
                                            Expanded(child: Container(),),
                                            //編集ボタン
                                            Padding(
                                              padding: const EdgeInsets.only(top: 20),
                                              child: ElevatedButton(
                                                  onPressed: () async {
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
                                                  child: Murecho('編集する', 15),
                                                  style: CircleMainColorButtonStyle(
                                                      _width * 0.3 , _height * 0.07 ),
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
                              delegate: SliverChildListDelegate(
                                [
                                  Visibility(
                                    visible: model.private == true,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 20),
                                      child: ElevatedButton(
                                        onPressed:  () async {
                                          final bool? result = await pushScreen<dynamic>(
                                            context,
                                            screen:
                                            MyAllowPage(pushId: widget.pushId,),
                                            withNavBar: true,
                                          );
                                        },
                                        child: Murecho('チェック申請を確認', 20),
                                        style: MainColorButtonStyle
                                          (
                                            _width * 0.95, _height  * 0.05),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric( horizontal: 10),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        //フォロー数
                                      SizedBox(
                                        width: _width * 0.1,
                                      ),
                                        TextButton(
                                          //チェック数
                                          child: Text(
                                            textAlign: TextAlign.center,
                                            '${model.checkNumber}\ncheck',
                                            style: TextStyle(
                                              fontFamily: 'Murecho',//カスタムフォント
                                              fontWeight: FontWeight.w400,
                                              fontSize: 25,
                                              color:  Colors.black,
                                            ),
                                          ),
                                          onPressed: ()async{
                                            await Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  settings: RouteSettings(name: '/MyCheckPage'),
                                                  builder: (BuildContext context) => MyCheckPage(pushId: widget.pushId,myuid:uid),
                                                )
                                            );
                                            setState(() {
                                              model.startLimitCount = 4;
                                              model.reFetchListBool = true;
                                              model.list.clear();
                                              model.playlist.clear();
                                              model.roomListNullCheck = null;
                                              model.playListNullCheck = null;
                                              model.fetchUser();
                                            });;
                                            },
                                        ),
                                        Expanded(child: Container()),
                                        //フォロワー数
                                        TextButton(
                                          //チェッカー数
                                          child: Text(
                                            textAlign: TextAlign.center,
                                            '${model.checkerNumber}\nchecker',
                                            style: TextStyle(
                                              fontFamily: 'Murecho',//カスタムフォント
                                              fontWeight: FontWeight.w400,
                                              fontSize: 25,
                                              color:  Colors.black,
                                            ),
                                          ),
                                          onPressed: ()async{
                                            await Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  settings: RouteSettings(name: '/MyCheckerPage'),
                                                  builder: (BuildContext context) => MyCheckerPage(pushId: widget.pushId,myuid: uid,),
                                                )
                                            );
                                            setState(() {
                                              model.startLimitCount = 4;
                                              model.reFetchListBool = true;
                                              model.list.clear();
                                              model.playlist.clear();
                                              model.roomListNullCheck = null;
                                              model.playListNullCheck = null;
                                              model.fetchUser();
                                            });
                                            },
                                        ),
                                        SizedBox(
                                          width: _width * 0.1,
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(
                                    height: _height * 0.02,
                                  ),
                                  //自己紹介覧
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 20),
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        model.sub ==
                                            '' ?
                                        '自己紹介文が入力されていません。\n「編集する」から入力してください。' :
                                        '${model.sub}',
                                        style: TextStyle(
                                          fontFamily: 'Murecho',//カスタムフォント
                                          fontWeight: FontWeight.w400,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    height: _height * 0.01,
                                  ),
                                  //url1
                                  Visibility(
                                    visible: model.url1 != null && model.url1 != '',
                                    child: Row(
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 20),
                                          child: Align(
                                            alignment: Alignment.centerLeft,
                                            child: Text(
                                              'URL1：',
                                              style: TextStyle(
                                                fontFamily: 'Murecho',//カスタムフォント
                                                fontWeight: FontWeight.w400,
                                                fontSize: 15,
                                              ),
                                            ),
                                          ),
                                        ),
                                        //url1
                                        Expanded(
                                          child: TextButton(
                                            onPressed: () async{
                                            await launchUrl(Uri.parse('${model.url1}'),
                                            );
                                            setState(() {
                                              model.startLimitCount = 4;
                                              model.reFetchListBool = true;
                                              model.list.clear();
                                              model.playlist.clear();
                                              model.roomListNullCheck = null;
                                              model.playListNullCheck = null;
                                              model.fetchUser();
                                            });
                                          },
                                            child:
                                            Text(
                                              model.url1 != null && model.url1 != '' && model.url1!.contains('x.com') ?
                                                  'xへ移動' :
                                              model.url1 != null && model.url1 != '' && model.url1!.contains('youtube.com') ?
                                              'youtubeへ移動' :
                                              model.url1 != null && model.url1 != '' && model.url1!.contains('instagram.com') ?
                                              'Instagramへ移動' :
                                              model.url1 != null && model.url1 != '' && model.url1!.contains('tiktok.com') ?
                                              'TikTokへ移動' :
                                              '${model.url1}',
                                              style: TextStyle(
                                                fontFamily: 'Murecho',//カスタムフォント
                                                fontWeight: FontWeight.w400,
                                                fontSize: 15,
                                                color: Color.fromRGBO(190, 2, 255, 1)
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Visibility(
                                    visible: model.url2 != null && model.url2 != '',
                                    child: Row(
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 20),
                                          child: Align(
                                            alignment: Alignment.centerLeft,
                                            child: Text(
                                              'URL2：',
                                              style: TextStyle(
                                                fontFamily: 'Murecho',//カスタムフォント
                                                fontWeight: FontWeight.w400,
                                                fontSize: 15,
                                              ),
                                            ),
                                          ),
                                        ),
                                        //url1
                                        Expanded(
                                          child: TextButton(
                                            onPressed: () async{
                                             await launchUrl(Uri.parse('${model.url2}'),
                                              );
                                             setState(() {
                                               model.startLimitCount = 4;
                                               model.reFetchListBool = true;
                                               model.list.clear();
                                               model.playlist.clear();
                                               model.roomListNullCheck = null;
                                               model.playListNullCheck = null;
                                               model.fetchUser();
                                             });
                                            },
                                            child:
                                            Text(
                                              model.url2 != null && model.url2 != '' && model.url2!.contains('x.com') ?
                                              'Xへ移動' :
                                              model.url2 != null && model.url2 != '' && model.url2!.contains('youtube.com') ?
                                              'youtubeへ移動' :
                                              model.url2 != null && model.url2 != '' && model.url2!.contains('instagram.com') ?
                                              'Instagramへ移動' :
                                              model.url2 != null && model.url2 != '' && model.url2!.contains('tiktok.com') ?
                                              'TikTokへ移動' :
                                              '${model.url2}',
                                              style: TextStyle(
                                                  fontFamily: 'Murecho',//カスタムフォント
                                                  fontWeight: FontWeight.w400,
                                                  fontSize: 15,
                                                  color: Color.fromRGBO(190, 2, 255, 1)
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _tabSection(),
                          ];
                        },
                        body: TabBarView(
                          children: [
                            Stack(
                              children: [
                                Center(
                                    child: SingleChildScrollView(
                                      child: Consumer<MyHomeModel>(builder: (context, model2, child){
                                        return Column(
                                          children: [
                                            ListView.builder(
                                                shrinkWrap: true,
                                                physics: NeverScrollableScrollPhysics(),
                                                itemCount: model2.list.length,
                                                itemBuilder: (BuildContext context, int index) {
                                                  var item = model2.list[index];
                                                  if (model2.list.isEmpty){
                                                    if(model2.isLoading == true){
                                                      return Container(
                                                        color: Colors.white,
                                                        child: Center(
                                                          child: CircularProgressIndicator(),
                                                        ),
                                                      );
                                                    }else{
                                                      return Container(
                                                        color: Colors.black,
                                                        child: Center(
                                                          child: Text('キューを追加しましょう'),
                                                        ),
                                                      );
                                                    }
                                                  }
                                                  return Column(
                                                    children: [
                                                      RoomEvent(
                                                        icon: '${model2.icon}',
                                                        plan: item['plan'],
                                                        title: item['roomname'],
                                                        explain: item['roomsub'],
                                                        mode:  item['openlimit'],
                                                        pushId:widget.pushId!,
                                                        onPressed: () async{
                                                          await Navigator.push(
                                                              context,
                                                              MaterialPageRoute(
                                                                settings: RouteSettings(name: '/RoomMyPage'),
                                                                builder: (BuildContext context) => RoomMyPage(
                                                                  pushId: widget.pushId!,
                                                                    icon:'${model2.icon}',
                                                                    id:item['id'],
                                                                    myname:model.name,
                                                                ),
                                                              )
                                                          );
                                                          setState(() {
                                                            model2.startLimitCount = 4;
                                                            model2.reFetchListBool = true;
                                                            model2.list.clear();
                                                            model2.playlist.clear();
                                                            model2.roomListNullCheck = null;
                                                            model2.playListNullCheck = null;
                                                            model2.fetchUser();
                                                          });
                                                        },
                                                        ownerBool: true,
                                                      ),
                                                      SizedBox(
                                                        height: _height * 0.02,
                                                      )
                                                    ],
                                                  );
                                                }
                                            ),
                                            Visibility(
                                              visible:model2.dataCount != model2.list.length && model2.list != null && model2.list.isNotEmpty,
                                              child: Column(
                                                children: [
                                                  TextButton(
                                                    onPressed:(){
                                                      setState(() {
                                                        model2.fetchReRoomList();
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

                                        );
                                      }),
                                    )
                                ),
                                Visibility(
                                  visible: model.roomListNullCheck == true,
                                  child: Center(
                                    child:
                                    Column(
                                      mainAxisAlignment:MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.center,
                                          '${'右下のアイコンから\nルームを作成しましょう'}',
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
                            Stack(
                              children: [
                                Center(
                                    child: SingleChildScrollView(
                                      child: Consumer<MyHomeModel>(builder: (context, model2, child){
                                        return Column(
                                          children: [
                                            ListView.builder(
                                                shrinkWrap: true,
                                                physics: NeverScrollableScrollPhysics(),
                                                itemCount: model2.playlist.length,
                                                itemBuilder: (BuildContext context, int index) {
                                                  var item = model2.playlist[index];
                                                  if (model2.playlist == null ||  model2.playlist.isEmpty){
                                                    if(model2.isLoading){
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
                                                  return Column(
                                                    children: [
                                                      ChangeNotifierProvider<MyHomeModel>(
                                                        create: (_) => MyHomeModel()..fetchPlayList2(item['myid'], item['roomid'],),
                                                        child: Consumer<MyHomeModel>(
                                                            builder: (context, model2, child) {
                                                            return Visibility(
                                                              visible:model2.delete == false,
                                                              child: Container(
                                                                child:
                                                                model2.openlimit == 'allow' ?
                                                                PlayListAllowRoomEvent(
                                                                        icon: model2.icon2,
                                                                        userid:item['myid'],
                                                                        roomid:item['roomid'],
                                                                        pushId:widget.pushId!,
                                                                        title: '${model2.roomname}',
                                                                        plan: '${model2.plan}',
                                                                        mode:  '${model2.openlimit}',
                                                                        onPressed:() async{
                                                                          if(item['myid'] == uid){

                                                                            await Navigator.push(
                                                                                context,
                                                                                MaterialPageRoute(
                                                                                  settings: RouteSettings(name: '/RoomMyPage'),
                                                                                  builder: (BuildContext context) => RoomMyPage(
                                                                                    pushId:widget.pushId!,
                                                                                      icon:model2.icon2,
                                                                                      id:item['roomid'], myname: model.name,
                                                                                  ),
                                                                                )
                                                                            );
                                                                            setState(() {
                                                                              model2.playlist.clear();
                                                                              model.fetchPlayList(item['myid'], item['roomid']);
                                                                            });
                                                                          }else if(item['myid'] != uid){
                                                                            await Navigator.push(
                                                                                context,
                                                                                MaterialPageRoute(
                                                                                  settings: RouteSettings(name: '/RoomPlayersPage'),
                                                                                  builder: (BuildContext context) => RoomPlayersPage(
                                                                                    icon:model2.icon2,
                                                                                    homeid:item['myid'],
                                                                                    roomid:item['roomid'],
                                                                                    myname: model.name,
                                                                                  ),
                                                                                )
                                                                            );
                                                                            setState(() {
                                                                              model2.playlist.clear();
                                                                              model.fetchPlayList(item['myid'], item['roomid']);
                                                                            });
                                                                          }
                                                                        }, ownerBool: false,
                                                                      ) :
                                                                model2.openlimit == 'password' ?
                                                                PlayListPasswordRoomEvent(
                                                                  icon: model2.icon2,
                                                                  userid:item['myid'],
                                                                  roomid:item['roomid'],
                                                                  pushId:widget.pushId!,
                                                                  title: '${model2.roomname}',
                                                                  plan: '${model2.plan}',
                                                                  mode:  '${model2.openlimit}',
                                                                  roompassword: item['roompassword'],
                                                                  onPressed:() async{
                                                                    if(item['myid'] == uid){
                                                                      await Navigator.push(
                                                                          context,
                                                                          MaterialPageRoute(
                                                                            settings: RouteSettings(name: '/RoomMyPage'),
                                                                            builder: (BuildContext context) => RoomMyPage(
                                                                              pushId: widget.pushId!,
                                                                                icon:model2.icon2,
                                                                                id:item['roomid'], myname: model.name,
                                                                            ),
                                                                          )
                                                                      );
                                                                      setState(() {
                                                                        model2.playlist.clear();
                                                                        model.fetchPlayList(item['myid'], item['roomid']);
                                                                      });
                                                                    }else if(item['myid'] != uid){
                                                                      await Navigator.push(
                                                                          context,
                                                                          MaterialPageRoute(
                                                                            settings: RouteSettings(name: '/RoomPlayersPage'),
                                                                            builder: (BuildContext context) => RoomPlayersPage(
                                                                              icon:model2.icon2,
                                                                              homeid:item['roomid'],
                                                                              roomid:item['roomid'],
                                                                              myname: model.name,
                                                                            ),
                                                                          )
                                                                      );
                                                                      setState(() {
                                                                        model2.playlist.clear();
                                                                        model.fetchPlayList(item['myid'], item['roomid']);
                                                                      });
                                                                    }
                                                                  },ownerBool: false,
                                                                ):
                                                                PlayListRoomEvent(
                                                                  icon: model2.icon2,
                                                                  title: '${model2.roomname}',
                                                                  plan: '${model2.plan}',
                                                                  mode:  '${model2.openlimit}',
                                                                  explain: '${model2.roomsub}',
                                                                  onPressed:() async{
                                                                    if(model2.openlimit == ''){
                                                                      if(item['myid'] == uid){
                                                                        await Navigator.push(
                                                                            context,
                                                                            MaterialPageRoute(
                                                                              settings: RouteSettings(name: '/RoomMyPage'),
                                                                              builder: (BuildContext context) => RoomMyPage(
                                                                                pushId: widget.pushId!,
                                                                                  icon:model2.icon2,
                                                                                  id:item['roomid'], myname: model.name,
                                                                              ),
                                                                            )
                                                                        );
                                                                        setState(() {
                                                                          model2.playlist.clear();
                                                                          model.fetchPlayList(item['myid'], item['roomid']);
                                                                        });
                                                                      }else if(item['myid'] != uid){
                                                                        await Navigator.push(
                                                                            context,
                                                                            MaterialPageRoute(
                                                                              settings: RouteSettings(name: '/RoomPlayersPage'),
                                                                              builder: (BuildContext context) => RoomPlayersPage(
                                                                                icon:model2.icon2,
                                                                                homeid:item['myid'],
                                                                                roomid: item['roomid'],
                                                                                myname: model.name,
                                                                              ),
                                                                            )
                                                                        );
                                                                        setState(() {
                                                                          model.startLimitCount = 4;
                                                                          model.reFetchListBool = true;
                                                                          model.list.clear();
                                                                          model.playlist.clear();
                                                                          model.roomListNullCheck = null;
                                                                          model.playListNullCheck = null;
                                                                          model.fetchUser();
                                                                        });
                                                                      }
                                                                    }
                                                                    else if(model2.openlimit == 'allow'){
                                                                      showDialog<void>(
                                                                          context: context,
                                                                          builder: (_) {
                                                                            return RoomEventFriendDialog(
                                                                                myid:uid,
                                                                                roomid:item['roomid'],
                                                                                id: item['myid']);
                                                                          });
                                                                      setState(() {
                                                                        model2.playlist.clear();
                                                                        model.fetchPlayList(item['myid'], item['roomid']);
                                                                      });
                                                                    }
                                                                    else if(model2.openlimit == 'password'){
                                                                      showDialog<void>(
                                                                          context: context,
                                                                          builder: (_) {
                                                                            return RoomEventLockDialog(
                                                                              icon: model2.icon2,
                                                                              roompassword:model2.roompassword!,
                                                                              roomid: item['roomid'],
                                                                              id: item['myid'],
                                                                            );
                                                                          });
                                                                      setState(() {
                                                                        model2.playlist.clear();
                                                                        model.fetchPlayList(item['myid'], item['roomid']);
                                                                      });
                                                                    }
                                                                  }, ownerBool: false,
                                                                ),
                                                              ),
                                                            );
                                                          }
                                                        ),
                                                      ),
                                                      SizedBox(height: _height * 0.02,)
                                                    ],
                                                  );
                                                }
                                            ),
                                            Visibility(
                                              visible:
                                              model2.playListDataCount !=
                                                  model2.playlist.length && model2.playlist != null &&
                                                  model2.playlist.isNotEmpty && model2.playListLastDoc != null,
                                              child: Column(
                                                children: [
                                                  TextButton(
                                                    onPressed:(){
                                                      setState(() {
                                                        model2.fetchRePlayLists();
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
                                        );
                                      }),
                                    )
                                ),
                                Visibility(
                                  visible: model.playListNullCheck == true,
                                  child: Center(
                                    child:
                                    Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.center,
                                          '${'参加中のルームはありません'}',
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
                                  backgroundColor: Color.fromRGBO(131, 6, 255, 1),
                                  heroTag:'add',
                                  onPressed: () async {
                                    await Navigator.of(context).push(MaterialPageRoute(
                                        settings: RouteSettings(name: '/RoomMakeLimitBuyPage'),
                                        builder: (context) => RoomMakeLimitBuyPage(
                                            plan: 'リミットプラン', private: model.private!,)
                                    ));
                                    // await showDialog<void>(
                                    //     context: context,
                                    //     builder: (_) {
                                    //       return RoomMakeSelectPage();
                                    //     });
                                    // await NotificationHelper.cancelAllNotifications();
                                    setState(() {
                                      model.startLimitCount = 4;
                                      model.reFetchListBool = true;
                                      model.list.clear();
                                      model.playlist.clear();
                                      model.roomListNullCheck = null;
                                      model.playListNullCheck = null;
                                      model.fetchUser();
                                      getScheduled();
                                    });
                                  },
                                  tooltip:'Increment',
                                  child: Icon(
                                      Icons.add,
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
            },
          ),
        ),
      ),
    );
  }
}
final _localNotifications = FlutterLocalNotificationsPlugin();
getScheduled() async {
  final List<PendingNotificationRequest> pendingNotificationRequests =
  await _localNotifications.pendingNotificationRequests();
  debugPrint('予約済みの通知');
  for (var pendingNotificationRequest in pendingNotificationRequests) {
    debugPrint(
        '予約済みの通知: ['
            'id: ${pendingNotificationRequest.id},'
            ' title: ${pendingNotificationRequest.title}, '
            'body: ${pendingNotificationRequest.body}, '
            'payload: ${pendingNotificationRequest.payload}]');
  }
}

void cancelAllNotifications() => _localNotifications.cancelAll();
//TabBar部分
Widget _tabSection() {
  return const SliverPersistentHeader(
    pinned: true,
    delegate: _StickyTabBarDelegate(
      tabBar: TabBar(
        indicatorColor: Color.fromRGBO(190, 2, 255, 1),
        labelColor: Colors.black,
        tabs: [
          Tab(
            text: '開催中',
          ),
          Tab(
            text: '参加中',
          )
        ],
      ),
    ),
  );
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