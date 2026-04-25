import 'package:flutter/material.dart';
import 'package:qganizer/que/make/que_make_edit_page.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';

class QueMakeQcheckPage extends StatefulWidget {

  QueMakeQcheckPage({
    required this.queList,
});
  List<Map<String, dynamic>> queList;

  @override
  State<QueMakeQcheckPage> createState() => _QueMakeQcheckPageState(
    queList: queList,
  );
}

class _QueMakeQcheckPageState extends State<QueMakeQcheckPage> {

  _QueMakeQcheckPageState({
    required this.queList,
  });
  List<Map<String, dynamic>> queList;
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
          'クイズ一覧',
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
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: queList.length,
                  itemBuilder: (BuildContext context, int index) {
                    var item = queList[index];
                    if(item['type'] == '選択問題'){
                      return ListTile(
                        title:Column(
                          children: [
                            QMakeSelectEvent(
                              title: item['title'],
                              truePoint: item['truePoint'],
                              falsePoint: item['falsePoint'],
                              contentList: item['wordList'],
                              answer: item['answer'],
                            ),
                            Row(
                              children: [
                                SizedBox(
                                  width: _width * 0.02,
                                ),
                                ElevatedButton(
                                  child:Align(
                                    alignment: Alignment(0, -0.2),
                                    child: Text(
                                      textAlign: TextAlign.center,
                                      '削除',
                                      style: TextStyle(
                                        fontFamily: 'Murecho',//カスタムフォント
                                        fontWeight: FontWeight.w700,
                                        fontSize: 20,
                                      ),
                                    ),
                                  ),
                                  onPressed:(){
                                    setState(() {
                                      queList.removeAt(index);
                                    });
                                  },
                                  style: ElevatedButton.styleFrom(
                                    fixedSize: Size(
                                      _width * 0.35,
                                      _height * 0.05,
                                    ),
                                    elevation: 9,
                                    foregroundColor: Colors.white, // 文字色変更
                                    backgroundColor: Colors.red,// 背景色変更
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15), // 角丸設定
                                    ),
                                  ),
                                ),
                                Expanded(child: SizedBox()
                                ),
                                ElevatedButton(
                                  child:Align(
                                    alignment: Alignment(0, -0.2),
                                    child: Text(
                                      textAlign: TextAlign.center,
                                      '編集',
                                      style: TextStyle(
                                        fontFamily: 'Murecho',//カスタムフォント
                                        fontWeight: FontWeight.w700,
                                        fontSize: 20,
                                      ),
                                    ),
                                  ),
                                  onPressed:()async {
                                    var result = item['wordList'].join(',');
                                    final Map<String , dynamic> added = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>QueMakeeditPage(
                                            count: item['count'],
                                            backup: item,
                                            title: item['title'],
                                            type: item['type'],
                                            wordList: result,
                                            truePoint: item['truePoint'],
                                            falsePoint: item['falsePoint'],
                                            carful: '',
                                            answer: item['answer']),
                                        fullscreenDialog: true,
                                      ),
                                    );
                                    setState(() {
                                      queList.removeAt(index);
                                    });
                                    if (added != null){
                                      queList.add(added);
                                      setState(() {
                                      });
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    fixedSize: Size(
                                      _width * 0.35,
                                      _height * 0.05,
                                    ),
                                    elevation: 9,
                                    foregroundColor: Colors.white, // 文字色変更
                                    backgroundColor: Color.fromRGBO(36, 7, 255, 1), // 背景色変更
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15), // 角丸設定
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: _width * 0.02,
                                ),
                              ],
                            ),
                            SizedBox(
                              height: _height * 0.02,
                            ),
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
                      );
                    }else{
                      return ListTile(
                        title:
                        Column(
                          children: [
                            QMakeWordEvent(
                              count: item['count'],
                              title: item['title'],
                              truePoint: item['truePoint'],
                              falsePoint: item['falsePoint'],
                              careful: item['carful'],
                              answer: item['answer'],
                            ),
                            Row(
                              children: [
                                SizedBox(
                                  width: _width * 0.02,
                                ),
                                ElevatedButton(
                                  child:Align(
                                    alignment: Alignment(0, -0.2),
                                    child: Text(
                                      textAlign: TextAlign.center,
                                      '削除',
                                      style: TextStyle(
                                        fontFamily: 'Murecho',//カスタムフォント
                                        fontWeight: FontWeight.w700,
                                        fontSize: 20,
                                      ),
                                    ),
                                  ),
                                  onPressed:(){
                                    setState(() {
                                      queList.removeAt(index);
                                    });
                                  },
                                  style: ElevatedButton.styleFrom(
                                    fixedSize: Size(
                                      _width * 0.35,
                                      _height * 0.05,
                                    ),
                                    elevation: 9,
                                    foregroundColor: Colors.white, // 文字色変更
                                    backgroundColor: Colors.red,// 背景色変更
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15), // 角丸設定
                                    ),
                                  ),
                                ),
                                Expanded(child: SizedBox()
                                ),
                                ElevatedButton(
                                  child:Align(
                                    alignment: Alignment(0, -0.2),
                                    child: Text(
                                      textAlign: TextAlign.center,
                                      '編集',
                                      style: TextStyle(
                                        fontFamily: 'Murecho',//カスタムフォント
                                        fontWeight: FontWeight.w700,
                                        fontSize: 20,
                                      ),
                                    ),
                                  ),
                                  onPressed:()async {
                                    var result = '未入力';
                                    final Map<String , dynamic> added = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>QueMakeeditPage(
                                            count:item['count'],
                                            backup:item,
                                            title: item['title'],
                                            type: item['type'],
                                            wordList: result,
                                            truePoint: item['truePoint'],
                                            falsePoint: item['falsePoint'],
                                            carful: item['carful'],
                                            answer: item['answer']),
                                        fullscreenDialog: true,
                                      ),
                                    );
                                    setState(() {
                                      queList.removeAt(index);
                                    });
                                    if (added != null){
                                      queList.add(added);
                                      final snackBar = SnackBar(
                                        backgroundColor: Colors.green,
                                        content: Text('クイズを追加しました'),
                                      );
                                      ScaffoldMessenger.of(context).showSnackBar(snackBar);
                                      setState(() {

                                      });
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    fixedSize: Size(
                                      _width * 0.35,
                                      _height * 0.05,
                                    ),
                                    elevation: 9,
                                    foregroundColor: Colors.white, // 文字色変更
                                    backgroundColor: Color.fromRGBO(36, 7, 255, 1), // 背景色変更
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15), // 角丸設定
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: _width * 0.02,
                                ),
                              ],
                            ),
                            SizedBox(
                              height: _height * 0.02,
                            ),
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
                      );
                    }
                  }
              ),
              //ボタン、戻る　問題を編集
              ElevatedButton(
                  child:Align(
                      alignment: Alignment(0, -0.2),
                      child: Murecho('戻る', 20)
                  ),
                  onPressed: ()async{
                    Navigator.of(context).pop(queList);
                  },
                  style: BlackButtonStyle(_width * 0.95 , _height * 0.07)
              ),
            ],
          ),
        ),
      ),
    );
  }
}