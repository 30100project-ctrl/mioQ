import 'dart:io';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:eraser/eraser.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/answer/answer_fin_page.dart';
import 'package:qganizer/answer/edit/answer_check_page.dart';
import 'package:qganizer/answer/edit/answer_edit_page.dart';
import 'package:qganizer/answer/edit/answer_recheck_page.dart';
import 'package:qganizer/answer/make/answer_make_page.dart';
import 'package:qganizer/answer/owner/owner_allow_page.dart';
import 'package:qganizer/answer/owner/owner_answer_page.dart';
import 'package:qganizer/answer/owner/owner_check_page.dart';
import 'package:qganizer/firebase_options.dart';
import 'package:qganizer/login/login_send_resetmail_page.dart';
import 'package:qganizer/login/login_yet_page.dart';
import 'package:qganizer/my/my_checker_page.dart';
import 'package:qganizer/my/my_friend_page.dart';
import 'package:qganizer/my/my_home_page.dart';
import 'package:qganizer/my/player_checker_page.dart';
import 'package:qganizer/my/player_home_page.dart';
import 'package:qganizer/push_notification_service.dart';
import 'package:qganizer/que/make/que_make_add_page.dart';
import 'package:qganizer/que/make/que_make_check_page.dart';
import 'package:qganizer/que/make/que_make_choice_page.dart';
import 'package:qganizer/que/make/que_make_content_page.dart';
import 'package:qganizer/que/make/que_make_edit_page.dart';
import 'package:qganizer/que/make/que_make_qcheck_page.dart';
import 'package:qganizer/que/make/que_make_rule_page.dart';
import 'package:qganizer/que/make/saves/que_make_save_page.dart';
import 'package:qganizer/que/make/saves/que_save_content_page.dart';
import 'package:qganizer/que/que_subscribe_page.dart';
import 'package:qganizer/rank/rank_make_qlist_page.dart';
import 'package:qganizer/rank/rank_make_que_page.dart';
import 'package:qganizer/rank/rank_make_room_page.dart';
import 'package:qganizer/rank/rank_make_rule_page.dart';
import 'package:qganizer/rank/rank_make_select_page.dart';
import 'package:qganizer/rank/rank_page.dart';
import 'package:qganizer/rank/rank_qcheck_page.dart';
import 'package:qganizer/room/make/room_make_check_iipage.dart';
import 'package:qganizer/room/make/room_make_limit_buy_page.dart';
import 'package:qganizer/room/make/room_make_rule_page.dart';
import 'package:qganizer/room/make/room_make_save_page.dart';
import 'package:qganizer/room/make/room_make_select_page.dart';
import 'package:qganizer/room/owner/limit/room_owner_buy_edit_page.dart';
import 'package:qganizer/room/owner/limit/room_owner_ledit_page.dart';
import 'package:qganizer/room/owner/limit/room_owner_limit_page.dart';
import 'package:qganizer/room/owner/limit/room_owner_lrecheck_page.dart';
import 'package:qganizer/room/owner/room_owner_allow_page.dart';
import 'package:qganizer/room/owner/spread/room_owner_sedit_page.dart';
import 'package:qganizer/room/owner/spread/room_owner_spread_page.dart';
import 'package:qganizer/room/owner/spread/room_owner_srecheck_page.dart';
import 'package:qganizer/room/room_my_page.dart';
import 'package:qganizer/room/room_players_page.dart';
import 'package:qganizer/search/search_home_page.dart';
import 'package:qganizer/setting_page.dart';
import 'package:qganizer/start/start_home_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';
import 'package:qganizer/stock/stock_massege_page.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'answer/make/answer_make_new_check_page.dart';
import 'answer/owner/owner_answer_check_page.dart';
import 'lock_bat_page.dart';
import 'login/login_already_page.dart';
import 'login/login_check_model.dart';
import 'login/login_check_page.dart';
import 'login/login_send_page.dart';
import 'my/my_check_page.dart';
import 'my/my_profile_page.dart';
import 'my/player_check_page.dart';

