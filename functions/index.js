/**
 * Import function triggers from their respective submodules:
 *
 * const {onCall} = require("firebase-functions/v2/https");
 * const {onDocumentWritten} = require("firebase-functions/v2/firestore");
 *
 * See a full list of supported triggers at https://firebase.google.com/docs/functions
 */

const {onRequest} = require("firebase-functions/v2/https");
const {onDocumentCreated} = require("firebase-functions/v2/firestore");
const {onCall, HttpsError} = require("firebase-functions/v2/https");
const functions = require('firebase-functions');
const admin = require("firebase-admin");
const {logger}= require("firebase-functions/v2");
const {getDatabase} = require("firebase-admin/database");
const {onSchedule} = require("firebase-functions/v2/scheduler");
const { getFirestore } = require("firebase-admin/firestore");
const { getMessaging } = require("firebase-admin/messaging");
const { initializeApp } = require("firebase-admin/app"); // admin SDKの初期化方法も少し変わることがある
const nodemailer = require("nodemailer");
const crypto = require('crypto'); // For generating secure tokens

admin.initializeApp();

 exports.helloWorldMax = onRequest({
 region: 'us-central1'
 },(request, response) => {
   logger.info("Hello logs!", {structuredData: true});
   response.send("Hello from Firebase!");
 });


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

exports.pushtalk = onCall((request) => {
  const token1 = request.data.token;
  const title = request.data.title;
  const body = request.data.body;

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
          token: token1
        };
        pushToDevice(token1, message);
  });

exports.pushtalk2 = onCall((request) => {
      const token1 = request.data.token;
      const title = request.data.title;
      const body = request.data.body;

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
              token: token1
            };
            pushToDevice2(token1, message);
      });

logger.info("Top level of index.js executed. Functions SDK and Admin SDK should be initialized.");

