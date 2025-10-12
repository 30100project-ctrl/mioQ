import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/answer/owner/owner_answer_check_page.dart';
import 'package:qganizer/answer/owner/owner_answer_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';

class OwnerAnswerPage extends StatefulWidget {
  OwnerAnswerPage({
    required this.roomname,
    required this.openlimit,
    required this.title,
    required this.queCount,
    required this.myid,
    required this.roomid,
    required this.queid,
    required this.cancel,
    required this.myname,
  });
  String? roomname;
  String? openlimit;
  String? title;
  int? queCount;
  String? myid;
  String? roomid;
  String? queid;
  bool? cancel;
  String? myname;
  @override
  State<OwnerAnswerPage> createState() => _OwnerAnswerPageState(
    roomname: roomname,
    openlimit: openlimit,
    title:title,
    queCount: queCount,
    myid: myid,
    roomid: roomid,
    queid: queid,
    cancel:cancel,
    myname: myname,
  );
}

class _OwnerAnswerPageState extends State<OwnerAnswerPage> {
  _OwnerAnswerPageState({
    required this.roomname,
    required this.openlimit,
    required this.title,
    required this.queCount,
    required this.myid,
    required this.roomid,
    required this.queid,
    required this.cancel,
    required this.myname,
  });
  String? roomname;
  String? openlimit;
  String? title;
  int? queCount;
  String? myid;
  String? roomid;
  String? queid;
  String? myname;
  bool? cancel;
  final answerController = TextEditingController();
  int answerCount = 0;

