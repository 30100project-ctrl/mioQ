
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/domain/roominfo.dart';
import 'package:qganizer/my/my_check_page.dart';
import 'package:qganizer/my/my_checker_page.dart';
import 'package:qganizer/my/player_check_page.dart';
import 'package:qganizer/my/player_checker_page.dart';
import 'package:qganizer/my/player_home_model.dart';
import 'package:qganizer/room/room_players_page.dart';
import 'package:qganizer/setting_page.dart';
import 'package:qganizer/stock/stock_button_page.dart';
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
  final myuid = FirebaseAuth.instance.currentUser!.uid;
  @override
  Widget build(BuildContext context) {
    double _width = MediaQuery.of(context).size.width;
    double _height = MediaQuery.of(context).size.height;
    return ChangeNotifierProvider<PlayerHomeModel>(
      create:(_)=>PlayerHomeModel(id: id,)..fetchUser(),
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          body: Consumer<PlayerHomeModel>(
            builder: (context, model, child) {
              return Stack(
                children: [
                  Visibility(
                    visible: model.isLoading == false,
                    child: NestedScrollView(
                      headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
                        return <Widget>[
                          SliverAppBar(
                            automaticallyImplyLeading: false,
                            leading: IconButton(
                                onPressed:(){
                              Navigator.of(context).pop(idList);
                            }, icon:
                            Icon(Icons.arrow_back_ios,
                            color: Colors.black,),),
                            expandedHeight: _height * 0.25,
                            pinned: false,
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
                                    screen: SettingPage(pushId: pushId,),
                                    withNavBar: false,
                                  );
                                },
                              )
                            ],
                            flexibleSpace:
                            FlexibleSpaceBar(
                              title: //名前とID
                              Container(
                                height: _height * 0.033,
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
                                      child: Icon(
                                        Icons.lock,
                                        color: Colors.black,
                                      ),
                                    )
                                  ],
                                ),
                              ),
                              background:
                              Padding(
                                padding: const EdgeInsets.only(bottom: 70),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: <Widget>[
                                    //アイコン
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 20),
                                      child:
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
                                            size: 100,
                                          ),
                                        ),
                                        onTap: () async {
                                        },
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
                            name: model.name,
                            username: model.username,
                            id: id,
                            checknumber: model.checkNumber,
                          checkernumber: model.checkerNumber,
                            lock:model.lock,
                            sub: model.sub,
                          private: model.private,
                          idList: idList!,
                          onPressed: (){
                            setState(() {
                          model.fetchRoomList();
                            });
                          },),

                        ];
                      },
                      body :
                      Visibility(
                        visible:
                        (model.private == false) ||
                            (model.private == true && model.requestUserBool == true) || model.checkbool == true,
                        child: Center(
                            child: SingleChildScrollView(
                              child: ChangeNotifierProvider<PlayerHomeModel>(
                                create: (_) => PlayerHomeModel(id: id,)..fetchRoomList(),
                                child: Consumer<PlayerHomeModel>(builder: (context, model2, child){
                                  return Stack(
                                    children: [
                                      Column(
                                        children: [
                                          ListView.builder(
                                              shrinkWrap: true,
                                              physics: NeverScrollableScrollPhysics(),
                                              itemCount: model2.list.length,
                                              itemBuilder: (BuildContext context, int index) {
                                                var item = model2.list[index];
                                                if (model2.list == null ||  model2.list.isEmpty){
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
                                                    Container(
                                                      child:
                                                      item['openlimit'] == 'allow' ?
                                                      AllowRoomEvent(
                                                        icon: model.icon,
                                                        userid:'$id',
                                                        roomid:item['id'],
                                                        title: item['roomname'],
                                                        plan: item['plan'],
                                                        mode:  item['openlimit'],
                                                        onPressed:() async{
                                                          Navigator.push(
                                                              context,
                                                              MaterialPageRoute(
                                                                settings: RouteSettings(name: '/RoomPlayersPage'),
                                                                builder: (BuildContext context) => RoomPlayersPage(
                                                                  icon: '${model.icon}',
                                                                  homeid: id,
                                                                  roomid: item['id'],
                                                                  myname: model.name,
                                                                ),
                                                              )
                                                          );
                                                        }, ownerBool: false,
                                                      ):
                                                      item['openlimit'] == 'password' ?
                                                      PasswordRoomEvent(
                                                        icon: model.icon,
                                                        roompassword: item['roompassword'],
                                                        userid: '$id',
                                                        roomid: item['id'],
                                                        title: item['roomname'],
                                                        plan: item['plan'],
                                                        mode:  item['openlimit'],
                                                        onPressed:() async{
                                                          Navigator.push(
                                                              context,
                                                              MaterialPageRoute(
                                                                settings: RouteSettings(name: '/RoomPlayerPsage'),
                                                                builder: (BuildContext context) => RoomPlayersPage(
                                                                  icon: '${model.icon}',
                                                                  homeid: id,
                                                                  roomid: item['id'],
                                                                  myname: model.name,
                                                                ),
                                                              )
                                                          );
                                                        },ownerBool: false,
                                                        dialogOnPressed: () async{
                                                          final bool? info = await showDialog(
                                                              context: context,
                                                              builder: (_) {
                                                                return RoomEventLockDialog(
                                                                  roompassword: item['roompassword'],
                                                                  roomid: item['id'],
                                                                  id: '$id', icon: model.icon,
                                                                );
                                                              });
                                                          if(info == true){
                                                            setState(() {
                                                              model.fetchUser();
                                                            });
                                                          }
                                                        },
                                                      ):
                                                      RoomEvent(
                                                        icon: '${model.icon}',
                                                        plan: item['plan'],
                                                        title: item['roomname'],
                                                        explain: item['roomsub'],
                                                        mode:  item['openlimit'],
                                                        pushId:pushId,
                                                        onPressed:() async{
                                                          if(item['openlimit'] == ''){
                                                            Navigator.push(
                                                                context,
                                                                MaterialPageRoute(
                                                                  settings: RouteSettings(name: '/RoomPlayersPage'),
                                                                  builder: (BuildContext context) => RoomPlayersPage(
                                                                    icon: '${model.icon}',
                                                                    homeid: id,
                                                                    roomid: item['id'],
                                                                    myname: model.name,
                                                                  ),
                                                                )
                                                            ).then((value) {
                                                              setState(() {
                                                                model.fetchUser();
                                                              });
                                                            });
                                                          }
                                                          else if(item['openlimit'] == 'allow'){
                                                            final bool info = await showDialog(
                                                                context: context,
                                                                builder: (_) {
                                                                  return RoomEventFriendDialog(
                                                                      myid: myuid,
                                                                      roomid: item['id'],id: id);
                                                                });
                                                            if(info == true){
                                                              setState(() {
                                                                model.fetchUser();
                                                              });
                                                            }
                                                          }
                                                          else if(item['openlimit'] == 'password'){
                                                            final bool info = await showDialog(
                                                                context: context,
                                                                builder: (_) {
                                                                  return RoomEventLockDialog(
                                                                    icon: model.icon,
                                                                      roompassword: item['roompassword'],
                                                                      roomid: item['id'],
                                                                      id: id!
                                                                  );
                                                                });
                                                            if(info == true){
                                                              setState(() {
                                                                model.fetchUser();
                                                              });
                                                            }
                                                          }
                                                        }, ownerBool: false,
                                                      ),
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
                                      ),
                                      Visibility(
                                        visible: model2.roomListNullCheck == true,
                                        child: Center(
                                          child:
                                          Column(
                                            mainAxisAlignment:MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                overflow: TextOverflow.ellipsis,
                                                textAlign: TextAlign.center,
                                                '${'ルームが作成されていません'}',
                                                style: const TextStyle(
                                                  color: Colors.black38,
                                                  fontFamily: 'Murecho',//カスタムフォント
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              SizedBox(
                                                height: _height * 0.02,
                                              )
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                }),
                              ),
                            )
                        ),
                      ),
                    ),
                  ),
                  if(model.isLoading == true)
                    Container(
                      color: Colors.white,
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                  Visibility(
                    visible: model.deleteAcount == true,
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
                              '${'アカウントが存在しません'}',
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
                ],
              );
            }
          ),
        ),
      ),
    );
  }
}

class _headerSection extends StatefulWidget{
  _headerSection({
    required this.pushId,
    required this.name,
    required this.username,
    required this.id,
    required this.checknumber,
    required this.checkernumber,
    required this.sub,
    required this.lock,
    required this.private,
    required this.idList,
    required this.onPressed,
});

  final int pushId;
  final String? name;
  final String? username;
  final String? id;
  final int? checknumber;
  final int? checkernumber;
  final String? sub;
  bool? lock;
  bool? private;
  final List idList;
  final onPressed;

  @override
  State<_headerSection> createState() => _headerSectionState();
}

class _headerSectionState extends State<_headerSection> {

  final myuid = FirebaseAuth.instance.currentUser!.uid;
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return Consumer<PlayerHomeModel>(
        builder: (context, model, child){
          return SliverList(
            delegate: SliverChildListDelegate(
              [
                Column(
                  children: [
                    Visibility(
                      visible: model.checkbool != null,
                      child: ElevatedButton(
                        child:Align(
                          alignment: Alignment(0, -0.2),
                          child: Text(
                            textAlign: TextAlign.center,
                            model.checkbool == false && model.myCheckNumber! > 5000  ? 'これ以上はチェックできません' :
                            widget.private == true && model.checkbool == true ? 'checked' :
                            widget.private == true && model.requestUserBool == null ? 'チェックを申請' :
                            widget.private == true && model.requestUserBool == false ? '申請を解除' :
                            widget.private == true && model.requestUserBool == true? 'checked' :
                            model.checkbool == false ? 'check' : 'checked',
                            style: TextStyle(
                              fontFamily: 'Murecho',//カスタムフォント
                              fontWeight: FontWeight.w700,
                              fontSize: model.checkbool == false &&  model.myCheckNumber! > 5000  ? 17 : 25,
                            ),
                          ),
                        ),
                        onPressed: model.checkbool == false && model.myCheckNumber! > 5000 ? null : (){
                          if(model.checkbool == false){
                            if(widget.private == true && model.requestUserBool == null){
                              setState(() {
                                model.followNumber = null;
                                model.addAllowRequestUser(widget.id);
                                model.checkuser(widget.private);
                              });
                            }else if(widget.private == false){
                              setState(() {
                                model.name = widget.name;
                                model.username = widget.username;
                                model.checkbool = true;
                                widget.idList.add(widget.id);
                                model.addcheckuser();
                              });
                            }else if(model.requestUserBool == false){
                              setState(() {
                                model.deleteBool(widget.id);
                                model.requestUserBool = null;
                                model.checkuser(widget.private);
                              });
                            }
                          }else if(model.checkbool == true){
                            if(widget.private == true){
                              setState(() {
                                model.deleteBool(widget.id);
                                widget.idList.remove(widget.id);
                                model.requestUserBool = null;
                                model.followNumber = null;
                                model.lock = true;
                                model.checkbool = false;
                                widget.idList.remove(widget.id);
                                model.deletecheckuser();
                                model.fetchRoomList();
                              });
                            }else{
                              setState(() {
                                model.requestUserBool = null;
                                model.followNumber = null;
                                widget.idList.remove(widget.id);
                                model.deletecheckuser();
                              });
                            }
                            model.checkbool = false;
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          fixedSize: Size(
                              _width * 0.7,
                              _height * 0.075
                          ),
                          elevation: 9,
                          foregroundColor: model.checkbool == true ?
                          Color.fromRGBO(190, 2, 255, 1):
                          Colors.white, // 文字色変更

                          backgroundColor: model.checkbool == true ?
                          Colors.white:
                          Color.fromRGBO(190, 2, 255, 1), // 背景色変更
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(50), // 角丸設定
                          ),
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
                            onPressed: (){
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    settings: RouteSettings(name: '/PlayerCheckPage'),
                                    builder: (BuildContext context) => PlayerCheckPage(pushId:widget.pushId,myuid: widget.id,),
                                  )
                              );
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
                            onPressed: (){
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    settings: RouteSettings(name: '/PlayerCheckerPage'),
                                    builder: (BuildContext context) => PlayerCheckerPage(pushId:widget.pushId,myuid: widget.id,),
                                  )
                              );
                              setState(() {
                                model.startLimitCount = 4;
                                model.reFetchListBool = true;
                                model.list.clear();
                                model.roomListNullCheck = null;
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
                  ],
                ),
                //自己紹介覧
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      model.lock == true && model.requestUserBool != true && model.checkbool == false?
                      'このアカウントは鍵アカウントです。閲覧するにはユーザーの許可が必要です。' :
                      widget.sub == '' ?
                      '自己紹介文が入力されていません。' :
                      '${widget.sub}',
                      style: TextStyle(
                        fontFamily: 'Murecho',//カスタムフォント
                        fontWeight: FontWeight.w400,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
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
                              model.roomListNullCheck = null;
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
                              model.roomListNullCheck = null;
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
          );
        }
    );
  }
}