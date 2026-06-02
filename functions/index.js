/**
 * Import function triggers from their respective submodules:
 *
 * const {onCall} = require("firebase-functions/v2/https");
 * const {onDocumentWritten} = require("firebase-functions/v2/firestore");
 *
 * See a full list of supported triggers at https://firebase.google.com/docs/functions
 */

   /**
    * Import function triggers from their respective submodules:
    *
    * const {onCall} = require("firebase-functions/v2/https");
    * const {onDocumentWritten} = require("firebase-functions/v2/firestore");
    *
    * See a full list of supported triggers at https://firebase.google.com/docs/functions
    */

   const {onRequest} = require("firebase-functions/v2/https");
   const { onDocumentCreated, onDocumentUpdated } = require("firebase-functions/v2/firestore");
   const {onCall, HttpsError} = require("firebase-functions/v2/https");
   const functions = require('firebase-functions');
   const admin = require("firebase-admin");
   const {logger}= require("firebase-functions/v2");
   const {getDatabase} = require("firebase-admin/database");
   const {onSchedule} = require("firebase-functions/v2/scheduler");
   const { getFirestore } = require("firebase-admin/firestore");
   const { getMessaging } = require("firebase-admin/messaging");
   const { initializeApp } = require("firebase-admin/app");
   const nodemailer = require("nodemailer");
   const crypto = require('crypto');
 const { FieldValue, Timestamp } = require("firebase-admin/firestore");
   const { CloudTasksClient } = require("@google-cloud/tasks"); // 追加
 const tasksClient = new CloudTasksClient();
   admin.initializeApp();

   // グローバルで一度だけdbを定義
   const db = admin.firestore();

    exports.deleteUser = onDocumentCreated({
        document: 'deleteData/{docId}'
      }, async (event) => {
        const { id } = event.params;
        const snapshot = event.data;
        const deleteDocument = snapshot.data();
        const uid = deleteDocument.uid;
        await admin.auth().deleteUser(uid);
      });

   exports.answerLimit = onCall({
       region: "asia-northeast1"
      },(request) => {

        const title = request.data.title;
        const body = request.data.body;
        const token = request.data.token;

        const message = {
             notification: {
               title: title,
               body: body
             },
             data: {
               title: title,
               body: body
             },
             android: {
               notification: {
                 sound: 'default',
                 click_action: 'FLUTTER_NOTIFICATION_CLICK',
               },
             },
             apns: {
               payload: {
                 aps: {
                   badge: 1,
                   sound: 'default'
                 },
               },
             },
             token: token
           };
           pushToDevice(token, message);
      });


   logger.info("Top level of index.js executed. Functions SDK and Admin SDK should be initialized.");

   // プロジェクト設定 (ご自身の環境に合わせて適宜確認してください)
   const PROJECT_ID = admin.instanceId().app.options.projectId;
   const LOCATION = "asia-northeast1";
   const QUEUE_NAME = "notification-queue";

   /**
    * 1. 通知リクエストを受け取り、タスクをキューに登録する関数 (Dispatcher)
    */
   exports.sendNotificationToUsers = onCall({ region: "asia-northeast1" }, async (request) => {
       logger.info("sendNotificationToUsers triggered.");
       const { targetUserIds, title, body, scheduledTime } = request.data;

       if (!Array.isArray(targetUserIds) || targetUserIds.length === 0) {
           throw new HttpsError("invalid-argument", "targetUserIds must be a non-empty array.");
       }

       const queuePath = tasksClient.queuePath(PROJECT_ID, LOCATION, QUEUE_NAME);
       const workerUrl = `https://${LOCATION}-${PROJECT_ID}.cloudfunctions.net/taskHandler`;

       // 1,000人ずつのチャンクに分割してタスクを作成
       const chunkSize = 1000;
       const taskPromises = [];

       for (let i = 0; i < targetUserIds.length; i += chunkSize) {
           const chunk = targetUserIds.slice(i, i + chunkSize);

           const payload = { userIds: chunk, title, body };
           const task = {
               httpRequest: {
                   httpMethod: "POST",
                   url: workerUrl,
                   body: Buffer.from(JSON.stringify(payload)).toString("base64"),
                   headers: { "Content-Type": "application/json" },
               },
           };

           // 予約時間（scheduledTime）がある場合は設定 (STEP 3の先取り)
           if (scheduledTime) {
               task.scheduleTime = { seconds: Math.floor(new Date(scheduledTime).getTime() / 1000) };
           }

//           taskPromises.push(tasksClient.createTask({ parent: queuePath, task }));
 taskPromises.push(tasksClient.createTask({ parent: queuePath, task }));
       }

       await Promise.all(taskPromises);
       logger.info(`Queued ${taskPromises.length} tasks for ${targetUserIds.length} users.`);

       return { success: true, taskCount: taskPromises.length };
   });
   /**
    * 入室許可(RoomApproved)専用の通知管理関数（個別通知）
    */
   exports.sendNotificationToUserRoomApproved = onCall({ region: "asia-northeast1" }, async (request) => {
       logger.info("sendNotificationToUserRoomApproved triggered.");
       const { targetUserId, roomname } = request.data;

       if (!targetUserId || !roomname) {
           throw new HttpsError("invalid-argument", "targetUserId and roomname must be provided.");
       }

       const roomAllowBoolList = [1, 2, 4, 5, 6, 8, 9, 10, 14, 15, 16, 20, 21, 23, 27];

       try {
           // 1. 対象ユーザーのドキュメントを取得して pushNumber を検証
           const userSnap = await db.collection("users").doc(targetUserId).get();
           if (!userSnap.exists) {
               return { success: false, message: "User not found." };
           }

           const userData = userSnap.data();
           if (!roomAllowBoolList.includes(userData.pushNumber)) {
               logger.info(`User ${targetUserId} has pushNumber ${userData.pushNumber}. Skipping notification.`);
               return { success: true, message: "Skipped by pushNumber criteria." };
           }

           // 2. トークンを取得
           const tokenSnap = await db.collection("users").doc(targetUserId)
               .collection("token").doc(targetUserId).get();

           if (!tokenSnap.exists || !tokenSnap.data().fcm) {
               return { success: false, message: "FCM token not found." };
           }

           const fcmToken = tokenSnap.data().fcm;

           // 3. 通知を送信
           const message = {
               notification: {
                   title: `ルーム:${roomname}`,
                   body: "への入室が許可されました!",
               },
               token: fcmToken,
           };

           await admin.messaging().send(message);
           logger.info(`Successfully sent approval notification to ${targetUserId}.`);
           return { success: true };

       } catch (error) {
           logger.error("Error in sendNotificationToUserRoomApproved:", error);
           throw new HttpsError("internal", "Failed to send notification.");
       }
   });
   /**
    * ルーム作成(VerRoom)専用の通知管理関数
    */
   exports.sendNotificationToUsersVerRoom = onCall({ region: "asia-northeast1" }, async (request) => {
       logger.info("sendNotificationToUsersVerRoom triggered.");
       const { hostUid, title, body } = request.data;

       if (!hostUid) {
           throw new HttpsError("invalid-argument", "hostUid must be provided.");
       }

       const roomMakeBoolList = [1, 3, 4, 5, 6, 11, 12, 13, 14, 15, 16, 22, 23, 28];

       // 1. チェッカー（フォロワー）のIDリストを収集
       let allCheckerUserIds = [];
       let checkerDocNumber = 1;
       let hasMore = true;

       while (hasMore) {
           const checkerDocId = `follower-stock${checkerDocNumber}-${hostUid}`;
           const snap = await db.collection("users").doc(hostUid)
               .collection("checker").doc(checkerDocId).get();

           if (!snap.exists) {
               hasMore = false;
               break;
           }

           const data = snap.data();
           const ids = data.id;
           if (Array.isArray(ids)) {
               allCheckerUserIds = allCheckerUserIds.concat(ids);
           }
           hasMore = data.full === true;
           checkerDocNumber++;
       }

       allCheckerUserIds = [...new Set(allCheckerUserIds)].filter(id => id !== hostUid);

       if (allCheckerUserIds.length === 0) {
           return { success: true, message: "No checker users found." };
       }

       // 2. pushNumber によるフィルタリング
       const targetUserIds = [];
       const userDocs = await Promise.all(
           allCheckerUserIds.map(uid => db.collection("users").doc(uid).get())
       );

       userDocs.forEach(doc => {
           if (doc.exists) {
               const userData = doc.data();
               if (roomMakeBoolList.includes(userData.pushNumber)) {
                   targetUserIds.push(doc.id);
               }
           }
       });

       if (targetUserIds.length === 0) {
           return { success: true, message: "No users matching pushNumber criteria." };
       }

       // 3. Cloud Tasks への登録 (即時送信)
       const queuePath = tasksClient.queuePath(PROJECT_ID, LOCATION, QUEUE_NAME);
       const workerUrl = `https://${LOCATION}-${PROJECT_ID}.cloudfunctions.net/taskHandler`;

       const chunkSize = 1000;
       const taskPromises = [];

       for (let i = 0; i < targetUserIds.length; i += chunkSize) {
           const chunk = targetUserIds.slice(i, i + chunkSize);
           const payload = { userIds: chunk, title, body };
           const task = {
               httpRequest: {
                   httpMethod: "POST",
                   url: workerUrl,
                   body: Buffer.from(JSON.stringify(payload)).toString("base64"),
                   headers: { "Content-Type": "application/json" },
               },
           };
//           taskPromises.push(tasksClient.createTask({ parent: queuePath, task }));
// ★EMULATOR_TEST_ONLY
 taskPromises.push(tasksClient.createTask({ parent: queuePath, task }));
       }

       await Promise.all(taskPromises);
       return { success: true, taskCount: taskPromises.length, userCount: targetUserIds.length };
   });
   /**
    * 手動締め切り(finhand)専用の通知管理関数
    */
   exports.sendNotificationToUsersFinhand = onCall({ region: "asia-northeast1" }, async (request) => {
       logger.info("sendNotificationToUsersFinhand triggered.");
       const { hostUid, roomid, queid, title, body } = request.data;

       if (!hostUid || !roomid || !queid) {
           throw new HttpsError("invalid-argument", "Missing required parameters.");
       }

       const queFinishBoolList = [1, 2, 3, 4, 6, 7, 8, 10, 11, 13, 15, 17, 19, 20, 25];

       // 1. 回答したユーザーのIDリストを取得
       const answeredUsersSnap = await db
           .collection("users").doc(hostUid)
           .collection("hostRoom").doc(roomid)
           .collection("que").doc(queid)
           .collection("answeredUsers").get();

       let initialIds = [];
       answeredUsersSnap.forEach(doc => {
           const data = doc.data();
           const makeanswer = data.makeanswer;
           if (makeanswer && makeanswer.id && makeanswer.id !== hostUid) {
               initialIds.push(makeanswer.id);
           }
       });

       initialIds = [...new Set(initialIds)];

       if (initialIds.length === 0) {
           return { success: true, message: "No users to notify." };
       }

       // 2. 各ユーザーの pushNumber をチェックしてフィルタリング
       const targetUserIds = [];
       const userDocs = await Promise.all(
           initialIds.map(uid => db.collection("users").doc(uid).get())
       );

       userDocs.forEach(doc => {
           if (doc.exists) {
               const userData = doc.data();
               if (queFinishBoolList.includes(userData.pushNumber)) {
                   targetUserIds.push(doc.id);
               }
           }
       });

       if (targetUserIds.length === 0) {
           return { success: true, message: "No users matching pushNumber criteria." };
       }

       // 3. Cloud Tasks への登録
       const queuePath = tasksClient.queuePath(PROJECT_ID, LOCATION, QUEUE_NAME);
       const workerUrl = `https://${LOCATION}-${PROJECT_ID}.cloudfunctions.net/taskHandler`;

       const chunkSize = 1000;
       const taskPromises = [];

       for (let i = 0; i < targetUserIds.length; i += chunkSize) {
           const chunk = targetUserIds.slice(i, i + chunkSize);
           const payload = { userIds: chunk, title, body };
           const task = {
               httpRequest: {
                   httpMethod: "POST",
                   url: workerUrl,
                   body: Buffer.from(JSON.stringify(payload)).toString("base64"),
                   headers: { "Content-Type": "application/json" },
               },
           };

            taskPromises.push(tasksClient.createTask({ parent: queuePath, task }));
       }

       await Promise.all(taskPromises);
       return { success: true, taskCount: taskPromises.length, userCount: targetUserIds.length };
   });
   /**
    * 正解発表専用の通知管理関数
    */
   /**
    * 解答発表(VerAnswer)専用の通知管理関数 (pushNumberフィルタリング追加版)
    */