  final checkFormKey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<OwnerAnswerModel>(
      create:(_) => OwnerAnswerModel(
        myid: myid!,
        roomid: roomid!,
        queid: queid!,)..fetchContentinfo(),
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Color.fromRGBO(36, 7, 255, 1),
          title: Text(
            textAlign: TextAlign.center,
            '正解を入力',
            style: TextStyle(
              fontFamily: 'Murecho',//カスタムフォント
              fontWeight: FontWeight.w400,
              fontSize: 20,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
        ),
        body: Consumer<OwnerAnswerModel>(
            builder: (context, model, child) {
            return Form(
              key: checkFormKey,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Expanded(
                      child: SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            children: [
                              ListView.builder(
                                  shrinkWrap: true,
                                  physics: NeverScrollableScrollPhysics(),
                                  itemCount: model.list.length,
                                  itemBuilder: (BuildContext context, int index) {
                                    var item = model.list[index];
                                    if(item['type'] == '選択問題'){
                                      return ListTile(
                                        title:Column(
                                          children: [
                                            SizedBox(
                                              height: _height * 0.02,
                                            ),
                                            //　テキスト　タイトル
                                            Text(
                                              textAlign: TextAlign.left,
                                              '${item['title']}',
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
                                                    textAlign: TextAlign.center,
                                                    '正解:\n${item['truePoint']}pt',
                                                    style: TextStyle(
                                                      fontFamily: 'Murecho',//カスタムフォント
                                                      fontWeight: FontWeight.w400,
                                                      fontSize: 20,
                                                    ),
                                                  ),
                                                  Expanded(child: SizedBox()),
                                                  //テキスト　不正解ポイント
                                                  Text(
                                                    textAlign: TextAlign.center,
                                                    '不正解:\n${item['falsePoint']}pt',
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
                                            //　リスト　番号　選択肢　ボックス
                                            ListView.builder(
                                              itemCount: item['contentList'].length,
                                              physics: NeverScrollableScrollPhysics(),
                                              scrollDirection: Axis.vertical,
                                              shrinkWrap: true,
                                              itemBuilder: (BuildContext context, int index){
                                                final items = item['contentList'].keys.elementAt(index);
                                                var itemBool = item['contentList'].values.elementAt(index);
                                                return Visibility(
                                                  visible: items != '消す',
                                                  child: ListTile(
                                                    title: Visibility(
                                                      visible: items != '未入力',
                                                      child: Row(
                                                        children: [
                                                          //テキスト　数字＋選択肢
                                                          Flexible(
                                                            child: Container(
                                                              width: _width * 0.9,
                                                              child: Text(
                                                                textAlign: TextAlign.left,
                                                                "$index" + " : " + '$items',
                                                                style: TextStyle(
                                                                  fontFamily: 'Murecho',//カスタムフォント
                                                                  fontWeight: FontWeight.w400,
                                                                  fontSize: 18,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                          //チェックボックス
                                                          FittedBox(
                                                            fit:BoxFit.fill,
                                                            child: IconButton(
                                                              alignment: Alignment.topLeft,
                                                              padding: EdgeInsets.zero,
                                                              onPressed: (){
                                                                setState(() {
                                                                  item['contentList'].updateAll((key, value) => false);
                                                                  if(item['guess'] == '' && itemBool == false){
                                                                      itemBool = true;
                                                                      item['contentList'].update(items, (value) => true);
                                                                      item['vote'] = index;
                                                                      item['guess'] = '$items';
                                                                      answerCount += 1;
                                                                  }else if(item['guess'] != '' && itemBool == true){
                                                                    item['contentList'].update(items, (value) => false);
                                                                    item['guess'] = '';
                                                                    item['vote'] = 0;
                                                                    answerCount -= 1;
                                                                  }else if(item['guess'] != '' && itemBool == false){
                                                                    item['contentList'].update(items, (value) => true);
                                                                    item['guess'] = '$items';
                                                                    item['vote'] = 1;
                                                                  }
                                                                });
                                                              },
                                                              icon:
                                                              itemBool == false ?
                                                              Icon(
                                                                Icons.check_box_outline_blank,
                                                                color: Colors.black26,
                                                                size: 50,
                                                              ) :
                                                              Icon(
                                                                Icons.check_box,
                                                                color: Color.fromRGBO(36, 7, 255, 1),
                                                                size: 50,
                                                              ) ,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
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
                                      );
                                    }else{
                                      return ListTile(
                                        title:
                                        Column(
                                          children: [
                                            Text(
                                              textAlign: TextAlign.left,
                                              '${item['title']}',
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
                                                    textAlign: TextAlign.center,
                                                    '正解:\n${item['truePoint']}pt',
                                                    style: TextStyle(
                                                      fontFamily: 'Murecho',//カスタムフォント
                                                      fontWeight: FontWeight.w400,
                                                      fontSize: 20,
                                                    ),
                                                  ),
                                                  Expanded(child: SizedBox()),
                                                  //テキスト　不正解ポイント
                                                  Text(
                                                    textAlign: TextAlign.center,
                                                    '不正解:\n${item['falsePoint']}pt',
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
                                            //テキスト　注意
                                            Text(
                                              textAlign: TextAlign.center,
                                              '注意:\n'
                                                  '${item['carful']}',
                                              style: TextStyle(
                                                fontFamily: 'Murecho',//カスタムフォント
                                                fontWeight: FontWeight.w400,
                                                fontSize: 20,
                                              ),
                                            ),
                                            SizedBox(
                                              height: _height * 0.02,
                                            ),
                                            //テキストフィールド　俺の名言を答えよ
                                            Column(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: <Widget>[
                                                SizedBox(
                                                  height: _height * 0.01,
                                                ),
                                                SizedBox(
                                                  width: _width * 0.95,
                                                  child: TextFormField(
                                                    validator:(text){
                                                      if(text!.length > 50){
                                                        return '文字数の上限を超えています';
                                                      }
                                                    },
                                                    maxLength: 50,
                                                    cursorColor:Color.fromRGBO(36, 7, 255, 1),
                                                    onChanged: (text){
                                                      setState(() {
                                                        item['guess'] = text;
                                                        if(item['guess'] == '' || item['guess'] == null){
                                                          item['guessBool'] = false;
                                                          answerCount -= 1;
                                                        }else if(item['guess'] != '' || item['guess'] != null){
                                                          if(item['guessBool'] == false){
                                                            item['guessBool'] = true;
                                                            answerCount += 1;
                                                          }else if(item['guessBool'] == true){
                                                          }
                                                        }
                                                      });
                                                    },
                                                    decoration: InputDecoration(
                                                      isDense: true,
                                                      contentPadding: EdgeInsets.symmetric(
                                                        horizontal: _width * 0.025,
                                                        vertical: _height * 0.025,
                                                      ),
                                                      focusedBorder: OutlineInputBorder(
                                                        borderSide: BorderSide(
                                                          color: Color.fromRGBO(36, 7, 255, 1),
                                                        ),
                                                      ),
                                                      hintText: '答えを50字以内で入力してください',
                                                      hintStyle: TextStyle(
                                                        color: Colors.black38,
                                                      ),
                                                      border: OutlineInputBorder(),
                                                    ),

                                                  ),
                                                ),
                                              ],
                                            ),
                                            SizedBox(
                                              height: _height * 0.02,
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
                                      );
                                    }
                                  }
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child:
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
                                  child: Murecho('確認する', 20)
                              ),
                              onPressed: widget.queCount != answerCount ? null :()async{
                                if(checkFormKey.currentState!.validate()){
                                  await Navigator.of(context).push(MaterialPageRoute(
                                    settings: RouteSettings(name: '/OwnerAnswerCheckPage'),
                                    builder: (context) => OwnerAnswerCheckPage(
                                      openlimit: openlimit,
                                      roomname: roomname,
                                      title:title,
                                      list: model.list,
                                      myid:myid,
                                      roomid: roomid,
                                      queid: queid,
                                      cancel:cancel,
                                      myname: myname,
                                    ),
                                  ));
                                }
                              },
                              style: BlueButtonStyle(_width * 0.45, _height * 0.07)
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
        ),
      ),
    );
  }
}