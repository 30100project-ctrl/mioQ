import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/que/make/que_make_check_model.dart';
import 'package:qganizer/que/make/que_make_qcheck_page.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';

class QueMakeCheckPage extends StatefulWidget {
  QueMakeCheckPage({
    required this.pushId,
    required this.openlimit,
    required this.icon,
    required this.roomname,
    required this.title,
    required this.sub,
    required this.id,
    required this.queList,
    required this.starttime,
    required this.endtime,
    required this.starttimefree,
    required this.endtimefree,
});
  int pushId;
  String? openlimit;
  String? icon;
  String roomname;
  String title;
  String sub;
  String id;
  List<Map<String, dynamic>> queList;
  Timestamp starttime;
  Timestamp? endtime;
  bool? starttimefree;
  bool? endtimefree;

  @override
  State<QueMakeCheckPage> createState() => _QueMakeCheckPageState(
    queList: queList,
  );
}

class _QueMakeCheckPageState extends State<QueMakeCheckPage> {

  _QueMakeCheckPageState({
    required this.queList,
});
  List<Map<String, dynamic>> queList;
  @override
  Widget build(BuildContext context) {
    final s = widget.starttime.toDate();
    final e = widget.endtime?.toDate();
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<QueMakeCheckModel>(
      create: (_) => QueMakeCheckModel(openlimit:widget.openlimit,id: widget.id),
      child: Consumer<QueMakeCheckModel>(
          builder: (context, model, child) {
          return Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: false,
              backgroundColor: Color.fromRGBO(36, 7, 255, 1),
              title: Text(
                textAlign: TextAlign.center,
                '内容の確認',
                style: TextStyle(
                  fontFamily: 'Murecho',//カスタムフォント
                  fontWeight: FontWeight.w400,
                  fontSize: 20,
                  color: Colors.white,
                ),
              ),
              centerTitle: true,
            ),
            body: Stack(
              children: [
                SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      SizedBox(
                        height: _height * 0.02,
                      ),
                      //テキスト　問題のテーマ
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Container(
                          width: double.infinity,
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
                      ),
                      //テキスト　サカナクションの部屋
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Container(
                          width: double.infinity,
                          child: Text(
                            textAlign: TextAlign.left,
                            widget.title,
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
                      //テキスト　説明
                      Visibility(
                        visible: widget.sub != null ||  widget.sub != '',
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Container(
                            width: double.infinity,
                            child: Text(
                              textAlign: TextAlign.left,
                              '説明:',
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 20,
                              ),
                            ),
                          ),
                        ),
                      ),
                      //テキスト　問題の説明
                      Visibility(
                        visible: widget.sub != null ||  widget.sub != '',
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Container(
                            width: double.infinity,
                            child: Text(
                              textAlign: TextAlign.left,
                              widget.sub == null || widget.sub == '' ?
                              '未入力' :
                              widget.sub,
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
                      ElevatedButton(
                          child:Align(
                              alignment: Alignment(0, -0.2),
                              child: Murecho('問題一覧', 20)
                          ),
                          onPressed: () async {
                            var backupList2 = await pushScreen<dynamic>(
                            context,
                            screen:QueMakeQcheckPage(queList: queList,),
                            withNavBar: false,
                            );
                            if(backupList2 != null){
                              queList = backupList2;
                            }
                          },
                          style: BlueButtonStyle(_width * 0.95 , _height * 0.07)
                      ),
                      SizedBox(
                        height: _height * 0.02,
                      ),
                      //テキスト　回答開始
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Container(
                          width: double.infinity,
                          child: Text(
                            textAlign: TextAlign.left,
                            '回答開始:',
                            style: TextStyle(
                              fontFamily: 'Murecho',//カスタムフォント
                              fontWeight: FontWeight.w400,
                              fontSize: 20,
                            ),
                          ),
                        ),
                      ),
                      //テキスト　時間
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Container(
                          width: double.infinity,
                          child: Text(
                            textAlign: TextAlign.center,
                            widget.starttimefree == true ? '作成直後に回答開始' :'${s.year}/${s.month}/${s.day} ${s.hour}:${s.minute}',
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
                      //テキスト　回答期限
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Container(
                          width: double.infinity,
                          child: Text(
                            textAlign: TextAlign.left,
                            '回答期限:',
                            style: TextStyle(
                              fontFamily: 'Murecho',//カスタムフォント
                              fontWeight: FontWeight.w400,
                              fontSize: 20,
                            ),
                          ),
                        ),
                      ),
                      //テキスト　時間
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Container(
                          width: double.infinity,
                          child: Text(
                            textAlign: TextAlign.center,
                              widget.endtimefree == true ? '手動で終了' :'${e!.year}/${e.month}/${e.day} ${e.hour}:${e.minute}',
                            style: TextStyle(
                              fontFamily: 'Murecho',//カスタムフォント
                              fontWeight: FontWeight.w400,
                              fontSize: 20,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: _height * 0.25,
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Expanded(child: SizedBox()),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton(
                            child:Align(
                                alignment: Alignment(0, -0.2),
                                child: Murecho('戻る', 20)
                            ),
                            onPressed: ()async{
                              Navigator.of(context).pop(queList);
                            },
                            style: BlackButtonStyle(_width * 0.45 , _height * 0.07)
                        ),
                        SizedBox(
                          width: _width * 0.02,
                        ),
                        ElevatedButton(
                            child:Align(
                                alignment: Alignment(0, -0.2),
                                child: Murecho('保存する', 20)
                            ),
                            onPressed: ()async{
                              showDialog(
                                  context: context,
                                  builder: (_) {
                                    return QueSaveDialog(
                                      openlimit: widget.openlimit,
                                      icon: widget.icon,
                                      roomname: widget.roomname,
                                      title: widget.title,
                                      sub: widget.sub,
                                      roomid: widget.id,
                                      queid: '',
                                      queList: queList,
                                      starttime: widget.starttime,
                                      endtime: widget.endtime,
                                      starttimefree: widget.starttimefree,
                                      endtimefree: widget.endtimefree,
                                    );
                                  });
                            },
                            style: BlueButtonStyle(_width * 0.45, _height * 0.07)
                        ),
                      ],
                    ),
                    SizedBox(
                      height: _height * 0.02,
                    ),
                    ElevatedButton(
                        child:Align(
                            alignment: Alignment(0, -0.2),
                            child: Murecho('作成する', 20)
                        ),
                        onPressed: ()async{
                          showDialog(
                              context: context,
                              builder: (_) {
                                return QueMakeDialog(
                                  startTimeFree:widget.starttimefree,
                                  endTimeFree: widget.endtimefree,
                                  pushId:widget.pushId,
                                  openlimit: widget.openlimit,
                                  icon: widget.icon,
                                  roomname: widget.roomname,
                                  title: widget.title,
                                  sub: widget.sub,
                                  id: widget.id,
                                  queList: queList,
                                  starttime: widget.starttime,
                                  endtime: widget.endtime,
                                );
                              });
                        },
                        style: BlueButtonStyle(_width * 0.92 , _height * 0.07)
                    ),
                    SizedBox(
                      height: _height * 0.05,
                    ),
                  ],
                )
              ],
            ),
          );
        }
      ),
    );
  }
}