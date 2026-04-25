import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/que/make/que_make_add_page.dart';
import 'package:qganizer/que/make/que_make_content_model.dart';
import 'package:qganizer/que/make/que_make_edit_page.dart';
import 'package:qganizer/que/make/que_make_rule_page.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';

class QueMakeContentPage extends StatefulWidget {
  QueMakeContentPage({
    required this.pushId,
    required this.openlimit,
    required this.icon,
    required this.queCount,
    required this.queLimit,
    required this.roomname,
    required this.id,
    required this.queList,
});
  final int pushId;
  final String? openlimit;
  final String? icon;
  final int? queCount;
  final int? queLimit;
  final String? roomname;
  final String? id;
  List<Map<String, dynamic>> queList;

  @override
  State<QueMakeContentPage> createState() => _QueMakeContentPageState(
    pushId:pushId,
    openlimit: openlimit,
    icon: icon,
    queCount: queCount,
    queLimit: queLimit,
    roomname: roomname,
    id: id,
    queList: queList,
  );
}

class _QueMakeContentPageState extends State<QueMakeContentPage> {
  _QueMakeContentPageState({
    required this.pushId,
    required this.openlimit,
    required this.icon,
    required this.queCount,
    required this.queLimit,
    required this.roomname,
    required this.id,
    required this.queList,
  });
  final int pushId;
  final String? icon;
  final int? queCount;
  final int? queLimit;
  final String? roomname;
  final String? id;

  String? openlimit;
  String quepassword = '';
  Timestamp? starttime;
  Timestamp? endtime;
  bool startTimeFree = true;
  bool endTimeFree = true;
  List<Map<String, dynamic>> queList;
  final formKey = GlobalKey<FormState>();
  int length = 0;
  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    var s = starttime?.toDate();
    return ChangeNotifierProvider<QueMakeContentModel>(
      create: (_) => QueMakeContentModel(id: id)..fetchque(),
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Color.fromRGBO(36, 7, 255, 1),
          title: Text(
            textAlign: TextAlign.center,
            'イベントを作成',
            style: TextStyle(
              fontFamily: 'Murecho',//カスタムフォント
              fontWeight: FontWeight.w400,
              fontSize: 20,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
        ),
        body: Consumer<QueMakeContentModel>(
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
                                  'イベント(必須)',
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
                                  return 'イベント名を入力してください'; // エラーメッセージとして表示される
                                }
                                if(text.length > 100){
                                  return '上限を超えています';
                                }
                              },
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
                                hintText: 'タイトルを入力してください',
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
                                visible: queLimit != 0,
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: _width * 0.025,
                                    ),
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        textAlign: TextAlign.right,
                                        '作成できるクイズの数',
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
                                        '${queCount! - queList.length} / $queLimit',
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
                            visible: queList.isEmpty,
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                textAlign: TextAlign.center,
                                'クイズがありません\n追加すると次へ進めます',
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
                                final item = queList.removeAt(oldIndex);
                                queList.insert(newIndex, item);
                              },
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemCount: queList.length,
                              itemBuilder: (BuildContext context, int index) {
                                var item = queList[index];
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
                                                 final Map<String , dynamic>? added = await Navigator.push(
                                                   context,
                                                   MaterialPageRoute(
                                                     builder: (context) =>QueMakeeditPage(
                                                       count:item['count'],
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
                                                        backup: item,
                                                        count: length,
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
                                                    length += 1;
                                                  });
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
                                    ),
                                  );
                                }
                              }
                              ),
                          //ボタン　問題を追加
                          ElevatedButton(
                              child:Align(
                                  alignment: Alignment(0, -0.2),
                                  child: Murecho('クイズを追加', 20)
                              ),
                              onPressed: queLimit != 0 && (queCount! - queList.length) == 0 ? null :() async {
                                final Map<String , dynamic>? added = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => QueMakeAddPage(
                                      length: length,
                                    ),
                                    fullscreenDialog: true,
                                  ),
                                );
                                setState(() {
                                  length += 1;
                                });
                                if (added != null){
                                  queList.add(added);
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
                                    Navigator.of(context).pop(true);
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
                                  onPressed: queList.isEmpty ? null :() async {
                                    print(starttime?.toDate());
                                    if(formKey.currentState!.validate()){
                                     var backupList =  await Navigator.of(context).push(MaterialPageRoute(
                                       settings: RouteSettings(name: '/QueMakeRulePage'),
                                       builder: (context) => QueMakeRulePage(
                                         pushId:pushId,
                                         openlimit: openlimit,
                                         icon: icon,
                                         roomname:'$roomname',
                                         title: '${model.title}',
                                         sub:model.sub == null ? '' : '${model.sub}',
                                         id: '${model.id}',
                                         queList: queList,
                                         starttime: starttime,
                                         endtime: endtime,
                                         startTimeFree: startTimeFree,
                                         endTimeFree: endTimeFree,
                                       ),
                                     ));
                                     if(backupList != null){
                                       setState(() {
                                         queList = backupList[0]['quelist'];
                                         openlimit = backupList[0]['openlimit'];
                                         quepassword = backupList[0]['quepassword'];
                                         starttime = backupList[0]['starttime'];
                                         endtime = backupList[0]['endtime'];
                                         startTimeFree = backupList[0]['startTimeFree'];
                                         endTimeFree = backupList[0]['endTimeFree'];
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