# 📱 mioQ（ミオキュー）- リアルタイム参加型クイズ＆イベントプラットフォーム

> **「今日の天気も、友達の遅刻も、全部ゲームにしよう。」**  
> 誰でも簡単にルームを作成し、リアルタイムでクイズ・予想イベントを開催・参加できるサービスです。

---

## 🔗 サービスリンク
- **App Store (iOS)**: [mioQ on App Store](https://apps.apple.com/jp/app/mioq)

---

## 🌟 アプリ概要
ライブ配信者、イベント主催者、友だち同士が、スマホ一つで簡単にクイズや予想イベントを出題。参加者はリアルタイムで回答し、自動集計された得点やランキングで盛り上がることができるUGCコンテンツです。

---

## 🛠 技術スタック（Tech Stack）

### 📱 フロントエンド（Mobile & Web）
**フレームワーク**: Flutter 3.x（iOS / Android / Web クロスプラットフォーム対応）

**言語**: Dart

**状態管理**: Provider + Flutter Hooks（状態管理およびライフサイクル制御）

### ☁️ バックエンド ＆ クラウドインフラ（GCP / Firebase）

**サーバーレスAPI**: Cloud Functions 2nd Gen（Node.js 22 Runtime）

**データベース**: Cloud Firestore（NoSQL リアルタイムデータベース）

**通知機能**: Firebase Cloud Messaging (FCM) + APNs + `flutter_local_notifications` 

**認証**: Firebase Authentication (Email/Password 認証)

**ストレージ**: Firebase Storage

### 🛡 セキュリティ ＆ コンプライアンス

**データベースのルール**: Cloud Firestore Security Rules v2（所有権ベースのアクセス制限）

**ボット対策**: Firebase App Check（iOS App Attest / Android Play Integrity）

**プライバシー&ガイドライン**: Apple Guideline 5.1.1 準拠の即時データ削除処理 (`deleteUserAccount`) ＋ AppTrackingTransparency (ATT) 対応

### 💰 マネタイズ
**モバイル広告**: Google AdMob (バナー広告 & 全画面インタースティシャル広告)

---

## 💡 技術的なこだわり・工夫したポイント

1. **長期的な運営を見据えた分散アーキテクチャ**
   - 学習用としてではなく、ある程度のユーザー数でも耐えることを想定しています。単一ドキュメントへの集中アクセス（1秒1回の限界）を突破するため、10個のシャードにランダム分散書き込みを行う分散カウンター設計を採用しています。

2. **UGCコンテンツとしてリリースするための対策**
   - Apple StoreのUGCコンテンツとしての基準を満たし、ユーザー生成コンテンツの安全性を高めるため、報告機能、ブロック機能、削除機能等を、retoolやslackを利用し構築。

3. **App Check による不正クライアントの完全遮断**
   - 正規のアプリ端末以外からの不正なAPI・データベース叩きを防止するため、App Checkをサーバー側で強制適用（Enforce）。
