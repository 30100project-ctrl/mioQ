import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/domain/queinfo.dart';
import 'package:qganizer/rank/rank_make_que_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';

class RankMakeQuePage extends StatefulWidget {
  RankMakeQuePage({
    required this.roomname,
    required this.openlimit,
    required this.roomid,
    required this.rankplan,
});

  final String? roomname;
  final String? openlimit;
  final String? roomid;
  final String? rankplan;
  @override
  State<RankMakeQuePage> createState() => _RankMakeQuePageState();
}

class _RankMakeQuePageState extends State<RankMakeQuePage> {

  Map queList = {};

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<RankMakeQueModel>(
      create: (_) => RankMakeQueModel(roomid: widget.roomid)..fetchQueList(),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color.fromRGBO(190, 2, 255, 1),
          automaticallyImplyLeading: false,
          title: Text(
            textAlign: TextAlign.center,
            '計算に含めるイベントの選択',
            style: TextStyle(
              fontFamily: 'Murecho',//カスタムフォント
              fontWeight: FontWeight.w400,
              fontSize: 20,
                color: Colors.white
            ),
          ),
          centerTitle: true,
        ),
        body: Stack(
          children: [
            SingleChildScrollView(
              child: Consumer<RankMakeQueModel>(
                  builder: (context, model, child) {
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: <Widget>[
                      SizedBox(
                        height: _height * 0.02,
                      ),
                      //リスト　計算に含めるキューの選択
                      ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: model.list.length,
                          itemBuilder: (BuildContext context, int index) {
                            var item = model.list[index];
                            if (model.list.isEmpty){
                              return Container(
                                  alignment: Alignment.center,
                                  child: Text(
                                      textAlign: TextAlign.center,
                                      'ランキングを作成可能なイベントが\nありません。'
                                          '\nFinのイベントがある場合、\n正解が発表されているかを'
                                          '\n確認してください。'));
                            }
                            return ListTile(
                              title:
                              //イベント　計算に含めるキュー
                              Column(
                                children: [
                                  SizedBox(
                                    width: _width * 0.75,
                                    child: ElevatedButton(
                                      child:Align(
                                        alignment: Alignment.center,
                                        child: Padding(
                                          padding:  EdgeInsets.symmetric(vertical: 20.0),
                                          child: Text(
                                            textAlign: TextAlign.left,
                                            '${item['title']}',
                                            style: TextStyle(
                                              fontFamily: 'Murecho',//カスタムフォント
                                              fontWeight: FontWeight.w400,
                                              fontSize: 20,
                                            ),
                                          ),
                                        ),
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          if(item['trueOrFalse'] == false){
                                            item['trueOrFalse'] = true;
                                            queList.addAll({
                                              item['title'] : item['id'],
                                            });
                                          }else{
                                            item['trueOrFalse'] = false;
                                            queList.remove(item['title']);
                                          }
                                        });
                                      },
                                      style: ElevatedButton.styleFrom(
                                        elevation: 9,
                                        side: BorderSide(
                                            color:
                                            item['trueOrFalse'] == true ?
                                            Color.fromRGBO(36, 7, 255, 1):
                                            Colors.black38,
                                            width: 5
                                        ),
                                        foregroundColor: Colors.black, // 文字色変更
                                        backgroundColor: Colors.white, // 背景色変更
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(15), // 角丸設定
                                        ),
                                      ),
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
                      Visibility(
                        visible:model.dataCount != model.list.length && model.list.isNotEmpty,
                        child: Column(
                          children: [
                            TextButton(
                              onPressed:(){
                                setState(() {
                                  model.fetchReQueList();
                                });
                              },
                              child: Text(
                                textAlign: TextAlign.center,
                                'さらに読み込む',
                                style: TextStyle(
                                  fontFamily: 'Murecho',//カスタムフォント
                                  fontWeight: FontWeight.w400,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                            SizedBox(
                              height: _height * 0.02,
                            )
                          ],
                        ),
                      ),
                      SizedBox(
                        height: _height * 0.1,
                      ),
                      //ボタン　戻る　次へ

                    ],
                  );
                }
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
                            child: Murecho('次へ', 20)
                        ),
                        onPressed:queList == null || queList.isEmpty ? null : () async {
                          await showDialog<void>(
                              context: context,
                              builder: (_) {
                                return RankTitleDialog(
                                  roomname: widget.roomname,
                                  openlimit: widget.openlimit,
                                  queList:queList,
                                  rankplan: widget.rankplan,
                                  roomid: widget.roomid,
                                );
                              });
                        },
                        style: MainColorButtonStyle(_width * 0.45, _height * 0.07)
                    ),
                  ],
                ),
                SizedBox(height: _height * 0.05,)
              ],
            ),
          ],
        ),
      ),
    );
  }
}