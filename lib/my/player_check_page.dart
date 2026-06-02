import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/my/player_check_model.dart';
import 'package:qganizer/my/player_home_page.dart';
import 'package:qganizer/search/search_home_page.dart';
import 'my_home_page.dart';

class PlayerCheckPage extends StatefulWidget {
  PlayerCheckPage({required this.pushId, required this.myuid});
  final int pushId;
  final String? myuid;

  @override
  State<PlayerCheckPage> createState() => _PlayerCheckPageState();
}

class _PlayerCheckPageState extends State<PlayerCheckPage> {
  late PlayerCheckModel _model;

  @override
  void initState() {
    super.initState();
    _model = PlayerCheckModel(id: widget.myuid);
    _initialFetch();
  }

  Future<void> _initialFetch() async {
    try {
      await _model.fetchUser();
    } catch (e) {
      if (mounted) _showRetryDialog();
    }
  }

  void _showRetryDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('通信エラー', style: TextStyle(fontFamily: 'Murecho')),
        content: const Text('データの取得に失敗しました。再試行してください。', style: TextStyle(fontFamily: 'Murecho')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('閉じる')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _initialFetch();
            },
            child: const Text('再読み込み'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final myAuthUid = FirebaseAuth.instance.currentUser!.uid;
    double _width = MediaQuery.of(context).size.width;

    return ChangeNotifierProvider<PlayerCheckModel>.value(
      value: _model,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color.fromRGBO(190, 2, 255, 1),
          leading: Consumer<PlayerCheckModel>(
            builder: (context, model, child) => IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
              onPressed: model.isLoading ? null : () => Navigator.pop(context),
            ),
          ),
          title: const Text('チェック一覧', style: TextStyle(color: Colors.white, fontFamily: 'Murecho')),
          centerTitle: true,
        ),
        body: Consumer<PlayerCheckModel>(builder: (context, model, child) {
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
                          padding: const EdgeInsets.all(8.0),
                          child: ElevatedButton(
                            // ★遷移ガード：ロード中は無効化
                            onPressed: model.isLoading ? null : () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  settings: item['id'] == myAuthUid ? const RouteSettings(name: '/MyHomePage') : const RouteSettings(name: '/PlayerHomePage'),
                                  builder: (context) => item['id'] == myAuthUid
                                      ? MyHomePage(pushId: widget.pushId)
                                      : PlayerHomePage(pushId: widget.pushId, id: item['id'], idList: []),
                                ),
                              );
                              model.deleteList();
                              _initialFetch();
                            },
                            style: ElevatedButton.styleFrom(
                              elevation: 9,
                              foregroundColor: Colors.black,
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Row(
                                children: [
                                  SizedBox(
                                    height: 60, width: 60,
                                    child: item['icon'] != '' && item['icon'] != null
                                        ? CircleAvatar(backgroundImage: NetworkImage('${item['icon']}'))
                                        : const Icon(Icons.account_circle, color: Colors.grey, size: 60),
                                  ),
                                  const SizedBox(width: 12),
                                  // ★デザインを維持しつつ、文字溢れを完全に防ぐ
                                  Flexible(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${item['name']}',
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,
                                          style: const TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 15),
                                        ),
                                        Text(
                                          '${item['username']}',
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,
                                          style: const TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 15, color: Colors.black54),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    if (model.dataCount != model.list.length && model.list.isNotEmpty)
                      TextButton(
                        onPressed: model.isLoading ? null : () => model.fetchReUSerList(),
                        child: const Text('さらに読み込む', style: TextStyle(fontFamily: 'Murecho', fontSize: 20)),
                      ),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
              // 空状態の表示
              if (model.checkListNullCheck == true)
                Center(
                  child: widget.myuid == myAuthUid
                      ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('お友達をチェックしましょう', style: TextStyle(fontFamily: 'Murecho', fontSize: 15, color: Colors.black38)),
                      IconButton(
                        icon: const Icon(Icons.search, color: Colors.black38, size: 100),
                        onPressed: () async {
                          await Navigator.push(context, MaterialPageRoute(builder: (context) => SearchHomePage(pushId: widget.pushId)));
                          model.deleteList();
                          _initialFetch();
                        },
                      ),
                      const Text('アイコンをタップして検索', style: TextStyle(fontFamily: 'Murecho', fontSize: 15, color: Colors.black38)),
                    ],
                  )
                      : const Text('チェックしているユーザーはいません', style: TextStyle(fontFamily: 'Murecho', fontSize: 15, color: Colors.black38)),
                ),
              // 全面ローディング
              if (model.isLoading)
                Container(
                  color: Colors.white.withOpacity(0.7),
                  child: const Center(child: CircularProgressIndicator(color: Color.fromRGBO(190, 2, 255, 1))),
                ),
            ],
          );
        }),
      ),
    );
  }
}