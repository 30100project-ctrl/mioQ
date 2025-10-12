import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/domain/yourrankinfo.dart';
import 'package:qganizer/my/my_home_page.dart';
import 'package:qganizer/my/player_home_page.dart';
import 'package:qganizer/rank/rank_make_qlist_page.dart';
import 'package:qganizer/rank/rank_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';

class RankPage extends StatefulWidget {

  RankPage({
    required this.quelist,
    required this.pushId,
    required this.myid,
    required this.roomid,
    required this.rankid,
    required this.plan,
    required this.rankname,
  });
  final Map? quelist;
  final int pushId;
  final String? myid;
  final String? roomid;
  final String? rankid;
  final String? plan;
  final String? rankname;




  @override
  State<RankPage> createState() => _RankPageState(
  );
}

class _RankPageState extends State<RankPage> {


  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<RankModel>(
      create: (_) => RankModel(
          myid: '${widget.myid}',
          roomid: '${widget.roomid}',
          rankid: '${widget.rankid}',
          plan: '${widget.plan}',
          rankname: '${widget.rankname}')..fetchRank(),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color.fromRGBO(190, 2, 255, 1),
          title: Text(
            textAlign: TextAlign.center,
            'ランキング詳細',
            style: TextStyle(
              fontFamily: 'Murecho',//カスタムフォント
              fontWeight: FontWeight.w400,
              fontSize: 20,
                color: Colors.white
            ),
          ),
          centerTitle: true,
        ),
        body:Consumer<RankModel>(
            builder: (context, model, child) {
              return SingleChildScrollView(
                child: Column(
                  children: [
                    Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        SizedBox(
                          height: _height * 0.02,
                        ),
                        //タイトル ランキング名
                        Text(
                          textAlign: TextAlign.center,
                          '${widget.plan}',
                          style: TextStyle(
                            fontFamily: 'Murecho',//カスタムフォント
                            fontWeight: FontWeight.w400,
                            fontSize: 25,
                          ),
                        ),
                        SizedBox(
                          height: _height * 0.01,
                        ),
                        Text(
                          textAlign: TextAlign.center,
                          '${widget.rankname}',
                          style: TextStyle(
                            fontFamily: 'Murecho',//カスタムフォント
                            fontWeight: FontWeight.w700,
                            fontSize: 25,
                          ),
                        ),
                        SizedBox(
                          height: _height * 0.01,
                        ),
                        //ボタン 反映したキューの一覧
                        Visibility(
                          visible: widget.plan == 'キューランキング',
                          child:
                            ElevatedButton(
                              onPressed:() async{
                                await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      settings: RouteSettings(name: '/RankMakeQlistPage'),
                                      builder: (BuildContext context) =>
                                          RankMakeQlistPage(queList: widget.quelist!,),
                                    )
                                );
                              },
                              child: Murecho('反映されたキューの一覧', 25),
                              style: MainColorButtonStyle(
                                  _width * 0.8,
                                  _height * 0.07
                              ),
                            )
                        ),
                        SizedBox(
                          height: _height * 0.01,
                        ),
                        //あなたの順位
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            //あなたの順位
                            Text(
                              textAlign: TextAlign.center,
                              'あなたの得点',
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 20,
                              ),
                            ),
                            //順位
                            Container(
                              width: _width * 0.6,
                              child: Text(
                                textAlign: TextAlign.center,
                                overflow: TextOverflow.ellipsis,
                                model.yourrank == null ?
                                '見つかりません' :
                                '${model.yourrank}点',
                                style: TextStyle(
                                  fontFamily: 'Murecho',//カスタムフォント
                                  fontWeight: FontWeight.w400,
                                  fontSize:model.yourrank == null ? 30 : 40,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: _height * 0.01,
                        ),
                        Consumer<RankModel>(builder: (context, model, child){
                          final List<YourRankInfo>? yourrankinfo = model.yourrankinfo;
                          if (yourrankinfo == null){
                            return Text('ランキングが\n見つかりません');
                          }
                          final List<Widget>widgets = yourrankinfo
                              .map(
                                (myref) =>
                                ListTile(
                                  title: Row(
                                    children: [
                                      Expanded(
                                        child: Container(
                                          width: _width * 0.85,
                                          child:
                                          TextButton(
                                            onPressed: (){
                                              Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    settings: RouteSettings(name:
                                                    myref.id == widget.myid ?
                                                    '/MyHomePage' :'/PlayerHomePage',
                                                    ),
                                                    builder: (BuildContext context) =>
                                                    myref.id == widget.myid ?
                                                    MyHomePage(pushId: widget.pushId,) :
                                                    PlayerHomePage(pushId:widget.pushId,id:  myref.id,idList: [],),
                                                  )
                                              );
                                            },
                                            child:
                                            myref.rank == 1 ?
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                SizedBox(
                                                  width: _width * 0.02,
                                                ),
                                                Container(
                                                  width: _width * 0.6,
                                                  child: Text(
                                                    '${myref.rank}' +'. '+ '${myref.name}',
                                                    style: TextStyle(
                                                      color: Color.fromRGBO(190, 2, 255, 1),
                                                      fontFamily: 'Murecho',//カスタムフォント
                                                      fontWeight: FontWeight.w500,
                                                      fontSize: 25,
                                                    ),
                                                  ),
                                                ),
                                                Spacer(),
                                                Text(
                                                  overflow: TextOverflow.ellipsis,
                                                  '${myref.point}点',
                                                  style: TextStyle(
                                                    color: Color.fromRGBO(190, 2, 255, 1),
                                                    fontFamily: 'Murecho',//カスタムフォント
                                                    fontWeight: FontWeight.w500,
                                                    fontSize: 25,
                                                  ),
                                                ),
                                                SizedBox(
                                                  width: _width * 0.02,
                                                ),
                                              ],
                                            ) :
                                            myref.rank == 2 ?
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                SizedBox(
                                                  width: _width * 0.02,
                                                ),
                                                Container(
                                                  width: _width * 0.6,
                                                  child: Text(
                                                    '${myref.rank}' +'. '+ '${myref.name}',
                                                    style: TextStyle(
                                                      color: Color.fromRGBO(131, 6, 255, 1),
                                                      fontFamily: 'Murecho',//カスタムフォント
                                                      fontWeight: FontWeight.w500,
                                                      fontSize: 20,
                                                    ),
                                                  ),
                                                ),
                                                Spacer(),
                                                Text(
                                                  '${myref.point}点',
                                                  style: TextStyle(
                                                    color: Color.fromRGBO(131, 6, 255, 1),
                                                    fontFamily: 'Murecho',//カスタムフォント
                                                    fontWeight: FontWeight.w500,
                                                    fontSize: 20,
                                                  ),
                                                ),
                                                SizedBox(
                                                  width: _width * 0.02,
                                                ),
                                              ],
                                            ) :
                                            myref.rank == 3 ?
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                SizedBox(
                                                  width: _width * 0.02,
                                                ),
                                                Container(
                                                  width: _width * 0.6,
                                                  child: Text(
                                                    '${myref.rank}' +'. '+ '${myref.name}',
                                                    style: TextStyle(
                                                      color: Color.fromRGBO(36, 7, 255, 1),
                                                      fontFamily: 'Murecho',//カスタムフォント
                                                      fontWeight: FontWeight.w500,
                                                      fontSize: 20,
                                                    ),
                                                  ),
                                                ),
                                                Spacer(),
                                                Text(
                                                  '${myref.point}点',
                                                  style: TextStyle(
                                                    color: Color.fromRGBO(36, 7, 255, 1),
                                                    fontFamily: 'Murecho',//カスタムフォント
                                                    fontWeight: FontWeight.w500,
                                                    fontSize: 20,
                                                  ),
                                                ),
                                                SizedBox(
                                                  width: _width * 0.02,
                                                ),
                                              ],
                                            ) :
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                SizedBox(
                                                  width: _width * 0.02,
                                                ),
                                                Container(
                                                  width: _width * 0.65,
                                                  child: Text(
                                                    '${myref.rank}' +'. '+ '${myref.name}',
                                                    style: TextStyle(
                                                      color: Colors.black,
                                                      fontFamily: 'Murecho',//カスタムフォント
                                                      fontWeight: FontWeight.w500,
                                                      fontSize: 15,
                                                    ),
                                                  ),
                                                ),
                                                Spacer(),
                                                Text(
                                                  '${myref.point}点',
                                                  style: TextStyle(
                                                    color: Colors.black,
                                                    fontFamily: 'Murecho',//カスタムフォント
                                                    fontWeight: FontWeight.w500,
                                                    fontSize: 15,
                                                  ),
                                                ),
                                                SizedBox(
                                                  width: _width * 0.02,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                          ).toList();
                          return ListView(
                            physics: NeverScrollableScrollPhysics(),
                            children: widgets,
                            scrollDirection: Axis.vertical,
                            shrinkWrap: true,
                          );
                        })
                      ],
                    ),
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