import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

class PushPage extends StatefulWidget {
  const PushPage({super.key});

  @override
  State<PushPage> createState() => _PushPageState();
}

class _PushPageState extends State<PushPage> {
  String tokenText = 'トークンはまだありません';

  final fcm = FirebaseMessaging.instance;
  Future getToken() async {
    final token = await fcm.getToken();
    setState(() {
      tokenText = token!;
    });
  }

  final functions = FirebaseFunctions.instanceFor(region: 'asia-northeast1');
  Future<void> push(String token) async {
    try {
      final HttpsCallable callable = functions.httpsCallable('pushTalk');
      await callable.call({
        'title': 'Push通知テスト',
        'body': '万個万個',
        'token': tokenText
      });// 関数を呼び出し、引数を渡す
    } catch (e) {
      print('エラー: $e'); // エラーハンドリング
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Push Page')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(tokenText),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: ElevatedButton(
                  onPressed: () async {
                    getToken();
                    print(tokenText);
                  },
                  child: const Text('トークン発行')),
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: ElevatedButton(
                  onPressed: () async {
                    push(tokenText);
                  },
                  child: const Text('通知')),
            )
          ],
        ),
      ),
    );
  }
}

// const functions = require('firebase-functions');
// const admin = require('firebase-admin');
//
// // Create and Deploy Your First Cloud Functions
// // https://firebase.google.com/docs/functions/write-firebase-functions
// admin.initializeApp();
//
// exports.deleteUser = functions
//     .region("us-central1")
// .firestore.document("deleteData/{docId}")
// .onCreate(async (snap, context) => {
// const deleteDocument = snap.data();
// const uid = deleteDocument.uid;
//
// // Authenticationのユーザーを削除する
// await admin.auth().deleteUser(uid);
// });
//
// exports.answerLimit = functions
//     .region('asia-northeast1')
// .firestore.document("users/{docId}/hostRoom/{docId}")
// .onCall(async (data, _response) => {
// const title = data.title;  // dataに格納されている引数を受け取る
// const body = data.body;
// const token = data.token;
//
// const message = {
//   notification: {
//     title: title,
//     body: body
//   },
//   data: {
//     title: title,
//     body: body
//   },
//   android: {
//     notification: {
//       sound: 'default',
//       click_action: 'FLUTTER_NOTIFICATION_CLICK',
//     },
//   },
//   apns: {
//     payload: {
//       aps: {
//         badge: 1,
//         sound: 'default'
//       },
//     },
//   },
//   token: token
// };
// pushToDevice(token, message);
// });
//
// exports.pushTalk = functions.region('asia-northeast1').https
//     .onCall(async (data, _response) => {
// const title = data.title;  // dataに格納されている引数を受け取る
// const body = data.body;
// const token = data.token;
//
// const message = {
//   notification: {
//     title: title,
//     body: body
//   },
//   data: {
//     title: title,
//     body: body
//   },
//   android: {
//     notification: {
//       sound: 'default',
//       click_action: 'FLUTTER_NOTIFICATION_CLICK',
//     },
//   },
//   apns: {
//     payload: {
//       aps: {
//         badge: 1,
//         sound: 'default'
//       },
//     },
//   },
//   token: token
// };
// pushToDevice(token, message);
// });
//
//
//
// function pushToDevice(token, payload) {
//
//   admin.messaging().send(payload)
//       .then(_pushResponse => {
//   return {
//   text: token
//   };
//   })
//       .catch(error => {
//   throw new functions.https.HttpsError('unknown', error.message, error);
//   });
// }
// // // Create and Deploy Your First Cloud Functions
// // // https://firebase.google.com/docs/functions/write-firebase-functions
// //
// // exports.helloWorld = functions.https.onRequest((request, response) => {
// //   functions.logger.info("Hello logs!", {structuredData: true});
// //   response.send("Hello from Firebase!");
// // });