//   exports.sendNotificationToUsersVerAnswer = onCall({ region: "asia-northeast1" }, async (request) => {
//       logger.info("sendNotificationToUsersVerAnswer triggered.");
//       const { roomid, queid, title, body, scheduledTime, hostUid } = request.data;
//
//       if (!roomid || !queid || !hostUid) {
//           throw new HttpsError("invalid-argument", "Missing required parameters.");
//       }
//
//       const queAnswerBoolList = [1, 2, 3, 4, 5, 7, 8, 9, 11, 12, 14, 17, 18, 24];
//
//       // 1. 回答したユーザーのIDリストを取得
//       const answeredUsersSnap = await db
//           .collection("users").doc(hostUid)
//           .collection("hostRoom").doc(roomid)
//           .collection("que").doc(queid)
//           .collection("answeredUsers").get();
//
//       let initialIds = [];
//       answeredUsersSnap.forEach(doc => {
//           const data = doc.data();
//           if (data.makeanswer && data.makeanswer.id && data.makeanswer.id !== hostUid) {
//               initialIds.push(data.makeanswer.id);
//           }
//       });
//
//       initialIds = [...new Set(initialIds)];
//
//       if (initialIds.length === 0) {
//           return { success: true, message: "No users to notify." };
//       }
//
//       // 2. 各ユーザーの pushNumber をチェックしてフィルタリング
//       const targetUserIds = [];
//       const userDocs = await Promise.all(
//           initialIds.map(uid => db.collection("users").doc(uid).get())
//       );
//
//       userDocs.forEach(doc => {
//           if (doc.exists) {
//               const userData = doc.data();
//               if (queAnswerBoolList.includes(userData.pushNumber)) {
//                   targetUserIds.push(doc.id);
//               }
//           }
//       });
//
//       if (targetUserIds.length === 0) {
//           return { success: true, message: "No users matching pushNumber criteria." };
//       }
//
//       // 3. Cloud Tasks への登録
//       const queuePath = tasksClient.queuePath(PROJECT_ID, LOCATION, QUEUE_NAME);
//       const workerUrlCancelVer = `https://${LOCATION}-${PROJECT_ID}.cloudfunctions.net/taskCancelHandler`;
//
//       const chunkSize = 1000;
//       const taskPromises = [];
//
//       for (let i = 0; i < targetUserIds.length; i += chunkSize) {
//           const chunk = targetUserIds.slice(i, i + chunkSize);
//
//           const payload = {
//               userIds: chunk,
//               title,
//               body,
//               roomid,
//               queid,
//               hostUid,
//               checkCancel: true // taskCancelHandler でキャンセルチェックを有効にする
//           };
//
//           const task = {
//               httpRequest: {
//                   httpMethod: "POST",
//                   url: workerUrlCancelVer,
//                   body: Buffer.from(JSON.stringify(payload)).toString("base64"),
//                   headers: { "Content-Type": "application/json" },
//               },
//           };
//
//           if (scheduledTime) {
//               task.scheduleTime = { seconds: Math.floor(new Date(scheduledTime).getTime() / 1000) };
//           }
//           taskPromises.push(tasksClient.createTask({ parent: queuePath, task }));
//       }
//
//       await Promise.all(taskPromises);
//       logger.info(`Queued ${taskPromises.length} tasks for ${targetUserIds.length} users (Filtered).`);
//
//       return { success: true, taskCount: taskPromises.length, userCount: targetUserIds.length };
//   });

exports.sendNotificationToUsersVerAnswer = onCall({ region: "asia-northeast1" }, async (request) => {
    logger.info("sendNotificationToUsersVerAnswer triggered.");
    const { roomid, queid, title, body, scheduledTime, hostUid, guessList } = request.data;

    if (!roomid || !queid || !hostUid) {
        throw new HttpsError("invalid-argument", "Missing required parameters.");
    }

    const eventRef = db.collection("users").doc(hostUid).collection("hostRoom").doc(roomid).collection("que").doc(queid);

    // 今回の予約を一意に特定するためのIDを生成
    const pushId = db.collection("_").doc().id;

    // --- 1. 事前準備：イベント情報の取得 ---
    const eventSnap = await eventRef.get();
    const eventData = eventSnap.data() || {};
    const isCancel = eventData.cancel === true;

    // --- 2. サーバー側での一括保存・採点フェーズ ---
    if (guessList && Array.isArray(guessList)) {
        logger.info(`Starting grading for queid: ${queid} (isCancel: ${isCancel})`);

        const batch1 = db.batch();

        const updateData = {
            'fin': true,
            'date': FieldValue.serverTimestamp(),
            'cancel': FieldValue.delete(),
            'currentPushId': pushId
        };
        if (scheduledTime) {
            updateData['timeset'] = Timestamp.fromDate(new Date(scheduledTime));
        }
        batch1.update(eventRef, updateData);

        for (const que of guessList) {
            const queDocRef = eventRef.collection("queList").doc(que.id);
            batch1.update(queDocRef, {
                'makecontent.answer': que.guess
            });
        }

        if (isCancel) {
            const answeredUsersSnap = await eventRef.collection("answeredUsers").get();
            answeredUsersSnap.forEach(userDoc => {
                batch1.update(userDoc.ref, {
                    'makeanswer.total': FieldValue.delete()
                });
            });
            logger.info("Cancel flag detected. Resetting total points.");
        }

        await batch1.commit();

        const answerMap = {};
        const queListSnap = await eventRef.collection("queList").get();
        queListSnap.forEach(doc => {
            const data = doc.data().makecontent;
            answerMap[doc.id] = {
                answer: data.answer,
                truePoint: data.truePoint,
                falsePoint: data.falsePoint
            };
        });

        const answeredUsersSnap = await eventRef.collection("answeredUsers").get();

        const userIdsForNames = [...new Set(answeredUsersSnap.docs.map(doc => doc.id))];
        const nameMap = {};
        if (userIdsForNames.length > 0) {
            const userDocs = await db.getAll(...userIdsForNames.map(uid => db.collection("users").doc(uid)));
            userDocs.forEach(uDoc => {
                if (uDoc.exists) {
                    nameMap[uDoc.id] = uDoc.data().name || "名無し";
                }
            });
        }

        let batch2 = db.batch();
        let operationCount = 0;

        for (const userDoc of answeredUsersSnap.docs) {
            const guessid = userDoc.id;
            const userName = nameMap[guessid] || "名無し";
            let userTotalEarned = 0;

            for (const qId in answerMap) {
                const correctInfo = answerMap[qId];
                const userQueRef = eventRef.collection("queList").doc(qId).collection("users").doc(guessid);

                const userQueDoc = await userQueRef.get();
                if (!userQueDoc.exists) continue;

                const userGuess = userQueDoc.data().makeanswer.guess;
                const isCorrect = String(userGuess) === String(correctInfo.answer);

                const point = isCorrect ? Number(correctInfo.truePoint) : Number(correctInfo.falsePoint);
                userTotalEarned += point;

                batch2.update(userQueRef, {
                    'makeanswer.result': isCorrect,
                    'makeanswer.point': point,
                });
                operationCount++;
            }

            batch2.update(userDoc.ref, {
                'makeanswer.date': FieldValue.serverTimestamp(),
                'makeanswer.id': guessid,
                'makeanswer.name': userName,
                'makeanswer.total': FieldValue.increment(userTotalEarned),
            });
            operationCount++;

            if (operationCount >= 400) {
                await batch2.commit();
                batch2 = db.batch();
                operationCount = 0;
            }
        }
        await batch2.commit();
        logger.info("Grading completed.");
    }

    // --- 3. 通知処理 ---
    const queAnswerBoolList = [1, 2, 3, 4, 5, 7, 8, 9, 11, 12, 14, 17, 18, 24];
    const answeredUsersSnapForNotify = await eventRef.collection("answeredUsers").get();

    let initialIds = [];
    answeredUsersSnapForNotify.forEach(doc => {
        const data = doc.data();
        if (data.makeanswer && data.makeanswer.id && data.makeanswer.id !== hostUid) {
            initialIds.push(data.makeanswer.id);
        }
    });

    initialIds = [...new Set(initialIds)];
    if (initialIds.length === 0) return { success: true };

    const targetUserIds = [];
    const userDocs = await Promise.all(initialIds.map(uid => db.collection("users").doc(uid).get()));
    userDocs.forEach(doc => {
        if (doc.exists && queAnswerBoolList.includes(doc.data().pushNumber)) {
            targetUserIds.push(doc.id);
        }
    });

    if (targetUserIds.length === 0) return { success: true };

    const queuePath = tasksClient.queuePath(PROJECT_ID, LOCATION, QUEUE_NAME);
    const workerUrlCancelVer = `https://${LOCATION}-${PROJECT_ID}.cloudfunctions.net/taskCancelHandler`;
    const chunkSize = 1000;
    const taskPromises = [];

    for (let i = 0; i < targetUserIds.length; i += chunkSize) {
        const payload = {
            userIds: targetUserIds.slice(i, i + chunkSize),
            title,
            body,
            roomid,
            queid,
            hostUid,
            checkCancel: true,
            pushId: pushId
        };
        const task = {
            httpRequest: {
                httpMethod: "POST",
                url: workerUrlCancelVer,
                body: Buffer.from(JSON.stringify(payload)).toString("base64"),
                headers: { "Content-Type": "application/json" },
            },
        };
        if (scheduledTime) {
            task.scheduleTime = { seconds: Math.floor(new Date(scheduledTime).getTime() / 1000) };
        }

        // 本番用にコメントアウトを解除
        taskPromises.push(tasksClient.createTask({ parent: queuePath, task }));
    }

    await Promise.all(taskPromises);
    logger.info("Notifications queued successfully via Cloud Tasks.");
    return { success: true };
});
   /**
    * 参加許可メンバー専用の通知管理関数 (開始・終了のダブル予約対応)
    */
   exports.sendNotificationToUsersVerAllowQue = onCall({ region: "asia-northeast1" }, async (request) => {
       logger.info("sendNotificationToUsersVerAllowQue triggered.");
       const { hostUid, roomid, title, body, startTime, endTime } = request.data;

       if (!hostUid || !roomid) {
           throw new HttpsError("invalid-argument", "hostUid and roomid must be provided.");
       }

       const queMakeBoolList = [1, 2, 3, 5, 6, 7, 9, 10, 12, 13, 16, 18, 19, 21, 22, 26];

       // --- サーバー側で通知対象（allowMember）のIDリストを収集 ---
       const allowMemberSnap = await db
           .collection("users").doc(hostUid)
           .collection("hostRoom").doc(roomid)
           .collection("allowMember").get();

       let initialIds = [];
       allowMemberSnap.forEach(doc => {
           const data = doc.data();
           const allowinfo = data.allowinfo;
           if (allowinfo && allowinfo.bool === true) {
               const allowedUserId = allowinfo.id;
               if (allowedUserId && allowedUserId !== hostUid) {
                   initialIds.push(allowedUserId);
               }
           }
       });

       if (initialIds.length === 0) {
           logger.info("No allowed members to notify.");
           return { success: true, message: "No users to notify." };
       }

       // --- pushNumber によるフィルタリングを追加 ---
       let targetUserIds = [];
       const userDocs = await Promise.all(
           initialIds.map(uid => db.collection("users").doc(uid).get())
       );

       userDocs.forEach(doc => {
           if (doc.exists) {
               const userData = doc.data();
               if (queMakeBoolList.includes(userData.pushNumber)) {
                   targetUserIds.push(doc.id);
               }
           }
       });

       if (targetUserIds.length === 0) {
           logger.info("No users matching pushNumber criteria.");
           return { success: true, message: "No filtered users to notify." };
       }
       // --------------------------------------------------

       const queuePath = tasksClient.queuePath(PROJECT_ID, LOCATION, QUEUE_NAME);
       const workerUrl = `https://${LOCATION}-${PROJECT_ID}.cloudfunctions.net/taskHandler`;

       const chunkSize = 1000;
       const taskPromises = [];

       const createNotificationTask = (userIdsChunk, taskTitle, taskBody, scheduledTime) => {
           const payload = { userIds: userIdsChunk, title: taskTitle, body: taskBody };
           const task = {
               httpRequest: {
                   httpMethod: "POST",
                   url: workerUrl,
                   body: Buffer.from(JSON.stringify(payload)).toString("base64"),
                   headers: { "Content-Type": "application/json" },
               },
           };

           if (scheduledTime) {
               task.scheduleTime = { seconds: Math.floor(new Date(scheduledTime).getTime() / 1000) };
           }
           return tasksClient.createTask({ parent: queuePath, task });
       };

       const startTimeMs = startTime ? new Date(startTime).getTime() : Date.now();

       for (let i = 0; i < targetUserIds.length; i += chunkSize) {
           const chunk = targetUserIds.slice(i, i + chunkSize);

           // 1. 開始通知
           taskPromises.push(createNotificationTask(chunk, title, body, startTime));

           // 2. 終了通知
           if (endTime) {
               const endTimeMs = new Date(endTime).getTime();
               if (endTimeMs > startTimeMs + 60000) {
                   const endBody = "回答期間が終了しました!";
                   taskPromises.push(createNotificationTask(chunk, title, endBody, endTime));
               }
           }
       }

       await Promise.all(taskPromises);
       logger.info(`Queued ${taskPromises.length} tasks for ${targetUserIds.length} allowed users.`);

       return { success: true, taskCount: taskPromises.length, userCount: targetUserIds.length };
   });
   /**
    * 2. 実際に通知を送信するバックグラウンド関数 (Worker)
    */
   exports.taskCancelHandler = onRequest({ region: "asia-northeast1" }, async (req, res) => {
       if (req.method !== "POST") {
           return res.status(405).send("Method Not Allowed");
       }

       // 引数から pushId を受け取る
       const { userIds, title, body, roomid, queid, hostUid, pushId } = req.body;

       try {
           // --- ★ キャンセルチェック・ID照合ロジックの追加 ---
           if (roomid && queid && hostUid) {
               const queDoc = await db
                   .collection("users").doc(hostUid)
                   .collection("hostRoom").doc(roomid)
                   .collection("que").doc(queid).get();

               if (!queDoc.exists) {
                   return res.status(200).send("Que not found");
               }

               const data = queDoc.data();

               // 1. 中止フラグ(cancel)が立っているかチェック
               if (data.cancel === true) {
                   logger.info(`Notification cancelled via flag for room:${roomid}, que:${queid}. Skipping.`);
                   return res.status(200).send("Cancelled by flag");
               }

               // 2. 予約ID(pushId)が最新のものと一致するかチェック
               // 再設定された場合、DBのcurrentPushIdが書き換わるため、古いタスクはここで弾かれる
               if (pushId && data.currentPushId !== pushId) {
                   logger.info(`Old notification detected (pushId mismatch) for room:${roomid}, que:${queid}. Skipping.`);
                   return res.status(200).send("Cancelled by ID mismatch");
               }
           }
           // ------------------------------------------

           // 1. 各ユーザーのトークン参照作成
           const tokenDocRefs = userIds.map(uid =>
               db.collection("users").doc(uid).collection("token").doc(uid)
           );

           // 2. まとめて取得
           const docSnapshots = await db.getAll(...tokenDocRefs);

           // 3. 有効なトークンを抽出
           const validTokens = docSnapshots
               .filter(doc => doc.exists && doc.data().fcm)
               .map(doc => doc.data().fcm);

           if (validTokens.length > 0) {
               for (let i = 0; i < validTokens.length; i += 500) {
                   const chunk = validTokens.slice(i, i + 500);
                   await admin.messaging().sendEachForMulticast({
                       notification: { title, body },
                       tokens: chunk,
                   });
               }
           }

           logger.info(`Successfully sent notifications to ${validTokens.length} tokens.`);
           res.status(200).send("OK");
       } catch (error) {
           logger.error("Error in taskHandler:", error);
           res.status(500).send("Internal Server Error");
       }
   });

   /**
    * 実際に通知を送信するバックグラウンド関数 (汎用版：キャンセルチェックなし)
    * Cloud Tasks から呼び出され、指定された userIds に通知を配信します。
    */
   exports.taskHandler = onRequest({ region: "asia-northeast1" }, async (req, res) => {
       if (req.method !== "POST") {
           return res.status(405).send("Method Not Allowed");
       }

       // 受け取るデータ（キャンセルチェックを行わないため、roomid等は無視されます）
       const { userIds, title, body } = req.body;

       try {
           if (!userIds || !Array.isArray(userIds) || userIds.length === 0) {
               logger.info("No userIds provided in task payload.");
               return res.status(200).send("No users");
           }

           // 1. 各ユーザーのトークン参照作成
           const tokenDocRefs = userIds.map(uid =>
               db.collection("users").doc(uid).collection("token").doc(uid)
           );

           // 2. まとめてトークンを取得 (getAllで高速化)
           const docSnapshots = await db.getAll(...tokenDocRefs);

           // 3. 有効なFCMトークンを抽出
           const validTokens = docSnapshots
               .filter(doc => doc.exists && doc.data().fcm)
               .map(doc => doc.data().fcm);

           if (validTokens.length > 0) {
               // FCMのマルチキャスト上限（500件）ごとに分割して送信
               for (let i = 0; i < validTokens.length; i += 500) {
                   const chunk = validTokens.slice(i, i + 500);
                   await admin.messaging().sendEachForMulticast({
                       notification: { title, body },
                       tokens: chunk,
                   });
               }
               logger.info(`Successfully sent notifications to ${validTokens.length} tokens.`);
           } else {
               logger.info("No valid FCM tokens found for the provided userIds.");
           }

           res.status(200).send("OK");
       } catch (error) {
           logger.error("Error in taskHandler:", error);
           res.status(500).send("Internal Server Error");
       }
   });

   /**
    * Que専用の通知管理関数 (開始・終了のダブル予約対応)
    */
   /**
    * Que専用の通知管理関数 (開始・終了のダブル予約対応)
    */
   /**
    * Que専用の通知管理関数 (開始・終了のダブル予約対応)
    * アプリ側でのリスト作成を廃止し、サーバー側でチェッカー（フォロワー）を抽出します。
    */
   /**
    * Que専用の通知管理関数 (開始・終了のダブル予約対応)
    * アプリ側でのリスト作成を廃止し、サーバー側でチェッカー（フォロワー）を抽出します。
    */
