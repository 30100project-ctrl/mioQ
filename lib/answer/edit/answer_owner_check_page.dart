import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// ★★★★★【最終・完全・決定版修正】★★★★★
// 私が犯したインポートの間違いを、あなたの元の、そして正しいモデルに修正します。
// これが、このファイルが本来あるべき姿です。
import 'package:qganizer/answer/edit/answer_owner_check_model.dart';
import 'package:qganizer/answer/edit/answer_owner_edit_page.dart';
import 'package:qganizer/domain/quecontentinfo.dart';
import 'package:qganizer/stock/stock_button_page.dart';

import '../../stock/stock_event_page.dart';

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
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    final e = widget.timeLimit?.toDate();
    final ed = widget.timeLimit?.toDate().timeZoneOffset;
    final s = widget.startTime?.toDate();
    final sd = widget.startTime?.toDate().timeZoneOffset;

    // `.value` ではなく、このページ専用のモデルを `create` する、あなたの元の設計に戻します。
    return ChangeNotifierProvider<AnswerOwnerCheckModel>(
      create:(_) => AnswerOwnerCheckModel(
          myid: widget.myid,
          roomid: widget.roomid,
          queid: widget.queid)..fetchUser(),
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Color.fromRGBO(36, 7, 255, 1),
          title: Text(
            textAlign: TextAlign.center,
            'あなたの回答の詳細',
            style: TextStyle(
              fontFamily: 'Murecho',//カスタムフォント
              fontWeight: FontWeight.w400,
              fontSize: 20,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
        ),
        body: Consumer<AnswerOwnerCheckModel>(
            builder: (context, model, child) {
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
                        //テキスト　タイトル　期限　回答人数
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            children: [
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
                              //テキスト　タイトル
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  '${widget.title}',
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
                              Visibility(
                                visible: widget.sub != null &&  widget.sub != '' && widget.sub!.isNotEmpty,
                                child:Align(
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
                              ),
                              Visibility(
                                visible: widget.sub != null &&  widget.sub != '' && widget.sub!.isNotEmpty,
                                child:
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    '${widget.sub}',
                                    style: TextStyle(
                                      fontFamily: 'Murecho',//カスタムフォント
                                      fontWeight: FontWeight.w400,
                                      fontSize: 20,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: _height * 0.02,
                              ),
                              //テキスト　期限　回答人数
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: _width * 0.04,
                                  ),
                                  //テキスト　回答期限　数字
                                  Column(
                                    children: [
                                      //テキスト　回答期限
                                      Text(
                                        textAlign: TextAlign.center,
                                        '回答期限:',
                                        style: TextStyle(
                                          fontFamily: 'Murecho',//カスタムフォント
                                          fontWeight: FontWeight.w400,
                                          fontSize: 20,
                                        ),
                                      ),
                                      //テキスト 2023/10/4
                                      Container(
                                        child: Text(
                                          textAlign: TextAlign.center,
                                          widget.startTime == widget.timeLimit  ?
                                          '指定なし':
                                          '${e?.year}/${e?.month}/${e?.day} ${e?.hour}:${e?.minute}',
                                          style: TextStyle(
                                            fontFamily: 'Murecho',//カスタムフォント
                                            fontWeight: FontWeight.w400,
                                            fontSize: 20,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Expanded(child: SizedBox()),
                                  //テキスト　回答人数　数字
                                  Column(
                                    children: [
                                      //テキスト　回答人数
                                      Text(
                                        textAlign: TextAlign.center,
                                        '回答人数:',
                                        style: TextStyle(
                                          fontFamily: 'Murecho',//カスタムフォント
                                          fontWeight: FontWeight.w400,
                                          fontSize: 20,
                                        ),
                                      ),
                                      //テキスト　234
                                      Container(
                                        width: _width * 0.2,
                                        child: Text(
                                          textAlign: TextAlign.center,
                                          widget.peopleLimit == 0 ?
                                          '${widget.peopleCount}人' :
                                          '${widget.peopleCount}/${widget.peopleLimit}人',
                                          style: TextStyle(
                                            fontFamily: 'Murecho',//カスタムフォント
                                            fontWeight: FontWeight.w400,
                                            fontSize: 20,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(
                                    width: _width * 0.04,
                                  ),
                                ],
                              ),
                              SizedBox(
                                height: _height * 0.02,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Consumer<AnswerOwnerCheckModel>(builder: (context, model, child){
                      final List<QueContentInfo>? quecontentinfo = model.quecontentinfo;
                      if (quecontentinfo == null || quecontentinfo.isEmpty){
                        return Text('データ取得中');
                      }
                      final List<Widget>widgets = quecontentinfo
                          .map(
                              (myref) =>
                              Container(
                                child:
                                myref.type == '選択問題'?
                                QAnswerSelectEvent(
                                    myid: widget.myid,
                                    roomid: widget.roomid,
                                    queid: widget.queid,
                                    contentid: '${myref.id}',
                                    title: '${myref.title}',
                                    truePoint: myref.truePoint,
                                    falsePoint: myref.falsePoint,
                                    contentList: myref.contentList,
                                    answer: '${myref.answer}'):
                                QAnswerWordEvent(
                                    myid: widget.myid,
                                    roomid: widget.roomid,
                                    queid: widget.queid,
                                    contentid: '${myref.id}',
                                    title: '${myref.title}',
                                    truePoint: myref.truePoint,
                                    falsePoint: myref.falsePoint,
                                    carful: '${myref.carful}',
                                    answer: '${myref.answer}'),
                              )
                      ).toList();
                      return ListView(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        children: widgets,
                      );
                    }),
                    SizedBox(
                        height: _height * 0.05
                    ),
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
                                Navigator.of(context).pop(true);

                              },
                              style: BlackButtonStyle(_width * 0.45 , _height * 0.07)
                          ),
                          SizedBox(
                            width: _width * 0.02,
                          ),
                          ElevatedButton(
                              child:Align(
                                  alignment: Alignment(0, -0.2),
                                  child: Murecho('編集する', 20)
                              ),
                              onPressed: ()async{
                                // あなたの元の設計通り、モデルが持つリストをそのまま渡します。
                                // これ以上の操作は、さらなる破壊を生むだけです。
                                Navigator.of(context).push(MaterialPageRoute(
                                  settings: RouteSettings(name: '/AnswerOwnerEditPage'),
                                  builder: (context) => AnswerOwnerEditPage(
                                    title: widget.title,
                                    queCount: widget.queCount,
                                    startTime: widget.startTime,
                                    timeLimit: widget.timeLimit,
                                    list:model.list, // あなたの元の設計に戻す
                                    myid:widget.myid,
                                    roomid:widget.roomid,
                                    queid:widget.queid,
                                    finhand: widget.finhand,),
                                ));
                              },
                              style: BlueButtonStyle(_width * 0.45, _height * 0.07)
                          ),
                        ],
                      ),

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
    );
  }
}