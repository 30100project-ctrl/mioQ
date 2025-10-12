import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/que/make/que_make_edit_page.dart';
import 'package:qganizer/que/make/saves/que_save_add_page.dart';
import 'package:qganizer/que/make/saves/que_save_content_model.dart';
import 'package:qganizer/que/make/saves/que_save_rule_page.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';

class QueSaveContentPage extends StatefulWidget {
  QueSaveContentPage({
    required this.openmode,
    required this.openlimit,
    required this.roomname,
    required this.icon,
    required this.title,
    required this.sub,
    required this.queLimit,
    required this.queCount,
    required this.startTime,
    required this.timeLimit,
    required this.peopleCount,
    required this.peopleLimit,
    required this.myid,
    required this.roomid,
    required this.queid,
    required this.queList,
    required this.startTimeFree,
    required this.endTimeFree,
  });
  final String? openmode;
  final String? openlimit;
  final String? roomname;
  final String? icon;
  final String? title;
  final String? sub;
  final int? queLimit;
  final int? queCount;
  Timestamp? startTime;
  Timestamp? timeLimit;
  final int? peopleCount;
  final int? peopleLimit;
  final String? myid;
  final String? roomid;
  final String? queid;
  List<Map<String, dynamic>> queList;
  bool? startTimeFree;
  bool? endTimeFree;
  @override
  State<QueSaveContentPage> createState() => _QueSaveContentPageState(
  );
}

