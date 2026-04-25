import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/answer/owner/owner_allow_page.dart';
import 'package:qganizer/answer/owner/owner_check_model.dart';
import 'package:qganizer/domain/voteinfo.dart';
import 'package:qganizer/domain/wordguessinfo.dart';
import 'package:qganizer/stock/stock_button_page.dart';

import '../../stock/stock_event_page.dart';

class OwnerCheckPage extends StatefulWidget {

  OwnerCheckPage({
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
    required this.myname,
  });
  final String? title;
  final String? sub;
  final Timestamp? startTime;
  final Timestamp? timeLimit;
  final int? peopleCount;
  final int? peopleLimit;
  final String? myid;
  final String? roomid;
  final String? queid;
  final bool? finhand;
  final String? myname;

  @override
  State<OwnerCheckPage> createState() => _OwnerCheckPageState();
}

class _OwnerCheckPageState extends State<OwnerCheckPage> {
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    final e = widget.timeLimit?.toDate();
    return Scaffold(
        appBar: AppBar(
          backgroundColor: Color.fromRGBO(36, 7, 255, 1),
          automaticallyImplyLeading: false,
          title: Text(
            textAlign: TextAlign.center,
            '回答状況を確認',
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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: SingleChildScrollView(
                  child:
                  Column(
                    children: [
                      SizedBox(
                        height: _height * 0.02,
                      ),
                      Visibility(
                        visible: widget.startTime == widget.timeLimit && widget.finhand == false,
                        child: ElevatedButton(
                            child:Align(
                                alignment: Alignment(0, -0.2),
                                child: Murecho('回答受付を終了する', 20)
                            ),
                            onPressed: (){
                              showDialog<void>(
                                  context: context,
                                  builder: (_) {
                                    return
                                      QueFinhandDialog(
                                        myid: widget.myid,
                                        roomid: widget.roomid,
                                        queid: widget.queid,
                                        title: widget.title,
                                        myname: widget.myname,);
                                  });
                            },
                            style: BlueReverseButtonStyle(_width * 0.9 , _height * 0.07)
                        ),
                      ),
                      SizedBox(
                        height: _height * 0.02,
                      ),
                      ChangeNotifierProvider(
                        create: (_) => OwnerCheckModel(
                            myid:widget.myid,
                            roomid: widget.roomid,
                            queid: widget.queid,myname: widget.myname, title: widget.title)..fetchUser(),
                        child: Consumer<OwnerCheckModel>(builder: (context, model, child){
                          final List<VoteInfo>? voteinfo = model.voteinfo;
                          if (voteinfo == null || voteinfo.isEmpty){
                            return Text('クイズを追加しましょう');
                          }
                          final List<Widget>widgets = voteinfo
                              .map(
                                  (myref) =>
                                  Container(
                                    child:
                                    myref.type == '選択問題'?
                                    Padding(
                                      padding: const EdgeInsets.all(10.0),
                                      child: Column(
                                            children: [
                                              //　テキスト　タイトル
                                              Padding(
                                                padding: const EdgeInsets.all(8.0),
                                                child: Text(
                                                  textAlign: TextAlign.left,
                                                '${myref.title}',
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
                                              //テキスト　正解不正解ポイント
                                              Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                                child: Row(
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    //テキスト　正解ポイント
                                                    Container(
                                                      child: Text(
                                                        textAlign: TextAlign.left,
                                                        '正解: ${myref.truePoint}pt',
                                                        style: TextStyle(
                                                          fontFamily: 'Murecho',//カスタムフォント
                                                          fontWeight: FontWeight.w400,
                                                          fontSize: 20,
                                                        ),
                                                      ),
                                                    ),
                                                    //テキスト　不正解ポイント
                                                    Expanded(child: SizedBox()),
                                                    Container(
                                                      child: Text(
                                                        textAlign: TextAlign.left,
                                                        '不正解: ${myref.falsePoint}pt',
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
                                                height: _height * 0.02,
                                              ),
                                              //　リスト　番号　選択肢　グラフ
                                              ListView.builder(
                                                physics: NeverScrollableScrollPhysics(),
                                                scrollDirection: Axis.vertical,
                                                shrinkWrap: true,
                                                itemCount: myref.contentList.length,
                                                itemBuilder: (BuildContext context, int index){
                                                  var sum1 = myref.voteCount.reduce((value, element) => value + element);
                                                  var vote = myref.voteCount.elementAt(index);
                                                  return Visibility(
                                                    visible: index != 0,
                                                    child: ListTile(
                                                      title: Stack(
                                                        alignment: AlignmentDirectional.center,
                                                        children: [
                                                          //テキスト　数字＋選択肢 票数＋パーセンテージ
                                                          Row(
                                                            children: [
                                                              //テキスト　数字＋選択肢
                                                              Flexible(
                                                                child: Container(
                                                                  width: _width * 0.7,
                                                                  child: Text(
                                                                    textAlign: TextAlign.left,
                                                                      '$index' + ': ' + myref.contentList[index],
                                                                    style: TextStyle(
                                                                      fontFamily: 'Murecho',//カスタムフォント
                                                                      fontWeight: FontWeight.w400,
                                                                      fontSize: 18,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                              //テキスト　票数＋パーセンテージ
                                                              Text(
                                                                textAlign: TextAlign.center,
                                                                vote == 0 ?
                                                                "0票" + " : " + '0%' :
                                                                "$vote票" + " : " + '${(vote / sum1 * 100).round()}%',
                                                                style: TextStyle(
                                                                  fontFamily: 'Murecho',//カスタムフォント
                                                                  fontWeight: FontWeight.w400,
                                                                  fontSize: 18,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          //コンテナ　グラフ
                                                          Visibility(
                                                            visible: vote != 0,
                                                            child: Align(
                                                              alignment: Alignment.centerRight,
                                                              child: Container(
                                                                width: _width * vote / sum1,
                                                                child:Align(
                                                                  alignment: Alignment.center,
                                                                  child: Padding(
                                                                    padding:  EdgeInsets.all(10),
                                                                    child: Text(
                                                                      textAlign: TextAlign.left,
                                                                      '',
                                                                      style: TextStyle(
                                                                        fontFamily: 'Murecho',//カスタムフォント
                                                                        fontWeight: FontWeight.w400,
                                                                        fontSize: 20,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                                decoration: BoxDecoration(
                                                                  color: Color.fromRGBO(36, 7, 255, 1).withOpacity(0.2),
                                                                  borderRadius: BorderRadius.circular(10),
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  );
                                                },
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
                                    ) :
                                    Padding(
                                      padding: const EdgeInsets.all(10.0),
                                      child: Column(
                                        children: [
                                          //　テキスト　タイトル
                                          Text(
                                            textAlign: TextAlign.left,
                                            '${myref.title}',
                                            style: TextStyle(
                                              fontFamily: 'Murecho',//カスタムフォント
                                              fontWeight: FontWeight.w400,
                                              fontSize: 20,
                                            ),
                                          ),
                                          SizedBox(
                                            height: _height * 0.02,
                                          ),
                                          //テキスト　正解不正解ポイント
                                          Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 10),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                //テキスト　正解ポイント
                                                Text(
                                                  textAlign: TextAlign.left,
                                                  '正解: ${myref.truePoint}pt',
                                                  style: TextStyle(
                                                    fontFamily: 'Murecho',//カスタムフォント
                                                    fontWeight: FontWeight.w400,
                                                    fontSize: 20,
                                                  ),
                                                ),
                                                //テキスト　不正解ポイント
                                                Expanded(child: SizedBox()),
                                                Text(
                                                  textAlign: TextAlign.left,
                                                  '不正解: ${myref.falsePoint}pt',
                                                  style: TextStyle(
                                                    fontFamily: 'Murecho',//カスタムフォント
                                                    fontWeight: FontWeight.w400,
                                                    fontSize: 20,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          SizedBox(
                                            height: _height * 0.02,
                                          ),
                                          //　テキスト　タイトル
                                          Text(
                                            textAlign: TextAlign.center,
                                            '多かった回答',
                                            style: TextStyle(
                                              fontFamily: 'Murecho',//カスタムフォント
                                              fontWeight: FontWeight.w400,
                                              fontSize: 20,
                                            ),
                                          ),
                                          SizedBox(
                                            height: _height * 0.02,
                                          ),
                                          //　リスト　番号　選択肢　グラフ
                                          ChangeNotifierProvider<OwnerCheckModel>(
                                            create: (_) => OwnerCheckModel(
                                                myid:widget.myid,
                                                roomid: widget.roomid,
                                                queid: widget.queid,
                                                myname: widget.myname,title:myref.title)..fetchVote(myref.id),
                                            child: Consumer<OwnerCheckModel>(
                                                builder: (context, model, child) {
                                                  final List<WordGuessInfo>? wordguessinfo = model.wordguessinfo;
                                                  if (wordguessinfo == null || wordguessinfo.isEmpty){
                                                    return Text('データがありません');
                                                  }
                                                  final List<Widget>widgets = wordguessinfo
                                                      .map(
                                                          (myref) =>
                                                          Container(
                                                            child:
                                                            Column(
                                                              children:[
                                                                Row(
                                                                  children: [
                                                                    SizedBox(
                                                                      width: _width * 0.05,
                                                                    ),
                                                                    Flexible(
                                                                      child: Container(
                                                                        width: _width * 0.9,
                                                                        alignment: Alignment.centerLeft,
                                                                        child: Text(
                                                                          textAlign: TextAlign.left,

                                                                          '${myref.guessData}',
                                                                          style: TextStyle(
                                                                            fontFamily: 'Murecho',//カスタムフォント
                                                                            fontWeight: FontWeight.w400,
                                                                            fontSize: 20,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    SizedBox(
                                                                      width: _width * 0.05,
                                                                    ),
                                                                    Container(
                                                                      alignment: Alignment.centerRight,
                                                                      child: Text(
                                                                        textAlign: TextAlign.center,
                                                                        '${myref.guessCount}票',
                                                                        style: TextStyle(
                                                                          fontFamily: 'Murecho',//カスタムフォント
                                                                          fontWeight: FontWeight.w400,
                                                                          fontSize: 20,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    SizedBox(
                                                                      width: _width * 0.05,
                                                                    ),
                                                                  ],
                                                                ),
                                                                SizedBox(
                                                                  height: _height * 0.02,
                                                                ),
                                                              ],
                                                            ) ,
                                                          )
                                                  ).toList();
                                                  return ListView(
                                                    children: widgets,
                                                    shrinkWrap: true,
                                                    physics: NeverScrollableScrollPhysics(),
                                                  );
                                              }
                                            ),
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
                                    ),
                                  )
                          ).toList();
                          return ListView(
                            children: widgets,
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                          );
                        }),
                      ),
                      SizedBox(
                        height: _height * 0.02,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                height: _height * 0.02,
              ),
              ElevatedButton(
                onPressed: (){
                  showDialog<void>(
                      context: context,
                      builder: (_) {
                        return
                        QueRemoveDialog(
                            myid: widget.myid,
                            roomid: widget.roomid,
                            queid: widget.queid,
                            title: widget.title,
                            sub: widget.sub,);
                      });
                },
                child: Murecho('イベントを削除する', 20),
                style: BlueButtonStyle
                  (
                    _width * 0.90, _height  * 0.07),
              ),
              SizedBox(
                height: _height * 0.02,
              ),
              ElevatedButton(
                  child:Align(
                      alignment: Alignment(0, -0.2),
                      child: Murecho('戻る', 20)
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  style: BlackButtonStyle(_width * 0.90 , _height * 0.07)
              ),
              SizedBox(
               height: _height * 0.02,
              ),
            ],
          ),
        ),
      );
  }
}