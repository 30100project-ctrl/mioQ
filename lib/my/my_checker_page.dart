import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/my/my_checker_model.dart';
import 'package:qganizer/my/my_home_page.dart';
import 'player_home_page.dart';


class MyCheckerPage extends StatefulWidget {
  MyCheckerPage({super.key, required this.pushId, required this.myuid});

  final int pushId;
  final String? myuid;

  @override
  State<MyCheckerPage> createState() => _MyCheckerPageState();
}

class _MyCheckerPageState extends State<MyCheckerPage> {
  late MyCheckerModel _model;

  @override
  void initState() {
    super.initState();
    _model = MyCheckerModel(id: widget.myuid);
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
            child: const Text('再試行'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final myAuthUid = FirebaseAuth.instance.currentUser!.uid;

    return ChangeNotifierProvider<MyCheckerModel>.value(
      value: _model,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color.fromRGBO(190, 2, 255, 1),
          leading: Consumer<MyCheckerModel>(
            builder: (context, model, child) => IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
              onPressed: model.isLoading ? null : () => Navigator.pop(context),
            ),
          ),
          title: const Text('チェッカー一覧',
              style: TextStyle(color: Colors.white, fontFamily: 'Murecho')),
          centerTitle: true,
        ),
        body: Consumer<MyCheckerModel>(builder: (context, model, child) {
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
                            // ★ボタン連打を物理的にガード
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
                              padding: const EdgeInsets.all(8),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15)),
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  height: 60,
                                  width: 60,
                                  child: item['icon'] != ''
                                      ? CircleAvatar(
                                      backgroundImage: NetworkImage(item['icon']))
                                      : const Icon(Icons.account_circle,
                                      color: Colors.grey, size: 60),
                                ),
                                const SizedBox(width: 12),
                                // ★UIデザインを維持しつつレスポンシブ崩れを防ぐFlexible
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
                                            fontSize: 13,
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
                          onPressed: model.isLoading
                              ? null
                              : () async {
                            try {
                              await model.fetchReUSerList();
                            } catch (e) {
                              _showRetryDialog();
                            }
                          },
                          child: const Text('さらに読み込む',
                              style: TextStyle(
                                  fontFamily: 'Murecho',
                                  fontSize: 20,
                                  color: Color.fromRGBO(190, 2, 255, 1))),
                        ),
                      ),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
              if (model.checkerListNullCheck == true)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      widget.myuid == myAuthUid
                          ? 'まだあなたをチェックしている人はいません'
                          : 'まだ誰にもチェックされていません',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: Colors.black38,
                          fontFamily: 'Murecho',
                          fontWeight: FontWeight.w600,
                          fontSize: 15),
                    ),
                  ),
                ),
              if (model.isLoading)
                Container(
                  color: Colors.white.withOpacity(0.7),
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