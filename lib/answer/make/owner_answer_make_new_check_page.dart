import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/answer/make/answer_make_new_check_model.dart';
import 'package:qganizer/answer/make/owner_answer_make_new_check_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';

class OwnerAnswerMakeNewCheckPage extends StatefulWidget {
  OwnerAnswerMakeNewCheckPage({
    required this.title,
    required this.peopleLimit,
    required this.startTime,
    required this.timeLimit,
    required this.list,
    required this.myid,
    required this.roomid,
    required this.queid,
  });

  String? title;
  Timestamp? startTime;
  int? peopleLimit;
  Timestamp? timeLimit;
  String? myid;
  String? roomid;
  String? queid;
  var list;

  @override
  State<OwnerAnswerMakeNewCheckPage> createState() => _OwnerAnswerMakeNewCheckPageState(
    title: title,
    peopleLimit: peopleLimit, startTime: startTime,timeLimit: timeLimit,
    list: list, myid:myid, roomid: roomid, queid: queid,
  );
}

class _OwnerAnswerMakeNewCheckPageState extends State<OwnerAnswerMakeNewCheckPage> {

  _OwnerAnswerMakeNewCheckPageState({
    required this.title,
    required this.peopleLimit,
    required this.startTime,
    required this.timeLimit,
    required this.list,
    required this.myid,
    required this.roomid,
    required this.queid,
  });

  String? title;
  int? peopleLimit;
  Timestamp? startTime;
  Timestamp? timeLimit;
  String? myid;
  String? roomid;
  String? queid;
  var list;

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<OwnerAnswerMakeNewCheckModel>(
      create: (_) => OwnerAnswerMakeNewCheckModel(),
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Color.fromRGBO(36, 7, 255, 1),
          title: Text(
            textAlign: TextAlign.center,
            '回答の確認',
            style: TextStyle(
              fontFamily: 'Murecho',//カスタムフォント
              fontWeight: FontWeight.w400,
              fontSize: 20,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
        ),
        body: Consumer<OwnerAnswerMakeNewCheckModel>(
            builder: (context, model, child) {
              return Stack(
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      SizedBox(
                        height: _height * 0.01,
                      ),
                      Row(
                        children: [
                          SizedBox(
                            width: _width * 0.05,
                          ),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'キュータイトル:',
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          SizedBox(
                            width: _width * 0.095,
                          ),
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '$title',
                                style: TextStyle(
                                  fontFamily: 'Murecho',//カスタムフォント
                                  fontWeight: FontWeight.w400,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: _width * 0.095,
                          ),
                        ],
                      ),
                      Divider(
                        color:  Color.fromRGBO(36, 7, 255, 1),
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
                                  physics: NeverScrollableScrollPhysics(),
                                  itemCount: list.length,
                                  itemBuilder: (BuildContext context, int index) {
                                    var item = list[index];
                                    return ListTile(
                                      title:Column(
                                        children: [
                                          SizedBox(
                                            height: _height * 0.01,
                                          ),
                                          //　テキスト　タイトル
                                          Align(
                                            alignment: Alignment.centerLeft,
                                            child: Text(
                                              'キュー:',
                                              style: TextStyle(
                                                fontFamily: 'Murecho',//カスタムフォント
                                                fontWeight: FontWeight.w400,
                                                fontSize: 20,
                                              ),
                                            ),
                                          ),
                                          Align(
                                            alignment: Alignment.centerLeft,
                                            child: Text(
                                              '${item['title']}',
                                              style: TextStyle(
                                                fontFamily: 'Murecho',//カスタムフォント
                                                fontWeight: FontWeight.w400,
                                                fontSize: 20,
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            height: _height * 0.02,
                                          ),
                                          //　テキスト　あなたの答え
                                          Align(
                                            alignment: Alignment.centerLeft,
                                            child: Text(
                                              'あなたの回答',
                                              style: TextStyle(
                                                fontFamily: 'Murecho',//カスタムフォント
                                                fontWeight: FontWeight.w400,
                                                fontSize: 20,
                                              ),
                                            ),
                                          ),
                                          Align(
                                            alignment: Alignment.centerLeft,
                                            child: Text(
                                              textAlign: TextAlign.left,
                                              item['type'] == '選択問題' ?
                                              "${item['vote']}" + " : " + "${item['guess']}" :
                                              "${item['guess']}",
                                              style: TextStyle(
                                                fontFamily: 'Murecho',//カスタムフォント
                                                fontWeight: FontWeight.w400,
                                                fontSize: 20,
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            height: _height * 0.02,
                                          ),
                                          //線
                                          Divider(
                                            color:  Color.fromRGBO(36, 7, 255, 1),
                                            thickness: 2,
                                            height: _height * 0.02,
                                            indent: 20,
                                            endIndent: 20,
                                          ),
                                          SizedBox(
                                            height: _height * 0.02,
                                          ),
                                        ],
                                      ),
                                    );
                                  }
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        height: _height * 0.17,
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      Expanded(child: SizedBox()),
                      //ボタン　戻る　編集する
                      Align(
                        alignment: Alignment.bottomCenter,
                        child:
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton(
                                child:Align(
                                    alignment: Alignment(0, -0.2),
                                    child: Murecho('戻る', 20)
                                ),
                                onPressed: () {
                                  Navigator.of(context).pop();

                                },
                                style: BlackButtonStyle(_width * 0.45 , _height * 0.07)
                            ),
                            SizedBox(
                              width: _width * 0.02,
                            ),
                            ElevatedButton(
                                child:Align(
                                    alignment: Alignment(0, -0.2),
                                    child: Murecho('回答する', 20)
                                ),
                                onPressed: (){
                                  showDialog<void>(
                                      context: context,
                                      barrierDismissible: false,
                                      builder: (_) {
                                        return
                                          OwnerQueAnswerDialog(
                                            title: title!,
                                            peopleLimit: peopleLimit,
                                            startTime: startTime,
                                            timeLimit: timeLimit,
                                            list: list,
                                            myid: myid,
                                            roomid: roomid,
                                            queid: queid,
                                          );
                                      });
                                },
                                style: BlueButtonStyle(_width * 0.45, _height * 0.07)
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: _height * 0.05,
                      ),
                    ],
                  )
                ],
              );
            }
        ),
      ),
    );
  }
}