import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/answer/make/answer_make_page.dart';
import 'package:qganizer/answer/make/owner_make_answer_page.dart';
import 'package:qganizer/que/owner_que_subscribe_model.dart';
import 'package:qganizer/que/que_subscribe_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';
import '../domain/quecontentinfo.dart';

class OwnerQueSubscribePage extends StatefulWidget {

  OwnerQueSubscribePage({
    required this.title,
    required this.sub,
    required this.queCount,
    required this.startTime,
    required this.timeLimit,
    required this.peopleCount,
    required this.peopleLimit,
    required this.myid,
    required this.roomid,
    required this.queid,
    required this.quepassword,
    required this.delete,
  });
  final String? title;
  final String? sub;
  final int? queCount;
  final Timestamp? startTime;
  final Timestamp? timeLimit;
  final int? peopleCount;
  final int? peopleLimit;
  final String? myid;
  final String? roomid;
  final String? queid;
  final String? quepassword;
  final bool? delete;

  @override
  State<OwnerQueSubscribePage> createState() => _OwnerQueSubscribePageState(
    title: title,
    sub: sub,
    queCount: queCount,
    startTime: startTime,
    timeLimit: timeLimit,
    peopleCount: peopleCount,
    peopleLimit: peopleLimit,
    myid: myid,
    roomid: roomid,
    queid: queid,
    quepassword: quepassword,
    delete: delete,
  );
}

class _OwnerQueSubscribePageState extends State<OwnerQueSubscribePage> {

  _OwnerQueSubscribePageState({
    required this.title,
    required this.sub,
    required this.queCount,
    required this.startTime,
    required this.timeLimit,
    required this.peopleCount,
    required this.peopleLimit,
    required this.myid,
    required this.roomid,
    required this.queid,
    required this.quepassword,
    required this.delete,
  });
  final String? title;
  final String? sub;
  final int? queCount;
  final Timestamp? startTime;
  final Timestamp? timeLimit;
  final int? peopleCount;
  final int? peopleLimit;
  final String? myid;
  final String? roomid;
  final String? queid;
  final String? quepassword;
  final bool? delete;
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    final e = widget.timeLimit?.toDate();
    return ChangeNotifierProvider<OwnerQueSubscribeModel>(
      create: (_) => OwnerQueSubscribeModel(myid:myid, roomid: roomid,queid: queid)..fetchUser(),
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Color.fromRGBO(36, 7, 255, 1),
          title: Text(
            textAlign: TextAlign.center,
            '$title',
            style: TextStyle(
              fontFamily: 'Murecho',//カスタムフォント
              fontWeight: FontWeight.w400,
              fontSize: 20,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
        ),
        body: Consumer<OwnerQueSubscribeModel>(
            builder: (context, model, child) {
              return Stack(
                children: [
                  SingleChildScrollView(
                    child: Column(
                      children: [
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
                                  //テキスト　タイトル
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
                                  Visibility(
                                    visible:sub != null &&  sub != '' && sub!.isNotEmpty,
                                    child: Column(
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
                                    visible: sub != null  &&  sub != '' && sub!.isNotEmpty,
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        '$sub',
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
                        Consumer<OwnerQueSubscribeModel>(builder: (context, model, child){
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
                                    QMakeSelectEvent(
                                        title: '${myref.title}',
                                        truePoint: myref.truePoint,
                                        falsePoint: myref.falsePoint,
                                        contentList: myref.contentList,
                                        answer: '${myref.answer}'):
                                    QMakeWordEvent(
                                        count: 0,
                                        title: '${myref.title}',
                                        truePoint: myref.truePoint,
                                        falsePoint: myref.falsePoint,
                                        careful: '${myref.carful}',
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
                      ],
                    ),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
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
                                  child: Murecho('回答', 20)
                              ),
                              onPressed: () async {
                                await Navigator.of(context).push(
                                    MaterialPageRoute(
                                      settings: RouteSettings(name: '/OwnerMakeAnswerPage'),
                                      builder: (context) => OwnerMakeAnswerPage(
                                          title: widget.title,
                                          queCount: widget.queCount,
                                          peopleLimit: widget.peopleLimit,
                                          startTime: widget.startTime,
                                          timeLimit: widget.timeLimit,
                                          list:model.list,
                                          myid:myid,
                                          roomid:roomid,
                                          queid:queid),
                                    )
                                );
                              },
                              style: BlueButtonStyle(_width * 0.45, _height * 0.07)
                          ),
                        ],
                      ),
                      SizedBox(
                        height: _height * 0.02,
                      )
                    ],
                  ),
                  Visibility(
                    visible: delete == true,
                    child: Container(
                      height: _height,
                      width: _width,
                      color: Colors.white,
                      child: Center(
                        child:
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              '${'このルームは削除されました'}',
                              style: const TextStyle(
                                color: Colors.black38,
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                            ElevatedButton(
                                child:Align(
                                    alignment: Alignment(0, -0.2),
                                    child: Murecho('戻る', 20)
                                ),
                                onPressed: ()async{
                                  Navigator.of(context).pop();
                                },
                                style: BlackButtonStyle(_width * 0.45 , _height * 0.07)
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }
        ),
      ),
    );
  }
}