// プッシュ通知バックグラウンドのHandler
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('Handling a background message: ${message.messageId}');
  final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  final notification = message.notification;

  final channel = const AndroidNotificationChannel(
    'fcm_sample_app_channel',
    'FcmSample App Notifications',
    description: 'This channel is used for FcmSample App notifications.',
    importance: Importance.high,
  );

  flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
      AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);

  flutterLocalNotificationsPlugin.show(
    notification.hashCode,
    notification!.title,
    notification.body,
    NotificationDetails(
      android: AndroidNotificationDetails(
        channel.id,
        channel.name,
        channelDescription: channel.description,
        icon: '@mipmap/ic_launcher',
      ),
    ),
  );
}

void main() async{

  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform);
  pushNotifications.initializePushNotifications(
    handler: _firebaseMessagingBackgroundHandler,
  );

  final token = await pushNotifications.messaging.getToken();
  print('💬 FCM TOKEN: $token');

  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // バックグラウンド通知の設定
  final messaging = FirebaseMessaging.instance;
  // 通知の許可をリクエスト
  await messaging.requestPermission(
    alert: true, // 通知が表示されるかどうか
    announcement: false, // アナウンスメント通知が有効かどうか
    badge: true, // バッジ（未読件数）が更新されるかどうか
    carPlay: false, // CarPlayで通知が表示されるかどうか
    criticalAlert: false, // 重要な通知（サイレントではない）が有効かどうか
    provisional: false, // 仮の通知（ユーザーによる設定を尊重）が有効かどうか
    sound: true, // 通知にサウンドが含まれるかどうか
  );

  FlutterLocalNotificationsPlugin()
    ..resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission()
    ..initialize(const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    ));
  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true, // フォアグラウンドで通知が表示されるかどうか
    badge: false, // バッジ（未読件数）が表示されるかどうか
    sound: true, // 通知にサウンドが含まれるかどうか
  );

  tz.initializeTimeZones();
  final locationName = await FlutterTimezone.getLocalTimezone();
  tz.setLocalLocation(tz.getLocation(locationName));

  runApp(MyApp());
}



// class MyApps extends StatelessWidget {
//   const MyApps({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Flutter Demo',
//       theme: ThemeData(
//         colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
//         useMaterial3: true,
//       ),
//       home: MyApp(),
//     );
//   }
// }

