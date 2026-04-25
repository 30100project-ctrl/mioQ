import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/answer/edit/answer_owner_edit_model.dart';
import 'package:qganizer/answer/edit/answer_owner_recheck_page.dart';
import 'package:qganizer/stock/stock_button_page.dart';

// ★★★★★【最終・完全・決定版修正】★★★★★
// 1. StatefulWidgetのクラス定義をFlutterの正しい作法に修正
class AnswerOwnerEditPage extends StatefulWidget {
  // コンストラクタは`const`にし、keyを受け取る
  const AnswerOwnerEditPage({
    super.key,
    required this.title,
    required this.queCount,
    required this.startTime,
    required this.timeLimit,
    required this.list,
    required this.myid,
    required this.roomid,
    required this.queid,
    required this.finhand,
  });

  // フィールドはすべて `final` にする
  final String? title;
  final int? queCount;
  final Timestamp? startTime;
  final Timestamp? timeLimit;
  final dynamic list;
  final String? myid;
  final String? roomid;
  final String? queid;
  final bool? finhand;

  @override
  // `createState`は引数を取らず、シンプルにStateオブジェクトを返す
  State<AnswerOwnerEditPage> createState() => _AnswerOwnerEditPageState();
}

// ★★★★★【最終・完全・決定版修正】★★★★★
// 2. Stateクラスの定義をFlutterの正しい作法に修正
class _AnswerOwnerEditPageState extends State<AnswerOwnerEditPage> {
  // Stateクラスはコンストラクタを持たず、重複するフィールドも持たない

