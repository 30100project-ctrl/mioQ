import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/my/my_check_model.dart';
import 'package:qganizer/my/player_home_page.dart';
import 'package:qganizer/search/search_home_page.dart';
import 'my_home_page.dart';

class MyCheckPage extends StatefulWidget {
  MyCheckPage({
    super.key,
    required this.pushId,
    required this.myuid,
  });

  final int pushId;
  final String? myuid;

  @override
  State<MyCheckPage> createState() => _MyCheckPageState();
}

class _MyCheckPageState extends State<MyCheckPage> {
  late MyCheckModel _model;

  @override
  void initState() {
    super.initState();
    _model = MyCheckModel(id: widget.myuid);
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
        content: const Text('データの取得に失敗しました。電波の良い場所で再度お試しください。',
            style: TextStyle(fontFamily: 'Murecho')),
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
    double _height = MediaQuery.of(context).size.height;

    return ChangeNotifierProvider<MyCheckModel>.value(
      value: _model,
      child: Scaffold(
        appBar: AppBar(
          leading: Consumer<MyCheckModel>(
            builder: (context, model, child) => IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
              onPressed: model.isLoading ? null : () => Navigator.pop(context),
            ),
          ),
          backgroundColor: const Color.fromRGBO(190, 2, 255, 1),
          title: const Text('チェック一覧',
              style: TextStyle(color: Colors.white, fontFamily: 'Murecho')),
          centerTitle: true,
        ),
        body: Consumer<MyCheckModel>(builder: (context, model, child) {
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
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          child: ElevatedButton(
                            onPressed: model.isLoading
                                ? null
                                : () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  settings: item['id'] == myAuthUid
                                      ? const RouteSettings(name: '/MyHomePage')
                                      : const RouteSettings(name: '/PlayerHomePage'),
                                  builder: (context) => item['id'] == myAuthUid
                                      ? MyHomePage(pushId: widget.pushId)
                                      : PlayerHomePage(
                                      pushId: widget.pushId,
                                      id: item['id'],
                                      idList: []),
                                ),
                              );
                              model.deleteList();
                              _initialFetch();
                            },
                            style: ElevatedButton.styleFrom(
                              elevation: 9,
                              foregroundColor: Colors.black,
                              backgroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15)),
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  height: 60, width: 60,
                                  child: item['icon'] != '' && item['icon'] != null
                                      ? CircleAvatar(
                                      radius: 30,
                                      backgroundImage: NetworkImage('${item['icon']}'))
                                      : const Icon(Icons.account_circle,
                                      color: Colors.grey, size: 60),
                                ),
                                const SizedBox(width: 12),
                                // ★UIデザインを維持しつつはみ出しを防ぐFlexible
                                Flexible(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${item['name']}',
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                        style: const TextStyle(
                                            fontFamily: 'Murecho',
                                            fontWeight: FontWeight.w400,
                                            fontSize: 15),
                                      ),
                                      Text(
                                        '${item['username']}',
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                        style: const TextStyle(
                                            fontFamily: 'Murecho',
                                            fontWeight: FontWeight.w400,
                                            fontSize: 15,
                                            color: Colors.black54),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    if (model.dataCount != model.list.length && model.list.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: TextButton(
                          onPressed: model.isLoading ? null : () => model.fetchReUSerList(),
                          child: const Text('さらに読み込む',
                              style: TextStyle(
                                  fontFamily: 'Murecho',
                                  fontSize: 20,
                                  color: Color.fromRGBO(190, 2, 255, 1))),
                        ),
                      ),
                  ],
                ),
              ),
              if (model.checkListNullCheck == true)
                Center(
                  child: widget.myuid == myAuthUid
                      ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('お友達をチェックしましょう',
                          style: TextStyle(fontFamily: 'Murecho', fontSize: 15)),
                      const SizedBox(height: 10),
                      IconButton(
                        icon: const Icon(Icons.search,
                            color: Colors.black38, size: 80),
                        onPressed: model.isLoading
                            ? null
                            : () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SearchHomePage(
                                  pushId: widget.pushId),
                            ),
                          );
                          model.deleteList();
                          _initialFetch();
                        },
                      ),
                      const Text('アイコンをタップして検索',
                          style: TextStyle(fontFamily: 'Murecho', fontSize: 15)),
                      SizedBox(height: _height * 0.1)
                    ],
                  )
                      : const Center(
                      child: Text('チェックしているユーザーはいません',
                          style: TextStyle(fontFamily: 'Murecho', fontSize: 15))),
                ),
              if (model.isLoading)
                Container(
                  color: Colors.white.withOpacity(0.8),
                  child: const Center(
                      child: CircularProgressIndicator(
                          color: Color.fromRGBO(190, 2, 255, 1))),
                ),
            ],
          );
        }),
      ),
    );
  }
}