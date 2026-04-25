import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/rank/rank_make_qlist_page.dart';
import 'package:qganizer/rank/rank_qcheck_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';

class RankCheckPage extends StatefulWidget {
  RankCheckPage({
    required this.roomname,
    required this.roomid,
    required this.queList,
    required this.rankname,
    required this.rankpassword,
    required this.openmode,
    required this.openlimit,
    required this.playerPoint,
    required this.playerRank,
    required this.plan,
  });

  final String? roomname;
  final String? roomid;
  final Map queList;

  final String? rankname;
  final String? rankpassword;

  final String? openmode;
  final String? openlimit;
  final String? playerPoint;
  final String? playerRank;

  final String? plan;
  @override
  State<RankCheckPage> createState() => _RankCheckPageState();
}

class _RankCheckPageState extends State<RankCheckPage> {
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<RankCheckModel>(
      create: (_)=>RankCheckModel(
        roomname: widget.roomname,
        roomid: widget.roomid,
        queList: widget.queList,
        rankname: widget.rankname,
        rankpassword: widget.rankpassword,
        openmode: widget.openmode,
        openlimit: widget.openlimit,
        playerPoint: widget.playerPoint,
        playerRank: widget.playerRank,
        plan: widget.plan,
      ),
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Color.fromRGBO(190, 2, 255, 1),
          title: Text(
            textAlign: TextAlign.center,
            '内容の確認',
            style: TextStyle(
              fontFamily: 'Murecho',//カスタムフォント
              fontWeight: FontWeight.w400,
              fontSize: 20,
                color: Colors.white
            ),
          ),
          centerTitle: true,
        ),
        body:
        Consumer<RankCheckModel>(
            builder: (context, model, child) {
            return Stack(
              children: [
                SingleChildScrollView(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        SizedBox(
                          height: _height * 0.02,
                        ),
                        //テキスト　ランキングの種類
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Container(
                            width: double.infinity,
                            child: Text(
                              textAlign: TextAlign.left,
                              'ランキングの種類',
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 20,
                              ),
                            ),
                          ),
                        ),
                        //テキスト　キューランキング
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Container(
                            width: double.infinity,
                            child: Text(
                              textAlign: TextAlign.left,
                              '${widget.plan}',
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
                        //テキスト　計算されるキューの確認
                        Visibility(
                          visible: widget.plan == 'イベントランキング',
                          child: ElevatedButton(
                            onPressed:  () async {
                              await pushScreen<dynamic>(
                              context,
                              screen: RankMakeQlistPage(queList: widget.queList,),
                              withNavBar: false,
                              );
                            },
                            child: Murecho('計算するイベントの確認', 25),
                            style: MainColorButtonStyle(
                                _width * 0.95 , _height * 0.07),
                          ),
                        ),
                        SizedBox(
                          height: _height * 0.02,
                        ),
                        //テキスト　ランニングタイトル
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Container(
                            width: double.infinity,
                            child: Text(
                              textAlign: TextAlign.left,
                              'ランキングタイトル',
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
                              '${widget.rankname}',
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
                        // //テキスト　部屋の公開方法
                        // Padding(
                        //   padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        //   child: Container(
                        //     width: double.infinity,
                        //     child: Text(
                        //       textAlign: TextAlign.left,
                        //       'ランキングの発表方法',
                        //       style: TextStyle(
                        //         fontFamily: 'Murecho',//カスタムフォント
                        //         fontWeight: FontWeight.w400,
                        //         fontSize: 20,
                        //       ),
                        //     ),
                        //   ),
                        // ),
                        // //テキスト　一般公開
                        // Padding(
                        //   padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        //   child: Container(
                        //     width: double.infinity,
                        //     child: Text(
                        //       textAlign: TextAlign.center,
                        //       '${widget.openmode}',
                        //       style: TextStyle(
                        //         fontFamily: 'Murecho',//カスタムフォント
                        //         fontWeight: FontWeight.w400,
                        //         fontSize: 20,
                        //       ),
                        //     ),
                        //   ),
                        // ),
                        // SizedBox(
                        //   height: _height * 0.02,
                        // ),
                        // //テキスト　公開を制限する
                        // Visibility(
                        //   visible: widget.openlimit != '',
                        //   child: Column(
                        //     children: [
                        //       Padding(
                        //         padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        //         child: Container(
                        //           width: double.infinity,
                        //           child: Text(
                        //             textAlign: TextAlign.left,
                        //             '公開を制限する',
                        //             style: TextStyle(
                        //               fontFamily: 'Murecho',//カスタムフォント
                        //               fontWeight: FontWeight.w400,
                        //               fontSize: 20,
                        //             ),
                        //           ),
                        //         ),
                        //       ),
                        //       //テキスト　合言葉を入力
                        //       Padding(
                        //         padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        //         child: Container(
                        //           width: double.infinity,
                        //           child: Text(
                        //             textAlign: TextAlign.center,
                        //             widget.openlimit == 'allow' ?
                        //             '許可したプレイヤーのみ入室可' :
                        //             '合言葉を入力する',
                        //             style: TextStyle(
                        //               fontFamily: 'Murecho',//カスタムフォント
                        //               fontWeight: FontWeight.w400,
                        //               fontSize: 20,
                        //             ),
                        //           ),
                        //         ),
                        //       ),
                        //       SizedBox(
                        //         height: _height * 0.02,
                        //       ),
                        //     ],
                        //   ),
                        // ),
                        // //テキスト　合言葉
                        // Visibility(
                        //   visible: widget.openlimit == 'password',
                        //   child: Column(
                        //     children: [
                        //       Padding(
                        //         padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        //         child: Container(
                        //           width: double.infinity,
                        //           child: Text(
                        //             textAlign: TextAlign.left,
                        //             '合言葉',
                        //             style: TextStyle(
                        //               fontFamily: 'Murecho',//カスタムフォント
                        //               fontWeight: FontWeight.w400,
                        //               fontSize: 20,
                        //             ),
                        //           ),
                        //         ),
                        //       ),
                        //       //テキスト　合言葉を入力
                        //       Padding(
                        //         padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        //         child: Container(
                        //           width: double.infinity,
                        //           child: Text(
                        //             textAlign: TextAlign.center,
                        //             '${widget.rankpassword}',
                        //             style: TextStyle(
                        //               fontFamily: 'Murecho',//カスタムフォント
                        //               fontWeight: FontWeight.w400,
                        //               fontSize: 20,
                        //             ),
                        //           ),
                        //         ),
                        //       ),
                        //       SizedBox(
                        //         height: _height * 0.02,
                        //       ),
                        //     ],
                        //   ),
                        // ),
                        // //テキスト　参加者の得点公表
                        // Padding(
                        //   padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        //   child: Container(
                        //     width: double.infinity,
                        //     child: Text(
                        //       textAlign: TextAlign.left,
                        //       '参加者の得点公表',
                        //       style: TextStyle(
                        //         fontFamily: 'Murecho',//カスタムフォント
                        //         fontWeight: FontWeight.w400,
                        //         fontSize: 20,
                        //       ),
                        //     ),
                        //   ),
                        // ),
                        // //テキスト　非公開
                        // Padding(
                        //   padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        //   child: Container(
                        //     width: double.infinity,
                        //     child: Text(
                        //       textAlign: TextAlign.center,
                        //       '${widget.playerPoint}',
                        //       style: TextStyle(
                        //         fontFamily: 'Murecho',//カスタムフォント
                        //         fontWeight: FontWeight.w400,
                        //         fontSize: 20,
                        //       ),
                        //     ),
                        //   ),
                        // ),
                        // SizedBox(
                        //   height: _height * 0.02,
                        // ),
                        // //テキスト　参加者の順位公表
                        // Padding(
                        //   padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        //   child: Container(
                        //     width: double.infinity,
                        //     child: Text(
                        //       textAlign: TextAlign.left,
                        //       '参加者の順位公開',
                        //       style: TextStyle(
                        //         fontFamily: 'Murecho',//カスタムフォント
                        //         fontWeight: FontWeight.w400,
                        //         fontSize: 20,
                        //       ),
                        //     ),
                        //   ),
                        // ),
                        // //テキスト　非公開
                        // Padding(
                        //   padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        //   child: Container(
                        //     width: double.infinity,
                        //     child: Text(
                        //       textAlign: TextAlign.center,
                        //       '${widget.playerRank}',
                        //       style: TextStyle(
                        //         fontFamily: 'Murecho',//カスタムフォント
                        //         fontWeight: FontWeight.w400,
                        //         fontSize: 20,
                        //       ),
                        //     ),
                        //   ),
                        // ),
                        // SizedBox(
                        //   height: _height * 0.02,
                        // ),
                        SizedBox(
                          height: _height * 0.17,
                        ),
                      ],
                    ),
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
                                child: Murecho('発表する', 20)
                            ),
                            onPressed: ()async{
                              await showDialog<void>(
                                  context: context,
                                  builder: (_) {
                                    return RankMakeDialog(
                                      roomname: widget.roomname,
                                        roomid: widget.roomid,
                                        queList: widget.queList,
                                        rankname: widget.rankname,
                                        rankpassword: widget.rankpassword,
                                        openmode: widget.openmode,
                                        openlimit: widget.openlimit,
                                        playerPoint:widget.playerPoint,
                                        playerRank: widget.playerRank,
                                        plan: widget.plan);
                                  });
                            },
                            style: MainColorButtonStyle(_width * 0.45, _height * 0.07)
                        ),
                      ],
                    ),
                    SizedBox(height: _height * 0.05,)
                  ],
                ),
                if(model.isLoading)
                  Container(
                    color: Colors.black54,
                    child: Center(
                      child: CircularProgressIndicator(),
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