import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/my/my_home_page.dart';
import 'package:qganizer/my/player_home_page.dart';
import 'package:qganizer/search/search_home_page.dart';
import 'package:qganizer/stock/stock_button_page.dart';

import 'my_allow_model.dart';

class MyAllowPage extends StatefulWidget {
  MyAllowPage({
    super.key,
    required this.pushId,
  });
  final int pushId;

  @override
  State<MyAllowPage> createState() => _RoomOwnerAllowPageState();
}

class _RoomOwnerAllowPageState extends State<MyAllowPage> {
  final myuid = FirebaseAuth.instance.currentUser!.uid;
  final MyAllowModel _model = MyAllowModel();

  @override
  void initState() {
    super.initState();
    _fetchInitialData();
  }

  // 初期読み込み（エラーハンドリング付き）
  Future<void> _fetchInitialData() async {
    try {
      await _model.fetchUser();
    } catch (e) {
      if (mounted) _showRetryDialog(context, 'データの取得に失敗しました', _fetchInitialData);
    }
  }

  // 再試行ダイアログ
  void _showRetryDialog(BuildContext context, String message, VoidCallback onRetry) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Murecho('通信エラー', 18),
        content: Text(message, style: const TextStyle(fontFamily: 'Murecho')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onRetry();
            },
            child: const Text('再試行'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    return ChangeNotifierProvider<MyAllowModel>.value(
      value: _model,
      child: Scaffold(
          appBar: AppBar(
            leading: Consumer<MyAllowModel>(
              builder: (context, model, child) => TextButton(
                onPressed: model.isLoading ? null : () => Navigator.of(context).pop(),
                child: const Icon(Icons.arrow_back_ios, color: Colors.white),
              ),
            ),
            backgroundColor: const Color.fromRGBO(190, 2, 255, 1),
            title: const Text(
              'チェック申請一覧',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Murecho',
                fontWeight: FontWeight.w400,
                fontSize: 20,
                color: Colors.white,
              ),
            ),
            centerTitle: true,
          ),
// ... (AppBar等は維持)
          body: Consumer<MyAllowModel>(builder: (context, model, child) {
            return Stack(
              children: [
                SingleChildScrollView(
                  child: Column(
                    children: [
                      ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: model.list.length,
                          itemBuilder: (BuildContext context, int index) {
                            var item = model.list[index];
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
                              child: ElevatedButton(
                                onPressed: (model.isLoading || model.isActionLoading) ? null : () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      settings: item['id'] == myuid
                                          ? const RouteSettings(name: '/MyHomePage')
                                          : const RouteSettings(name: '/PlayerHomePage'),
                                      builder: (context) => item['id'] == myuid
                                          ? MyHomePage(pushId: widget.pushId)
                                          : PlayerHomePage(
                                        pushId: widget.pushId,
                                        id: item['id'],
                                        idList: const [],
                                      ),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  elevation: 9,
                                  foregroundColor: Colors.black,
                                  backgroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    // アイコン表示（非正規化データを使用）
                                    CircleAvatar(
                                      backgroundImage: item['icon'] != '' ? NetworkImage(item['icon']) : null,
                                      child: item['icon'] == '' ? const Icon(Icons.person) : null,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Murecho(item['name'], 14),
                                          Murecho(item['username'], 12),
                                        ],
                                      ),
                                    ),
                                    // B & Cの対策：アクションボタン
                                    if (item['bool'] == false)
                                      ElevatedButton(
                                        onPressed: model.isActionLoading ? null : () async {
                                          try {
                                            await model.deleteUser(index);
                                          } catch (e) {
                                            if (mounted) _showRetryDialog(context, '処理がタイムアウトしました。', () => model.deleteUser(index));
                                          }
                                        },
                                        style: BlackButtonStyle(_width * 0.18, _height * 0.035),
                                        child: Murecho('削除', 13),
                                      ),
                                    const SizedBox(width: 8),
                                    ElevatedButton(
                                      onPressed: model.isActionLoading ? null : () async {
                                        try {
                                          await model.handleApproval(index, !item['bool']);
                                        } catch (e) {
                                          if (mounted) _showRetryDialog(context, '処理がタイムアウトしました。', () => model.handleApproval(index, !item['bool']));
                                        }
                                      },
                                      style: item['bool']
                                          ? MainColorReverseButtonStyle(_width * 0.18, _height * 0.035)
                                          : MainColorButtonStyle(_width * 0.18, _height * 0.035),
                                      child: Murecho(item['bool'] ? '解除' : '許可', 13),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                      // Cの対策：追加読み込み時のインジケーター表示
                      if (model.dataCount != model.list.length && model.list.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: model.isMoreLoading
                              ? const CircularProgressIndicator()
                              : TextButton(
                            onPressed: () => model.fetchReDataList(),
                            child: Murecho('さらに読み込む', 18),
                          ),
                        ),
                    ],
                  ),
                ),
                // 初回読み込み時のみ全画面表示
                if (model.isLoading)
                  Container(
                    color: Colors.white,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                // ボタン操作中の透過ガード（連打防止を視覚化したい場合）
                if (model.isActionLoading)
                  const ModalBarrier(dismissible: false, color: Colors.transparent),
              ],
            );
          })),
    );
  }
}