class MyApp extends HookWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // これで、useEffect のようなフックをここで安全に呼び出すことができます
    useEffect(
          () {
        // アプリを開いている場合にバナーを表示（Android）
        pushNotifications.handleNotification();
        Future.wait(
          [
            // 権限リクエストの設定
            pushNotifications.settingPushNotification(),
          ],
        );
        return null;
      },
      const [],
    );

    return MaterialApp(
      title: 'Flutter Demo',
      home:ChangeNotifierProvider<LoginCheckModel>(
        create: (_) => LoginCheckModel()..fetchUser(),
        child: Consumer<LoginCheckModel>(
            builder: (context, model, child) {
            return Container( // または MaterialApp の home: プロパティなど
              child: StreamBuilder<User?>(
                // Firebaseの認証状態の変更を監視するストリーム
                stream: FirebaseAuth.instance.authStateChanges(),
                builder: (context, snapshot) {
                  // 1. 接続状態を待っている間は、ローディング表示を出す
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  }

                  // 2. データ（Userオブジェクト）が存在する場合 = ログイン済み
                  if (snapshot.hasData) {
                    print("authStateChanges: ログイン状態を検知しました。ホーム画面に遷移します。");
                    return StartHomePage(); // ★ ログイン済みの場合はホーム画面へ
                  }

                  // 3. データが存在しない場合 = 未ログイン
                  print("authStateChanges: 未ログイン状態を検知しました。ログイン画面に遷移します。");
                  return LoginAlreadyPage(); // ★ 未ログインの場合はログイン画面へ
                },
              ),
            );
          }
        ),
      ),
      onGenerateRoute: (settings) {
        if (settings.name == '/RankMakeQuePage') {
          // ↓settings.argumentsに渡された引数入ってる
          final info = settings.arguments as Map;
          return MaterialPageRoute(
            builder: (context) {
              // ↓こんな感じで引数をコンストラクタに渡せるので便利
              return RankMakeQuePage(
                // args = "渡したい引数"
                roomid: info['roomid'],
                rankplan: info['rankplan'], openlimit: '', roomname: '',
              );
            },
          );
        }else if(settings.name == '/SkipRankMakeQuePage'){
          final info = settings.arguments as Map;
          return MaterialPageRoute(
            builder: (context) {
              // ↓こんな感じで引数をコンストラクタに渡せるので便利
              return RankMakeRulePage(
                // args = "渡したい引数"
                roomid: info['roomid'],
                rankplan: info['rankplan'],
                queList: info['queList'], roomname: '',
              );
            },
          );
        }
      },
      routes: {
        //任意の画面に遷移するために使う名前

        //Setting
        '/SettingPage':(BuildContext context) => SettingPage(pushId: 1,),

        //Answer
        '/AnswerMakePage':(BuildContext context) => AnswerMakePage(timeLimit: null,list: null, roomid: '', queid: '', myid: '', peopleLimit: null, queCount: 0, startTime: null, title: '',),
        '/AnswerMakeNewCheckPage':(BuildContext context) => AnswerMakeNewCheckPage(list: null, roomid: '', queid: '', myid: '', timeLimit: null, peopleLimit: null, startTime: null, title: '',),
        '/AnswerCheckPage':(BuildContext context) => AnswerCheckPage(
          title:'',
          sub:'',
          timeLimit: null,
          peopleLimit: 0,
          peopleCount: 0,
          myid: '',
          queid: '',
          roomid: '', queCount: 0, startTime: null, finhand: null,quepassword: '',),
        '/AnswerEditPage':(BuildContext context) => AnswerEditPage(
          timeLimit: null,list: null, roomid: '',
          queid: '', myid: '', queCount: 0,
          startTime: null, finhand: null, title: '',),
        '/AnswerRecheckPage':(BuildContext context) => AnswerRecheckPage(
          timeLimit:null,list: null, myid: '',
          roomid: '', queid: '', startTime: null,
           title: '',),
        '/AnswerFinPage':(BuildContext context) => AnswerFinPage(
          myid: '',
          roomid:'',
          queid: '',
          title: '',
          sub: '',
          timeLimit: null,
          owner: false, timeset: null,
          startTime: null,
        ),

        //Owner
        '/OwnerCheckPage':(BuildContext context) => OwnerCheckPage(
          peopleLimit: 0,
          peopleCount: 0,
          myid: '',
          roomid: '',
          queid:'',
          title: '',
          sub: '',
          startTime: null,
          timeLimit:null, finhand: null, myname: '',

        ),
        '/OwnerAllowPage':(BuildContext context) => OwnerAllowPage(roomid: '', queid: '', pushId: 1,),
        '/OwnerAnswerPage':(BuildContext context) => OwnerAnswerPage(
           myid: '', roomid: '', queid: '', queCount: null, cancel: null, title: '', roomname: '', openlimit: '', myname: '',),
        '/OwnerAnswerCheckPage':(BuildContext context) => OwnerAnswerCheckPage(
          list: null, myid: '', roomid: '', queid: '', cancel: null, title: '', openlimit: '', roomname: '', myname: '',),

        //login
        '/LoginAlreadyPage':(BuildContext context) => LoginAlreadyPage(),
        '/LoginCheckPage':(BuildContext context) => LoginCheckPage(
          password: '',
          name: '',
          email: '',
          username: ''
        ),
        '/LoginSendPage':(BuildContext context) => LoginSendPage(
          password: '',
          name: '',
          email: '',
          username: '',),
        '/LoginSendResetmailPage':(BuildContext context) => LoginSendResetmailPage(
        ),
        '/LoginYetPage':(BuildContext context) => LoginYetPage(),

        //start
        '/StartHomePage':(BuildContext context) => StartHomePage(),

        //My
        '/MyHomePage':(BuildContext context) => MyHomePage(pushId: 1,
        ),
        '/MyProfilePage':(BuildContext context) => MyProfilePage(
          icon: '',
          name: '', sub: '', url1: '', url2: '',private:false),
        '/MyCheckPage':(BuildContext context) => MyCheckPage(myuid: '', pushId: 1,),
        '/PlayerCheckPage':(BuildContext context) => PlayerCheckPage(myuid: '', pushId: 1,),
        '/MyCheckerPage':(BuildContext context) => MyCheckerPage(myuid: '', pushId: 1,),
        '/PlayerCheckerPage':(BuildContext context) => PlayerCheckerPage(myuid: '', pushId: 1,),
        '/MyFriendPage':(BuildContext context) => MyFriendPage(),
        '/PlayerHomePage':(BuildContext context) => PlayerHomePage(id: '', idList: [], pushId: 1,),

        //Rank
        '/RankPage':(BuildContext context) => RankPage(
          myid: '', roomid: '', rankid: '', plan: '', rankname: '', quelist: {}, pushId: 1,
        ),
        '/RankCheckPage':(BuildContext context) => RankCheckPage(
          rankname: '', rankpassword: '', openmode: '',
          openlimit: '', playerPoint: '', playerRank: '',
          plan: '', roomid: '', queList: {}, roomname: '',),
        '/RankMakeSelectPage':(BuildContext context) => RankMakeSelectPage(roomid: '', openlimit: ''
            '', roomname: '',),
        '/RankMakeRoomPage':(BuildContext context) => RankMakeRoomPage(),
        '/RankMakeRulePage':(BuildContext context) => RankMakeRulePage(queList: {}, rankplan: '', roomid: '', roomname: '',),
        '/RankMakeQlistPage':(BuildContext context) => RankMakeQlistPage(queList: {},),

        //que
        '/QueMakeChoicePage':(BuildContext context) => QueMakeChoicePage(openlimit: '',),
        '/QueMakeContentPage':(BuildContext context) => QueMakeContentPage(
          icon: '', queLimit: 0, queCount: 0,roomname: '', id: '', queList: [], openlimit: '', pushId: 1,
        ),
        '/QueMakeAddPage':(BuildContext context) => QueMakeAddPage(length: 0,),
        '/QueMakeEditPage':(BuildContext context) => QueMakeeditPage(
          title: '', wordList: '',
          truePoint: 0, falsePoint: 0, carful: '', answer: '', type: '', backup: null, count: 0,),
        '/QueMakeRulePage':(BuildContext context) => QueMakeRulePage(
         icon: '', title: '', sub: '', id: '', queList: [], roomname: '',
        starttime: Timestamp.now(),
          endtime: Timestamp.now(), startTimeFree: false, endTimeFree: false, openlimit: '', pushId: 1,),
        '/QueMakeCheckPage':(BuildContext context) => QueMakeCheckPage(
          icon:'',title: '', sub: '', id: '',  starttime: Timestamp.now(),
          endtime: Timestamp.now(), queList: [], roomname: '', starttimefree: null, endtimefree: null, openlimit: '', pushId: 1,
        ),
        '/QueMakeSavePage':(BuildContext context) => QueMakeSavePage(roomid: '', icon: '', roomname: '',
          queCount: 0, queLimit: 0, openlimit: '',),
        '/QueMakeContentPage':(BuildContext context) => QueSaveContentPage(
            openmode: '', roomname: '', icon: '', title: '', sub: '',
            queLimit: 0, queCount: 0, startTime: null,
            timeLimit: null, peopleCount: 0, peopleLimit: 0, myid: '', roomid: '',
            queid: '', queList: [], startTimeFree: null, endTimeFree: null, openlimit: '',),
        '/QueMakeQcheckPage':(BuildContext context) => QueMakeQcheckPage(queList: [],),
        '/QueSubscribePage':(BuildContext context) => QueSubscribePage(
          title:'',
          sub:'',
          queCount: 0,
          timeLimit: null,
          peopleLimit: 0,
          peopleCount: 0,
          roomid: '', queid: '', myid: '', startTime: null, quepassword: '', delete: true,),

        //Room
        '/RoomMyPage':(BuildContext context) => RoomMyPage(icon: '',id: '', myname: '', pushId: 1,),
        '/RoomPlayersPage':(BuildContext context) => RoomPlayersPage(icon:'',homeid: '', roomid: '', myname: '',),
        '/RoomMakeSavePage':(BuildContext context) => RoomMakeSavePage(),
        '/RoomMakeSelectPage':(BuildContext context) => RoomMakeSelectPage(private: false,),
        '/RoomMakeLimitBuyPage':(BuildContext context) => RoomMakeLimitBuyPage(
          plan: '',private: false,),
        '/RoomMakeRulePage':(BuildContext context) => RoomMakeRulePage(
          plan: '', cap: 0, queCount: 0, peopleCount: 0,private: false,),
        '/RoomMakeCheckPage':(BuildContext context) => RoomMakeCheckPage(
          roomname: '', roomsub: '', roompassword: '',
          openmode: '', openlimit: '', playerPoint: '',
          playerRank: '', plan: '', queCount: null,
          peopleCount: null, cap: null,private: false,),
        '/RoomOwnerLimitPage':(BuildContext context) => RoomOwnerLimitPage(
            roomname: '', roomsub: '', roompassword: '', openlimit: '',  plan: '',
            queCount: 0, peopleCount: 0, cap: 0, queLimit: 0,peopleLimit: 0, id: '', pushId: 1,),
        ''
        '/RoomOwnerSpreadPage':(BuildContext context) => RoomOwnerSpreadPage(
          roomname: '', roomsub: '', roompassword: '',
          openlimit: '',  plan: '',
          queCount: 0, peopleCount: 0, cap: 0, queLimit: 0,peopleLimit: 0, id: '', pushId: 1,
        ),
        '/RoomOwnerLeditPage':(BuildContext context) => RoomOwnerLeditPage(
            roomname: '', roomsub: '', roompassword: '', openlimit: '', id: '',),
        '/RoomOwnerLrecheckPage':(BuildContext context) => RoomOwnerLrecheckPage(
            roomname: '', roomsub: '', roompassword: '', openlimit: '', id: '',),
        '/RoomOwnerSeditPage':(BuildContext context) => RoomOwnerSeditPage(
          roomname: '', roomsub: '', roompassword: '', openlimit: '',id: '',
        ),
        '/RoomRemoveDialog':(BuildContext context) => RoomRemoveDialog(
          roomname: '', roomsub: '', roompassword: '', openlimit: '', id: '',
        ),
        '/RoomOwnerSrecheckPage':(BuildContext context) => RoomOwnerSrecheckPage(
          roomname: '', roomsub: '', roompassword: '', openlimit: '', id: '',),
        '/RoomOwnerBuyEditPage':(BuildContext context) => RoomOwnerBuyEditPage(
          peopleCount: null, queCount: null, id: ''),
        '/RoomOwnerAllowPage':(BuildContext context) => RoomOwnerAllowPage(openlimit: '',id: '',roomname: '', pushId: 1,),

        //Stock
        '/StockEventPage':(BuildContext context) => StockEventPage(pushId: 1,),
        '/StockMassegePage':(BuildContext context) => StockMassegePage(pushId: 1,),

        '/LockBarPage':(BuildContext context) => LockBarPage(pushId: 1,),
        '/RoomEventLockDialog':(BuildContext context) => RoomEventLockDialog(
          roompassword: '', roomid: '', id: '', icon: '',),
        '/RoomEventFriendDialog':(BuildContext context) => RoomEventFriendDialog(myid: '', roomid: '', id: '',),
        '/RoomOwnerBuyEditDialog':(BuildContext context) => RoomOwnerBuyEditDialog(
          queCount: null, peopleCount: null, id: '',
          newQueCount: null, newPeopleCount: null,),
        '/RoomMakeDialog':(BuildContext context) => RoomMakeDialog(
          roomname: '', roomsub: '', roompassword: '',
          openmode: '', openlimit: '', playerPoint: '',
          playerRank: '', plan: '', queCount: null,
          peopleCount: null, cap: null,),
        '/RoomSaveDialog':(BuildContext context) => RoomSaveDialog(
          roomname: '', roomsub: '', roompassword: '',
          openmode: '', openlimit: '', playerPoint: '',
          playerRank: '', plan: '', queCount: null,
          peopleCount: null, cap: null,
        ),
        '/QueFinhandDialog':(BuildContext context) => QueFinhandDialog(
          myid: '', roomid: '', queid: '', title: '', myname: '',
        ),

        //Search
        '/SearchHomePage':(BuildContext context) => SearchHomePage(pushId: 1,),
      },
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (AppLifecycleState.resumed == state) {
      Eraser.clearAllAppNotifications();
    }
  }

}
