import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/answer/edit/answer_check_model.dart';
import 'package:qganizer/answer/edit/answer_edit_page.dart';
import 'package:qganizer/domain/quecontentinfo.dart';
import 'package:qganizer/stock/stock_button_page.dart';

import '../../stock/stock_event_page.dart';

class AnswerCheckPage extends StatefulWidget {
  AnswerCheckPage({
    required this.queCount,
    required this.title,
    required this.sub,
    required this.startTime,
    required this.timeLimit,
    required this.peopleCount,
    required this.peopleLimit,
    required this.myid,
    required this.roomid,
    required this.queid,
    required this.finhand,
    required this.quepassword,
  });
  final int? queCount;
  final String? title;
  final String? sub;
  final Timestamp? startTime;
  final Timestamp? timeLimit;
  final int? peopleCount;
  final int? peopleLimit;
  final String myid;
  final String queid;
  final String roomid;
  final bool? finhand;
  final String? quepassword;
  @override
  State<AnswerCheckPage> createState() => _AnswerCheckPageState();
}

class _AnswerCheckPageState extends State<AnswerCheckPage> {
  // 二重遷移防止フラグ
  bool _isNavigating = false;

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    final e = widget.timeLimit?.toDate();

    return ChangeNotifierProvider<AnswerOwnerCheckModel>(
      // .value ではなく create を使うのが Provider の標準（二重発火防止）
      create: (_) => AnswerOwnerCheckModel(
          myid: widget.myid,
          roomid: widget.roomid,
          queid: widget.queid)..fetchUser(),
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: const Color.fromRGBO(36, 7, 255, 1),
          title: Text(
            'あなたの回答の詳細',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Murecho',
              fontWeight: FontWeight.w400, // 太さは元のまま
              fontSize: 20,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
        ),
        body: Consumer<AnswerOwnerCheckModel>(
            builder: (context, model, child) {

              // --- 追加：通信エラー・読み込み中のリスクヘッジ ---
              if (model.status == FetchStatus.loading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (model.status == FetchStatus.error) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Murecho('データの取得に失敗しました', 16),
                      ElevatedButton(
                        onPressed: () => model.fetchUser(),
                        child: const Text('再試行'),
                      )
                    ],
                  ),
                );
              }
              // ------------------------------------------

              return SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Colors.black26,
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            children: [
                              Align(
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
                                  softWrap: true, // 文字化け・溢れ対策
                                  style: TextStyle(
                                    fontFamily: 'Murecho',
                                    fontWeight: FontWeight.w400,
                                    fontSize: 20,
                                  ),
                                ),
                              ),
                              SizedBox(height: _height * 0.02),
                              Visibility(
                                visible: widget.sub != null && widget.sub != '' && widget.sub!.isNotEmpty,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    '説明:',
                                    style: TextStyle(
                                      fontFamily: 'Murecho',
                                      fontWeight: FontWeight.w400,
                                      fontSize: 20,
                                    ),
                                  ),
                                ),
                              ),
                              Visibility(
                                visible: widget.sub != null && widget.sub != '' && widget.sub!.isNotEmpty,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    '${widget.sub}',
                                    softWrap: true, // 文字溢れ対策
                                    style: TextStyle(
                                      fontFamily: 'Murecho',
                                      fontWeight: FontWeight.w400,
                                      fontSize: 20,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: _height * 0.02),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(width: _width * 0.04),
                                  Column(
                                    children: [
                                      Text(
                                        '回答期限:',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontFamily: 'Murecho',
                                          fontWeight: FontWeight.w400,
                                          fontSize: 20,
                                        ),
                                      ),
                                      Text(
                                        widget.startTime == widget.timeLimit  ? '指定なし' : '${e?.year}/${e?.month}/${e?.day} ${e?.hour}:${e?.minute}',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontFamily: 'Murecho',
                                          fontWeight: FontWeight.w400,
                                          fontSize: 20,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Expanded(child: SizedBox()),
                                  Column(
                                    children: [
                                      Text(
                                        '回答人数:',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontFamily: 'Murecho',
                                          fontWeight: FontWeight.w400,
                                          fontSize: 20,
                                        ),
                                      ),
                                      SizedBox(
                                        width: _width * 0.2,
                                        child: Text(
                                          widget.peopleLimit == 0 ? '${widget.peopleCount}人' : '${widget.peopleCount}/${widget.peopleLimit}人',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontFamily: 'Murecho',
                                            fontWeight: FontWeight.w400,
                                            fontSize: 20,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(width: _width * 0.04),
                                ],
                              ),
                              SizedBox(height: _height * 0.02),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // リスト部分は ListView.builder にしてメモリ効率を最適化
                    if (model.quecontentinfo != null)
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: model.quecontentinfo!.length,
                        itemBuilder: (context, index) {
                          final myref = model.quecontentinfo![index];
                          return Container(
                            child: myref.type == '選択問題'
                                ? QAnswerSelectEvent(
                                myid: widget.myid,
                                roomid: widget.roomid,
                                queid: widget.queid,
                                contentid: '${myref.id}',
                                title: '${myref.title}',
                                truePoint: myref.truePoint,
                                falsePoint: myref.falsePoint,
                                contentList: myref.contentList,
                                answer: '${myref.answer}')
                                : QAnswerWordEvent(
                                myid: widget.myid,
                                roomid: widget.roomid,
                                queid: widget.queid,
                                contentid: '${myref.id}',
                                title: '${myref.title}',
                                truePoint: myref.truePoint,
                                falsePoint: myref.falsePoint,
                                carful: '${myref.carful}',
                                answer: '${myref.answer}'),
                          );
                        },
                      ),

                    SizedBox(height: _height * 0.05),

                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton(
                              style: BlackButtonStyle(_width * 0.45, _height * 0.07),
                              onPressed: _isNavigating ? null : () {
                                Navigator.of(context).pop(true);
                              },
                              child: Align(
                                  alignment: const Alignment(0, -0.2),
                                  child: Murecho('戻る', 20)
                              )
                          ),
                          SizedBox(width: _width * 0.02),
                          ElevatedButton(
                              style: BlueButtonStyle(_width * 0.45, _height * 0.07),
                              // 連打ガード追加
                              onPressed: _isNavigating ? null : () async {
                                setState(() => _isNavigating = true); // ガード開始
                                await Navigator.of(context).push(MaterialPageRoute(
                                  settings: const RouteSettings(name: '/AnswerEditPage'),
                                  builder: (context) => AnswerEditPage(
                                    title: widget.title,
                                    queCount: widget.queCount,
                                    startTime: widget.startTime,
                                    timeLimit: widget.timeLimit,
                                    list: model.list,
                                    myid: widget.myid,
                                    roomid: widget.roomid,
                                    queid: widget.queid,
                                    finhand: widget.finhand,
                                  ),
                                ));
                                if (mounted) setState(() => _isNavigating = false); // ガード解除
                              },
                              child: Align(
                                  alignment: const Alignment(0, -0.2),
                                  child: Murecho('編集する', 20)
                              )
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: _height * 0.02),
                  ],
                ),
              );
            }
        ),
      ),
    );
  }
}