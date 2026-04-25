import 'package:flutter/material.dart';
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
  State<RankPage> createState() => _RankPageState();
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
            'ランキング詳細',
            style: TextStyle(
              fontFamily: 'Murecho',
              fontWeight: FontWeight.w400,
              fontSize: 20,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
        ),
        body: Consumer<RankModel>(builder: (context, model, child) {
          return SingleChildScrollView(
            child: Column(
              children: [
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      SizedBox(height: _height * 0.02),
                      Text(
                        '${widget.plan}',
                        style: TextStyle(fontFamily: 'Murecho', fontSize: 25),
                      ),
                      SizedBox(height: _height * 0.01),
                      Text(
                        '${widget.rankname}',
                        style: TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w700, fontSize: 25),
                      ),
                      SizedBox(height: _height * 0.01),
                      Visibility(
                        visible: widget.plan == 'イベントランキング',
                        child: ElevatedButton(
                          onPressed: () async {
                            await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  settings: RouteSettings(name: '/RankMakeQlistPage'),
                                  builder: (BuildContext context) => RankMakeQlistPage(queList: widget.quelist!),
                                ));
                          },
                          child: Murecho('反映されたイベントの一覧', 25),
                          style: MainColorButtonStyle(_width * 0.8, _height * 0.07),
                        ),
                      ),
                      SizedBox(height: _height * 0.01),
                      // あなたの順位表示エリア
                      Column(
                        children: [
                          Text('あなたの成績', style: TextStyle(fontFamily: 'Murecho', fontSize: 20)),
                          Text(
                            model.myRank == null ? '集計中...' : '${model.myRank}位 / ${model.yourPoint}点',
                            style: TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.bold, fontSize: 30),
                          ),
                        ],
                      ),
                      SizedBox(height: _height * 0.01),
                      // ランキング一覧
                      Consumer<RankModel>(builder: (context, model, child) {
                        final List<YourRankInfo>? yourrankinfo = model.yourrankinfo;
                        if (yourrankinfo == null) {
                          return CircularProgressIndicator();
                        }
                        if (yourrankinfo.isEmpty) {
                          return Text('ランキングデータがありません');
                        }

                        return ListView.builder(
                          physics: NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemCount: yourrankinfo.length,
                          itemBuilder: (context, index) {
                            final myref = yourrankinfo[index];
                            // 順位に応じた色の設定
                            Color rankColor = Colors.black;
                            double fontSize = 15;
                            if (myref.rank == 1) {
                              rankColor = Color.fromRGBO(190, 2, 255, 1);
                              fontSize = 25;
                            } else if (myref.rank == 2) {
                              rankColor = Color.fromRGBO(131, 6, 255, 1);
                              fontSize = 20;
                            } else if (myref.rank == 3) {
                              rankColor = Color.fromRGBO(36, 7, 255, 1);
                              fontSize = 20;
                            }

                            return ListTile(
                              title: TextButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      settings: RouteSettings(
                                        name: myref.id == model.uid ? '/MyHomePage' : '/PlayerHomePage',
                                      ),
                                      builder: (context) => myref.id == model.uid
                                          ? MyHomePage(pushId: widget.pushId)
                                          : PlayerHomePage(pushId: widget.pushId, id: myref.id, idList: []),
                                    ),
                                  );
                                },
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${myref.rank}. ${myref.name}',
                                        style: TextStyle(color: rankColor, fontFamily: 'Murecho', fontWeight: FontWeight.w500, fontSize: fontSize),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Text(
                                      '${myref.point}点',
                                      style: TextStyle(color: rankColor, fontFamily: 'Murecho', fontWeight: FontWeight.w500, fontSize: fontSize),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      })
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}