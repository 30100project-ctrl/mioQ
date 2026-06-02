import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/answer/edit/answer_owner_edit_page.dart';
import 'package:qganizer/answer/edit/answer_owner_check_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';

class AnswerOwnerCheckPage extends StatefulWidget {
  AnswerOwnerCheckPage({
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
  State<AnswerOwnerCheckPage> createState() => _AnswerOwnerCheckPageState();
}

class _AnswerOwnerCheckPageState extends State<AnswerOwnerCheckPage> {
  // 二重遷移防止フラグ
  bool _isNavigating = false;

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    final e = widget.timeLimit?.toDate();

    return ChangeNotifierProvider<AnswerOwnerCheckModel>(
      create: (_) => AnswerOwnerCheckModel(
        myid: widget.myid,
        roomid: widget.roomid,
        queid: widget.queid,
      )..fetchUser(),
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: const Color.fromRGBO(36, 7, 255, 1),
          title: const Text(
            'あなたの回答の詳細',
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
        body: Consumer<AnswerOwnerCheckModel>(
          builder: (context, model, child) {
            // --- 通信状態に応じた表示の切り替え ---
            if (model.status == FetchStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (model.status == FetchStatus.error) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Murecho('データの取得に失敗しました', 16),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => model.retry(),
                      child: const Text('再試行する'),
                    ),
                  ],
                ),
              );
            }
            // ------------------------------------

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
                            SizedBox(height: _height * 0.02),
                            Visibility(
                              visible: widget.sub != null && widget.sub != '' && widget.sub!.isNotEmpty,
                              child: const Align(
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
                                  softWrap: true, // はみ出し対策
                                  style: const TextStyle(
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
                                    const Text(
                                      '回答期限:',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontFamily: 'Murecho',
                                        fontWeight: FontWeight.w400,
                                        fontSize: 20,
                                      ),
                                    ),
                                    Text(
                                      widget.startTime == widget.timeLimit
                                          ? '指定なし'
                                          : '${e?.year}/${e?.month}/${e?.day} ${e?.hour}:${e?.minute}',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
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
                                    const Text(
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
                                        widget.peopleLimit == 0
                                            ? '${widget.peopleCount}人'
                                            : '${widget.peopleCount}/${widget.peopleLimit}人',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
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
                            child: Murecho('戻る', 20),
                          ),
                        ),
                        SizedBox(width: _width * 0.02),
                        ElevatedButton(
                          style: BlueButtonStyle(_width * 0.45, _height * 0.07),
                          onPressed: _isNavigating ? null : () async {
                            setState(() => _isNavigating = true);
                            await Navigator.of(context).push(MaterialPageRoute(
                              settings: const RouteSettings(name: '/AnswerOwnerEditPage'),
                              builder: (context) => AnswerOwnerEditPage(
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
                            if (mounted) setState(() => _isNavigating = false);
                          },
                          child: Align(
                            alignment: const Alignment(0, -0.2),
                            child: Murecho('編集する', 20),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: _height * 0.02),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