exports.sendNotificationToUsers = onCall(
    { region: "us-central1" },
    async (request) => {
      logger.info("sendNotificationToUsers function triggered.");
      try {
        logger.info("Received data:", request.data);

        const targetUserIds = request.data.targetUserIds;
        const title = request.data.title;
        const body = request.data.body;

        logger.info("Parsed parameters: ", { targetUserIds, title, body });

        if (!Array.isArray(targetUserIds) || targetUserIds.length === 0) {
          logger.warn("Validation failed: No target user IDs.");
          return { success: false, message: "Target user IDs must be a non-empty array." };
        }

        logger.info(`Attempting to fetch FCM tokens for ${targetUserIds.length} users.`);
        const tokens = [];
        const fcmTokenPromises = [];

        const db = admin.firestore();

        for (const userId of targetUserIds) {
          if (typeof userId !== 'string' || userId.trim() === "") {
            logger.warn(`Invalid user ID format: '${userId}'. Skipping.`);
            continue;
          }
          logger.debug(`Starting token fetch for user ID: ${userId}`);

          const tokenPromise = db.collection("users").doc(userId).collection("token").doc(userId).get()
            .then(userDoc => {
              if (userDoc.exists) {
                const userData = userDoc.data();
                logger.debug(`User data for ${userId}:`, userData);
                if (userData && userData.fcm && typeof userData.fcm === 'string') {
                  const fcmToken = userData.fcm.trim();
                  if (fcmToken !== "") {
                    logger.info(`SUCCESS: Valid FCM token found for user ${userId}: ${fcmToken.substring(0,10)}...`);
                    return fcmToken;
                  } else {
                    logger.warn(`WARN: FCM token for user ${userId} is an empty string after trim.`);
                  }
                } else {
                  logger.warn(`WARN: FCM token field not found, not a string, or undefined for user ${userId}. userData.fcm:`, userData ? userData.fcm : 'userData is undefined/null');
                }
              } else {
                logger.warn(`WARN: Token document users/${userId}/token/${userId} not found for user ID: ${userId}.`);
              }
              return null;
            })
            .catch(error => {
              logger.error(`ERROR: Failed to fetch token for user ${userId}:`, error);
              return null;
            });
          fcmTokenPromises.push(tokenPromise);
        }

        const resolvedTokens = await Promise.all(fcmTokenPromises);
        logger.info("All token fetch promises resolved.");

        resolvedTokens.forEach(token => {
          if (token) {
            tokens.push(token);
          }
        });

        logger.info(`Finished collecting tokens. Total valid tokens found: ${tokens.length}. Tokens: [${tokens.map(t => t.substring(0,10)+"...").join(", ")}]`);

        if (tokens.length === 0) {
          logger.warn("No valid FCM tokens found after processing all users. No notifications will be sent.");
          return { success: false, message: "No valid FCM tokens were found for the provided user IDs." };
        }

        const messagePayload = {
          notification: { title, body },
          tokens: tokens,
        };
        logger.info("Constructed FCM messagePayload with tokens count:", tokens.length);

        const messaging = admin.messaging();
        logger.info("Attempting to send notifications via FCM sendEachForMulticast...");
        const response = await messaging.sendEachForMulticast(messagePayload);
        logger.info("FCM sendEachForMulticast response:", {
            successCount: response.successCount,
            failureCount: response.failureCount,
        });

        logger.info("sendNotificationToUsers function completed.");
        return {
          success: response.successCount > 0,
          successCount: response.successCount,
          failureCount: response.failureCount,
        };

      } catch (e) {
        logger.error("Unhandled error in sendNotificationToUsers:", e);
        throw new HttpsError("internal", "An unexpected error occurred in sendNotificationToUsers.", e.message);
      }
    });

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

   exports.deleteUserAccount = functions.region("us-central1").https.onCall(async (data, context) => {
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

       // (b) users ドキュメントを削除 (または無効化)
       // 今回は完全に削除する
       const userDocRef = firestore.collection("users").doc(uid);
       await userDocRef.delete();
       console.log(`Firestoreドキュメントを削除しました: users/${uid}`);

       // (c) 他にもユーザーに紐づくデータがあれば、ここで削除する
       // 例: usersListのドキュメント (これはクライアント側でやってもOK)
       // const userListDocRef = firestore.collection("usersList").doc(username); // usernameを渡す必要あり
       // await userListDocRef.delete();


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
  },
  async (request) => {
    const { subject, text, to } = request.data;

    if (!subject || !text || !to) {
      functions.logger.warn("Send email attempt with missing fields.", request.data);
      throw new HttpsError(
        "invalid-argument",
        "The function must be called with 'subject', 'text', and 'to' fields in the data object."
      );
    }

    const mailAccount = process.env.GMAIL_USER_SECRET;
    const mailPassword = process.env.GMAIL_APP_PASS_SECRET;

    if (!mailAccount || !mailPassword) {
      functions.logger.error(
        "Missing GMAIL_USER_SECRET or GMAIL_APP_PASS_SECRET environment variables. Ensure secrets are configured for the function."
      );
      throw new HttpsError(
        "internal",
        "Email server configuration is incomplete. Please contact support."
      );
    }

    const currentMailOptions = {
      from: mailAccount,
      to: to,
      subject: subject,
      text: text,
    };

    const mailTransporter = nodemailer.createTransport({
      service: "gmail",
      auth: {
        user: mailAccount,
        pass: mailPassword,
      },
    });

    try {
      await sendEmailWithHelper(mailTransporter, currentMailOptions);
      return {
        success: true,
        message: `Email successfully scheduled to be sent to ${to}.`,
      };
    } catch (error) {
      if (error instanceof HttpsError) {
        throw error;
      }
      functions.logger.error("An unexpected error occurred in sendEmail callable function:", error);
      throw new HttpsError("internal", "An unexpected error occurred while processing your request.");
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

function isValidEmail(email) {
  if (!email || typeof email !== 'string') return false;
  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  return emailRegex.test(email);
}

exports.requestEmailVerification = onCall(
  {
    secrets: ["GMAIL_USER_SECRET", "GMAIL_APP_PASS_SECRET"],
    region: "us-central1",
  },
  async (request) => {
    const { email } = request.data;

    functions.logger.info(`Received request to send verification email to: ${email}`, { structuredData: true });

    if (!isValidEmail(email)) {
      functions.logger.warn("Invalid email address provided:", email, { structuredData: true });
      throw new HttpsError("invalid-argument", "A valid 'email' address must be provided.");
    }

    try {
      const userRecord = await admin.auth().getUserByEmail(email);
      if (userRecord && userRecord.emailVerified) {
        functions.logger.info(`Email ${email} is already registered and verified.`, { structuredData: true });
        return {
          success: false,
          message: "This email address is already verified. You can try logging in.",
          code: "already-verified"
        };
      }
    } catch (error) {
      if (error.code !== 'auth/user-not-found') {
        functions.logger.error("Error checking existing user by email:", email, error, { structuredData: true });
      }
    }

    const verificationToken = crypto.randomBytes(32).toString('hex');
    const expiresAtHours = 24;
    const expiresAt = new Date(Date.now() + expiresAtHours * 60 * 60 * 1000);

    const db = admin.firestore();
    const tokenDocRef = db.collection("emailVerificationTokens").doc(verificationToken);

    try {
      await tokenDocRef.set({
        email: email,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
        expiresAt: admin.firestore.Timestamp.fromDate(expiresAt),
      });
      functions.logger.info(`Verification token ${verificationToken} stored for email ${email}`, { structuredData: true });
    } catch (error) {
      functions.logger.error(`Failed to store verification token for ${email}:`, error, { structuredData: true });
      throw new HttpsError("internal", "Could not initiate email verification. Please try again later. (Error code: S1)");
    }

    const appName = "Qganizer";
    const verificationLink = `https://us-central1-qganizer.cloudfunctions.net/verifyEmailToken?token=${verificationToken}`;
    const mailAccount = process.env.GMAIL_USER_SECRET;
    const mailPassword = process.env.GMAIL_APP_PASS_SECRET;

    if (!mailAccount || !mailPassword) {
      functions.logger.error("Email server credentials (GMAIL_USER_SECRET or GMAIL_APP_PASS_SECRET) are not configured.");
      throw new HttpsError("internal", "Email server configuration is incomplete. Please contact support. (Error code: S2)");
    }

    const mailTransporter = nodemailer.createTransport({
      service: "gmail",
      auth: {
        user: mailAccount,
        pass: mailPassword,
      },
    });

    const mailOptions = {
      from: `${appName} <${mailAccount}>`,
      to: email,
      subject: `Verify Your Email for ${appName}`,
      html: `
        <p>Hello,</p>
        <p>Thank you for starting the registration process for ${appName}.</p>
        <p>Please click the link below to verify your email address. This link is valid for ${expiresAtHours} hours:</p>
        <p><a href="${verificationLink}" style="padding: 10px 15px; background-color: #007bff; color: white; text-decoration: none; border-radius: 5px;">Verify Email Address</a></p>
        <p>If you did not request this email, please ignore it.</p>
        <p>Thanks,<br/>The ${appName} Team</p>
      `,
      text: `
        Hello,\n
        Thank you for starting the registration process for ${appName}.\n
        Please copy and paste the following link into your browser to verify your email address. This link is valid for ${expiresAtHours} hours:\n
        ${verificationLink}\n
        If you did not request this email, please ignore it.\n
        Thanks,\nThe ${appName} Team
      `
    };

    try {
      await sendEmailWithNodemailer(mailTransporter, mailOptions);
      functions.logger.info(`Verification email successfully scheduled to be sent to ${email}. Token: ${verificationToken}`, { structuredData: true });
      return {
        success: true,
        message: `A verification email has been sent to ${email}. Please check your inbox (and spam folder) and click the link to complete your registration.`,
      };
    } catch (error) {
      functions.logger.error(`Failed to send verification email to ${email} using Nodemailer:`, error, { structuredData: true });
      try {
        await tokenDocRef.delete();
        functions.logger.info(`Deleted verification token ${verificationToken} for ${email} after email sending failure.`, { structuredData: true });
      } catch (deleteError) {
        functions.logger.error(`CRITICAL: Failed to delete verification token ${verificationToken} for ${email} after email sending failure. Manual cleanup may be required.`, deleteError, { structuredData: true });
      }
      throw new HttpsError("internal", "Could not send the verification email at this time. Please try again later. (Error code: S3)");
    }
  }
);

exports.cleanupExpiredVerificationTokens = onSchedule(
  {
    schedule: "every 6 hours",
    region: "us-central1",
    timeZone: "America/Los_Angeles",
  },
  async (event) => {
    functions.logger.info("Running scheduled job: cleanupExpiredVerificationTokens");
    const db = admin.firestore();
    const now = admin.firestore.Timestamp.now();
    const query = db.collection("emailVerificationTokens").where("expiresAt", "<=", now);

    try {
      const snapshot = await query.get();
      if (snapshot.empty) {
        functions.logger.info("No expired verification tokens found to clean up.");
        return null;
      }

      const batch = db.batch();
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

const YOUR_PROJECT_ID = "qganizer";
const YOUR_REGION = "us-central1";

exports.verifyEmailToken = onRequest(
  { region: "us-central1" }, // リージョンを既存の関数と合わせる
  async (req, res) => {
    // 1. URLのクエリパラメータから 'token' を取得
    const token = req.query.token;
    logger.info(`Received verification request with token: ${token}`);

    if (!token || typeof token !== 'string') {
      logger.warn("Verification request received without a token.");
      // ユーザーフレンドリーなエラーページを表示
      return res.status(400).send(createHtmlResponse("Invalid Link", "The verification link is invalid or has expired. Please try registering again."));
    }

    const db = admin.firestore();
    const tokenDocRef = db.collection("emailVerificationTokens").doc(token);

    try {
      const tokenDoc = await tokenDocRef.get();

      // 2. トークンがDBに存在するかチェック
      if (!tokenDoc.exists) {
        logger.warn(`Token not found in database: ${token}`);
        return res.status(404).send(createHtmlResponse("Invalid or Expired Token", "This verification link is either invalid or has expired. Please request a new verification email."));
      }

      const tokenData = tokenDoc.data();
      const email = tokenData.email;

      // 3. トークンの有効期限をチェック
      const expiresAt = tokenData.expiresAt.toDate();
      if (expiresAt < new Date()) {
        logger.warn(`Expired token used for email: ${email}. Token: ${token}`);
        await tokenDocRef.delete(); // 期限切れのトークンは削除
        return res.status(400).send(createHtmlResponse("Link Expired", "This verification link has expired. Please go back to the app and request a new one."));
      }

      // 4. 【重要】検証済みフラグを新しいコレクションに保存
      // これにより、アプリ側で検証完了をリアルタイムでリッスンできる
      await db.collection("verifiedEmails").doc(email).set({
        verified: true,
        verifiedAt: admin.firestore.FieldValue.serverTimestamp(),
        tokenUsed: token,
      });

      // 5. 使用済みの検証トークンを削除して再利用を防ぐ
      await tokenDocRef.delete();

      logger.info(`Successfully verified email: ${email}`);

      // 6. 検証成功ページをユーザーに表示
      return res.status(200).send(createHtmlResponse("✅ Email Verified!", `Your email address <strong>${email}</strong> has been successfully verified. You can now return to the app to complete your registration.`, true));

    } catch (error) {
      logger.error(`Error during token verification for token ${token}:`, error);
      return res.status(500).send(createHtmlResponse("Error", "An unexpected error occurred while verifying your email. Please try again later."));
    }
  }
);

/**
 * ユーザーに表示するHTMLページを生成するヘルパー関数
 * @param {string} title - ページのタイトル
 * @param {string} message - 表示するメッセージ
 * @param {boolean} isSuccess - 成功したかどうかでスタイルを変更
 * @returns {string} HTML文字列
 */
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

exports.createVerifiedUser = functions
  .region("us-central1") // リージョンを合わせる
  .https.onCall(async (data, context) => {
    // 1. クライアントから渡されたデータを取得
    const { email, password, name, username } = data;

    // 2. 入力データのバリデーション
    if (!email || !password || !name || !username) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "アカウント作成に必要な情報（email, password, name, username）が不足しています。",
      );
    }

    // 3. Firestoreの`verifiedEmails`を再チェック（サーバーサイドでのセキュリティチェック）
    const db = admin.firestore();
    const verifiedEmailRef = db.collection("verifiedEmails").doc(email);
    const verifiedEmailDoc = await verifiedEmailRef.get();

    if (!verifiedEmailDoc.exists || !verifiedEmailDoc.data().verified) {
        console.log(`不正なアカウント作成試行: ${email} はFirestoreで検証済みではありません。`);
        throw new functions.https.HttpsError(
            "permission-denied",
            "このメールアドレスはサーバーで検証されていません。",
        );
    }

    try {
      // 4. Firebase Authenticationでユーザーアカウントを作成
      console.log(`アカウント作成を開始: ${email}`);
      const userRecord = await admin.auth().createUser({
        email: email,
        password: password,
        displayName: name, // displayNameに'name'をセット
        emailVerified: true, // ★★★ emailVerifiedフラグをtrueに設定 ★★★
      });
      console.log(`Authアカウント作成成功: UID=${userRecord.uid}`);
      const uid = userRecord.uid;

      // 5. Firestoreに初期データを一括で作成（バッチ処理）
      const batch = db.batch();

      // users/{uid}
      const userDocRef = db.collection("users").doc(uid);
      batch.set(userDocRef, {
        date: admin.firestore.FieldValue.serverTimestamp(),
        name: name,
        username: username,
        email: email,
        uid: uid,
        massege: "データがありません",
        checkNumber: 0,
        checkerNumber: 0,
        pushNumber: 1,
        sub: "",
        url1: "",
        url2: "",
        icon: "",
        pushId: 1,
        private: false,
      });

      // users/{uid}/check/{docId}
      const checkDocRef = userDocRef.collection("check").doc(`follow-stock1-${uid}`);
      batch.set(checkDocRef, { id: [], full: false, number: 1 });

      // users/{uid}/checker/{docId}
      const checkerDocRef = userDocRef.collection("checker").doc(`follower-stock1-${uid}`);
      batch.set(checkerDocRef, { id: [], full: false, number: 1 });

      // usersList/{username}
      const userListDocRef = db.collection("usersList").doc(username);
      batch.set(userListDocRef, { uid: uid });

      // ★注意: FCMトークンのドキュメントは、ここでは作成しません。
      // クライアント側でログイン後に最新のトークンを保存する方が確実なため。

      // バッチ処理を実行
      await batch.commit();
      console.log(`Firestoreの初期データ作成完了: UID=${uid}`);

      // 6. 成功レスポンスをクライアントに返す
      return { success: true, uid: uid };

    } catch (error) {
      console.error("サーバーでのアカウント作成中にエラー:", error);
      let message = "サーバーで不明なエラーが発生しました。";
      if (error.code === 'auth/email-already-exists') {
          message = "このメールアドレスは既に使用されています。";
      }
      // エラーをクライアントに伝える
      throw new functions.https.HttpsError("internal", message, error);
    }
  });
