import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:qganizer/answer/make/answer_make_page.dart';
import 'package:qganizer/answer/owner/owner_allow_page.dart';
import 'package:qganizer/que/que_subscribe_page.dart';
import 'package:qganizer/rank/rank_page.dart';
import 'package:qganizer/room/owner/room_owner_allow_page.dart';
import 'package:qganizer/room/room_players_page.dart';

class StockMassegePage extends StatefulWidget {
  StockMassegePage({
    required this.pushId,
  });

  final int pushId;

  @override
  State<StockMassegePage> createState() => _StockMassegePageState();
}

class _StockMassegePageState extends State<StockMassegePage> {
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color.fromRGBO(190, 2, 255, 1),
        title: Text(
          textAlign: TextAlign.center,
          '通知一覧',
          style: TextStyle(
            fontFamily: 'Murecho',//カスタムフォント
            fontWeight: FontWeight.w400,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
             RoomAllowMassege(pushId: widget.pushId,),
              QueAllowMassege(),
              RoomOkMassege(),
              QueOkMassege(),
              RoomRankMassege(),
              QueRankMassege(),
              SizedBox(
                height: _height * 0.1,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

//ウィジェット　ルーム入室許可申請の通知
class RoomAllowMassege extends StatelessWidget{
  RoomAllowMassege({
    required this.pushId,
  });

  final int pushId;
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return Container(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            //アイコンの円
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
            //テキスト　通知
            SizedBox(
              width: _width * 0.95,
              child: ElevatedButton(
                child:
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Container(
                    alignment: Alignment.center,
                    child: Text(
                      textAlign: TextAlign.left,
                      '〇〇さんが\n\n'
                          'ルーム名：\n卵クラブひよこくらぶこっこクラブ太鼓叩く思考グラフ六個うばう '
                          '\n\nへの入室許可を申請しています。',
                      style: TextStyle(
                        fontFamily: 'Murecho',//カスタムフォント
                        fontWeight: FontWeight.w400,
                        fontSize: 20,
                      ),
                    ),
                  ),
                ),
                onPressed: () {
                  pushScreen<dynamic>(
                    context,
                    screen:  RoomOwnerAllowPage(
                      pushId:pushId,openlimit: '',id: '',roomname: '',),
                    withNavBar: false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  side: BorderSide(
                      color: Color.fromRGBO(131, 6, 255, 1),
                      width: 3
                  ),
                  foregroundColor: Colors.black, // 文字色変更
                  backgroundColor: Colors.white, // 背景色変更
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15), // 角丸設定
                  ),
                ),
              ),
            ),
          ],
        ),
    );
  }
}
//ウィジェット　キュー参加許可申請の通知
class QueAllowMassege extends StatelessWidget{
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return Container(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          //アイコンの円
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          //テキスト　通知
          SizedBox(
            width: _width * 0.95,
            child: ElevatedButton(
              child:
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Container(
                  alignment: Alignment.center,
                  child: Text(
                    textAlign: TextAlign.left,
                    '〇〇さんが\n\n'
                        'キュー名：\n卵クラブひよこくらぶこっこクラブ太鼓叩く思考グラフ六個うばう '
                        '\n\nへの参加許可を申請しています。',
                    style: TextStyle(
                      fontFamily: 'Murecho',//カスタムフォント
                      fontWeight: FontWeight.w400,
                      fontSize: 20,
                    ),
                  ),
                ),
              ),
              onPressed: () {
                pushScreen<dynamic>(
                  context,
                  screen: OwnerAllowPage(pushId :1,roomid: '', queid: '',),
                  withNavBar: false,
                );
              },
              style: ElevatedButton.styleFrom(
                elevation: 0,
                side: BorderSide(
                    color: Color.fromRGBO(36, 7, 255, 1),
                    width: 3
                ),
                foregroundColor: Colors.black, // 文字色変更
                backgroundColor: Colors.white, // 背景色変更
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15), // 角丸設定
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
//ウィジェット　ルーム入室許可申請がおりた通知
class RoomOkMassege extends StatelessWidget{
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return Container(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          //アイコンの円
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          //テキスト　通知
          SizedBox(
            width: _width * 0.95,
            child: ElevatedButton(
              child:
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Container(
                  alignment: Alignment.center,
                  child: Text(
                    textAlign: TextAlign.left,
                    '□□さんが\n\n'
                        'ルーム名：\n卵クラブひよこくらぶこっこクラブ太鼓叩く思考グラフ六個うばう '
                        '\n\nへの入室を許可しました。',
                    style: TextStyle(
                      fontFamily: 'Murecho',//カスタムフォント
                      fontWeight: FontWeight.w400,
                      fontSize: 20,
                    ),
                  ),
                ),
              ),
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                      settings: RouteSettings(name:'/RoomPlayerPage'),
                      builder: (BuildContext context) => RoomPlayersPage(
                        homeid: '', roomid: '', icon: '', myname: '',),
                    )
                );
              },
              style: ElevatedButton.styleFrom(
                elevation: 0,
                side: BorderSide(
                    color: Color.fromRGBO(131, 6, 255, 1),
                    width: 3
                ),
                foregroundColor: Colors.black, // 文字色変更
                backgroundColor: Colors.white, // 背景色変更
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15), // 角丸設定
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
//ウィジェット　キュー参加許可申請がおりた通知
class QueOkMassege extends StatelessWidget{
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return Container(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          //アイコンの円
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          //テキスト　通知
          SizedBox(
            width: _width * 0.95,
            child: ElevatedButton(
              child:
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Container(
                  alignment: Alignment.center,
                  child: Text(
                    textAlign: TextAlign.left,
                    '□□さんが\n\n'
                        'キュー名：\n卵クラブひよこくらぶこっこクラブ太鼓叩く思考グラフ六個うばう '
                        '\n\nへの参加を許可しました。',
                    style: TextStyle(
                      fontFamily: 'Murecho',//カスタムフォント
                      fontWeight: FontWeight.w400,
                      fontSize: 20,
                    ),
                  ),
                ),
              ),
              onPressed: () {
                pushScreen<dynamic>(
                  context,
                  screen: QueSubscribePage(
                    title:'',
                    sub:'',
                    queCount: 0,
                    timeLimit: null,
                    peopleLimit: 0,
                    peopleCount: 0,
                    roomid: '',
                    queid: '',
                    myid: '', startTime: null, quepassword: '',delete: true,),
                  withNavBar: false,
                );
              },
              style: ElevatedButton.styleFrom(
                elevation: 0,
                side: BorderSide(
                    color: Color.fromRGBO(36, 7, 255, 1),
                    width: 3
                ),
                foregroundColor: Colors.black, // 文字色変更
                backgroundColor: Colors.white, // 背景色変更
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15), // 角丸設定
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
//ウィジェット　ルーム出題者としての権利が与えられた通知
class RoomOwnerMassege extends StatelessWidget{
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return Container(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          //アイコンの円
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          //テキスト　通知
          SizedBox(
            width: _width * 0.95,
            child: ElevatedButton(
              child:
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Container(
                  alignment: Alignment.center,
                  child: Text(
                    textAlign: TextAlign.left,
                    '□□さんが\n\n'
                        'ルーム名：\n卵クラブひよこくらぶこっこクラブ太鼓叩く思考グラフ六個うばう '
                        '\n\nへの入室を許可しました。',
                    style: TextStyle(
                      fontFamily: 'Murecho',//カスタムフォント
                      fontWeight: FontWeight.w400,
                      fontSize: 20,
                    ),
                  ),
                ),
              ),
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                      settings: RouteSettings(name:'/RoomPlayerPage'),
                      builder: (BuildContext context) => RoomPlayersPage(homeid: '', roomid: '', icon: '', myname: '',),
                    )
                );
              },
              style: ElevatedButton.styleFrom(
                elevation: 0,
                side: BorderSide(
                    color: Color.fromRGBO(131, 6, 255, 1),
                    width: 3
                ),
                foregroundColor: Colors.black, // 文字色変更
                backgroundColor: Colors.white, // 背景色変更
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15), // 角丸設定
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
//ウィジェット　キュー回答期限た通知
class QueLimitMassege extends StatelessWidget{
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return Container(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          //アイコンの円
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          //テキスト　通知
          SizedBox(
            width: _width * 0.95,
            child: ElevatedButton(
              child:
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Container(
                  alignment: Alignment.center,
                  child: Text(
                    textAlign: TextAlign.left,
                    '□□さんが\n\n'
                        'キュー名：\n卵クラブひよこくらぶこっこクラブ太鼓叩く思考グラフ六個うばう '
                        '\n\nへの参加を許可しました。',
                    style: TextStyle(
                      fontFamily: 'Murecho',//カスタムフォント
                      fontWeight: FontWeight.w400,
                      fontSize: 20,
                    ),
                  ),
                ),
              ),
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                      settings: RouteSettings(name: '/AnswerMakePage'),
                      builder: (BuildContext context) => AnswerMakePage(list: null, roomid: '', queid: '', myid: '', timeLimit: null, peopleLimit: null, queCount: 0, startTime: null, title: '',),
                    )
                );
              },
              style: ElevatedButton.styleFrom(
                elevation: 0,
                side: BorderSide(
                    color: Color.fromRGBO(36, 7, 255, 1),
                    width: 3
                ),
                foregroundColor: Colors.black, // 文字色変更
                backgroundColor: Colors.white, // 背景色変更
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15), // 角丸設定
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
//ウィジェット　ルームランキング発表の通知
class RoomRankMassege extends StatelessWidget{
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return Container(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          //アイコンの円
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          //テキスト　通知
          SizedBox(
            width: _width * 0.95,
            child: ElevatedButton(
              child:
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Container(
                  alignment: Alignment.center,
                  child: Text(
                    textAlign: TextAlign.left,
                        'ルーム名：\n卵クラブひよこくらぶこっこクラブ太鼓叩く思考グラフ六個うばう '
                        '\n\nにて、ルームランキングが発表されました。',
                    style: TextStyle(
                      fontFamily: 'Murecho',//カスタムフォント
                      fontWeight: FontWeight.w400,
                      fontSize: 20,
                    ),
                  ),
                ),
              ),
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                      settings: RouteSettings(name:'/RankPage'),
                      builder: (BuildContext context) => RankPage(
                        pushId: 1,
                        myid: '',
                        roomid: '',
                        rankid: '',
                        plan: '',
                        rankname: '', quelist: {},

                      ),
                    )
                );
              },
              style: ElevatedButton.styleFrom(
                elevation: 0,
                side: BorderSide(
                    color: Color.fromRGBO(190, 2, 255, 1),
                    width: 3
                ),
                foregroundColor: Colors.black, // 文字色変更
                backgroundColor: Colors.white, // 背景色変更
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15), // 角丸設定
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
//ウィジェット　キューランキング発表の通知
class QueRankMassege extends StatelessWidget{
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return Container(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          //アイコンの円
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          //テキスト　通知
          SizedBox(
            width: _width * 0.95,
            child: ElevatedButton(
              child:
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Container(
                  alignment: Alignment.center,
                  child: Text(
                    textAlign: TextAlign.left,
                        'イベント：\n卵クラブひよこくらぶこっこクラブ太鼓叩く思考グラフ六個うばう '
                        '\n\nへにて、イベントランキングが発表されました。',
                    style: TextStyle(
                      fontFamily: 'Murecho',//カスタムフォント
                      fontWeight: FontWeight.w400,
                      fontSize: 20,
                    ),
                  ),
                ),
              ),
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                      settings: RouteSettings(name: '/RankPage'),
                      builder: (BuildContext context) => RankPage(
                        pushId: 1,
                        plan: '',
                        rankname: '', myid: '', roomid: '', rankid: '', quelist: {},
                      ),
                    )
                );
              },
              style: ElevatedButton.styleFrom(
                elevation: 0,
                side: BorderSide(
                    color: Color.fromRGBO(190, 2, 255, 1),
                    width: 3
                ),
                foregroundColor: Colors.black, // 文字色変更
                backgroundColor: Colors.white, // 背景色変更
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15), // 角丸設定
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}