  final answerController = TextEditingController();
  int editPoint = 0;
  final checkFormKey = GlobalKey<FormState>();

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
          '回答',
          style: TextStyle(
            fontFamily: 'Murecho',//カスタムフォント
            fontWeight: FontWeight.w400,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: Form(
        child: Center(
          key: checkFormKey,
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
                            // Stateクラスからは `widget.` を使ってStatefulWidgetのデータにアクセスする
                            itemCount: widget.list.length,
                            itemBuilder: (BuildContext context, int index) {
                              var item = widget.list[index];
                              if(item['type'] == '選択問題'){
                                return ChangeNotifierProvider<AnswerOwnerEditModel>(
                                  create: (_) => AnswerOwnerEditModel(
                                    myid: widget.myid,
                                    roomid:widget.roomid,
                                    queid:widget.queid,
                                    newGuess: '',
                                  )..fetchAnswer(item['id']),
                                  child: Consumer<AnswerOwnerEditModel>(
                                      builder: (context, model, child) {
                                        return ListTile(
                                          title:Column(
                                            children: [
                                              SizedBox(
                                                height: _height * 0.02,
                                              ),
                                              Text(
                                                textAlign: TextAlign.left,
                                                '${item['title']}',
                                                style: TextStyle(
                                                  fontFamily: 'Murecho',
                                                  fontWeight: FontWeight.w400,
                                                  fontSize: 20,
                                                ),
                                              ),
                                              SizedBox(
                                                height: _height * 0.02,
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                                child: Row(
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    Text(
                                                      textAlign: TextAlign.center,
                                                      '正解:\n${item['truePoint']}pt',
                                                      style: TextStyle(
                                                        fontFamily: 'Murecho',
                                                        fontWeight: FontWeight.w400,
                                                        fontSize: 20,
                                                      ),
                                                    ),
                                                    Expanded(child: SizedBox()),
                                                    Text(
                                                      textAlign: TextAlign.center,
                                                      '不正解:\n${item['falsePoint']}pt',
                                                      style: TextStyle(
                                                        fontFamily: 'Murecho',
                                                        fontWeight: FontWeight.w400,
                                                        fontSize: 20,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              ListView.builder(
                                                itemCount: item['contentList'].length,
                                                physics: NeverScrollableScrollPhysics(),
                                                scrollDirection: Axis.vertical,
                                                shrinkWrap: true,
                                                itemBuilder: (BuildContext context, int index){
                                                  final items = item['contentList'].keys.elementAt(index);
                                                  var itemBool = item['contentList'].values.elementAt(index);
                                                  if(items == model.newGuess){
                                                    itemBool = true;
                                                    item['guess'] = model.newGuess;
                                                    if(item['type'] == '選択問題'){
                                                      item['vote'] = model.vote;
                                                      item['newVote'] = index;
                                                    }
                                                  }else{
                                                    itemBool = false;
                                                  }
                                                  return Visibility(
                                                    visible: items != '消す',
                                                    child: ListTile(
                                                      title: Visibility(
                                                        visible: items != '未入力',
                                                        child: Row(
                                                          children: [
                                                            Flexible(
                                                              child: Container(
                                                                width: _width * 0.9,
                                                                child: Text(
                                                                  textAlign: TextAlign.left,
                                                                  "$index" + " : " + '$items',
                                                                  style: TextStyle(
                                                                    fontFamily: 'Murecho',
                                                                    fontWeight: FontWeight.w400,
                                                                    fontSize: 18,
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                            FittedBox(
                                                              fit:BoxFit.fill,
                                                              child: IconButton(
                                                                alignment: Alignment.topLeft,
                                                                padding: EdgeInsets.zero,
                                                                onPressed: (){
                                                                  setState(() {
                                                                    item['contentList'].updateAll((key, value) => false);
                                                                    if(itemBool == false){
                                                                      if(item['guess'] != ''){
                                                                        item['contentList'].update(items, (value) => true);
                                                                        model.newGuess =  '$items';
                                                                        item['guess'] = model.newGuess;
                                                                        item['newVote'] = index;
                                                                      }else{
                                                                        item['contentList'].update(items, (value) => true);
                                                                        model.newGuess =  '$items';
                                                                        item['guess'] = model.newGuess;
                                                                        item['newVote'] = index;
                                                                        editPoint -= 1;
                                                                      }
                                                                    }else{
                                                                      item['contentList'].update(items, (value) => false);
                                                                      model.newGuess =  '';
                                                                      item['guess'] = model.newGuess;
                                                                      item['newVote'] = 0;
                                                                      editPoint += 1;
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
                                  ),
                                );
                              }else{
                                return ChangeNotifierProvider<AnswerOwnerEditModel>(
                                  create: (_) => AnswerOwnerEditModel(
                                      myid: widget.myid,
                                      roomid:widget.roomid,
                                      queid:widget.queid, newGuess: '')..fetchAnswer(item['id']),
                                  child: Consumer<AnswerOwnerEditModel>(
                                      builder: (context, model, child) {
                                        item['guess'] = model.guess;
                                        return ListTile(
                                          title:
                                          Column(
                                            children: [
                                              Text(
                                                textAlign: TextAlign.center,
                                                '${item['title']}',
                                                style: TextStyle(
                                                  fontFamily: 'Murecho',
                                                  fontWeight: FontWeight.w400,
                                                  fontSize: 20,
                                                ),
                                              ),
                                              SizedBox(
                                                height: _height * 0.02,
                                              ),
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Padding(
                                                    padding: EdgeInsets.symmetric(horizontal: 35),
                                                    child: Container(
                                                      child: Text(
                                                        textAlign: TextAlign.center,
                                                        '正解:\n${item['truePoint']}pt',
                                                        style: TextStyle(
                                                          fontFamily: 'Murecho',
                                                          fontWeight: FontWeight.w400,
                                                          fontSize: 20,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding: EdgeInsets.symmetric(horizontal: 35),
                                                    child: Container(
                                                      child: Text(
                                                        textAlign: TextAlign.center,
                                                        '不正解:\n${item['falsePoint']}pt',
                                                        style: TextStyle(
                                                          fontFamily: 'Murecho',
                                                          fontWeight: FontWeight.w400,
                                                          fontSize: 20,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              SizedBox(
                                                height: _height * 0.02,
                                              ),
                                              Text(
                                                textAlign: TextAlign.center,
                                                '注意:\n'
                                                    '${item['carful']}',
                                                style: TextStyle(
                                                  fontFamily: 'Murecho',
                                                  fontWeight: FontWeight.w400,
                                                  fontSize: 20,
                                                ),
                                              ),
                                              SizedBox(
                                                height: _height * 0.02,
                                              ),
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
                                                      },
                                                      maxLength: 50,
                                                      onChanged: (text){
                                                        setState(() {
                                                          model.setGuess(text);
                                                          item['newGuess'] = model.newGuess;
                                                          if(item['newGuess'] == '' || item['newGuess'] == null){
                                                            item['newGuessBool'] = true;
                                                            editPoint += 1;
                                                          }else if(item['newGuess'] != '' ||
                                                              item['newGuess'] != null ){
                                                            if(item['newGuessBool'] == true){
                                                              item['newGuessBool'] = false;
                                                              editPoint -= 1;
                                                            }else if(item['newGuessBool'] == false){
                                                            }

                                                            if(text.length > 50){
                                                              if(item['newGuessBool'] == false){
                                                                item['newGuessBool'] = true;
                                                                editPoint += 1;
                                                              }
                                                            }else if(text.length <= 50){
                                                              if(item['newGuessBool'] == true){
                                                                item['newGuessBool'] = false;
                                                                editPoint -= 1;
                                                              }
                                                            }
                                                          }
                                                        });
                                                      },
                                                      cursorColor:Color.fromRGBO(36, 7, 255, 1),
                                                      controller: model.guessController,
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
                                                        hintText: 'イベントを入力してください',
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
                        onPressed: editPoint != 0? null :()async{
                          // このページの作り方が間違っていたため、Providerを二重に提供する必要はない
                          Navigator.of(context).push(MaterialPageRoute(
                            settings: RouteSettings(name: '/AnswerOwnerRecheckPage'),
                            builder: (context) => AnswerOwnerRecheckPage(
                              // `widget.` を使ってアクセス
                              title: widget.title,
                              startTime: widget.startTime,
                              timeLimit: widget.timeLimit,
                              list: widget.list,
                              myid: widget.myid,
                              roomid: widget.roomid,
                              queid: widget.queid,
                            ),
                          ));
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
      ),
    );
  }
}