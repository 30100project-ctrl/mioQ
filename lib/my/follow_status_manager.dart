import 'package:flutter/cupertino.dart';

/// アプリ全体でフォロー/アンフォロー処理の状態を管理するシングルトンクラス
class FollowStatusManager extends ChangeNotifier {
  // シングルトンのための定型句
  FollowStatusManager._privateConstructor();
  static final FollowStatusManager _instance = FollowStatusManager._privateConstructor();
  static FollowStatusManager get instance => _instance;

  // 処理中のユーザーIDを保持するSet
  final Set<String> _processingUserIds = {};

  /// 特定のユーザーが処理中かどうかを確認する
  bool isProcessing(String userId) {
    return _processingUserIds.contains(userId);
  }

  /// ユーザーの処理を開始する
  void startProcessing(String userId) {
    if (_processingUserIds.add(userId)) {
      // Setに新しい要素が追加された場合のみ通知する
      notifyListeners();
    }
  }

  /// ユーザーの処理を終了する
  void endProcessing(String userId) {
    if (_processingUserIds.remove(userId)) {
      // Setから要素が削除された場合のみ通知する
      notifyListeners();
    }
  }
}