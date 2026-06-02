import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/answer/edit/answer_recheck_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'answer_recheck_model.dart';
import '../../stock/stock_event_page.dart'; // DeleteDialog, TimeOverDialog 等のインポート

class AnswerRecheckPage extends StatefulWidget {
  AnswerRecheckPage({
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
  final List list;

  @override
  State<AnswerRecheckPage> createState() => _AnswerRecheckPageState();
}

class _AnswerRecheckPageState extends State<AnswerRecheckPage> {
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    return ChangeNotifierProvider<AnswerRecheckModel>(
      create: (_) => AnswerRecheckModel(),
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
        body: Consumer<AnswerRecheckModel>(
          builder: (context, model, child) {
            return Stack(
              children: [
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      SizedBox(height: _height * 0.02),
                      // イベントタイトルセクション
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
                                softWrap: true,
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
                                          softWrap: true,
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
                                              : "${item['guess']}",
                                          textAlign: TextAlign.left,
                                          softWrap: true,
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

                                await model.gudgefinhand(widget.myid, widget.roomid, widget.queid);
                                if (!mounted) return;

                                if (model.delete == true) {
                                  showDialog<void>(context: context, builder: (_) => DeleteDialog());
                                  return;
                                }

                                try {
                                  await model.makeanswer(context, widget.timeLimit!);
                                  if (mounted && model.finalGudgeBool == true) {
                                    Navigator.of(context).popUntil(ModalRoute.withName('/RoomPlayersPage'));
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
            );
          },
        ),
      ),
    );
  }
}