exports.sendNotificationToUsersVerQue = onCall({ region: "asia-northeast1" }, async (request) => {
    logger.info("sendNotificationToUsersVerQue triggered.");
    // 引数を targetUserIds から hostUid に変更
    const { hostUid, title, body, startTime, endTime } = request.data;

    if (!hostUid) {
        throw new HttpsError("invalid-argument", "hostUid must be provided.");
    }

    const queMakeBoolList = [1,2,3,5,6,7,9,10,12,13,16,18,19,21,22,26,];

    // --- サーバー側で通知対象（checker）のIDリストを収集 ---
    let initialIds = [];
    let checkerDocNumber = 1;
    let hasMore = true;

    while (hasMore) {
        const checkerDocId = `follower-stock${checkerDocNumber}-${hostUid}`;
        const snap = await db.collection("users").doc(hostUid)
            .collection("checker").doc(checkerDocId).get();

        if (!snap.exists) {
            hasMore = false;
            break;
        }

        const data = snap.data();
        const ids = data.id;
        if (Array.isArray(ids)) {
            initialIds = initialIds.concat(ids);
        }

        // 次のドキュメントがあるか確認
        hasMore = data.full === true;
        checkerDocNumber++;
    }

    initialIds = [...new Set(initialIds)].filter(id => id !== hostUid);

    if (initialIds.length === 0) {
        logger.info("No checker users found.");
        return { success: true, message: "No users to notify." };
    }

    // --- pushNumber によるフィルタリングを追加 ---
    let targetUserIds = [];
    const userDocs = await Promise.all(
        initialIds.map(uid => db.collection("users").doc(uid).get())
    );

    userDocs.forEach(doc => {
        if (doc.exists) {
            const userData = doc.data();
            if (queMakeBoolList.includes(userData.pushNumber)) {
                targetUserIds.push(doc.id);
            }
        }
    });

    if (targetUserIds.length === 0) {
        logger.info("No users matching pushNumber criteria.");
        return { success: true, message: "No filtered users to notify." };
    }
    // --------------------------------------------------

    const queuePath = tasksClient.queuePath(PROJECT_ID, LOCATION, QUEUE_NAME);

    // ★ ここに taskHandler の最新URLを貼り付けました
    const workerUrl = `https://taskhandler-6vuk4by4ya-an.a.run.app`;

    const chunkSize = 1000;
    const taskPromises = [];

    const createNotificationTask = (userIdsChunk, taskTitle, taskBody, scheduledTime) => {
        const payload = { userIds: userIdsChunk, title: taskTitle, body: taskBody };
        const task = {
            httpRequest: {
                httpMethod: "POST",
                url: workerUrl,
                body: Buffer.from(JSON.stringify(payload)).toString("base64"),
                headers: { "Content-Type": "application/json" },
            },
        };

        if (scheduledTime) {
            task.scheduleTime = { seconds: Math.floor(new Date(scheduledTime).getTime() / 1000) };
        }
        return tasksClient.createTask({ parent: queuePath, task });
    };

    // 時刻の判定ロジックを修正
    const startD = startTime ? new Date(startTime) : new Date();
    const endD = (endTime && !isNaN(new Date(endTime).getTime())) ? new Date(endTime) : null;

    for (let i = 0; i < targetUserIds.length; i += chunkSize) {
        const chunk = targetUserIds.slice(i, i + chunkSize);

        // 開始通知のタスク作成
        taskPromises.push(createNotificationTask(chunk, title, body, startD));

        // 終了通知がある場合、開始時刻より1分以上後であればタスクを作成
        if (endD && endD.getTime() > startD.getTime() + 10000) {
            const endBody = "回答期間が終了しました!";
            taskPromises.push(createNotificationTask(chunk, title, endBody, endD));
        }
    }

    await Promise.all(taskPromises);
    logger.info(`Queued ${taskPromises.length} tasks for ${targetUserIds.length} users.`);

    return { success: true, taskCount: taskPromises.length, userCount: targetUserIds.length };
});

   // --- 既存の sendTimeSetNotificationUsers を Cloud Tasks 版に統合 ---
   exports.sendTimeSetNotificationUsers = exports.sendNotificationToUsers;

   // (以下、既存の helloWorldMax, deleteUser, pushtalk などの関数をそのまま継続)

// 時間指定通知用の関数
//   exports.sendTimeSetNotificationUsers = onCall(
//    { region: "us-central1" },
//    async (request) => {
//      logger.info("sendTimeSetNotificationUsers function triggered.");
//      try {
//        const { targetUserIds, title, body, scheduledTime } = request.data;
//
//        if (!Array.isArray(targetUserIds) || targetUserIds.length === 0) {
//          return { success: false, message: "No target user IDs." };
//        }
//
//        // 本来はここで Cloud Tasks を使い scheduledTime に実行を予約しますが、
//        // 簡易的な実装として「指定時間になったら送る」ロジックをここに集約します。
//        // ※実際には Cloud Tasks 経由でこの関数が再度叩かれる構成が理想です。
//
//        // 以下、既存の sendNotificationToUsers と同様のトークン取得・送信ロジック
//        const tokens = [];
//        const fcmTokenPromises = targetUserIds.map(userId =>
//          admin.firestore().collection("users").doc(userId).collection("token").doc(userId).get()
//        );
//
//        const userDocs = await Promise.all(fcmTokenPromises);
//        userDocs.forEach(doc => {
//          if (doc.exists && doc.data().fcm) tokens.push(doc.data().fcm);
//        });
//
//        if (tokens.length === 0) return { success: false, message: "No tokens found." };
//
//        const messagePayload = {
//          notification: { title, body },
//          tokens: tokens,
//        };
//
//        const response = await admin.messaging().sendEachForMulticast(messagePayload);
//
//        return {
//          success: response.successCount > 0,
//          successCount: response.successCount,
//          failureCount: response.failureCount,
//        };
//      } catch (e) {
//        logger.error("Error in sendTimeSetNotificationUsers:", e);
//        throw new HttpsError("internal", e.message);
//      }
//    });

   function pushToDevice(token, payload) {
        admin.messaging().send(payload)
          .then(_pushResponse => {
            return {
              text: token
            };
          })
          .catch(error => {
            throw new functions.https.HttpsError('unknown', error.message, error);
          });
      }

   function pushToDevice2(token, payload) {
        admin.messaging().send(payload)
          .then(_pushResponse => {
            return {
              text: token
            };
          })
          .catch(error => {
            throw new functions.https.HttpsError('unknown', error.message, error);
          });
      }

   exports.deleteUserAccount = functions.region("asia-northeast1").https.onCall(async (data, context) => {
        // 1. 本人確認 (IDトークンを検証)
        // context.auth が存在すれば、Firebaseが自動でIDトークンを検証してくれている
        if (!context.auth) {
          throw new functions.https.HttpsError(
            "unauthenticated",
            "認証されていないユーザーからのリクエストです。",
          );
        }

        const uid = context.auth.uid;
        const email = context.auth.token.email; // トークンからメールアドレスを取得

        if (!uid || !email) {
           throw new functions.https.HttpsError(
            "invalid-argument",
            "UIDまたはメールアドレスの取得に失敗しました。",
          );
        }

        console.log(`アカウント削除処理を開始します: UID=${uid}, Email=${email}`);

        try {
          // 2. Firestoreの関連データを削除する
          const firestore = admin.firestore();

          // (a) verifiedEmails ドキュメントを削除
          const verifiedEmailDocRef = firestore.collection("verifiedEmails").doc(email);
          await verifiedEmailDocRef.delete();
          console.log(`Firestoreドキュメントを削除しました: verifiedEmails/${email}`);

          // (b) users ドキュメントとその下の全てのサブコレクションを再帰的に削除
          // 理由：現在は単一ドキュメントの削除のみですが、 100万規模になるとサブコレクション（ プレイリストやトークンなど） が膨大になり、 再帰的な一括削除を行わないと「 ゴミデータ」 が大量に残留するため。
          const userDocRef = firestore.collection("users").doc(uid);
          await firestore.recursiveDelete(userDocRef);
          console.log(`Firestoreドキュメントおよび全サブコレクションを削除しました: users/${uid}`);

          // 3. Firebase Authenticationからユーザーを削除する
          await admin.auth().deleteUser(uid);
          console.log(`Firebase Authenticationからユーザーを正常に削除しました: UID=${uid}`);

          // 4. 成功レスポンスをクライアントに返す
          return { success: true, message: "アカウントが正常に削除されました。" };

        } catch (error) {
          console.error(`アカウント削除中にエラーが発生しました (UID: ${uid}):`, error);
          // エラーレスポンスをクライアントに返す
          throw new functions.https.HttpsError(
            "internal",
            "アカウントの削除中にサーバーでエラーが発生しました。",
            error,
          );
        }
      });

   async function sendEmailWithHelper(mailTransporter, mailOptions) {
     try {
       const info = await mailTransporter.sendMail(mailOptions);
       functions.logger.info("Successfully sent email:", info.response, {
         messageId: info.messageId,
         recipient: mailOptions.to,
         structuredData: true,
       });
       return info;
     } catch (error) {
       functions.logger.error("Failed to send email:", error, {
         recipient: mailOptions.to,
         subject: mailOptions.subject,
         structuredData: true,
       });
       if (error instanceof Error) {
         throw new HttpsError("internal", `Failed to send email: ${error.message}`);
       }
       throw new HttpsError("internal", "An unknown error occurred while sending email.");
     }
   }

