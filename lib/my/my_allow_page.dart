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
    required this.pushId,
  });
  final int pushId;

  @override
  State<MyAllowPage> createState() => _RoomOwnerAllowPageState();
}

class _RoomOwnerAllowPageState extends State<MyAllowPage> {
  final myuid = FirebaseAuth.instance.currentUser!.uid;

  // ★ インスタンスをStateで保持して再生成を防ぐ
  final MyAllowModel _model = MyAllowModel();

  @override
  void initState() {
    super.initState();
    // ★ ページ起動時にデータを取得
    _model.fetchUser();
  }

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    // ★ .value を使用してモデルを確実に同期させる
    return ChangeNotifierProvider<MyAllowModel>.value(
      value: _model,
      child: Scaffold(
          appBar: AppBar(
            leading: TextButton(
              child: const Icon(
                Icons.arrow_back_ios,
                color: Colors.white,
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            backgroundColor: const Color.fromRGBO(190, 2, 255, 1),
            title: const Text(
              textAlign: TextAlign.center,
              'チェック申請一覧',
              style: TextStyle(
                fontFamily: 'Murecho',
                fontWeight: FontWeight.w400,
                fontSize: 20,
                color: Colors.white,
              ),
            ),
            centerTitle: true,
          ),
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
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              child: ElevatedButton(
                                onPressed: () async {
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
                                      ));
                                },
                                style: ElevatedButton.styleFrom(
                                  elevation: 9,
                                  foregroundColor: Colors.black,
                                  backgroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 2.0),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Column(
                                        children: [
                                          SizedBox(
                                            height: 50,
                                            width: 50,
                                            child: '${item['icon']}' != '' && '${item['icon']}' != null
                                                ? CircleAvatar(
                                              radius: 40,
                                              backgroundColor: Colors.white,
                                              backgroundImage: NetworkImage('${item['icon']}'),
                                            )
                                                : const Icon(
                                              Icons.account_circle,
                                              color: Colors.grey,
                                              size: 55,
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(width: _width * 0.02),
                                      Container(
                                        width: _width * 0.3,
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              overflow: TextOverflow.ellipsis,
                                              textAlign: TextAlign.left,
                                              '${item['name']}',
                                              style: const TextStyle(
                                                fontFamily: 'Murecho',
                                                fontWeight: FontWeight.w400,
                                                fontSize: 15,
                                              ),
                                            ),
                                            Text(
                                              overflow: TextOverflow.ellipsis,
                                              textAlign: TextAlign.left,
                                              '${item['username']}',
                                              style: const TextStyle(
                                                fontFamily: 'Murecho',
                                                fontWeight: FontWeight.w400,
                                                fontSize: 15,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Expanded(child: SizedBox()),
                                      Row(
                                        children: [
                                          Visibility(
                                            visible: item['bool'] == false,
                                            child: ElevatedButton(
                                                child: Align(
                                                    alignment: const Alignment(0, -0.2),
                                                    child: Murecho('削除', 15)),
                                                onPressed: () async {
                                                  // 削除処理を待機して画面を更新
                                                    await model.checkUser(item['id']);

                                                  // ★ 2. 待機後の最新の結果で判定
                                                  if (model.checkUserBool == true) {
                                                      await model.deleteBool(item['id'], item['bool']);
                                                      model.list.removeAt(index);
                                                      model.dataCount = model.list.length;
                                                  } else {
                                                    await model.deleteBool(item['id'], item['bool']);
                                                    // 存在しない場合はリストから即削除
                                                    setState(() {

                                                      model.list.removeAt(index);
                                                      model.dataCount = model.list.length;
                                                    });
                                                  }
                                                },
                                                style: BlackButtonStyle(_width * 0.2, _height * 0.03)),
                                          ),
                                          SizedBox(width: _width * 0.02),
                                          item['bool'] == false
                                              ? ElevatedButton(
                                              onPressed: () async {
                                                // ★ 1. 存在確認が終わるまで待機
                                                await model.checkUser(item['id']);

                                                // ★ 2. 待機後の最新の結果で判定
                                                if (model.checkUserBool == true) {
                                                  await model.chengebool(true, item['id']);
                                                  setState(() {
                                                    item['bool'] = true;
                                                  });
                                                } else {
                                                  // 存在しない場合はリストから即削除
                                                  setState(() {
                                                    model.list.removeAt(index);
                                                    model.dataCount = model.list.length;
                                                  });
                                                }
                                              },
                                              child: Align(
                                                  alignment: const Alignment(0, -0.2),
                                                  child: Murecho('許可', 15)),
                                              style: MainColorButtonStyle(_width * 0.2, _height * 0.03))
                                              : ElevatedButton(
                                              onPressed: () async {
                                                // ★ 1. まず存在確認を行う
                                                await model.checkUser(item['id']);

                                                // ★ 2. 存在する場合のみ解除処理を実行
                                                if (model.checkUserBool == true) {
                                                  await model.chengebool(false, item['id']);
                                                  setState(() {
                                                    item['bool'] = false;
                                                  });
                                                } else {
                                                  // ★ 3. 存在しない場合はエラーにせずリストから即削除
                                                  setState(() {
                                                    model.list.removeAt(index);
                                                    model.dataCount = model.list.length;
                                                    // リストが空になったかチェック
                                                    if(model.list.isEmpty) model.allowListNullCheck = true;
                                                  });
                                                }
                                              },
                                              child: Align(
                                                  alignment: const Alignment(0, -0.2),
                                                  child: Murecho('解除', 15)),
                                              style: MainColorReverseButtonStyle(_width * 0.2, _height * 0.03))
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                      Visibility(
                        visible: model.dataCount != model.list.length && model.list.isNotEmpty,
                        child: Column(
                          children: [
                            TextButton(
                              onPressed: () async {
                                await model.fetchReDataList();
                              },
                              child: const Text(
                                textAlign: TextAlign.center,
                                'さらに読み込む',
                                style: TextStyle(
                                  fontFamily: 'Murecho',
                                  fontWeight: FontWeight.w400,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                            SizedBox(height: _height * 0.02)
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Visibility(
                  visible: model.allowListNullCheck == true,
                  child: Center(
                    child: Container(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            'チェック申請はありません',
                            style: TextStyle(
                              color: Colors.black38,
                              fontFamily: 'Murecho',
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                          SizedBox(height: _height * 0.1)
                        ],
                      ),
                    ),
                  ),
                ),
                if (model.isLoading)
                  Container(
                    color: Colors.white,
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
              ],
            );
          })),
    );
  }
}