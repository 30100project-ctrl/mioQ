import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/domain/quecontentinfo.dart';
import 'package:qganizer/que/make/saves/que_save_content_page.dart';
import 'package:qganizer/que/make/saves/que_save_subscribe_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';


class QueSaveSubscribePage extends StatefulWidget {

  QueSaveSubscribePage({
    required this.openlimit,
    required this.openmode,
    required this.roomname,
    required this.icon,
    required this.title,
    required this.sub,
    required this.startTime,
    required this.queLimit,
    required this.queCount,
    required this.timeLimit,
    required this.peopleCount,
    required this.peopleLimit,
    required this.myid,
    required this.roomid,
    required this.queid,
    required this.startTimeFree,
    required this.endTimeFree,
  });
  final String? openlimit;
  final String? openmode;
  final String? roomname;
  final String? icon;
  final String? title;
  final String? sub;
  final int? queLimit;
  final int? queCount;
  final Timestamp? startTime;
  final Timestamp? timeLimit;
  final int? peopleCount;
  final int? peopleLimit;
  final String? myid;
  final String? roomid;
  final String? queid;
  final bool? startTimeFree;
  final bool? endTimeFree;

  @override
  State<QueSaveSubscribePage> createState() => _QueSaveSubscribePageState(
  );
}

class _QueSaveSubscribePageState extends State<QueSaveSubscribePage> {

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    final e = widget.timeLimit?.toDate();
    return ChangeNotifierProvider<QueSaveSubscribeModel>(
      create: (_) => QueSaveSubscribeModel(
          myid:widget.myid,
          roomid: widget.roomid,
          queid: widget.queid)..fetchUser(),
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Color.fromRGBO(36, 7, 255, 1),
          title: Text(
            textAlign: TextAlign.center,
            '詳細',
            style: TextStyle(
              fontFamily: 'Murecho',//カスタムフォント
              fontWeight: FontWeight.w400,
              fontSize: 20,
              color: Colors.white
            ),
          ),
          centerTitle: true,
        ),
        body: Consumer<QueSaveSubscribeModel>(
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
                                  Text(
                                    textAlign: TextAlign.left,
                                    'タイトル',
                                    style: TextStyle(
                                      fontFamily: 'Murecho',//カスタムフォント
                                      fontWeight: FontWeight.w400,
                                      fontSize: 20,
                                    ),
                                  ),
                                  Text(
                                    '${widget.title}',
                                    style: TextStyle(
                                      fontFamily: 'Murecho',//カスタムフォント
                                      fontWeight: FontWeight.w400,
                                      fontSize: 20,
                                    ),
                                  ),
                                  Visibility(
                                    visible: widget.sub != ''|| widget.sub!.isNotEmpty,
                                    child: Text(
                                      '説明',
                                      style: TextStyle(
                                        fontFamily: 'Murecho',//カスタムフォント
                                        fontWeight: FontWeight.w400,
                                        fontSize: 20,
                                      ),
                                    ),
                                  ),
                                  Visibility(
                                    visible: widget.sub != '' || widget.sub!.isNotEmpty,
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
                                            '回答期限',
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
                                            '回答人数',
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
                        Consumer<QueSaveSubscribeModel>(builder: (context, model, child){
                          final List<QueContentInfo>? quecontentinfo = model.quecontentinfo;
                          if (quecontentinfo == null || quecontentinfo.isEmpty){
                            return Text('キューを追加しましょう');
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
                                  child: Murecho('作成', 20)
                              ),
                              onPressed: () async {
                                await Navigator.of(context).push(MaterialPageRoute(
                                  settings: RouteSettings(name: '/QueSaveContentPage'),
                                  builder: (context) => QueSaveContentPage(
                                    openmode: widget.openmode,
                                    openlimit: widget.openlimit,
                                    roomname: widget.roomname,
                                    icon: widget.icon,
                                    title:'${widget.title}',
                                    sub:'${widget.sub}',
                                    queLimit: widget.queLimit != null ? widget.queLimit : 0,
                                    queCount: widget.queCount,
                                    startTime: widget.startTime,
                                    timeLimit: widget.timeLimit,
                                    peopleLimit: widget.peopleLimit,
                                    peopleCount: widget.peopleCount!,
                                    myid: '${widget.myid}',
                                    roomid: '${widget.roomid}',
                                    queid: '${widget.queid}',
                                    queList: model.queList,
                                    startTimeFree: widget.startTimeFree,
                                    endTimeFree: widget.endTimeFree,
                                  ),
                                ));
                              },
                              style: BlueButtonStyle(_width * 0.45, _height * 0.07)
                          ),
                        ],
                      ),
                      SizedBox(
                        height: _height * 0.02,
                      )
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