import 'package:flutter/material.dart';
import 'package:qganizer/stock/stock_button_page.dart';

class RankMakeQlistPage extends StatefulWidget {
  RankMakeQlistPage({
    required this.queList,
});
  final Map queList;

  @override
  State<RankMakeQlistPage> createState() => _RankMakeQlistPageState();
}

class _RankMakeQlistPageState extends State<RankMakeQlistPage> {

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color.fromRGBO(190, 2, 255, 1),

        title: Text(
          textAlign: TextAlign.center,
          '計算に含める問題の一覧',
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
        child:
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: ListView.builder(
                  scrollDirection: Axis.vertical,
                  shrinkWrap: true,
                  itemBuilder: (BuildContext context, int index){
                    var key = widget.queList.keys.elementAt(index);
                    var value = widget.queList.values.elementAt(index);
                    return ListTile(
                      title:
                      //イベント　計算に含めるキュー
                      Column(
                        children: [
                          //イベント内容
                          SizedBox(
                            width: _width * 0.95,
                            child: Container(
                              child:Align(
                                alignment: Alignment.center,
                                child: Padding(
                                  padding:  EdgeInsets.all(10),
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
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Color.fromRGBO(190, 2, 255, 1),
                                  width: 3,
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                          ),
                          SizedBox(
                            height: _height * 0.02,
                          ),
                        ],
                      ),
                    );
                  },
                  itemCount: widget.queList.length,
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