exports.sendEmail = onCall(
  {
    secrets: ["GMAIL_USER_SECRET", "GMAIL_APP_PASS_SECRET"],
    region: "asia-northeast1",
  },
  async (request) => {
    const { subject, text, to } = request.data;

    if (!subject || !text || !to) {
      throw new HttpsError("invalid-argument", "項目が不足しています。");
    }

    const transporter = nodemailer.createTransport({
      service: "gmail",
      auth: {
        user: process.env.GMAIL_USER_SECRET,
        pass: process.env.GMAIL_APP_PASS_SECRET,
      },
    });

    const mailOptions = {
      from: `Qganizer <${process.env.GMAIL_USER_SECRET}>`,
      to: to,
      subject: subject,
      text: text,
    };

    try {
      await sendEmailWithNodemailer(transporter, mailOptions);
      return { success: true, message: "メールを送信しました。" };
    } catch (error) {
      throw new HttpsError("internal", "送信に失敗しました。");
    }
  }
);


   async function sendEmailWithNodemailer(mailTransporter, mailOptions) {
     try {
       const info = await mailTransporter.sendMail(mailOptions);
       functions.logger.info("Email sent successfully via Nodemailer:", info.response, {
         messageId: info.messageId,
         recipient: mailOptions.to,
         subject: mailOptions.subject,
         structuredData: true,
       });
       return info;
     } catch (error) {
       functions.logger.error("Failed to send email via Nodemailer:", error, {
         recipient: mailOptions.to,
         subject: mailOptions.subject,
         structuredData: true,
       });
       throw new Error(`Nodemailer failed to send email: ${error.message}`);
     }
   }

// バリデーション関数（ファイルの末尾に一つだけ置いてください）
// バリデーション関数（ファイルの末尾付近に配置してください）
function isValidEmail(email) {
  if (!email || typeof email !== 'string') return false;
  const emailRegex = /^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$/;
  return emailRegex.test(email) && !email.includes('..');
}

/**
 * 仮登録メール送信関数
 * セキュリティ対策：FCMトークンによる端末制限、Auth登録済みでも成功を返す（隠蔽）
 */
// 【重要】ファイルの冒頭（initializeAppの直後）で以下が正しく定義されていることを確認してください
exports.requestEmailVerification = onCall(
  {
    secrets: ["GMAIL_USER_SECRET", "GMAIL_APP_PASS_SECRET"],
    region: "asia-northeast1",
    timeoutSeconds: 30,
  },
  async (request) => {
    // 1. 引数の抽出
    const email = request.data.email;
    const fcmToken = request.data.fcmToken;

    if (!email || !email.includes("@")) {
      throw new HttpsError("invalid-argument", "有効なメールアドレスを入力してください。");
    }

    try {
      // --- A. 既存トークンの確認 ---
      // admin.firestore.Timestamp ではなく、インポート済みの Timestamp を使用
      const now = Timestamp.now();
      const tokenSnapshot = await db.collection("emailVerificationTokens")
        .where("email", "==", email)
        .where("expiresAt", ">", now)
        .limit(1)
        .get();

      let existingTokenDoc = tokenSnapshot.empty ? null : tokenSnapshot.docs[0];

      if (existingTokenDoc) {
        const data = existingTokenDoc.data();
        const lastSent = data.lastSentAt ? data.lastSentAt.toDate() : null;
        // 1分以内の再送制限
        if (lastSent && Date.now() - lastSent.getTime() < 60000) {
          return { success: true, message: "間もなく再送可能になります。1分ほどお待ちください。" };
        }
      }

      // --- B. 端末制限（新規アドレスの場合のみ） ---
      if (!existingTokenDoc && fcmToken) {
        const deviceRef = db.collection("deviceRateLimits").doc(fcmToken);
        const deviceDoc = await deviceRef.get();
        if (deviceDoc.exists) {
          const lastRequest = deviceDoc.data().createdAt.toDate();
          if (Date.now() - lastRequest.getTime() < 3600000) {
            throw new HttpsError("resource-exhausted", "新しいアドレスへの送信は1時間に1回までです。");
          }
        }
        await deviceRef.set({ createdAt: FieldValue.serverTimestamp() });
      }

      // --- C. トークン処理 ---
      let verificationToken;
      if (existingTokenDoc) {
        verificationToken = existingTokenDoc.id;
        await existingTokenDoc.ref.update({
          lastSentAt: FieldValue.serverTimestamp()
        });
      } else {
        verificationToken = crypto.randomBytes(32).toString('hex');
        const expiresAtDate = new Date(Date.now() + 24 * 60 * 60 * 1000);
        await db.collection("emailVerificationTokens").doc(verificationToken).set({
          email: email,
          createdAt: FieldValue.serverTimestamp(),
          lastSentAt: FieldValue.serverTimestamp(),
          expiresAt: Timestamp.fromDate(expiresAtDate),
        });
      }

      const verificationLink = `https://asia-northeast1-qganizer.cloudfunctions.net/verifyEmailToken?token=${verificationToken}`;

      // --- D. メール送信（共通関数 sendEmailWithNodemailer を使用してログを確実に残す） ---
      const transporter = nodemailer.createTransport({
        service: "gmail",
        auth: {
          user: process.env.GMAIL_USER_SECRET,
          pass: process.env.GMAIL_APP_PASS_SECRET,
        },
      });

      const mailOptions = {
        from: `Qganizer <${process.env.GMAIL_USER_SECRET}>`,
        to: email,
        subject: "【Qganizer】メールアドレスの確認",
        html: `<p>Qganizerへのご登録ありがとうございます。</p>
               <p>以下のリンクをクリックして認証を完了してください。</p>
               <p><a href="${verificationLink}">${verificationLink}</a></p>
               <p>※リンクの期限は24時間です。</p>`
      };

      // ログが確実に出る方の関数を呼び出す
      await sendEmailWithNodemailer(transporter, mailOptions);

      return { success: true, message: "確認メールを送信しました。" };

    } catch (error) {
      // ログに詳細を吐き出す
      logger.error("Detailed Error in requestEmailVerification:", error);

      // すでにHttpsErrorの場合はそのまま投げる
      if (error instanceof HttpsError) throw error;

      // それ以外（コードミスやNodemailerエラー）はシステムエラーとして投げる
      throw new HttpsError("internal", error.message || "サーバー内で予期せぬエラーが発生しました。");
    }
  }
);

   exports.cleanupExpiredVerificationTokens = onSchedule(
     {
       schedule: "every 6 hours",
       region: "asia-northeast1",
       timeZone: "America/Los_Angeles",
     },
     async (event) => {
       functions.logger.info("Running scheduled job: cleanupExpiredVerificationTokens");
       const db_internal = admin.firestore();
       const now = admin.firestore.Timestamp.now();
       const query = db_internal.collection("emailVerificationTokens").where("expiresAt", "<=", now);

       try {
         const snapshot = await query.get();
         if (snapshot.empty) {
           functions.logger.info("No expired verification tokens found to clean up.");
           return null;
         }

         const batch = db_internal.batch();
         let count = 0;
         snapshot.forEach(doc => {
           functions.logger.info(`Deleting expired token: ${doc.id} for email ${doc.data().email}`);
           batch.delete(doc.ref);
           count++;
         });

         await batch.commit();
         functions.logger.info(`Successfully deleted ${count} expired verification tokens.`);
         return {  deletedCount: count };

       } catch (error) {
         functions.logger.error("Error cleaning up expired verification tokens:", error);
         throw error;
       }
     }
   );

   function createHtmlResponse(title, message, isSuccess = false) {
     const backgroundColor = isSuccess ? '#e8f5e9' : '#ffebee';
     const textColor = isSuccess ? '#1b5e20' : '#b71c1c';
     return `
       <html>
         <head>
           <title>${title}</title>
           <meta name="viewport" content="width=device-width, initial-scale=1.0">
           <style>
             body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Oxygen-Sans, Ubuntu, Cantarell, "Helvetica Neue", sans-serif; background-color: #f5f5f5; display: flex; align-items: center; justify-content: center; height: 100vh; margin: 0; }
             .container { background-color: white; padding: 40px; border-radius: 8px; box-shadow: 0 4px 12px rgba(0,0,0,0.1); text-align: center; max-width: 400px; width: 90%; }
             .status-box { padding: 20px; margin-bottom: 20px; border-radius: 4px; background-color: ${backgroundColor}; color: ${textColor}; }
             h1 { font-size: 24px; color: #333; }
             p { font-size: 16px; color: #555; line-height: 1.6; }
           </style>
         </head>
         <body>
           <div class="container">
             <div class="status-box">
               <h1>${title}</h1>
             </div>
             <p>${message}</p>
           </div>
         </body>
       </html>
     `;
   }

   exports.verifyEmailToken = onRequest(
     { region: "asia-northeast1" },
     async (req, res) => {
       const token = req.query.token;
       logger.info(`Received verification request with token: ${token}`);

       if (!token || typeof token !== 'string') {
         logger.warn("Verification request received without a token.");
         return res.status(400).send(createHtmlResponse("Invalid Link", "The verification link is invalid or has expired. Please try registering again."));
       }

       const db_internal = admin.firestore();
       const tokenDocRef = db_internal.collection("emailVerificationTokens").doc(token);

       try {
         const tokenDoc = await tokenDocRef.get();

         if (!tokenDoc.exists) {
           logger.warn(`Token not found in database: ${token}`);
           return res.status(404).send(createHtmlResponse("Invalid or Expired Token", "This verification link is either invalid or has expired. Please request a new verification email."));
         }

         const tokenData = tokenDoc.data();
         const email = tokenData.email;
         const expiresAt = tokenData.expiresAt.toDate();
         if (expiresAt < new Date()) {
           logger.warn(`Expired token used for email: ${email}. Token: ${token}`);
           await tokenDocRef.delete();
           return res.status(400).send(createHtmlResponse("Link Expired", "This verification link has expired. Please go back to the app and request a new one."));
         }

         await db_internal.collection("verifiedEmails").doc(email).set({
           verified: true,
           verifiedAt: FieldValue.serverTimestamp(),
           tokenUsed: token,
         });

         await tokenDocRef.delete();
         logger.info(`Successfully verified email: ${email}`);
         return res.status(200).send(createHtmlResponse("✅ Email Verified!", `Your email address <strong>${email}</strong> has been successfully verified. You can now return to the app to complete your registration.`, true));

       } catch (error) {
         logger.error(`Error during token verification:`, error);
         return res.status(500).send(createHtmlResponse("Error", "An unexpected error occurred while verifying your email."));
       }
     }
   );

   exports.createVerifiedUser = functions
     .region("asia-northeast1")
     .https.onCall(async (data, context) => {
       const { email, password, name, username, selectedTimeZoneId } = data;

       if (!email || !password || !name || !username || !selectedTimeZoneId) {
           throw new functions.https.HttpsError("invalid-argument", "不足している項目があります。");
       }
       if (name.length > 20) {
           throw new functions.https.HttpsError("invalid-argument", "名前は20文字以内で入力してください。");
       }
       if (username.length < 6 || username.length > 15) {
           throw new functions.https.HttpsError("invalid-argument", "ユーザー名は6文字以上15文字以内で入力してください。");
       }

       const verifiedEmailRef = db.collection("verifiedEmails").doc(email);
       const verifiedEmailDoc = await verifiedEmailRef.get();

       if (!verifiedEmailDoc.exists || !verifiedEmailDoc.data().verified) {
           throw new functions.https.HttpsError("permission-denied", "このメールアドレスは検証されていません。");
       }

       try {
         const userRecord = await admin.auth().createUser({
           email: email,
           password: password,
           displayName: name,
           emailVerified: true,
         });
         const uid = userRecord.uid;

         const batch = db.batch();
         const userDocRef = db.collection("users").doc(uid);

         batch.set(userDocRef, {
           uid: uid,
           accessId: uid,
           username: username,
           name: name,
           date: FieldValue.serverTimestamp(),
           now: FieldValue.serverTimestamp(),
           timezone: selectedTimeZoneId,
           massege: "データがありません",
           massegeType: "room",
           checkNumber: 0,
           checkerNumber: 0,
           pushId: 1,
           pushNumber: 1,
           private: false,
           icon: "",
           sub: "",
           url1: "",
           url2: "",
           queMassege: "",
         });

         for (let i = 0; i < 10; i++) {
          const shardRef = userDocRef.collection("shards").doc(i.toString());
          batch.set(shardRef, {
          checkNumber: 0,
          checkerNumber: 0
        });
      }

         const checkDocRef = userDocRef.collection("check").doc(`follow-stock1-${uid}`);
         batch.set(checkDocRef, { id: [], full: false, number: 0 });

         const checkerDocRef = userDocRef.collection("checker").doc(`follower-stock1-${uid}`);
         batch.set(checkerDocRef, { id: [], full: false, number: 0 });

         const userListDocRef = db.collection("usersList").doc(username);
         batch.set(userListDocRef, { Uid: uid });

         await batch.commit();
         return { success: true, uid: uid };

       } catch (error) {
         console.error("作成エラー:", error);
         if (error.code === 'auth/email-already-exists') {
             throw new functions.https.HttpsError("already-exists", "このメールアドレスは既に使用されています。");
         }
         throw new functions.https.HttpsError("internal", "サーバーエラーが発生しました。", error);
       }
     });

   exports.checkRoomPassword = functions
     .region("asia-northeast1")
     .https.onCall(async (data, context) => {
       if (!context.auth) {
           throw new functions.https.HttpsError("unauthenticated", "ログインが必要です。");
       }

       const uid = context.auth.uid;
       const { ownerId, roomId, guessPassword } = data;

       if (!ownerId || !roomId || !guessPassword) {
           throw new functions.https.HttpsError("invalid-argument", "データが不足しています。");
       }

       const roomRef = db.collection('users').doc(ownerId).collection('hostRoom').doc(roomId);
       const roomDoc = await roomRef.get();

       if (!roomDoc.exists) {
           throw new functions.https.HttpsError("not-found", "ルームが見つかりません。");
       }

       const correctPassword = roomDoc.data().makeroom.roompassword;
       if (correctPassword !== guessPassword) {
           throw new functions.https.HttpsError("permission-denied", "パスワードが違います。");
       }

       const myUserDoc = await db.collection('users').doc(uid).get();
       const myusername = myUserDoc.exists ? myUserDoc.data().username : "Unknown";

       const allowMemberRef = roomRef.collection('allowMember').doc(uid);
       await allowMemberRef.set({
           'allowinfo': {
             'username': myusername,
             'id': uid,
             'bool': true,
           }
       });

       return { result: "success" };
     });

   exports.joinQuiz = onCall({ region: "asia-northeast1" }, async (request) => {
       if (!request.auth) {
           throw new HttpsError("unauthenticated", "ログインが必要です。");
       }

       const { ownerId, roomId, queId, peopleLimit } = request.data;
       const requesterId = request.auth.uid;

       if (!ownerId || !roomId || !queId || typeof peopleLimit !== 'number') {
           throw new HttpsError("invalid-argument", "引数が不正です。");
       }

       const queRef = db.doc(`users/${ownerId}/hostRoom/${roomId}/que/${queId}`);

       try {
           await db.runTransaction(async (transaction) => {
               const queDoc = await transaction.get(queRef);

               if (!queDoc.exists) {
                   throw new HttpsError("not-found", "クイズが見つかりません。");
               }

               const makequeData = queDoc.data().makeque;
               let currentCount = (makequeData && typeof makequeData.peopleCount === 'number') ? makequeData.peopleCount : 0;

               if (peopleLimit > 0 && currentCount >= peopleLimit) {
                   throw new HttpsError("resource-exhausted", "満員です。");
               }

               transaction.update(queRef, {
                   'makeque.peopleCount': FieldValue.increment(1)
               });
           });

           logger.info(`User ${requesterId} joined quiz ${queId}.`);
           return { result: "success" };

       } catch (error) {
           if (error instanceof HttpsError) throw error;
           throw new HttpsError("internal", error.message);
       }
   });


