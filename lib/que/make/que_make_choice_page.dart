
import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:qganizer/que/make/que_make_content_page.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';

class QueMakeChoicePage extends StatefulWidget {
  QueMakeChoicePage({
    required this.openlimit,
});
  String? openlimit;

  @override
  State<QueMakeChoicePage> createState() => _QueMakeChoicePageState();
}

class _QueMakeChoicePageState extends State<QueMakeChoicePage> {
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Color.fromRGBO(36, 7, 255, 1),
        title: Text(
          textAlign: TextAlign.center,
          'イベントを作成するルームの選択',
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
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    RoomChoiceEvent(
                        plan: 'リミットプラン',
                        qcount: '35',
                        title: '世界征服をする',
                        explain: '中村水音が世界征服をするまでのお話',
                        mode: 'lock',
                        routemake:
                         '/QueMakeContentPage',
                        routego: QueMakeContentPage(
                          pushId: 1,
                          queLimit: 0,
                          queCount: 0,
                          roomname: '',
                          queList: [], icon: '', id: '',
                          openlimit:widget.openlimit,
                        ),
                    ),
                    RoomChoiceEvent(
                      plan: 'リミットプラン',
                      qcount: '35',
                      title: '世界征服をする',
                      explain: '中村水音が世界征服をするまでのお話',
                      mode: 'lock',
                      routemake:
                      '',
                      routego: null,
                    ),
                    RoomChoiceEvent(
                      plan: 'スプレッドプラン',
                      qcount: '',
                      title: '寿司の値段を当てる',
                      explain: '中村水音が食べた寿司はいくらだったのクイズ',
                      mode: 'all',
                      routemake:
                      '',
                      routego: null,
                    ),
                  ],
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                    child:Align(
                        alignment: Alignment(0, -0.2),
                        child: Murecho('キャンセル', 20)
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
                        child: Murecho('ルームに作成', 20)
                    ),
                    onPressed: () async {
                      await pushScreen<dynamic>(
                      context,
                      screen: QueMakeContentPage(
                        pushId: 1,
                        queLimit: 0,
                        queCount: 0,
                        roomname: '',
                        queList: [], icon: '', id: '', openlimit: widget.openlimit,
                      ),
                      withNavBar: false,
                      );
                    },
                    style: BlueButtonStyle(_width * 0.45, _height * 0.07)
                ),
              ],
            ),

          ],
        ),
      ),
    );
  }
}