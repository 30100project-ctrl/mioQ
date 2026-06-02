import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/answer/make/answer_make_new_check_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/answer/make/answer_make_new_check_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';

class AnswerMakeNewCheckPage extends StatefulWidget {
  const AnswerMakeNewCheckPage({
    super.key,
    required this.title,
    required this.peopleLimit,
    required this.startTime,
    required this.timeLimit,
    required this.list,
    required this.myid,
    required this.roomid,
    required this.queid,
  });

  final String? title;
  final Timestamp? startTime;
  final int? peopleLimit;
  final Timestamp? timeLimit;
  final String? myid;
  final String? roomid;
  final String? queid;
  final List<dynamic> list;

  @override
  State<AnswerMakeNewCheckPage> createState() => _AnswerMakeNewCheckPageState();
}

class _AnswerMakeNewCheckPageState extends State<AnswerMakeNewCheckPage> {
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    return ChangeNotifierProvider<AnswerMakeNewCheckModel>(
      create: (_) => AnswerMakeNewCheckModel(),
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
        body: Consumer<AnswerMakeNewCheckModel>(
          builder: (context, model, child) {
            return Stack(
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    SizedBox(height: _height * 0.01),
                    Row(
                      children: [
                        SizedBox(width: _width * 0.05),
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
                      ],
                    ),
                    Row(
                      children: [
                        SizedBox(width: _width * 0.095),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '${widget.title}',
                              softWrap: true,
                              overflow: TextOverflow.visible,
                              style: TextStyle(
                                fontFamily: 'Murecho',
                                fontWeight: FontWeight.w400,
                                fontSize: 20,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: _width * 0.095),
                      ],
                    ),
                    Divider(
                      color: const Color.fromRGBO(36, 7, 255, 1),
                      thickness: 2,
                      height: _height * 0.02,
                      indent: 20,
                      endIndent: 20,
                    ),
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
                                    children: [
                                      SizedBox(height: _height * 0.01),
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          'クイズ:',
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
                                          '${item['title']}',
                                          softWrap: true,
                                          style: TextStyle(
                                            fontFamily: 'Murecho',
                                            fontWeight: FontWeight.w400,
                                            fontSize: 20,
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: _height * 0.02),
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          'あなたの回答',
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
                                          item['type'] == '選択問題'
                                              ? "${item['vote']} : ${item['guess']}"
                                              : "${item['guess']}",
                                          textAlign: TextAlign.left,
                                          softWrap: true,
                                          style: TextStyle(
                                            fontFamily: 'Murecho',
                                            fontWeight: FontWeight.w400,
                                            fontSize: 20,
                                          ),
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
                                      SizedBox(height: _height * 0.02),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: _height * 0.17),
                  ],
                ),
                Column(
                  children: [
                    Expanded(child: SizedBox()),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton(
                            style: BlackButtonStyle(_width * 0.45, _height * 0.07),
                            onPressed: model.isLoading ? null : () => Navigator.of(context).pop(),
                            child: Align(
                                alignment: Alignment(0, -0.2),
                                child: Murecho('戻る', 20)),
                          ),
                          SizedBox(width: _width * 0.02),
                          ElevatedButton(
                            style: BlueButtonStyle(_width * 0.45, _height * 0.07),
                            onPressed: model.isLoading
                                ? null
                                : () {
                              showDialog<void>(
                                context: context,
                                barrierDismissible: false,
                                builder: (_) {
                                  return QueAnswerDialog(
                                    title: widget.title!,
                                    peopleLimit: widget.peopleLimit,
                                    startTime: widget.startTime,
                                    timeLimit: widget.timeLimit,
                                    list: widget.list,
                                    myid: widget.myid,
                                    roomid: widget.roomid,
                                    queid: widget.queid,
                                  );
                                },
                              );
                            },
                            child: Align(
                                alignment: Alignment(0, -0.2),
                                child: Murecho('回答する', 20)),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: _height * 0.05),
                  ],
                ),
                if (model.isLoading)
                  Container(
                    color: Colors.black26,
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: Color.fromRGBO(36, 7, 255, 1),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}