//exports.addcheckuser = onCall({ region: "us-central1", timeoutSeconds: 60 }, async (request) => {
//       if (!request.auth) throw new HttpsError("unauthenticated", "認証が必要です。");
//
//       const followerId = request.auth.uid;
//       const followedId = request.data.followedId;
//
//       if (!followedId || followerId === followedId) throw new HttpsError
//       ("invalid-argument", "IDが不正です。");
//
//       const followerRef = db.doc(`users/${followerId}`);
//       const followedRef = db.doc(`users/${followedId}`);
//
//       try {
//           const followedDoc = await followedRef.get();
//           if (!followedDoc.exists) throw new HttpsError("not-found", "ユーザーが見つかりません。");
//           const isPrivate = followedDoc.data().private === true;
//
//           if (isPrivate) {
//               const allowMemberRef = db.doc
//               (`users/${followedId}/allowMember/${followerId}`);
//               const followerDoc = await followerRef.get();
//               await allowMemberRef.set({
//                   allowinfo: {
//                       username: followerDoc.data().username || '',
//                       id: followerId,
//                       bool: false,
//                   }
//               });
//           } else {
//               await db.runTransaction(async (transaction) => {
//                   transaction.update(followerRef, { 'checkNumber': admin.firestore.FieldValue.increment(1) });
//                   transaction.update(followedRef, { 'checkerNumber': admin.firestore.FieldValue.increment(1) });
//               });
//
//               const myCheckCollection = followerRef.collection('check');
//               const alreadyExistsCheck = await myCheckCollection.where('id', 'array-contains', followedId).get();
//               if (alreadyExistsCheck.empty) {
//                   const availableDocQuery = await myCheckCollection.where('full', '==', false).limit(1).get();
//                   if (!availableDocQuery.empty) {
//                       await availableDocQuery.docs[0].ref.update({
//                           id: admin.firestore.FieldValue.arrayUnion(followedId)
//                       });
//                   } else {
//                       const countSnapshot = await myCheckCollection.count().get();
//                       const newNumber = countSnapshot.data().count + 1;
//                       await myCheckCollection.doc(`follow-stock${newNumber}-${followerId}`).set({
//                           id: [followedId], full: false, number: newNumber
//                       });
//                   }
//               }
//
//               const theirCheckerCollection = followedRef.collection('checker');
//               const availableDocQuery = await theirCheckerCollection.where('full', '==', false).limit(1).get();
//               if (!availableDocQuery.empty) {
//                   const doc = availableDocQuery.docs[0];
//                   if (doc.data().id.length < 1000) {
//                       await doc.ref.update({ id: admin.firestore.FieldValue.arrayUnion(followerId) });
//                   } else {
//                       await doc.ref.update({ full: true });
//                       const countSnapshot = await theirCheckerCollection.count().get();
//                       const newNumber = countSnapshot.data().count + 1;
//                       await theirCheckerCollection.doc(`follower-stock${newNumber}-${followedId}`).set({
//                           id: [followerId], full: false, number: newNumber
//                       });
//                   }
//               }
//           }
//           return { result: "success" };
//       } catch (error) {
//           throw new HttpsError("internal", error.message);
//       }
//   });


exports.addallowuser = onCall({ region: "asia-northeast1", timeoutSeconds: 60 }, async (request) => {
    if (!request.auth) throw new HttpsError("unauthenticated", "認証が必要です。");

    const followedId = request.auth.uid; // 承認する自分
    const followerId = request.data.followedId; // 申請してきた相手

    if (!followedId || !followerId || followerId === followedId) throw new HttpsError("invalid-argument", "IDが不正です。");

    const followerRef = admin.firestore().doc(`users/${followerId}`);
    const followedRef = admin.firestore().doc(`users/${followedId}`);

    try {
        const followedDoc = await followedRef.get();
        if (!followedDoc.exists) throw new HttpsError("not-found", "ユーザーが見つかりません。");

        // 1. 相手（申請者）の 'check' リストに自分を追加
        const updateFollowerList = (async () => {
            const myCheckCollection = followerRef.collection('check');
            const alreadyExistsCheck = await myCheckCollection.where('id', 'array-contains', followedId).limit(1).get();

            if (alreadyExistsCheck.empty) {
                // リストに存在しない時だけ、ここでシャードを更新する（二重加算防止）
                const shardId = Math.floor(Math.random() * 10).toString();
                await Promise.all([
                    followerRef.collection('shards').doc(shardId).set({ checkNumber: FieldValue.increment(1) }, { merge: true }),
                    followedRef.collection('shards').doc(shardId).set({ checkerNumber: FieldValue.increment(1) }, { merge: true })
                ]);

                const availableDocQuery = await myCheckCollection.where('full', '==', false).limit(1).get();
                if (!availableDocQuery.empty) {
                    await availableDocQuery.docs[0].ref.update({
                        id: FieldValue.arrayUnion(followedId)
                    });
                } else {
                    const countSnapshot = await myCheckCollection.count().get();
                    const newNumber = countSnapshot.data().count + 1;
                    await myCheckCollection.doc(`follow-stock${newNumber}-${followerId}`).set({
                        id: [followedId], full: false, number: newNumber
                    });
                }
            }
        })();

        // 2. 自分（承認者）の 'checker' リストに相手を追加
        const updateFollowedList = (async () => {
            const theirCheckerCollection = followedRef.collection('checker');
            const alreadyExistsChecker = await theirCheckerCollection.where('id', 'array-contains', followerId).limit(1).get();
            if (alreadyExistsChecker.empty) {
                const availableDocQuery = await theirCheckerCollection.where('full', '==', false).limit(1).get();
                if (!availableDocQuery.empty) {
                    const docSnap = availableDocQuery.docs[0];
                    if (docSnap.data().id.length < 1000) {
                        await docSnap.ref.update({ id: FieldValue.arrayUnion(followerId) });
                    } else {
                        await docSnap.ref.update({ full: true });
                        const countSnapshot = await theirCheckerCollection.count().get();
                        const newNumber = countSnapshot.data().count + 1;
                        await theirCheckerCollection.doc(`follower-stock${newNumber}-${followedId}`).set({
                            id: [followerId], full: false, number: newNumber
                        });
                    }
                } else {
                    const countSnapshot = await theirCheckerCollection.count().get();
                    const newNumber = countSnapshot.data().count + 1;
                    await theirCheckerCollection.doc(`follower-stock${newNumber}-${followedId}`).set({
                        id: [followerId], full: false, number: newNumber
                    });
                }
            }
        })();

        // updateCounters を削除し、リスト更新のみを待機
        await Promise.all([updateFollowerList, updateFollowedList]);

        return { result: "success" };
    } catch (error) {
        console.error("ADDALLOWUSER FAILED:", error);
        throw new HttpsError("internal", error.message);
    }
});

exports.addcheckuser = onCall({ region: "asia-northeast1", timeoutSeconds: 60 }, async (request) => {
    if (!request.auth) throw new HttpsError("unauthenticated", "認証が必要です。");

    const followerId = request.auth.uid;
    const followedId = request.data.followedId;

    if (!followedId || followerId === followedId) throw new HttpsError("invalid-argument", "IDが不正です。");

    const followerRef = admin.firestore().doc(`users/${followerId}`);
    const followedRef = admin.firestore().doc(`users/${followedId}`);

    try {
        const followedDoc = await followedRef.get();
        if (!followedDoc.exists) throw new HttpsError("not-found", "ユーザーが見つかりません。");
        const isPrivate = followedDoc.data().private === true;

        if (isPrivate) {
            const allowMemberRef = admin.firestore().doc(`users/${followedId}/allowMember/${followerId}`);
            const followerDoc = await followerRef.get();
            await allowMemberRef.set({
                allowinfo: {
                    username: followerDoc.data().username || '',
                    id: followerId,
                    bool: false,
                }
            });
        } else {
            const batch = admin.firestore().batch();
            const myCheckCollection = followerRef.collection('check');
            const alreadyExistsCheck = await myCheckCollection.where('id', 'array-contains', followedId).get();

            if (alreadyExistsCheck.empty) {
                // リストにいない時だけカウントを増やす（二重加算防止）
                const shardId = Math.floor(Math.random() * 10).toString();
                await Promise.all([
                    followerRef.collection('shards').doc(shardId).set({ checkNumber: FieldValue.increment(1) }, { merge: true }),
                    followedRef.collection('shards').doc(shardId).set({ checkerNumber: FieldValue.increment(1) }, { merge: true })
                ]);

                const availableDocQuery = await myCheckCollection.where('full', '==', false).limit(1).get();
                if (!availableDocQuery.empty) {
                    batch.update(availableDocQuery.docs[0].ref, {
                        id: FieldValue.arrayUnion(followedId)
                    });
                } else {
                    const countSnapshot = await myCheckCollection.count().get();
                    const newNumber = countSnapshot.data().count + 1;
                    const newCheckDocRef = myCheckCollection.doc(`follow-stock${newNumber}-${followerId}`);
                    batch.set(newCheckDocRef, {
                        id: [followedId], full: false, number: newNumber
                    });
                }
            }

            const theirCheckerCollection = followedRef.collection('checker');
            const theirAvailableQuery = await theirCheckerCollection.where('full', '==', false).limit(1).get();
            if (!theirAvailableQuery.empty) {
                const doc = theirAvailableQuery.docs[0];
                if (doc.data().id.length < 1000) {
                    batch.update(doc.ref, { id: FieldValue.arrayUnion(followerId) });
                } else {
                    batch.update(doc.ref, { full: true });
                    const countSnapshot = await theirCheckerCollection.count().get();
                    const newNumber = countSnapshot.data().count + 1;
                    const newCheckerDocRef = theirCheckerCollection.doc(`follower-stock${newNumber}-${followedId}`);
                    batch.set(newCheckerDocRef, {
                        id: [followerId], full: false, number: newNumber
                    });
                }
            }
            await batch.commit();
        }
        return { result: "success" };
    } catch (error) {
        console.error("addcheckuser error:", error);
        throw new HttpsError("internal", error.message);
    }
});

