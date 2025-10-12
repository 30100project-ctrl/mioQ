import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:qganizer/rank/rank_make_rule_page.dart';
import 'package:qganizer/stock/stock_button_page.dart';

class RankMakeRoomPage extends StatefulWidget {

  @override
  State<RankMakeRoomPage> createState() => _RankMakeRoomPageState();
}

class _RankMakeRoomPageState extends State<RankMakeRoomPage> {

  Map<String,bool> roomList = {
    'サカナクション部屋':false,
    'ヒカキン部屋':false,
    '第二グループ部屋':false,
  };

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color.fromRGBO(190, 2, 255, 1),
        automaticallyImplyLeading: false,
        title: Text(
          textAlign: TextAlign.center,
          'ランキングを作成する部屋の選択',
          style: TextStyle(
            fontFamily: 'Murecho',//カスタムフォント
            fontWeight: FontWeight.w400,
            fontSize: 20,
              color: Colors.white
          ),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            SizedBox(
              height: _height * 0.02,
            ),
            //リスト　計算に含めるキューの選択
            Expanded(
              child: SingleChildScrollView(
                child: ListView.builder(
                  scrollDirection: Axis.vertical,
                  shrinkWrap: true,
                  itemBuilder: (BuildContext context, int index){
                    final item = roomList[index];
                    var key = roomList.keys.elementAt(index);
                    return ListTile(
                      title:
                      //イベント　計算に含めるキュー
                      Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              //アイコンの円
                              Column(
                                children: [
                                  Container(
                                    width: 65,
                                    height: 65,
                                    decoration: BoxDecoration(
                                      color: Colors.blue,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  SizedBox(
                                    height: _height * 0.03,
                                  ),
                                ],
                              ),
                              SizedBox(
                                width: _width * 0.02,
                              ),
                              //イベント内容
                              Expanded(
                                child: SizedBox(
                                  width: _width * 0.75,
                                  child: ElevatedButton(
                                    child:Align(
                                      alignment: Alignment.center,
                                      child: Padding(
                                        padding:  EdgeInsets.symmetric(vertical: 20.0),
                                        child: Text(
                                          textAlign: TextAlign.left,
                                          '$key',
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
                                        roomList[key] = !roomList[key]!;
                                      });
                                    },
                                    style: ElevatedButton.styleFrom(
                                      elevation: 9,
                                      side: BorderSide(
                                          color:
                                          roomList[key] == false ?
                                          Colors.black26 :
                                          Color.fromRGBO(131, 6, 255, 1),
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
                              ),
                            ],
                          ),
                          SizedBox(
                            height: _height * 0.02,
                          ),
                        ],
                      ),
                    );
                  },
                  itemCount: roomList.length,
                ),
              ),
            ),
            SizedBox(
              height: _height * 0.02,
            ),
            //ボタン　戻る　次へ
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
                      onPressed: () async {
                        await Navigator.push(
                            context,
                            MaterialPageRoute(
                              settings: RouteSettings(name: '/RankMakeRulePage'),
                              builder: (BuildContext context) =>
                                  RankMakeRulePage(
                                    roomname: '',
                                    queList: {},rankplan: '', roomid: '',),
                            )
                        );
                      },
                      style: MainColorButtonStyle(_width * 0.45, _height * 0.07)
                  ),
                ],
              ),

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