class _QueSaveContentPageState extends State<QueSaveContentPage> {
  final formKey = GlobalKey<FormState>();
  int length = 0;
  int newLength = 0;
  Map<String, dynamic> backQueList = {};
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<QueSaveContentModel>(
      create: (_) => QueSaveContentModel(
          widget.title,widget.sub,widget.roomid,widget.queList),
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Color.fromRGBO(36, 7, 255, 1),
          title: Text(
            textAlign: TextAlign.center,
            'キューを作成',
            style: TextStyle(
              fontFamily: 'Murecho',//カスタムフォント
              fontWeight: FontWeight.w400,
              fontSize: 20,
              color: Colors.white
            ),
          ),
          centerTitle: true,
        ),
        body: Consumer<QueSaveContentModel>(
            builder: (BuildContext context, model, child) {
              return Form(
                key: formKey,
                child: Center(
                  child: Stack(
                    children: [
                      SingleChildScrollView(
                        child: Column(
                          children: [
                            Row(
                              children: [
                                SizedBox(
                                  width: _width * 0.025,
                                ),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    textAlign: TextAlign.right,
                                    'キューネーム(必須)',
                                    style: TextStyle(
                                      fontFamily: 'Murecho',//カスタムフォント
                                      fontWeight: FontWeight.w400,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(
                              height: _height * 0.01,
                            ),
                            SizedBox(
                              width: _width * 0.95,
                              child: TextFormField(
                                inputFormatters: [
                                  FilteringTextInputFormatter.deny(
                                    RegExp(r'\s'),
                                    //英数字、@、_、.、-のみ入力可にする
                                  ),
                                ],
                                cursorColor:Color.fromRGBO(36, 7, 255, 1),
                                maxLength: 100,
                                validator: (text){
                                  if(text == null || text.isEmpty){
                                    return 'キューネームを入力してください'; // エラーメッセージとして表示される
                                  }
                                  if(text.length > 100){
                                    return '上限を超えています';
                                  }
                                },
                                controller: model.titleController,
                                onChanged: (text){
                                  setState(() {
                                    model.setTitle(text);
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
                                  hintText: 'キューネームを入力してください',
                                  hintStyle: TextStyle(
                                    color: Colors.black38,
                                  ),
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            SizedBox(
                              height: _height * 0.02,
                            ),
                            //テキストフィールド　説明
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Row(
                                  children: [
                                    SizedBox(
                                      width: _width * 0.025,
                                    ),
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        textAlign: TextAlign.right,
                                        '説明',
                                        style: TextStyle(
                                          fontFamily: 'Murecho',//カスタムフォント
                                          fontWeight: FontWeight.w400,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(
                                  height: _height * 0.01,
                                ),
                                SizedBox(
                                  width: _width * 0.95,
                                  child:
                                  TextFormField(
                                    textAlignVertical: TextAlignVertical.top,
                                    controller: model.subController,
                                    onChanged: (text){
                                      setState(() {
                                        model.setSub(text);
                                      });
                                    },
                                    validator: (text){
                                      if(text != null && text.length > 200){
                                        return '上限を超えています';
                                      }
                                    },
                                    cursorColor:Color.fromRGBO(36, 7, 255, 1),
                                    keyboardType: TextInputType.multiline,
                                    maxLines: null,
                                    maxLength: 200,
                                    decoration: InputDecoration(
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: _width * 0.025,
                                        vertical: _height * 0.025,
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: Color.fromRGBO(36, 7, 255, 1),
                                        ),
                                      ),
                                      hintText: '200文字以内で入力。改行可能',
                                      hintStyle: TextStyle(
                                        color: Colors.black38,
                                      ),
                                      border: OutlineInputBorder(),
                                    ),
                                  ),
                                ),
                                Visibility(
                                  visible: widget.queLimit != 0,
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: _width * 0.025,
                                      ),
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          textAlign: TextAlign.right,
                                          '作成できるキューの数',
                                          style: TextStyle(
                                            fontFamily: 'Murecho',//カスタムフォント
                                            fontWeight: FontWeight.w400,
                                            fontSize: 18,
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        width: _width * 0.025,
                                      ),
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          textAlign: TextAlign.right,
                                          '${widget.queCount! - widget.queList.length} / ${widget.queLimit}',
                                          style: TextStyle(
                                            fontFamily: 'Murecho',//カスタムフォント
                                            fontWeight: FontWeight.w400,
                                            fontSize: 18,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(
                              height: _height * 0.02,
                            ),
                            Visibility(
                              visible: widget.queList.isEmpty,
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  textAlign: TextAlign.center,
                                  '問題がありません\n追加すると次へ進めます',
                                  style: TextStyle(
                                    fontFamily: 'Murecho',//カスタムフォント
                                    fontWeight: FontWeight.w400,
                                    fontSize: 20,
                                  ),
                                ),
                              ),
                            ),
                            ReorderableListView.builder(
                                onReorder: (int oldIndex, int newIndex) {
                                  if (oldIndex < newIndex) {
                                    newIndex -= 1;
                                  }
                                  final item = model.queList.removeAt(oldIndex);
                                  model.queList.insert(newIndex, item);
                                },
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                itemCount: model.queList.length,
                                itemBuilder: (BuildContext context, int index) {
                                  var item = model.queList[index];
                                  if(item['type'] == '選択問題'){
                                    return Card(
                                      key: Key(item['count'].toString()),
                                      child: ListTile(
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
                                                      widget.queList.removeAt(index);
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
                                                    final Map<String , dynamic>? added = await Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                        builder: (context) =>QueMakeeditPage(
                                                          count:newLength == 0 ? widget.queCount : newLength,
                                                          backup: item,
                                                          title: item['title'],
                                                          type: item['type'],
                                                          wordList: result,
                                                          truePoint: item['truePoint'],
                                                          falsePoint: item['falsePoint'],
                                                          carful: '',
                                                          answer: item['answer'],),
                                                        fullscreenDialog: true,
                                                      ),
                                                    );
                                                    setState(() {
                                                      widget.queList.removeAt(index);
                                                    });
                                                    if (added != null){
                                                      widget.queList.add(added);
                                                      setState(() {
                                                        length += 1;
                                                        newLength = widget.queCount! + length;
                                                        print(newLength);
                                                        print(model.queList);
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
                                            )
                                          ],
                                        ),
                                      ),
                                    );
                                  }else{
                                    return Card(
                                      key: Key(item['count'].toString()),
                                      child: ListTile(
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
                                                    print(newLength);
                                                    setState(() {
                                                      widget.queList.removeAt(index);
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
                                                          backup: item,
                                                          count: newLength == 0 ? widget.queCount : newLength,
                                                          title: item['title'],
                                                          type: item['type'],
                                                          wordList: result,
                                                          truePoint: item['truePoint'],
                                                          falsePoint: item['falsePoint'],
                                                          carful: item['carful'],
                                                          answer: item['answer'],),
                                                        fullscreenDialog: true,
                                                      ),
                                                    );
                                                    setState(() {
                                                      widget.queList.removeAt(index);
                                                    });
                                                    if (added != null){
                                                      widget.queList.add(added);
                                                      setState(() {
                                                        length += 1;
                                                        newLength = widget.queCount! + length;
                                                        print(newLength);
                                                        print(model.queList);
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
                                            )
                                          ],
                                        ),
                                      ),
                                    );
                                  }
                                }
                            ),
                            //ボタン　問題を追加
                            ElevatedButton(
                                child:Align(
                                    alignment: Alignment(0, -0.2),
                                    child: Murecho('問題を追加', 20)
                                ),
                                onPressed: widget.queLimit != 0 && (widget.queCount! - widget.queList.length) == 0 ? null :() async {
                                 final added = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => QueSaveAddPage(
                                        length: newLength == 0 ? widget.queCount : newLength,
                                      ),
                                      fullscreenDialog: true,
                                    ),
                                  );
                                  if (added != null){
                                    model.queList.add(added);
                                    setState(() {
                                      length += 1;
                                      newLength = widget.queCount! + length;
                                    });
                                  }
                                },
                                style: BlueButtonStyle(_width * 0.9 , _height * 0.07)
                            ),
                            SizedBox(
                              height: _height * 0.02,
                            ),
                            //ボタン、キャンセル、次へ
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ElevatedButton(
                                    child:Align(
                                        alignment: Alignment(0, -0.2),
                                        child: Murecho('キャンセル', 20)
                                    ),
                                    onPressed: () {
                                      widget.queList.clear();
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
                                    onPressed: widget.queList.isEmpty ? null :() async {
                                      if(formKey.currentState!.validate()){
                                        var backupList =  await Navigator.of(context).push(MaterialPageRoute(
                                          settings: RouteSettings(name: '/QueSaveRulePage'),
                                          builder: (context) =>  QueSaveRulePage(
                                            openlimit: widget.openlimit,
                                            roomname: widget.roomname,
                                            icon: widget.icon,
                                            title:'${model.title}',
                                            sub:'${model.sub}',
                                            queLimit: widget.queLimit != null ? widget.queLimit : 0,
                                            queCount: widget.queCount,
                                            startTime: widget.startTime,
                                            timeLimit: widget.timeLimit,
                                            peopleLimit: widget.peopleLimit,
                                            peopleCount: widget.peopleCount!,
                                            myid: '${widget.myid}',
                                            roomid: '${widget.roomid}',
                                            queid: '${widget.queid}',
                                            queList: widget.queList,
                                            startTimeFree: widget.startTimeFree,
                                            endTimeFree: widget.endTimeFree,
                                          ),
                                        ));
                                        if(backupList != null){
                                          setState(() {
                                            widget.queList = backupList[0]['quelist'];
                                            widget.startTime = backupList[0]['starttime'];
                                            widget.timeLimit = backupList[0]['endtime'];
                                            widget.startTimeFree = backupList[0]['startTimeFree'];
                                            widget.endTimeFree = backupList[0]['endTimeFree'];
                                          });
                                        }
                                      }
                                    },
                                    style: BlueButtonStyle(_width * 0.45, _height * 0.07)
                                ),
                              ],
                            ),
                            SizedBox(
                              height: _height * 0.02,
                            ),
                          ],
                        ),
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