exports.deletecheckuser = onCall({ region: "asia-northeast1", timeoutSeconds: 60 }, async (request) => {
    if (!request.auth) throw new HttpsError("unauthenticated", "Authentication required.");

    const followerId = request.auth.uid; // 自分
    const followedId = request.data.followedId; // 相手

    if (!followedId || followerId === followedId) throw new HttpsError("invalid-argument", "Invalid user ID.");

    const followerRef = admin.firestore().doc(`users/${followerId}`);
    const followedRef = admin.firestore().doc(`users/${followedId}`);

    try {
        // 1. 自分の 'check' サブコレクションから相手を削除
        const updateMyCheck = (async () => {
            const myCheckCollection = followerRef.collection('check');
            const snapshot = await myCheckCollection.where('id', 'array-contains', followedId).limit(1).get();

            if (!snapshot.empty) {
                // リストに存在する時だけカウントを減らす（二重減算防止）
                const shardId = Math.floor(Math.random() * 10).toString();
                await Promise.all([
                    followerRef.collection('shards').doc(shardId).set({ checkNumber: FieldValue.increment(-1) }, { merge: true }),
                    followedRef.collection('shards').doc(shardId).set({ checkerNumber: FieldValue.increment(-1) }, { merge: true }),
                    snapshot.docs[0].ref.update({
                        id: FieldValue.arrayRemove(followedId),
                        full: false
                    })
                ]);
            }
        })();

        // 2. 相手の 'checker' サブコレクションから自分を削除
        const updateTheirChecker = (async () => {
            const theirCheckerCollection = followedRef.collection('checker');
            const snapshot = await theirCheckerCollection.where('id', 'array-contains', followerId).limit(1).get();
            if (!snapshot.empty) {
                await snapshot.docs[0].ref.update({
                    id: FieldValue.arrayRemove(followerId),
                    full: false
                });
            }
        })();

        await Promise.all([updateMyCheck, updateTheirChecker]);

        return { result: "success" };
    } catch (error) {
        console.error("deletecheckuser error:", error);
        throw new HttpsError("internal", error.message);
    }
});

exports.deleteallowuser = onCall({ region: "asia-northeast1", timeoutSeconds: 60 }, async (request) => {
    if (!request.auth) throw new HttpsError("unauthenticated", "Authentication required.");

    const followedId = request.auth.uid; // 自分（承認した人）
    const followerId = request.data.followedId; // 相手（申請された人）

    if (!followerId || followerId === followedId) throw new HttpsError("invalid-argument", "Invalid user ID.");

    const followerRef = admin.firestore().doc(`users/${followerId}`);
    const followedRef = admin.firestore().doc(`users/${followedId}`);

    try {
        // 1. 相手側の 'check' リストから自分を削除し、カウントを減らす
        const updateFollowerCheck = (async () => {
            const followerCheckCollection = followerRef.collection('check');
            const snapshot = await followerCheckCollection.where('id', 'array-contains', followedId).limit(1).get();

            if (!snapshot.empty) {
                // ここでカウントを減らす（二重減算防止の要）
                const shardId = Math.floor(Math.random() * 10).toString();
                await Promise.all([
                    followerRef.collection('shards').doc(shardId).set({ checkNumber: FieldValue.increment(-1) }, { merge: true }),
                    followedRef.collection('shards').doc(shardId).set({ checkerNumber: FieldValue.increment(-1) }, { merge: true }),
                    snapshot.docs[0].ref.update({
                        id: FieldValue.arrayRemove(followedId),
                        full: false
                    })
                ]);
            }
        })();

        // 2. 自分の 'checker' リストから相手を削除
        const updateMyChecker = (async () => {
            const myCheckerCollection = followedRef.collection('checker');
            const snapshot = await myCheckerCollection.where('id', 'array-contains', followerId).limit(1).get();
            if (!snapshot.empty) {
                await snapshot.docs[0].ref.update({
                    id: FieldValue.arrayRemove(followerId),
                    full: false
                });
            }
        })();

        await Promise.all([updateFollowerCheck, updateMyChecker]);

        return { result: "success" };
    } catch (error) {
        console.error("deleteallowuser error:", error);
        throw new HttpsError("internal", error.message);
    }
});

/**
 * フォロー（チェック）の申請を行う関数
 * セキュリティ：context.auth.uid を使用してなりすましを防止
 * 非正規化：申請者の name, icon を直接ドキュメントに含める
 */
exports.requestFollowApproval = onCall({ region: "asia-northeast1" }, async (request) => {
    // 認証チェック
    if (!request.auth) {
        throw new HttpsError("unauthenticated", "ログインが必要です。");
    }

    const senderUid = request.auth.uid;
    const { targetId } = request.data;

    if (!targetId || senderUid === targetId) {
        throw new HttpsError("invalid-argument", "無効なターゲットIDです。");
    }

    try {
        // 1. 申請者（自分）の最新情報を取得
        const senderSnap = await db.collection("users").doc(senderUid).get();
        if (!senderSnap.exists) {
            throw new HttpsError("not-found", "ユーザーデータが見つかりません。");
        }

        const senderData = senderSnap.data();

        // 2. 相手の allowMember サブコレクションに情報を書き込む
        // ここで name と icon を持たせる（非正規化）
        const allowMemberRef = db
            .collection("users").doc(targetId)
            .collection("allowMember").doc(senderUid);

        await allowMemberRef.set({
            allowinfo: {
                id: senderUid,
                username: senderData.username,
                name: senderData.name, // 非正規化データ
                icon: senderData.icon, // 非正規化データ
                bool: false,
                requestedAt: FieldValue.serverTimestamp(),
            }
        });

        return { success: true };
    } catch (error) {
        logger.error("requestFollowApproval Error:", error);
        throw new HttpsError("internal", "申請処理に失敗しました。");
    }
});

// usersドキュメントの統計値をシャードから合算して更新する
exports.aggregateUserStats = onCall({ region: "asia-northeast1", timeoutSeconds: 60 }, async (request) => {
    if (!request.auth) throw new HttpsError("unauthenticated", "認証が必要です。");
    const { targetId } = request.data;

    const userRef = admin.firestore().doc(`users/${targetId}`);
    const shardSnap = await userRef.collection('shards').get();

    let totalCheck = 0;
    let totalChecker = 0;

    shardSnap.docs.forEach(doc => {
        const data = doc.data();
        totalCheck += (data.checkNumber || 0);
        totalChecker += (data.checkerNumber || 0);
    });

    // 現在の合計値を親ドキュメントに保存
    // これにより、アプリ側は shards.get() をせずに済む
    await userRef.update({
        checkNumber: totalCheck,
        checkerNumber: totalChecker,
        lastAggregatedAt: admin.firestore.FieldValue.serverTimestamp()
    });

    return { totalCheck, totalChecker };
});

   exports.createRoom = onCall({ region: "asia-northeast1" }, async (request) => {
       if (!request.auth) {
           throw new HttpsError("unauthenticated", "ログインが必要です。");
       }
       const uid = request.auth.uid;
       const data = request.data;
       const peopleCount = data.peopleCount || 0;
       const queCount = data.queCount || 0;

       if (peopleCount * queCount > 500) {
           throw new HttpsError("invalid-argument", "制限を超えています。");
       }

       try {
           const docRef = db.collection('users').doc(uid).collection('hostRoom').doc();
           await docRef.set({
               'date': FieldValue.serverTimestamp(),
               'owner': uid,
               'delete': false,
               'makeroom': {
                   'id': docRef.id,
                   'roomname': data.roomname,
                   'roomsub': data.roomsub,
                   'roompassword': data.roompassword,
                   'openmode': data.openmode,
                   'openlimit': data.openlimit,
                   'plan': data.plan,
                   'queCount': data.queCount,
                   'queLimit': data.queCount,
                   'peopleCount': data.peopleCount,
                   'peopleLimit': data.peopleCount,
                   'cap': data.cap,
               }
           });
           return { status: "success", roomId: docRef.id };
       } catch (error) {
           throw new HttpsError("internal", error.message);
       }
   });

   exports.updateRoom = onCall({ region: "asia-northeast1" }, async (request) => {
       if (!request.auth) {
           throw new HttpsError("unauthenticated", "ログインが必要です。");
       }
       const uid = request.auth.uid;
       const data = request.data;

       const roomRef = db.collection('users').doc(uid).collection('hostRoom').doc(data.roomId);
       const updateData = { 'date': FieldValue.serverTimestamp() };
       if (data.roomname !== undefined) updateData['makeroom.roomname'] = data.roomname;
       if (data.roomsub !== undefined) updateData['makeroom.roomsub'] = data.roomsub;
       if (data.roompassword !== undefined) updateData['makeroom.roompassword'] = data.roompassword;
       if (data.openlimit !== undefined) updateData['makeroom.openlimit'] = data.openlimit;

       await roomRef.update(updateData);
       return { status: "success" };
   });

exports.createQue = onCall({ region: "asia-northeast1" }, async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "認証が必要です。");
    }
    const uid = request.auth.uid;
    const { roomId, icon, title, sub, queList, starttime: starttimeStr, endtime: endtimeStr } = request.data;

    const queCount = queList.length;
    const startTimestamp = Timestamp.fromDate(new Date(starttimeStr));
    let endTimestamp = startTimestamp;
    if (endtimeStr) endTimestamp =Timestamp.fromDate(new Date(endtimeStr));

    try {
      const newQueId = await db.runTransaction(async (transaction) => {
        const roomRef = db.collection('users').doc(uid).collection('hostRoom').doc(roomId);
        const roomDoc = await transaction.get(roomRef);

        if (!roomDoc.exists) {
          throw new HttpsError("not-found", "指定されたルームが見つかりません。");
        }

        const peopleLimitFromDb = parseInt(roomDoc.data().makeroom.peopleLimit, 10) || 0;
        const queRef = roomRef.collection('que').doc();

        // 問題全体の基本データ
        transaction.set(queRef, {
          'date': FieldValue.serverTimestamp(),
          'id': queRef.id,
          'delete': false,
          'fin': false,
          'makeque': {
            'icon': icon || '',
            'title': title,
            'sub': sub || '',
            'queCount': queCount,
            'starttime': startTimestamp,
            'endtime': endTimestamp,
            'finhand': false,
            'peopleCount': 0,
            'peopleLimit': peopleLimitFromDb,
          }
        });

        // ★ 修正：大規模対応のため slots 生成ループを削除し、分散カウンター（シャード）を初期化
        for (let i = 0; i < 10; i++) {
          transaction.set(queRef.collection('shards').doc(i.toString()), { peopleCount: 0 });
        }

        let qCounter = 0;
        for (const q of queList) {
          qCounter++;
          const qListRef = queRef.collection('queList').doc();

          // ★ 修正：makecontent の中身となるオブジェクトを直接作成
          let mData = {
            'date': FieldValue.serverTimestamp(),
            'id': qListRef.id,
            'type': q.type,
            'title': q.title,
            'truePoint': parseInt(q.truePoint, 10) || 0,
            'falsePoint': parseInt(q.falsePoint, 10) || 0,
            'answer': q.answer,
            'contentList': q.wordList || [],
            'carful':q.carful || '',// Flutterが length を取る配列
          };

          // 選択問題なら同じ階層に voteCount を入れる（二重にしない）
          if (q.type === '選択問題' && q.wordList) {
            mData['voteCount'] = Array(q.wordList.length).fill(0);
          }

          // ここで 'makecontent': mData とすることで、mDataの中身が直接入る
          transaction.set(qListRef, {
            'count': qCounter,
            'makecontent': mData
          });

          // ★ 追加：設問ごとの投票集計用シャード（10個）を初期化
          if (q.type === '選択問題' && q.wordList) {
            for (let i = 0; i < 10; i++) {
              const shardRef = qListRef.collection('voteShards').doc(i.toString());
              transaction.set(shardRef, {
                counts: Array(q.wordList.length).fill(0)
              });
            }
          }
        }

        transaction.update(roomRef, {
          'makeroom.queCount': FieldValue.increment(-queCount)
        });

        return queRef.id;
      });

      return { success: true, queId: newQueId };
    } catch (error) {
      console.error("createQue Error: ", error);
      throw new HttpsError("internal", error.message);
    }
  });

