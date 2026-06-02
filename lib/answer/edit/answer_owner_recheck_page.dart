
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/answer/edit/answer_owner_recheck_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';

class AnswerOwnerRecheckPage extends StatefulWidget {
  const AnswerOwnerRecheckPage({
    super.key,
    required this.title,
    required this.startTime,
    required this.timeLimit,
    required this.list,
    required this.myid,
    required this.roomid,
    required this.queid,
  });

  final String? title;
  final Timestamp? startTime;
  final Timestamp? timeLimit;
  final String? myid;
  final String? roomid;
  final String? queid;
  final dynamic list;

  @override
  State<AnswerOwnerRecheckPage> createState() => _AnswerOwnerRecheckPageState();
}

class _AnswerOwnerRecheckPageState extends State<AnswerOwnerRecheckPage> {
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    return ChangeNotifierProvider<AnswerOwnerRecheckModel>(
      create: (_) => AnswerOwnerRecheckModel(),
      child: Consumer<AnswerOwnerRecheckModel>(
        builder: (context, model, child) {
          return PopScope(
            // 送信処理中(isLoading)は戻る操作を無効化して不整合を防ぐ
            canPop: !model.isLoading,
            child: Scaffold(
              appBar: AppBar(
                automaticallyImplyLeading: false,
                backgroundColor: const Color.fromRGBO(36, 7, 255, 1),
                title: const Text(
                  '回答の確認',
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
              body: Stack(
                children: [
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        SizedBox(height: _height * 0.02),
                        // イベントタイトルセクション（ゆとりのあるPadding）
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: _width * 0.05),
                          child: Column(
                            children: [
                              const Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'イベント:',
                                  style: TextStyle(
                                    fontFamily: 'Murecho',
                                    fontWeight: FontWeight.w400,
                                    fontSize: 20,
                                  ),
                                ),
                              ),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  '${widget.title}',
                                  softWrap: true, // はみ出し対策
                                  style: const TextStyle(
                                    fontFamily: 'Murecho',
                                    fontWeight: FontWeight.w400,
                                    fontSize: 20,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Divider(
                          color: const Color.fromRGBO(36, 7, 255, 1),
                          thickness: 2,
                          height: _height * 0.02,
                          indent: 20,
                          endIndent: 20,
                        ),
                        // 回答リストセクション
                        Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              children: [
                                ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: widget.list.length,
                                  itemBuilder: (BuildContext context, int index) {
                                    var item = widget.list[index];
                                    return ListTile(
                                      title: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(height: _height * 0.01),
                                          const Text(
                                            'クイズ:',
                                            style: TextStyle(
                                              fontFamily: 'Murecho',
                                              fontWeight: FontWeight.w400,
                                              fontSize: 20,
                                            ),
                                          ),
                                          Text(
                                            '${item['title']}',
                                            softWrap: true, // はみ出し対策
                                            style: const TextStyle(
                                              fontFamily: 'Murecho',
                                              fontWeight: FontWeight.w400,
                                              fontSize: 20,
                                            ),
                                          ),
                                          SizedBox(height: _height * 0.02),
                                          const Text(
                                            'あなたの回答',
                                            style: TextStyle(
                                              fontFamily: 'Murecho',
                                              fontWeight: FontWeight.w400,
                                              fontSize: 20,
                                            ),
                                          ),
                                          Text(
                                            item['type'] == '選択問題'
                                                ? "${item['vote']} : ${item['guess']}"
                                                : "${item['newGuess']}",
                                            textAlign: TextAlign.left,
                                            softWrap: true, // はみ出し対策
                                            style: const TextStyle(
                                              fontFamily: 'Murecho',
                                              fontWeight: FontWeight.w400,
                                              fontSize: 20,
                                            ),
                                          ),
                                          SizedBox(height: _height * 0.02),
                                          Divider(
                                            color: const Color.fromRGBO(36, 7, 255, 1),
                                            thickness: 2,
                                            height: _height * 0.02,
                                            indent: 20,
                                            endIndent: 20,
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                        // ボタンエリア
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ElevatedButton(
                                style: BlackButtonStyle(_width * 0.45, _height * 0.07),
                                onPressed: model.isLoading
                                    ? null
                                    : () {
                                  Navigator.of(context).pop();
                                },
                                child: Align(
                                  alignment: const Alignment(0, -0.2),
                                  child: Murecho('戻る', 20),
                                ),
                              ),
                              SizedBox(width: _width * 0.02),
                              ElevatedButton(
                                style: BlueButtonStyle(_width * 0.45, _height * 0.07),
                                onPressed: model.isLoading
                                    ? null
                                    : () async {
                                  model.myid = widget.myid;
                                  model.roomid = widget.roomid;
                                  model.queid = widget.queid;
                                  model.guessList = widget.list;

                                  // サーバー側の削除チェック
                                  await model.gudgefinhand(widget.myid, widget.roomid, widget.queid);
                                  if (!mounted) return;

                                  if (model.delete == true) {
                                    showDialog<void>(context: context, builder: (_) => DeleteOwnerDialog());
                                    return;
                                  }

                                  try {
                                    await model.makeanswer(context, widget.timeLimit!);
                                    if (mounted && model.finalGudgeBool == true) {
                                      // 主催者用のマイページへ戻る
                                      Navigator.of(context).popUntil(ModalRoute.withName('/RoomMyPage'));
                                    }
                                  } catch (e) {
                                    debugPrint("回答エラー: $e");
                                  }
                                },
                                child: Align(
                                  alignment: const Alignment(0, -0.2),
                                  child: Murecho('回答する', 20),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: MediaQuery.of(context).padding.bottom + 10),
                      ],
                    ),
                  ),
                  // ローディングインジケーター（二重送信防止の視覚フィードバック）
                  if (model.isLoading)
                    const Opacity(
                      opacity: 0.5,
                      child: ModalBarrier(dismissible: false, color: Colors.black),
                    ),
                  if (model.isLoading)
                    const Center(
                      child: CircularProgressIndicator(),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}