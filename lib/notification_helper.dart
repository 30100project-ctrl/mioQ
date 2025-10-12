import 'dart:io';
import 'package:flutter_app_badger/flutter_app_badger.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationHelper {
  static final _flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  // 通知を削除する関数
  static Future<void> cancelNotification(int id) async {
    await _flutterLocalNotificationsPlugin.cancel(id);
    // 通知を個別に消した際にバッジ数も更新したい場合は、
    // ここで現在の通知数を再計算して FlutterAppBadger.updateBadgeCount() を呼ぶか、
    // 単純にリセットしてしまうかなどの検討が必要
    await _updateBadgeAfterNotificationChange();
  }

  // 全ての通知を削除する関数
  static Future<void> cancelAllNotifications() async {
    await _flutterLocalNotificationsPlugin.cancelAll();
    await resetBadge(); // 全ての通知を消したらバッジもリセット
  }

  // バッジの数をリセットする関数 (iOS と Android 両対応)
  static Future<void> resetBadge() async {
    // flutter_app_badger を使ってバッジを0にする (実際には削除)
    await FlutterAppBadger.removeBadge();
    print("App badge count reset.");
  }

  // 特定の数にバッジを更新する関数 (オプション)
  static Future<void> updateBadgeCount(int count) async {
    if (count > 0) {
      await FlutterAppBadger.updateBadgeCount(count);
      print("App badge count updated to: $count");
    } else {
      await FlutterAppBadger.removeBadge();
      print("App badge count reset (as count was <= 0).");
    }
  }

  // 通知の追加・削除時にバッジ数を適切に更新するためのヘルパー (実装例)
  // この関数は、現在表示されている (またはスケジュールされている) 通知の数に基づいて
  // バッジを更新するロジックを持つ必要があります。
  // flutter_local_notifications の `pendingNotificationRequests()` や
  // `getActiveNotifications()` (バージョンによる) を使って現在の通知数を取得し、
  // それを `updateBadgeCount` に渡すなどの実装が考えられます。
  static Future<void> _updateBadgeAfterNotificationChange() async {
    // 例: アクティブな通知の数を取得してバッジを更新する
    // (注意: getActiveNotifications は v10 以降で利用可能。それ以前は pendingNotificationRequests)
    // FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
    // final List<ActiveNotification> activeNotifications = await _plugin.getActiveNotifications() ?? [];
    // await updateBadgeCount(activeNotifications.length);

    // より単純なアプローチとして、通知を消したら常にバッジをリセットするなら resetBadge() を呼ぶ
    // または、サーバー側で未読管理していて、それを元にバッジ数を更新するならそのロジックを呼ぶ
    print("Notification changed, consider updating badge count accordingly.");
    // ここでは一旦リセットする例
    // await resetBadge();
  }

  // --- flutter_local_notifications の初期化処理など ---
  // (もしあれば、ここに記述)
  static Future<void> initialize() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher'); // アプリアイコンを指定

    final DarwinInitializationSettings initializationSettingsIOS =
    const DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true, // バッジの許可をリクエスト
      requestSoundPermission: true,
    );

    final InitializationSettings initializationSettings =
    InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: onDidReceiveNotificationResponse,
    );

    // iOSフォアグラウンド通知設定 (必要に応じて)
    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  static void onDidReceiveLocalNotification(
      int id, String? title, String? body, String? payload) async {
    // iOS 9以前のフォアグラウンド通知受信時の処理
    print('onDidReceiveLocalNotification: id $id, title $title, body $body, payload $payload');
  }

  static void onDidReceiveNotificationResponse(NotificationResponse notificationResponse) async {
    final String? payload = notificationResponse.payload;
    if (notificationResponse.payload != null) {
      print('notification payload: $payload');
    }
    // ここで通知タップ時の画面遷移などを行う
    // 例: navigatorKey.currentState?.pushNamed('/detail-page', arguments: payload);

    // 通知をタップして開いたらバッジを更新する (例: 1減らすか、関連通知を消して再計算)
    // await cancelNotification(notificationResponse.id!); // タップされた通知を消す
    // await _updateBadgeAfterNotificationChange(); // バッジ数を更新
  }

  // テスト用の通知表示関数 (バッジ付き)
  static Future<void> showNotificationWithBadge(int id, String title, String body, int badgeNumber) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
    AndroidNotificationDetails('your_channel_id', 'your_channel_name',
      channelDescription: 'your_channel_description',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: false,
      // Androidでは通知自体にnumberを設定することでバッジ風表示が可能 (ランチャー依存)
      // number: badgeNumber, // 必要に応じて
    );


    final DarwinNotificationDetails iOSPlatformChannelSpecifics =
    DarwinNotificationDetails(
      badgeNumber: badgeNumber, // ここでバッジ数を指定
    );

    final NotificationDetails platformChannelSpecifics =
    NotificationDetails(android: androidPlatformChannelSpecifics, iOS: iOSPlatformChannelSpecifics);

    await _flutterLocalNotificationsPlugin.show(
        id, title, body, platformChannelSpecifics,
        payload: 'item x');

    // flutter_app_badger を使って明示的にバッジを更新
    await updateBadgeCount(badgeNumber);
  }
}