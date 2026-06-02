import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/answer/edit/answer_owner_edit_model.dart';
import 'package:qganizer/answer/edit/answer_owner_recheck_page.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';

class AnswerOwnerEditPage extends StatefulWidget {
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
  State<AnswerOwnerEditPage> createState() => _AnswerOwnerEditPageState();
}

class _AnswerOwnerEditPageState extends State<AnswerOwnerEditPage> {
  // 二重遷移防止フラグ
  bool _isNavigating = false;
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
        title: const Text(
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
                            itemCount: widget.list.length,
                            itemBuilder: (BuildContext context, int index) {
                              var item = widget.list[index];
                              if (item['type'] == '選択問題') {
                                return OwnerEditSelectItem(
                                  item: item,
                                  widget: widget,
                                  onChanged: () => setState(() {}),
                                  onEditPointChanged: (val) => editPoint += val,
                                );
                              } else {
                                return OwnerEditWordItem(
                                  item: item,
                                  widget: widget,
                                  onChanged: () => setState(() {}),
                                  onEditPointChanged: (val) => editPoint += val,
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
                        onPressed: (editPoint != 0 || _isNavigating)
                            ? null
                            : () async {
                          setState(() => _isNavigating = true);
                          await Navigator.of(context).push(MaterialPageRoute(
                            settings: const RouteSettings(name: '/AnswerOwnerRecheckPage'),
                            builder: (context) => AnswerOwnerRecheckPage(
                              title: widget.title,
                              startTime: widget.startTime,
                              timeLimit: widget.timeLimit,
                              list: widget.list,
                              myid: widget.myid,
                              roomid: widget.roomid,
                              queid: widget.queid,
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

// --- 選択問題コンポーネント ---
class OwnerEditSelectItem extends StatelessWidget {
  const OwnerEditSelectItem({
    super.key,
    required this.item,
    required this.widget,
    required this.onChanged,
    required this.onEditPointChanged,
  });

  final dynamic item;
  final AnswerOwnerEditPage widget;
  final VoidCallback onChanged;
  final Function(int) onEditPointChanged;

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    return ChangeNotifierProvider<AnswerOwnerEditModel>(
      create: (_) => AnswerOwnerEditModel(
        myid: widget.myid,
        roomid: widget.roomid,
        queid: widget.queid,
        newGuess: '',
      )..fetchAnswer(item['id']),
      child: Consumer<AnswerOwnerEditModel>(
        builder: (context, model, child) {
          if (model.isLoading) return const Center(child: CircularProgressIndicator());
          if (model.status == FetchStatus.error) {
            return Center(child: TextButton(onPressed: () => model.retry(item['id']), child: const Text("再読み込み")));
          }

          return ListTile(
            title: Column(
              children: [
                SizedBox(height: _height * 0.02),
                Text(
                  '${item['title']}',
                  textAlign: TextAlign.left,
                  softWrap: true,
                  style: const TextStyle(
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
                        style: const TextStyle(
                          fontFamily: 'Murecho',
                          fontWeight: FontWeight.w400,
                          fontSize: 20,
                        ),
                      ),
                      const Expanded(child: SizedBox()),
                      Text(
                        '不正解:\n${item['falsePoint']}pt',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Murecho',
                          fontWeight: FontWeight.w400,
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),
                ),
                // ★空間を復元
                SizedBox(height: _height * 0.02),
                ListView.builder(
                  itemCount: item['contentList'].length,
                  physics: const NeverScrollableScrollPhysics(),
                  scrollDirection: Axis.vertical,
                  shrinkWrap: true,
                  itemBuilder: (BuildContext context, int index) {
                    final key = item['contentList'].keys.elementAt(index);
                    if (index == 0 || key == '消す' || key == '未入力') return const SizedBox.shrink();

                    var itemBool = item['contentList'].values.elementAt(index);
                    if (key == model.newGuess) {
                      itemBool = true;
                      item['guess'] = model.newGuess;
                      item['vote'] = model.vote;
                      item['newVote'] = index;
                    } else {
                      itemBool = false;
                    }

                    return ListTile(
                      title: Row(
                        children: [
                          Flexible(
                            child: SizedBox(
                              width: _width * 0.9,
                              child: Text(
                                "$index" + " : " + '$key',
                                textAlign: TextAlign.left,
                                softWrap: true,
                                style: const TextStyle(
                                  fontFamily: 'Murecho',
                                  fontWeight: FontWeight.w400,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              item['contentList'].updateAll((k, v) => false);
                              if (itemBool == false) {
                                if (item['guess'] != '') {
                                  item['contentList'].update(key, (v) => true);
                                  model.setGuess('$key');
                                  item['guess'] = model.newGuess;
                                  item['newVote'] = index;
                                } else {
                                  item['contentList'].update(key, (v) => true);
                                  model.setGuess('$key');
                                  item['guess'] = model.newGuess;
                                  item['newVote'] = index;
                                  onEditPointChanged(-1);
                                }
                              } else {
                                item['contentList'].update(key, (v) => false);
                                model.setGuess('');
                                item['guess'] = model.newGuess;
                                item['newVote'] = 0;
                                onEditPointChanged(1);
                              }
                              onChanged();
                            },
                            icon: itemBool == false
                                ? const Icon(Icons.check_box_outline_blank, color: Colors.black26, size: 50)
                                : const Icon(Icons.check_box, color: Color.fromRGBO(36, 7, 255, 1), size: 50),
                          ),
                        ],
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
        },
      ),
    );
  }
}

// --- 記述問題コンポーネント ---
class OwnerEditWordItem extends StatelessWidget {
  const OwnerEditWordItem({
    super.key,
    required this.item,
    required this.widget,
    required this.onChanged,
    required this.onEditPointChanged,
  });

  final dynamic item;
  final AnswerOwnerEditPage widget;
  final VoidCallback onChanged;
  final Function(int) onEditPointChanged;

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    return ChangeNotifierProvider<AnswerOwnerEditModel>(
      create: (_) => AnswerOwnerEditModel(
        myid: widget.myid,
        roomid: widget.roomid,
        queid: widget.queid,
        newGuess: '',
      )..fetchAnswer(item['id']),
      child: Consumer<AnswerOwnerEditModel>(
        builder: (context, model, child) {
          if (model.isLoading) return const Center(child: CircularProgressIndicator());
          if (model.status == FetchStatus.error) {
            return Center(child: TextButton(onPressed: () => model.retry(item['id']), child: const Text("再読み込み")));
          }
          item['guess'] = model.guess;

          return ListTile(
            title: Column(
              children: [
                Text(
                  '${item['title']}',
                  textAlign: TextAlign.center,
                  softWrap: true,
                  style: const TextStyle(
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
                        style: const TextStyle(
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
                        style: const TextStyle(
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
                  style: const TextStyle(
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
                          model.setGuess(text);
                          item['newGuess'] = model.newGuess;
                          if (item['newGuess'] == '' || item['newGuess'] == null) {
                            if (item['newGuessBool'] != true) {
                              item['newGuessBool'] = true;
                              onEditPointChanged(1);
                            }
                          } else {
                            if (item['newGuessBool'] == true) {
                              item['newGuessBool'] = false;
                              onEditPointChanged(-1);
                            }
                            if (text.length > 50) {
                              if (item['newGuessBool'] == false) {
                                item['newGuessBool'] = true;
                                onEditPointChanged(1);
                              }
                            } else {
                              if (item['newGuessBool'] == true) {
                                item['newGuessBool'] = false;
                                onEditPointChanged(-1);
                              }
                            }
                          }
                          onChanged();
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
        },
      ),
    );
  }
}