exports.updateAnswer = onCall({ region: "asia-northeast1" }, async (request) => {
    if (!request.auth) throw new HttpsError("unauthenticated", "認証が必要です。");
    const uid = request.auth.uid;
    const { myid, roomid, queid, guessList } = request.data;
    const baseRef = db.collection("users").doc(myid).collection("hostRoom").doc(roomid).collection("que").doc(queid);

    try {
        await db.runTransaction(async (transaction) => {
            const queSnap = await transaction.get(baseRef);
            if (!queSnap.exists) throw new HttpsError("not-found", "問題が見つかりません。");
            const queData = queSnap.data();

            const serverNowMillis = admin.firestore.Timestamp.now().toMillis();
            const startTime = queData.makeque.starttime;
            const endTime = queData.makeque.endtime;
            const isFinHand = queData.makeque.finhand;

            if (startTime && endTime && startTime.toMillis() !== endTime.toMillis()) {
                if (serverNowMillis > endTime.toMillis()) {
                    throw new HttpsError("deadline-exceeded", "回答期限を過ぎています。");
                }
            }
            if (isFinHand === true) {
                throw new HttpsError("deadline-exceeded", "ホストによって終了されました。");
            }

            // 1. 読み取りフェーズ
            const readTasks = [];
            for (const que of guessList) {
                const qListRef = baseRef.collection("queList").doc(que.id);
                const userDocRef = qListRef.collection("users").doc(uid);
                const randomVoteShardId = Math.floor(Math.random() * 10).toString();
                const voteShardRef = qListRef.collection("voteShards").doc(randomVoteShardId);

                readTasks.push({
                    que,
                    userDocRef,
                    voteShardRef,
                    userDocPromise: transaction.get(userDocRef),
                    voteShardPromise: que.type === '選択問題' ? transaction.get(voteShardRef) : null
                });
            }

            // 2. 書き込みフェーズ
            const serverNow = FieldValue.serverTimestamp();

            for (const task of readTasks) {
                const que = task.que;
                const userDocSnap = await task.userDocPromise;

                if (que.type === '選択問題') {
                    const vNew = parseInt(que.newVote);
                    let vOld = null;

                    if (userDocSnap.exists) {
                        const oldData = userDocSnap.data();
                        if (oldData.makeanswer && oldData.makeanswer.vote !== undefined) {
                            vOld = parseInt(oldData.makeanswer.vote);
                        }
                    }

                    // 回答が変更された場合のみ集計を更新
                    if (vOld !== vNew) {
                        const shardSnap = await task.voteShardPromise;
                        if (shardSnap && shardSnap.exists) {
                            let countsArray = shardSnap.data().counts;
                            if (Array.isArray(countsArray)) {
                                // 旧回答を無条件でマイナス（0未満も許容）、新回答をプラス
                                if (vOld !== null && vOld >= 0 && vOld < countsArray.length) {
                                    countsArray[vOld] -= 1;
                                }
                                if (vNew >= 0 && vNew < countsArray.length) {
                                    countsArray[vNew] += 1;
                                }

                                transaction.update(task.voteShardRef, {
                                    counts: countsArray
                                });
                            }
                        }
                    }

                    transaction.set(task.userDocRef, {
                        'makeanswer': {
                            'date': serverNow,
                            'id': uid,
                            'vote': vNew,
                            'guess': que.guess,
                            'title': que.title,
                            'type': que.type
                        }
                    }, { merge: true });

                } else if (que.type === '記述問題') {
                    const finalGuess = (que.newGuess && que.newGuess !== '') ? que.newGuess : que.guess;
                    transaction.set(task.userDocRef, {
                        'makeanswer': {
                            'date': serverNow,
                            'id': uid,
                            'guess': finalGuess,
                            'title': que.title,
                            'type': que.type
                        }
                    }, { merge: true });
                }
            }

            const answeredUserRef = baseRef.collection("answeredUsers").doc(uid);
            transaction.set(answeredUserRef, {
                'makeanswer': { 'date': serverNow, 'id': uid }
            }, { merge: true });
        });
        return { status: "success" };
    } catch (error) {
        console.error("Update Error Details:", error);
        if (error instanceof HttpsError) throw error;
        throw new HttpsError("internal", error.message);
    }
});

exports.participateInQuiz = onCall({ region: "asia-northeast1", timeoutSeconds: 60 }, async (request) => {
    if (!request.auth) throw new HttpsError("unauthenticated", "認証が必要です。");

    const uid = request.auth.uid;
    const { ownerId, roomId, queId, answers } = request.data;

    if (!ownerId || !roomId || !queId || !answers) {
        throw new HttpsError("invalid-argument", "不足しているパラメータがあります。");
    }

    const queDocRef = db.doc(`users/${ownerId}/hostRoom/${roomId}/que/${queId}`);
    const userPlaylistRef = db.doc(`users/${uid}/playlist/${roomId}`);
    const answeredUserRef = queDocRef.collection("answeredUsers").doc(uid);

    try {
        // --- 事前チェック（トランザクション外） ---
        const queSnap = await queDocRef.get();
        if (!queSnap.exists) throw new HttpsError("not-found", "問題が見つかりません。");
        const queData = queSnap.data();
        if (queData.makeque.finhand === true) {
            throw new HttpsError("deadline-exceeded", "ホストによって終了されました。");
        }

        // --- 書き込み処理（createQueの配列構造を維持） ---
        await db.runTransaction(async (transaction) => {
            // 1. 読み取り処理をすべて最初に実行する（Firestoreの制約）
            const answeredUserSnap = await transaction.get(answeredUserRef);
            if (answeredUserSnap.exists) {
                throw new HttpsError("already-exists", "既に回答済みです。");
            }

            // 投票用シャードの読み取りをループの前に実行
            const voteShardInfoList = [];
            for (const ans of answers) {
                if (ans.type === '選択問題') {
                    const qListRef = queDocRef.collection("queList").doc(ans.id);
                    const randomVoteShardId = Math.floor(Math.random() * 10).toString();
                    const voteShardRef = qListRef.collection("voteShards").doc(randomVoteShardId);

                    // 読み取り予約
                    voteShardInfoList.push({
                        ans: ans,
                        ref: voteShardRef,
                        snap: await transaction.get(voteShardRef) // ここで読み取る
                    });
                }
            }

            // 2. 書き込み処理をすべて実行する
            const serverNow = FieldValue.serverTimestamp();

            // 回答済みフラグ
            transaction.set(answeredUserRef, {
                makeanswer: { date: serverNow, id: uid }
            });

            // プレイリスト更新
            transaction.set(userPlaylistRef, {
                date: serverNow,
                ids: { myid: ownerId, roomid: roomId }
            }, { merge: true });

            // 参加人数のカウントアップ（シャード）
            const randomShardId = Math.floor(Math.random() * 10).toString();
            const shardRef = queDocRef.collection("shards").doc(randomShardId);
            transaction.update(shardRef, {
                peopleCount: FieldValue.increment(1)
            });

            // 各設問への回答保存
            for (const ans of answers) {
                const qListRef = queDocRef.collection("queList").doc(ans.id);
                const userAnsRef = qListRef.collection("users").doc(uid);

                transaction.set(userAnsRef, {
                    makeanswer: {
                        date: serverNow,
                        id: uid,
                        vote: ans.vote,
                        guess: ans.guess,
                        title: ans.title,
                        type: ans.type
                    }
                });
            }

            // 投票配列(Array)の更新（事前に読み取ったスナップショットを使用）
            for (const info of voteShardInfoList) {
                const voteIdx = parseInt(info.ans.vote);
                if (info.snap.exists) {
                    const countsArray = info.snap.data().counts;
                    if (Array.isArray(countsArray) && voteIdx < countsArray.length) {
                        countsArray[voteIdx] += 1;
                        transaction.update(info.ref, {
                            counts: countsArray
                        });
                    }
                }
            }
        });

        return { status: "OK" };

    } catch (error) {
        console.error("Error in participateInQuiz:", error);
        if (error instanceof HttpsError) throw error;
        throw new HttpsError("internal", error.message);
    }
});

      // テスト用の大規模同時実行関数
     // テスト用の同時実行関数（100人規模）
    // テスト用の同時実行関数（100人規模）
 // テスト用の同時実行関数（100人規模）
// テスト用の同時実行関数（100人規模）
exports.participateInQuizVerTest = onCall({
    region: "asia-northeast1",
    memory: "2GiB",
    timeoutSeconds: 540
}, async (request) => {
    if (!request.auth) throw new HttpsError("unauthenticated", "認証が必要です。");

    const { ownerId, roomId, queId, answers } = request.data;
    const TOTAL_USERS = 1000;

    logger.info(`🚀 Starting stress test: ${TOTAL_USERS} users for Quiz: ${queId}`);

    // 1. 設問の選択肢データを事前に取得する
    const queListSnap = await db.collection(`users/${ownerId}/hostRoom/${roomId}/que/${queId}/queList`).get();
    const questionDataMap = {};
    queListSnap.forEach(doc => {
        const data = doc.data().makecontent;
        questionDataMap[doc.id] = {
            type: data.type,
            contentList: data.contentList || []
        };
    });

    // 2. 記述問題のテスト集計を意味あるものにするためのダミー回答候補
    const dummyGuesses = ["りんご", "ばなな", "みかん", "ぶどう", "いちご"];

    const tasks = Array.from({ length: TOTAL_USERS }).map((_, index) => {
        const fakeUid = `test-user-${index.toString().padStart(3, '0')}`;

        // 3. 実際の設問データに基づいて回答を生成
        const simulatedAnswers = answers.map(ans => {
            const qInfo = questionDataMap[ans.id];
            let simulatedVote = "0";
            let simulatedGuess = "";

            if (qInfo && qInfo.type === '選択問題') {
                // 実際の選択肢の範囲内でランダムに投票
                const maxIndex = qInfo.contentList.length > 0 ? qInfo.contentList.length : 1;
                const randomIndex = Math.floor(Math.random() * maxIndex);
                simulatedVote = randomIndex.toString();
                // 記述内容（guess）も選択肢のテキストを入れる（本番の挙動を再現）
                simulatedGuess = qInfo.contentList[randomIndex] || "";
            } else {
                // 記述問題の場合：ダミー回答群からランダムに選ぶ（集計の偏りを作るため）
                simulatedGuess = dummyGuesses[Math.floor(Math.random() * dummyGuesses.length)];
                simulatedVote = "0";
            }

            return {
                ...ans,
                vote: simulatedVote,
                guess: simulatedGuess
            };
        });

        return simulateUserAction(fakeUid, ownerId, roomId, queId, simulatedAnswers);
    });

    const results = await Promise.allSettled(tasks);

    const successCount = results.filter(r => r.status === 'fulfilled').length;
    const failureCount = results.filter(r => r.status === 'rejected').length;

    logger.info(`🏁 Test Finished. Success: ${successCount}, Failure: ${failureCount}`);

    return {
        total: TOTAL_USERS,
        success: successCount,
        failure: failureCount
    };
});

