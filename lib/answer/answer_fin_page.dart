import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/answer/answer_fin_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';

import '../domain/quecontentinfo.dart';

class AnswerFinPage extends StatefulWidget {
  AnswerFinPage({super.key,
    required this.myid,
    required this.roomid,
    required this.queid,

    required this.title,
    required this.sub,
    required this.timeLimit,

    required this.owner,
    required this.timeset,
    required this.startTime,

  });

  final String myid;
  final String roomid;
  final String queid;

  final String title;
  final String sub;
  final Timestamp? timeLimit;

  final bool owner;
  final Timestamp? timeset;
  final Timestamp? startTime;

  @override
  State<AnswerFinPage> createState() => _AnswerFinPageState();
}

class _AnswerFinPageState extends State<AnswerFinPage> {
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    final e = widget.timeLimit?.toDate();
    final s = widget.startTime?.toDate();
    final a = widget.timeset?.toDate();
    return ChangeNotifierProvider<AnswerFinModel>.value(
      value: AnswerFinModel(
          myid: widget.myid,
          roomid: widget.roomid,
          queid: widget.queid)..fetchUser(),
      child: Consumer<AnswerFinModel>(
          builder: (context, model, child) {
            return Scaffold(
            appBar: AppBar(
              backgroundColor: Color.fromRGBO(36, 7, 255, 1),
              automaticallyImplyLeading: false,
              title: Text(
                textAlign: TextAlign.center,
                '結果を確認',
                style: TextStyle(
                  fontFamily: 'Murecho',//カスタムフォント
                  fontWeight: FontWeight.w400,
                  fontSize: 20,
                  color: Colors.white,
                ),
              ),
              centerTitle: true,
            ),
            body: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    //コンテナ　タイトル　期限　回答人数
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
                        //テキスト　タイトル　期限　回答人数
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                                children: [
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      textAlign: TextAlign.left,
                                      'キュータイトル:',
                                      style: TextStyle(
                                        fontFamily: 'Murecho',//カスタムフォント
                                        fontWeight: FontWeight.w400,
                                        fontSize: 20,
                                      ),
                                    ),
                                  ),
                                  //テキスト　タイトル
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      textAlign: TextAlign.left,
                                      '${widget.title}',
                                      style: TextStyle(
                                        fontFamily: 'Murecho',//カスタムフォント
                                        fontWeight: FontWeight.w400,
                                        fontSize: 20,
                                      ),
                                    ),
                                  ),
                                  Visibility(
                                    visible: widget.sub != null && widget.sub != '' && widget.sub.isNotEmpty,
                                    child:
                                    Column(
                                      children: [
                                        SizedBox(
                                          height: _height * 0.02,
                                        ),
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            '説明:',
                                            style: TextStyle(
                                              fontFamily: 'Murecho',//カスタムフォント
                                              fontWeight: FontWeight.w400,
                                              fontSize: 20,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Visibility(
                                    visible: widget.sub != null && widget.sub != '' && widget.sub.isNotEmpty,
                                    child: Container(
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          textAlign: TextAlign.left,
                                          '${widget.sub}',
                                          style: TextStyle(
                                            fontFamily: 'Murecho',//カスタムフォント
                                            fontWeight: FontWeight.w400,
                                            fontSize: 20,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    height: _height * 0.02,
                                  ),
                                ],
                              ),
                        ),
                      ),
                    ),
                    Visibility(
                      visible: widget.owner == true && widget.timeset != null &&
                          DateTime(
                            a!.year, a.month, a.day, a.hour, a.minute,
                          ).isAfter(DateTime.now()),
                      child: Column(
                        children: [
                          Text(
                            textAlign: TextAlign.center,
                            'プレイヤーには\n${a?.year}/${a?.month}/${a?.day} ${a?.hour}:${a?.minute}\n'
                                'に答えを発表する予定です。',
                            style: TextStyle(
                              fontFamily: 'Murecho',//カスタムフォント
                              fontWeight: FontWeight.w400,
                              fontSize: 20,
                            ),
                          ),
                          SizedBox(
                            height: _height * 0.02,
                          ),
                          ElevatedButton(
                              child:Align(
                                  alignment: Alignment(0, -0.2),
                                  child: Murecho('答えの発表を中止する', 20)
                              ),
                              onPressed: (){
                                showDialog<void>(
                                    context: context,
                                    builder: (_) {
                                      return
                                        QueTimesetCancelDialog(
                                          myid: widget.myid,
                                          roomid: widget.roomid,
                                          queid: widget.queid,
                                          title: widget.title,);
                                    });
                              },
                              style: BlueReverseButtonStyle(_width * 0.9 , _height * 0.07)
                          ),
                          SizedBox(
                            height: _height * 0.02,
                          ),
                          Divider(
                            color:  Color.fromRGBO(36, 7, 255, 1),
                            thickness: 2,
                            height: _height * 0.02,
                            indent: 20,
                            endIndent: 20,
                          ),
                        ],
                      ),
                    ),
                    Consumer<AnswerFinModel>(builder: (context, model, child){
                      final List<QueContentInfo>? quecontentinfo = model.quecontentinfo;
                      if (quecontentinfo == null || quecontentinfo.isEmpty){
                        return Text('データ取得中');
                      }else if(model.sum == null){
                        return Container(
                          alignment: Alignment.center,
                            height: _height * 0.2,
                            child:Text(
                              textAlign: TextAlign.left,
                              'あなたは答えていません',
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 20,
                              ),
                            ),
                        );
                      }
                      final List<Widget>widgets = quecontentinfo
                          .map(
                              (myref) =>
                                  Center(
                                    child: ChangeNotifierProvider<AnswerFinModel>.value(
                                      value: AnswerFinModel(
                                          myid: widget.myid,
                                          roomid: widget.roomid,
                                          queid: widget.queid)..fetchAnswer(myref.id),
                                      child: Consumer<AnswerFinModel>(
                                          builder: (context, model, child) {
                                          return Padding(
                                            padding: const EdgeInsets.all(10.0),
                                            child: Column(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: <Widget>[
                                                //カラム　中村水音の血液型はどれか選べ
                                                Text(
                                                  textAlign: TextAlign.left,
                                                  '${model.title}',
                                                  style: TextStyle(
                                                    fontFamily: 'Murecho',//カスタムフォント
                                                    fontWeight: FontWeight.w400,
                                                    fontSize: 20,
                                                  ),
                                                ),
                                                SizedBox(
                                                  height: _height * 0.02,
                                                ),
                                                //テキスト あなたの解答
                                                Padding(
                                                  padding: const EdgeInsets.symmetric(horizontal:10.0),
                                                  child: Column(
                                                    children: [
                                                      Align(
                                                        alignment: Alignment.topLeft,
                                                        child: Text(
                                                          'あなたの回答:',
                                                          style: TextStyle(
                                                            fontFamily: 'Murecho',//カスタムフォント
                                                            fontWeight: FontWeight.w400,
                                                            fontSize: 20,
                                                          ),
                                                        ),
                                                      ),
                                                      Align(
                                                        alignment: Alignment.topLeft,
                                                        child: Text(
                                                          textAlign: TextAlign.left,
                                                          '${model.guess}',
                                                          style: TextStyle(
                                                            fontFamily: 'Murecho',//カスタムフォント
                                                            fontWeight: FontWeight.w400,
                                                            fontSize: 20,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                SizedBox(
                                                  height: _height * 0.01,
                                                ),
                                                //テキスト 答え
                                                Padding(
                                                  padding: const EdgeInsets.symmetric(horizontal:10.0),
                                                  child: Column(
                                                    children: [
                                                      Align(
                                                        alignment: Alignment.topLeft,
                                                        child: Text(
                                                          '正解:',
                                                          style: TextStyle(
                                                            fontFamily: 'Murecho',//カスタムフォント
                                                            fontWeight: FontWeight.w400,
                                                            fontSize: 20,
                                                          ),
                                                        ),
                                                      ),
                                                      Align(
                                                        alignment: Alignment.topLeft,
                                                        child: Text(
                                                          textAlign: TextAlign.left,
                                                          '${myref.answer}',
                                                          style: TextStyle(
                                                            fontFamily: 'Murecho',//カスタムフォント
                                                            fontWeight: FontWeight.w400,
                                                            fontSize: 20,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                SizedBox(
                                                  height: _height * 0.01,
                                                ),
                                                //テキスト　得点　正解不正解判定
                                                Row(
                                                  children: [
                                                    SizedBox(
                                                      width: _width * 0.08,
                                                    ),
                                                    //テキスト 判定
                                                    Text(
                                                      textAlign: TextAlign.center,
                                                      '判定:',
                                                      style: TextStyle(
                                                        fontFamily: 'Murecho',//カスタムフォント
                                                        fontWeight: FontWeight.w400,
                                                        fontSize: 20,
                                                      ),
                                                    ),
                                                    Text(
                                                      textAlign: TextAlign.center,
                                                      model.result == true ? ' ◯' :'✖️',
                                                      style: TextStyle(
                                                        color:
                                                        model.result == true ?
                                                        Colors.blue :Colors.red,
                                                        fontFamily: 'Murecho',//カスタムフォント
                                                        fontWeight: FontWeight.w500,
                                                        fontSize: 30,
                                                      ),
                                                    ),
                                                    Expanded(
                                                      child: SizedBox(
                                                      ),
                                                    ),
                                                    //テキスト　得点
                                                    Text(
                                                      textAlign: TextAlign.center,
                                                      '得点:',
                                                      style: TextStyle(
                                                        fontFamily: 'Murecho',//カスタムフォント
                                                        fontWeight: FontWeight.w400,
                                                        fontSize: 20,
                                                      ),
                                                    ),
                                                    Text(
                                                      textAlign: TextAlign.center,
                                                      '${model.point}',
                                                      style: TextStyle(
                                                        fontFamily: 'Murecho',//カスタムフォント
                                                        fontWeight: FontWeight.w400,
                                                        fontSize: 20,
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      width: _width * 0.08,
                                                    ),
                                                  ],
                                                ),
                                                SizedBox(
                                                  height: _height * 0.02,
                                                ),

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
                                    ),
                                  ),
                      ).toList();
                      return ListView(
                        children: widgets,
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                      );
                    }),
                    Row(
                      children: [
                        SizedBox(
                          width: _width * 0.08,
                        ),
                        //テキスト 獲得した得点
                        Text(
                          textAlign: TextAlign.center,
                          '獲得した得点',
                          style: TextStyle(
                            fontFamily: 'Murecho',//カスタムフォント
                            fontWeight: FontWeight.w500,
                            fontSize: 30,
                          ),
                        ),
                        Expanded(
                          child: SizedBox(
                          ),
                        ),
                        Text(
                          textAlign: TextAlign.center,
                          model.sum == null ? '0' : '${model.sum}',
                          style: TextStyle(
                            fontFamily: 'Murecho',//カスタムフォント
                            fontWeight: FontWeight.w500,
                            fontSize: 30,
                          ),
                        ),
                        SizedBox(
                          width: _width * 0.08,
                        ),
                      ],
                    ),
                    SizedBox(
                      height: _height * 0.02,
                    ),
                    ElevatedButton(
                        child:Align(
                            alignment: Alignment(0, -0.2),
                            child: Murecho('戻る', 20)
                        ),
                        onPressed: ()async{
                          Navigator.of(context).pop();
                        },
                        style: BlackButtonStyle(_width * 0.95 , _height * 0.07)
                    ),
                    SizedBox(
                      height: _height * 0.05,
                    ),


                  ],
                ),
              ),
            ),
          );
        }
      ),
    );
  }
}