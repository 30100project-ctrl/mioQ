import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/answer/edit/answer_edit_model.dart';
import 'package:qganizer/answer/edit/answer_recheck_page.dart';
import 'package:qganizer/stock/stock_button_page.dart';

class AnswerEditPage extends StatefulWidget {
  AnswerEditPage({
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

  String? title;
  int? queCount;
  Timestamp? startTime;
  Timestamp? timeLimit;
  var list;
  String? myid;
  String? roomid;
  String? queid;
  bool? finhand;
  @override
  State<AnswerEditPage> createState() => _AnswerEditPageState(
    title: title,
    startTime: startTime,
    queCount: queCount,
    timeLimit: timeLimit,
    list: list,
    myid: myid,
    roomid: roomid,
    queid: queid,
    finhand: finhand,
  );
}

class _AnswerEditPageState extends State<AnswerEditPage> {
  // 二重遷移防止フラグ
  bool _isNavigating = false;

  _AnswerEditPageState({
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

  String? title;
  int? queCount;
  Timestamp? startTime;
  Timestamp? timeLimit;
  var list;
  String? myid;
  String? roomid;
  String? queid;
  final answerController = TextEditingController();
  bool? finhand;

  int editPoint = 0;

  final checkFormKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color.fromRGBO(36, 7, 255, 1),
        title: Text(
          '回答',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Murecho',
            fontWeight: FontWeight.w400,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: Form(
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
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: list.length,
                            itemBuilder: (BuildContext context, int index) {
                              var item = list[index];
                              if (item['type'] == '選択問題') {
                                return ChangeNotifierProvider<AnswerEditModel>(
                                  create: (_) => AnswerEditModel(
                                    myid: widget.myid,
                                    roomid: widget.roomid,
                                    queid: widget.queid,
                                    newGuess: '',
                                  )..fetchAnswer(item['id']),
                                  child: Consumer<AnswerEditModel>(
                                      builder: (context, model, child) {
                                        // 読み込み中・エラー時のガード（文字化け・クラッシュ防止）
                                        if (model.isLoading) return const Center(child: CircularProgressIndicator());

                                        return ListTile(
                                          title: Column(
                                            children: [
                                              SizedBox(height: _height * 0.02),
                                              Text(
                                                '${item['title']}',
                                                textAlign: TextAlign.left,
                                                softWrap: true, // 文字溢れ対策
                                                style: TextStyle(
                                                  fontFamily: 'Murecho',
                                                  fontWeight: FontWeight.w400,
                                                  fontSize: 20,
                                                ),
                                              ),
                                              SizedBox(height: _height * 0.02),
                                              Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                                child: Row(
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    Text(
                                                      '正解:\n${item['truePoint']}pt',
                                                      textAlign: TextAlign.center,
                                                      style: TextStyle(
                                                        fontFamily: 'Murecho',
                                                        fontWeight: FontWeight.w400,
                                                        fontSize: 20,
                                                      ),
                                                    ),
                                                    const Expanded(child: SizedBox()),
                                                    Text(
                                                      '不正解:\n${item['falsePoint']}pt',
                                                      textAlign: TextAlign.center,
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
                                                physics: const NeverScrollableScrollPhysics(),
                                                scrollDirection: Axis.vertical,
                                                shrinkWrap: true,
                                                itemBuilder: (BuildContext context, int index) {
                                                  final items = item['contentList'].keys.elementAt(index);
                                                  var itemBool = item['contentList'].values.elementAt(index);
                                                  if (items == model.newGuess) {
                                                    itemBool = true;
                                                    item['guess'] = model.newGuess;
                                                    if (item['type'] == '選択問題') {
                                                      item['vote'] = model.vote;
                                                      item['newVote'] = index;
                                                    }
                                                  } else {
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
                                                              child: SizedBox(
                                                                width: _width * 0.9,
                                                                child: Text(
                                                                  "$index" + " : " + '$items',
                                                                  textAlign: TextAlign.left,
                                                                  softWrap: true, // 文字溢れ対策
                                                                  style: TextStyle(
                                                                    fontFamily: 'Murecho',
                                                                    fontWeight: FontWeight.w400,
                                                                    fontSize: 18,
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                            IconButton(
                                                              onPressed: () {
                                                                setState(() {
                                                                  item['contentList'].updateAll((key, value) => false);
                                                                  if (itemBool == false) {
                                                                    if (item['guess'] != '') {
                                                                      item['contentList'].update(items, (value) => true);
                                                                      model.newGuess = '$items';
                                                                      item['guess'] = model.newGuess;
                                                                      item['newVote'] = index;
                                                                    } else {
                                                                      item['contentList'].update(items, (value) => true);
                                                                      model.newGuess = '$items';
                                                                      item['guess'] = model.newGuess;
                                                                      item['newVote'] = index;
                                                                      editPoint -= 1;
                                                                    }
                                                                  } else {
                                                                    item['contentList'].update(items, (value) => false);
                                                                    model.newGuess = '';
                                                                    item['guess'] = model.newGuess;
                                                                    item['newVote'] = 0;
                                                                    editPoint += 1;
                                                                  }
                                                                });
                                                              },
                                                              icon: itemBool == false
                                                                  ? const Icon(Icons.check_box_outline_blank, color: Colors.black26, size: 50)
                                                                  : const Icon(Icons.check_box, color: Color.fromRGBO(36, 7, 255, 1), size: 50),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),
                                              Divider(
                                                color: const Color.fromRGBO(36, 7, 255, 1),
                                                thickness: 2,
                                                height: _height * 0.02,
                                                indent: 20,
                                                endIndent: 20,
                                              ),
                                              SizedBox(height: _height * 0.02),
                                            ],
                                          ),
                                        );
                                      }),
                                );
                              } else {
                                return ChangeNotifierProvider<AnswerEditModel>(
                                  create: (_) => AnswerEditModel(
                                    myid: widget.myid,
                                    roomid: widget.roomid,
                                    queid: widget.queid,
                                    newGuess: '',
                                  )..fetchAnswer(item['id']),
                                  child: Consumer<AnswerEditModel>(builder: (context, model, child) {
                                    item['guess'] = model.guess;
                                    return ListTile(
                                      title: Column(
                                        children: [
                                          Text(
                                            '${item['title']}',
                                            textAlign: TextAlign.center,
                                            softWrap: true,
                                            style: TextStyle(
                                              fontFamily: 'Murecho',
                                              fontWeight: FontWeight.w400,
                                              fontSize: 20,
                                            ),
                                          ),
                                          SizedBox(height: _height * 0.02),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 35),
                                                child: Text(
                                                  '正解:\n${item['truePoint']}pt',
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    fontFamily: 'Murecho',
                                                    fontWeight: FontWeight.w400,
                                                    fontSize: 20,
                                                  ),
                                                ),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 35),
                                                child: Text(
                                                  '不正解:\n${item['falsePoint']}pt',
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    fontFamily: 'Murecho',
                                                    fontWeight: FontWeight.w400,
                                                    fontSize: 20,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: _height * 0.02),
                                          Text(
                                            '注意:\n${item['carful']}',
                                            textAlign: TextAlign.center,
                                            softWrap: true,
                                            style: TextStyle(
                                              fontFamily: 'Murecho',
                                              fontWeight: FontWeight.w400,
                                              fontSize: 20,
                                            ),
                                          ),
                                          SizedBox(height: _height * 0.02),
                                          Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: <Widget>[
                                              SizedBox(height: _height * 0.01),
                                              SizedBox(
                                                width: _width * 0.95,
                                                child: TextFormField(
                                                  maxLength: 50,
                                                  onChanged: (text) {
                                                    setState(() {
                                                      model.setGuess(text);
                                                      item['newGuess'] = model.newGuess;
                                                      if (item['newGuess'] == '' || item['newGuess'] == null) {
                                                        item['newGuessBool'] = true;
                                                        editPoint += 1;
                                                      } else if (item['newGuess'] != '' || item['newGuess'] != null) {
                                                        if (item['newGuessBool'] == true) {
                                                          item['newGuessBool'] = false;
                                                          editPoint -= 1;
                                                        }
                                                        if (text.length > 50) {
                                                          if (item['newGuessBool'] == false) {
                                                            item['newGuessBool'] = true;
                                                            editPoint += 1;
                                                          }
                                                        } else if (text.length <= 50) {
                                                          if (item['newGuessBool'] == true) {
                                                            item['newGuessBool'] = false;
                                                            editPoint -= 1;
                                                          }
                                                        }
                                                      }
                                                    });
                                                  },
                                                  cursorColor: const Color.fromRGBO(36, 7, 255, 1),
                                                  controller: model.guessController,
                                                  decoration: const InputDecoration(
                                                    isDense: true,
                                                    focusedBorder: OutlineInputBorder(
                                                      borderSide: BorderSide(color: Color.fromRGBO(36, 7, 255, 1)),
                                                    ),
                                                    hintText: '回答を入力してください',
                                                    hintStyle: TextStyle(color: Colors.black38),
                                                    border: OutlineInputBorder(),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: _height * 0.02),
                                          Divider(
                                            color: const Color.fromRGBO(36, 7, 255, 1),
                                            thickness: 2,
                                            height: _height * 0.02,
                                            indent: 20,
                                            endIndent: 20,
                                          ),
                                          SizedBox(height: _height * 0.02),
                                        ],
                                      ),
                                    );
                                  }),
                                );
                              }
                            }),
                      ],
                    ),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                        style: BlackButtonStyle(_width * 0.45, _height * 0.07),
                        onPressed: _isNavigating ? null : () {
                          Navigator.of(context).pop();
                        },
                        child: Align(
                            alignment: const Alignment(0, -0.2),
                            child: Murecho('キャンセル', 20))),
                    SizedBox(width: _width * 0.02),
                    ElevatedButton(
                        style: BlueButtonStyle(_width * 0.45, _height * 0.07),
                        // 連打防止ガード
                        onPressed: (editPoint != 0 || _isNavigating)
                            ? null
                            : () async {
                          setState(() => _isNavigating = true);
                          await Navigator.of(context).push(MaterialPageRoute(
                            settings: const RouteSettings(name: '/AnswerRecheckPage'),
                            builder: (context) => AnswerRecheckPage(
                              title: title,
                              startTime: startTime,
                              timeLimit: timeLimit,
                              list: list,
                              myid: myid,
                              roomid: roomid,
                              queid: queid,
                            ),
                          ));
                          if (mounted) setState(() => _isNavigating = false);
                        },
                        child: Align(
                            alignment: const Alignment(0, -0.2),
                            child: Murecho('確認する', 20))),
                  ],
                ),
              ),
              SizedBox(height: _height * 0.02),
            ],
          ),
        ),
      ),
    );
  }
}