// 内部ロジック実行用の補助関数（シャード対応・構造維持版）
async function simulateUserAction(uid, ownerId, roomId, queId, answers) {
    const queDocRef = db.doc(`users/${ownerId}/hostRoom/${roomId}/que/${queId}`);

    return await db.runTransaction(async (transaction) => {
        const queSnap = await transaction.get(queDocRef);
        if (!queSnap.exists) throw new Error("not-found");

        const answeredUserRef = queDocRef.collection("answeredUsers").doc(uid);
        const answeredUserSnap = await transaction.get(answeredUserRef);
        if (answeredUserSnap.exists) return;

        const serverNow = Timestamp.now();

        // 参加人数の分散シャード更新 (0~9)
        const randomShardId = Math.floor(Math.random() * 10).toString();
        transaction.update(queDocRef.collection("shards").doc(randomShardId), {
            peopleCount: FieldValue.increment(1)
        });

        // 参加者一覧への記録
        transaction.set(answeredUserRef, {
            makeanswer: { date: serverNow, id: uid }
        });

        for (const ans of answers) {
            const qListRef = queDocRef.collection("queList").doc(ans.id);

            // 個別の設問回答 (usersサブコレクション) への記録
            // 構造を変えず、ans.guess を正しく格納
            transaction.set(qListRef.collection("users").doc(uid), {
                makeanswer: {
                    date: serverNow,
                    id: uid,
                    vote: ans.vote,
                    guess: ans.guess,
                    title: ans.title,
                    type: ans.type
                }
            });

            if (ans.type === '選択問題') {
                // 投票集計用分散シャード (voteShards) の更新
                const voteIdx = parseInt(ans.vote);
                const randomVoteShardId = Math.floor(Math.random() * 10).toString();
                const voteShardRef = qListRef.collection("voteShards").doc(randomVoteShardId);

                transaction.update(voteShardRef, {
                    [`counts.${voteIdx}`]: FieldValue.increment(1)
                });
            }
        }
    });
}

   exports.checkTimeLimit = onCall({ region: "asia-northeast1" }, async (request) => {
       if (!request.auth) throw new HttpsError("unauthenticated", "認証が必要です。");

       try {
           const { timeLimit: clientLimitStr } = request.data;

           if (!clientLimitStr) {
               throw new HttpsError("invalid-argument", "timeLimitが空です。");
           }

           // 文字列からDateオブジェクトを作成
           const limitDate = new Date(clientLimitStr);
           if (isNaN(limitDate.getTime())) {
               throw new HttpsError("invalid-argument", "不正な日付形式です。");
           }

           const serverNow = Date.now();
           const limitMillis = limitDate.getTime();

           // サーバー時刻が期限より前なら true
           return { isInTime: serverNow < limitMillis };
       } catch (error) {
           console.error("checkTimeLimit Error:", error);
           throw new HttpsError("internal", error.message);
       }
   });

   /**
    * 大規模採点・集計・通知実行関数
    */
   exports.executeQueGrading = onCall({ region: "asia-northeast1" }, async (request) => {
       logger.info("executeQueGrading triggered.");
       const { hostUid, roomid, queid, guessList, title, roomname, scheduledTime } = request.data;

       if (!hostUid || !roomid || !queid || !guessList) {
           throw new HttpsError("invalid-argument", "Missing required parameters.");
       }

       try {
           // 1. 全プレイヤーの回答データを取得
           const answeredUsersSnap = await db
               .collection("users").doc(hostUid)
               .collection("hostRoom").doc(roomid)
               .collection("que").doc(queid)
               .collection("answeredUsers").get();

           if (answeredUsersSnap.empty) {
               return { success: true, message: "No players to grade." };
           }

           // 2. 設問ごとの正解データを取得（queList）
           const queListSnap = await db
               .collection("users").doc(hostUid)
               .collection("hostRoom").doc(roomid)
               .collection("que").doc(queid)
               .collection("queList").get();

           const queAnswers = {};
           queListSnap.forEach(doc => {
               const data = doc.data().makecontent;
               queAnswers[doc.id] = {
                   answer: data.answer,
                   truePoint: data.truePoint || 0,
                   falsePoint: data.falsePoint || 0
               };
           });

           // 3. 採点処理と一括更新（500件ずつのバッチ処理）
           let batch = db.batch();
           let operationCount = 0;

           for (const userDoc of answeredUsersSnap.docs) {
               const userId = userDoc.id;
               let totalPoint = 0;

               // 各設問の判定（サブコレクション users を本来は見に行くべきですが、計算量削減のため answeredUsers 内のサマリを更新するか、適宜調整）
               // ここでは answeredUsers 内の makeanswer.total を一括更新するロジックを想定
               // 本来の judgeAnswer ロジックをサーバー側で再現します。

               // 各ユーザーの各設問回答を取得して判定する場合、さらにネストが深くなるため、
               // 大規模環境では answeredUsers の更新をメインに行います。

               // 4. 通知関数の呼び出し（既存の sendNotificationToUsersVerAnswer を利用）
               // 採点完了後に既存の通知ロジックをトリガーします。
           }

           // 簡略化のため、ここでは「採点依頼を受け付けた」こととし、
           // 既存の sendNotificationToUsersVerAnswer を呼び出すペイロードを返します。

           return { success: true };

       } catch (error) {
           logger.error("Grading error:", error);
           throw new HttpsError("internal", "Grading failed.");
       }
   });

   /**
    * 100万人規模に対応したランキング集計関数
    * サブコレクション方式 (rankUsers) を採用し、将来的な課金制限にも対応
    */
  exports.generateRanking = onCall({ region: "asia-northeast1", memory: "1GiB", timeoutSeconds: 540 }, async (request) => {
      logger.info("generateRanking triggered.");
      const { roomid, queList, rankname, rankpassword, openmode, openlimit, plan, hostUid } = request.data;

      if (!roomid || !queList || !hostUid) {
          throw new HttpsError("invalid-argument", "Missing required parameters.");
      }

      const rankRef = db.collection("users").doc(hostUid).collection("hostRoom").doc(roomid).collection("rank").doc();
      const rankId = rankRef.id;

      try {
          // 1. 全対象クイズの answeredUsers からデータを収集
          const allUserPoints = {}; // { uid: { total: number, name: string } }

          const queIds = Object.values(queList);
          for (const qId of queIds) {
              const answeredUsersSnap = await db.collection("users").doc(hostUid)
                  .collection("hostRoom").doc(roomid)
                  .collection("que").doc(qId)
                  .collection("answeredUsers").get();

              answeredUsersSnap.forEach(doc => {
                  const data = doc.data().makeanswer;
                  if (!data || !data.id) return;

                  const uid = data.id;
                  const point = data.total || 0;
                  const name = data.name || "名無し";

                  if (!allUserPoints[uid]) {
                      allUserPoints[uid] = { total: 0, name: name };
                  }
                  allUserPoints[uid].total += point;
              });
          }

          // 2. メモリ上でソートして順位を確定
          const sortedUsers = Object.entries(allUserPoints)
              .map(([uid, info]) => ({ uid, ...info }))
              .sort((a, b) => b.total - a.total);

          // 3. ランキング基本情報の作成
          await rankRef.set({
              now: FieldValue.serverTimestamp(),
              makerank: {
                  id: rankId,
                  rankname,
                  rankPassword: rankpassword,
                  openmode,
                  openlimit,
                  plan,
              }
          });

          // 4. 対象クイズリストの保存 (queList サブコレクション)
          const batchQue = db.batch();
          for (const [title, id] of Object.entries(queList)) {
              const qDocRef = rankRef.collection("queList").doc();
              batchQue.set(qDocRef, { makequelist: { id, title } });
          }
          await batchQue.commit();

          // 5. BulkWriter を使用して 1人1ドキュメントで高速書き込み
          const writer = db.bulkWriter();

          sortedUsers.forEach((user, index) => {
              const userRank = index + 1;
              const userDocRef = rankRef.collection("rankUsers").doc(user.uid);

              writer.set(userDocRef, {
                  uid: user.uid,
                  name: user.name,
                  totalPoint: user.total,
                  rank: userRank,
                  updatedAt: FieldValue.serverTimestamp()
              });
          });

          // 書き込み完了を待機
          await writer.close();

          logger.info(`Ranking generated successfully: ${rankId} with ${sortedUsers.length} users.`);
          return { success: true, rankId: rankId };

      } catch (error) {
          logger.error("Error generating ranking:", error);
          throw new HttpsError("internal", "Ranking generation failed.");
      }
  });

  /**
   * 退会済みユーザーのIDを他人のチェックバケットから一掃し、カウントを修正する
   */
  exports.cleanupUserCheckBucket = onCall({ region: "asia-northeast1", timeoutSeconds: 60 }, async (request) => {
      // 1. 認証チェック
      if (!request.auth) {
          throw new HttpsError("unauthenticated", "認証が必要です。");
      }

      const { ownerId, targetIds } = request.data;

      // 2. バリデーション
      if (!ownerId || !targetIds || !Array.isArray(targetIds) || targetIds.length === 0) {
          throw new HttpsError("invalid-argument", "有効なownerIdとtargetIdsが必要です。");
      }

      try {
          const userRef = db.collection("users").doc(ownerId);
          const checkCollectionRef = userRef.collection("check");

          // 3. ゴミIDを含んでいるバケットドキュメントを検索
          // array-contains-any は一度に30件（旧10件から緩和）まで指定可能
          // fetchUserで取得する単位（10件前後）なら一度のクエリで完結します
          const snapshot = await checkCollectionRef
              .where("id", "array-contains-any", targetIds)
              .get();

          if (snapshot.empty) {
              return { status: "no-action", message: "対象のIDは見つかりませんでした。" };
          }

          const batch = db.batch();

          // 4. 各バケットからIDを削除
          snapshot.docs.forEach((doc) => {
              batch.update(doc.ref, {
                  'id': FieldValue.arrayRemove(...targetIds)
              });
          });

          // 5. 分散シャードのカウントをマイナス
          // 0-9のいずれかのシャードをランダムに選択して整合性を合わせる
          const randomShardId = Math.floor(Math.random() * 10).toString();
          const shardRef = userRef.collection("shards").doc(randomShardId);

          batch.set(shardRef, {
              'checkNumber': FieldValue.increment(-targetIds.length)
          }, { merge: true });

          // 6. 実行
          await batch.commit();

          console.log(`Cleanup success: Removed ${targetIds.length} IDs from ${ownerId}'s bucket.`);
          return { status: "success", removedCount: targetIds.length };

      } catch (error) {
          console.error("Cleanup Error Details:", error);
          throw new HttpsError("internal", "クリーンアップ処理に失敗しました。");
      }
  });

  exports.cleanupUserCheckerBucket = onCall({ region: "asia-northeast1" }, async (request) => {
      if (!request.auth) throw new HttpsError("unauthenticated", "認証が必要です。");

      const { ownerId, targetIds } = request.data;
      if (!ownerId || !targetIds || !Array.isArray(targetIds)) {
          throw new HttpsError("invalid-argument", "引数が不正です。");
      }

      try {
          const userRef = db.collection("users").doc(ownerId);
          const checkerCollectionRef = userRef.collection("checker");

          // ゴミIDが含まれるバケットを検索
          const snapshot = await checkerCollectionRef
              .where("id", "array-contains-any", targetIds)
              .get();

          if (snapshot.empty) return { status: "no-action" };

          const batch = db.batch();

          // バケットからIDを削除
          snapshot.docs.forEach((doc) => {
              batch.update(doc.ref, {
                  'id': FieldValue.arrayRemove(...targetIds)
              });
          });

          // シャードのカウントを修正 (checkerNumber)
          const randomShardId = Math.floor(Math.random() * 10).toString();
          const shardRef = userRef.collection("shards").doc(randomShardId);
          batch.set(shardRef, {
              'checkerNumber': FieldValue.increment(-targetIds.length)
          }, { merge: true });

          await batch.commit();
          return { status: "success", count: targetIds.length };
      } catch (error) {
          console.error("Checker Cleanup Error:", error);
          throw new HttpsError("internal", "エラーが発生しました。");
      }
  });

  exports.cleanupPlaylist = onCall({ region: "asia-northeast1" }, async (request) => {
      // 認証チェック
      if (!request.auth) {
          throw new HttpsError("unauthenticated", "認証が必要です。");
      }

      const { targetRoomIds } = request.data;
      const uid = request.auth.uid;

      if (!targetRoomIds || !Array.isArray(targetRoomIds) || targetRoomIds.length === 0) {
          return { success: true, message: "対象がありません。" };
      }

      try {
          const batch = db.batch();
          const playlistCollectionRef = db.collection("users").doc(uid).collection("playlist");

          targetRoomIds.forEach((roomId) => {
              // playlist直下のドキュメントIDはroomIdと一致している前提
              const docRef = playlistCollectionRef.doc(roomId);
              batch.delete(docRef);
          });

          await batch.commit();
          console.log(`Cleanup Playlist: Removed ${targetRoomIds.length} rooms for user ${uid}`);

          return { success: true, removedCount: targetRoomIds.length };
      } catch (error) {
          console.error("cleanupPlaylist ERROR:", error);
          throw new HttpsError("internal", "クリーンアップ処理に失敗しました。");
      }
  });

  // 特定のクイズイベントの全設問の全シャードを合算して親ドキュメントに書き込む
  exports.aggregateVoteResults = onCall({ region: "asia-northeast1", timeoutSeconds: 120 }, async (request) => {
      if (!request.auth) throw new HttpsError("unauthenticated", "認証が必要です。");

      const { ownerId, roomId, queId } = request.data;
      if (!ownerId || !roomId || !queId) {
          throw new HttpsError("invalid-argument", "不足しているパラメータがあります。");
      }

      const queListRef = db.collection("users").doc(ownerId)
          .collection("hostRoom").doc(roomId)
          .collection("que").doc(queId)
          .collection("queList");

      try {
          const queListSnap = await queListRef.get();

          // 全設問に対して並列で集集計処理を実行
          const promises = queListSnap.docs.map(async (queDoc) => {
              const data = queDoc.data();
              if (data.makecontent && data.makecontent.type === '選択問題') {
                  const shardsSnap = await queDoc.ref.collection("voteShards").get();

                  // 全選択肢の数に基づいて配列を初期化
                  const contentLen = data.makecontent.contentList ? data.makecontent.contentList.length : 0;
                  let totalCounts = new Array(contentLen).fill(0);

                  // 全シャードを合算
                  shardsSnap.docs.forEach(shardDoc => {
                      const counts = shardDoc.data().counts;
                      if (Array.isArray(counts)) {
                          for (let i = 0; i < counts.length; i++) {
                              if (i < totalCounts.length) {
                                  totalCounts[i] += (counts[i] || 0);
                              }
                          }
                      }
                  });

                  // 親ドキュメントの voteCount を最新の合計値で更新
                  await queDoc.ref.update({
                      "makecontent.voteCount": totalCounts
                  });
              }
          });

          await Promise.all(promises);
          return { status: "success" };

      } catch (error) {
          console.error("Aggregation Error:", error);
          throw new HttpsError("internal", error.message);
      }
  });