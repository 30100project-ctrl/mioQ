import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/que/make/que_make_add_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';
class QueSaveAddPage extends StatefulWidget {
  QueSaveAddPage ({
    required this.length,
  });
  final int? length;
  @override
  State<QueSaveAddPage> createState() => _QueSaveAddPageState(
  );
}

class _QueSaveAddPageState extends State<QueSaveAddPage> {


  final choiceController = TextEditingController();

  var wordList = ['未入力'];
  Map<String, dynamic> addQue = {};

  String selectType = '選択問題';
  String choiceType = '未入力';

  int truePoint = 0;
  int falsePoint = 0;
  int choiceCount = 0;
  bool isChoiceAddButtonActive = false;


  void _addItem(String inputtext) {
    setState(() {
      choiceCount++;
      wordList.add(inputtext);
    });
  }

  final checkFormKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery
        .of(context)
        .size
        .height;
    double _width = MediaQuery
        .of(context)
        .size
        .width;
    return ChangeNotifierProvider<QueMakeAddModel>(
      create: (_) => QueMakeAddModel(),
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Color.fromRGBO(36, 7, 255, 1),
          title: Text(
            textAlign: TextAlign.center,
            '問題を追加',
            style: TextStyle(
              fontFamily: 'Murecho', //カスタムフォント
              fontWeight: FontWeight.w400,
              fontSize: 20,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
        ),
        body: Consumer<QueMakeAddModel>(
            builder: (context, model, child) {
              return SingleChildScrollView(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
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
                                  '問題文(必須)',
                                  style: TextStyle(
                                    fontFamily: 'Murecho',//カスタムフォント
                                    fontWeight: FontWeight.w400,
                                    fontSize: 18,
                                    color: Colors.black,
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
                              validator: (value) {
                                if (wordList.contains(value)) {
                                  return '同じ選択肢を入れないでください';
                                }
                                if (value == null || value.isEmpty) {
                                  return '問題文を入力してください'; // エラーメッセージとして表示される
                                }
                                if(value.length > 50){
                                  return '上限を超えています';;
                                }
                                if(wordList.length > 20){
                                  return '選択肢の数の上限を超えています';
                                }
                              },
                              cursorColor: Color.fromRGBO(36, 7, 255, 1),
                              maxLength: 50,
                              onChanged: (text) {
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
                                hintText: '問題文を入力してください',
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
                      //選択欄　問題形式
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          //テキスト　問題形式
                          Row(
                            children: [
                              SizedBox(
                                width: _width * 0.025,
                              ),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  textAlign: TextAlign.right,
                                  '問題形式',
                                  style: TextStyle(
                                    fontFamily: 'Murecho', //カスタムフォント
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
                          //選択卵　問題形式
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Stack(
                              alignment: Alignment.centerLeft,
                              children: [
                                Container(
                                  width: _width * 0.3,
                                  height: _height * 0.06,
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.black38),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                                Row(
                                  children: [
                                    SizedBox(
                                      width: _width * 0.025,
                                    ),
                                    DropdownButton(
                                      //4
                                      items: const [
                                        //5
                                        DropdownMenuItem(
                                          child: Text('選択問題'),
                                          value: '選択問題',
                                        ),
                                        DropdownMenuItem(
                                          child: Text('記述問題'),
                                          value: '記述問題',
                                        ),
                                      ],
                                      onChanged: (String? value) {
                                        setState(() {
                                          selectType = value!;
                                          truePoint = 0;
                                        });
                                      },
                                      value: selectType,
                                    ),
                                    SizedBox(
                                      height: _height * 0.01,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: _height * 0.02,
                          ),
                        ],
                      ),
                      SizedBox(
                        height: _height * 0.02,
                      ),
                      //解答欄　選択問題
                      Form(
                        key: checkFormKey,
                        child: Visibility(
                          visible: selectType == '選択問題',
                          child: Column(
                            children: [
                              //テキストフィールド　選択肢
                              Row(
                                children: [
                                  SizedBox(
                                    width: _width * 0.025,
                                  ),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      '選択肢(２つ以上の入力必須。最大20個まで。)',
                                      style: TextStyle(
                                        fontFamily: 'Murecho', //カスタムフォント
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
                              Column(
                                children: [
                                  SizedBox(
                                    width: _width * 0.95,
                                    child: TextFormField(
                                      cursorColor: Color.fromRGBO(
                                          36, 7, 255, 1),
                                      validator: (value) {
                                        if (wordList.contains(value)) {
                                          return '同じ選択肢を入れないでください';
                                        }
                                        if(value == null || value.isEmpty){
                                          return '問題文を入力してください'; // エラーメッセージとして表示される
                                        }
                                        if(value.length > 50){
                                          return '文字数の上限を超えています';
                                        }
                                        if(wordList.length > 20){
                                          return '選択肢の数の上限を超えています';
                                        }
                                      },
                                      onChanged: (value) {
                                        setState(() {
                                          isChoiceAddButtonActive =
                                              value.isNotEmpty;
                                        });
                                      },
                                      controller: choiceController,
                                      maxLength: 50,
                                      decoration: InputDecoration(
                                        isDense: true,
                                        contentPadding: EdgeInsets.symmetric(
                                          horizontal: _width * 0.025,
                                          vertical: _height * 0.025,
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Color.fromRGBO(
                                                36, 7, 255, 1),
                                          ),
                                        ),
                                        hintText: '同じ選択肢は追加できません',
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
                                  //ボタン　選択肢を追加
                                  ElevatedButton(
                                    child: Align(
                                      alignment: Alignment(0, -0.2),
                                      child: Text(
                                        textAlign: TextAlign.center,
                                        '選択肢を追加',
                                        style: TextStyle(
                                          fontFamily: 'Murecho', //カスタムフォント
                                          fontWeight: FontWeight.w700,
                                          fontSize: 30,
                                        ),
                                      ),
                                    ),
                                    onPressed:
                                    isChoiceAddButtonActive == false || wordList.length > 20?
                                    null :
                                        () {
                                      if (checkFormKey.currentState
                                          ?.validate() == false) {
                                        null;
                                      } else {
                                        _addItem(choiceController.text);
                                        choiceController.clear();
                                        isChoiceAddButtonActive = false;
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      fixedSize: Size(
                                        _width * 0.65,
                                        _height * 0.07,
                                      ),
                                      elevation: 9,
                                      foregroundColor: Colors.white,
                                      // 文字色変更
                                      backgroundColor: Color.fromRGBO(
                                          36, 7, 255, 1),
                                      // 背景色変更
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                            15), // 角丸設定
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(
                                height: _height * 0.02,
                              ),
                              //テキスト　番号　選択肢　削除
                              ListView.builder(
                                physics: NeverScrollableScrollPhysics(),
                                scrollDirection: Axis.vertical,
                                shrinkWrap: true,
                                itemBuilder: (BuildContext context, int index) {
                                  final item = wordList[index];
                                  return new Card(
                                    child: Visibility(
                                      visible: item != '未入力',
                                      child: ListTile(
                                        title: Row(
                                          children: [
                                            Flexible(
                                                child:
                                                Container(
                                                    width: _width * 0.9,
                                                    child: Text("$index" + " : " +
                                                        '$item'))
                                            ),
                                            SizedBox(
                                              width: _width * 0.02,
                                            ),
                                            ElevatedButton(
                                              child: Align(
                                                alignment: Alignment(0, -0.2),
                                                child: Text(
                                                  textAlign: TextAlign.center,
                                                  '削除',
                                                  style: TextStyle(
                                                    fontFamily: 'Murecho',
                                                    fontWeight: FontWeight.w400,
                                                    fontSize: 20,
                                                  ),
                                                ),
                                              ),
                                              onPressed: () {
                                                setState(() {
                                                  wordList.removeAt(index);
                                                });
                                                choiceType = '未入力';
                                              },
                                              style: ElevatedButton.styleFrom(
                                                fixedSize: Size(
                                                  _width * 0.2,
                                                  _height * 0.07,
                                                ),
                                                elevation: 9,
                                                side: BorderSide(
                                                    color: Color.fromRGBO(36, 7, 255, 1),
                                                    width: 2
                                                ),
                                                foregroundColor: Color.fromRGBO(36, 7, 255, 1),
                                                // 文字色変更
                                                backgroundColor: Colors.white,
                                                // 背景色変更
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(15), //角丸設定
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                                itemCount: wordList.length,
                              ),
                              SizedBox(
                                height: _height * 0.02,
                              ),
                              //テキスト　配点
                              Align(
                                alignment: Alignment.center,
                                child: Text(
                                  textAlign: TextAlign.right,
                                  '配点',
                                  style: TextStyle(
                                    fontFamily: 'Murecho', //カスタムフォント
                                    fontWeight: FontWeight.w400,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: _height * 0.02,
                              ),
                              //テキストフィールド　配点　正解　不正解
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    //テキストフィールド　正解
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
                                                '正解(必須)',
                                                style: TextStyle(
                                                  fontFamily: 'Murecho',
                                                  //カスタムフォント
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
                                          width: _width * 0.4,
                                          child: TextFormField(
                                            cursorColor: Color.fromRGBO(
                                                36, 7, 255, 1),
                                            maxLength: 4,
                                            onChanged: (text) {
                                              setState(() {
                                                text != '' ?
                                                truePoint = int.parse(text) :
                                                truePoint = int.parse('0');
                                              });
                                            },
                                            decoration: InputDecoration(
                                              isDense: true,
                                              contentPadding: EdgeInsets
                                                  .symmetric(
                                                horizontal: _width * 0.025,
                                                vertical: _height * 0.025,
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderSide: BorderSide(
                                                  color: Color.fromRGBO(
                                                      36, 7, 255, 1),
                                                ),
                                              ),
                                              hintStyle: TextStyle(
                                                color: Colors.black38,
                                              ),
                                              border: OutlineInputBorder(),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Expanded(child: SizedBox()),
                                    //テキストフィールド　不正解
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
                                                '不正解',
                                                style: TextStyle(
                                                  fontFamily: 'Murecho',
                                                  //カスタムフォント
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
                                          width: _width * 0.4,
                                          child: TextFormField(
                                            cursorColor: Color.fromRGBO(
                                                36, 7, 255, 1),
                                            maxLength: 4,
                                            onChanged: (text) {
                                              setState(() {
                                                text != '' ?
                                                falsePoint = int.parse(text) :
                                                falsePoint = int.parse('0');
                                              });
                                            },
                                            decoration: InputDecoration(
                                              isDense: true,
                                              contentPadding: EdgeInsets
                                                  .symmetric(
                                                horizontal: _width * 0.025,
                                                vertical: _height * 0.025,
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderSide: BorderSide(
                                                  color: Color.fromRGBO(
                                                      36, 7, 255, 1),
                                                ),
                                              ),
                                              hintStyle: TextStyle(
                                                color: Colors.black38,
                                              ),
                                              border: OutlineInputBorder(),
                                            ),
                                          ),
                                        ),
                                      ],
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
                      //解答欄　記述式問題
                      Visibility(
                        visible: selectType == '記述問題',
                        child: Column(
                          children: [
                            //テキストフィールド　回答上の注意
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Row(
                                  children: [
                                    SizedBox(
                                      width: _width * 0.025,
                                    ),
                                    //テキスト　回答上の注意
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        textAlign: TextAlign.right,
                                        '回答上の注意',
                                        style: TextStyle(
                                          fontFamily: 'Murecho', //カスタムフォント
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
                                  child: TextField(
                                    maxLength: 50,
                                    onChanged: (text) {
                                      setState(() {
                                        model.setCarful(text);
                                      });
                                    },
                                    cursorColor: Color.fromRGBO(36, 7, 255, 1),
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
                                      hintText: '回答中に気をつけることを入力してください',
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
                            //テキストフィールド　答え
                            // Column(
                            //   mainAxisAlignment: MainAxisAlignment.center,
                            //   children: <Widget>[
                            //     Row(
                            //       children: [
                            //         SizedBox(
                            //           width: _width * 0.025,
                            //         ),
                            //         Align(
                            //           alignment: Alignment.centerLeft,
                            //           child: Text(
                            //             textAlign: TextAlign.right,
                            //             '答え',
                            //             style: TextStyle(
                            //               fontFamily: 'Murecho', //カスタムフォント
                            //               fontWeight: FontWeight.w400,
                            //               fontSize: 18,
                            //             ),
                            //           ),
                            //         ),
                            //       ],
                            //     ),
                            //     SizedBox(
                            //       height: _height * 0.01,
                            //     ),
                            //     SizedBox(
                            //       width: _width * 0.95,
                            //       child: TextFormField(
                            //         onChanged: (text) {
                            //           setState(() {
                            //             model.setAnswer(text);
                            //           });
                            //         },
                            //         cursorColor: Color.fromRGBO(36, 7, 255, 1),
                            //         decoration: InputDecoration(
                            //           isDense: true,
                            //           contentPadding: EdgeInsets.symmetric(
                            //             horizontal: _width * 0.025,
                            //             vertical: _height * 0.025,
                            //           ),
                            //           focusedBorder: OutlineInputBorder(
                            //             borderSide: BorderSide(
                            //               color: Color.fromRGBO(36, 7, 255, 1),
                            //             ),
                            //           ),
                            //           hintText: '入力のない場合、未入力と登録されます',
                            //           hintStyle: TextStyle(
                            //             color: Colors.black38,
                            //           ),
                            //           border: OutlineInputBorder(),
                            //         ),
                            //       ),
                            //     ),
                            //   ],
                            // ),
                            // SizedBox(
                            //   height: _height * 0.02,
                            // ),
                            //テキスト　配点
                            Align(
                              alignment: Alignment.center,
                              child: Text(
                                textAlign: TextAlign.right,
                                '配点',
                                style: TextStyle(
                                  fontFamily: 'Murecho', //カスタムフォント
                                  fontWeight: FontWeight.w400,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                            SizedBox(
                              height: _height * 0.02,
                            ),
                            //テキストフィールド　配点　正解　不正解
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                //テキストフィールド　正解
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 15),
                                  child: Column(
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
                                              '正解(必須)',
                                              style: TextStyle(
                                                fontFamily: 'Murecho',
                                                //カスタムフォント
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
                                        width: _width * 0.4,
                                        child: TextField(
                                          onChanged: (text) {
                                            setState(() {
                                              truePoint = int.parse(text);
                                            });
                                          },
                                          cursorColor: Color.fromRGBO(
                                              36, 7, 255, 1),
                                          maxLength: 4,
                                          decoration: InputDecoration(
                                            isDense: true,
                                            contentPadding: EdgeInsets
                                                .symmetric(
                                              horizontal: _width * 0.025,
                                              vertical: _height * 0.025,
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color: Color.fromRGBO(
                                                    36, 7, 255, 1),
                                              ),
                                            ),
                                            hintStyle: TextStyle(
                                              color: Colors.black38,
                                            ),
                                            border: OutlineInputBorder(),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                //テキストフィールド　不正解
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 15),
                                  child: Column(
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
                                              '不正解',
                                              style: TextStyle(
                                                fontFamily: 'Murecho',
                                                //カスタムフォント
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
                                        width: _width * 0.4,
                                        child: TextField(
                                          onChanged: (text) {
                                            setState(() {
                                              falsePoint = int.parse(text);
                                            });
                                          },
                                          cursorColor: Color.fromRGBO(
                                              36, 7, 255, 1),
                                          maxLength: 4,
                                          decoration: InputDecoration(
                                            isDense: true,
                                            contentPadding: EdgeInsets
                                                .symmetric(
                                              horizontal: _width * 0.025,
                                              vertical: _height * 0.025,
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color: Color.fromRGBO(
                                                    36, 7, 255, 1),
                                              ),
                                            ),
                                            hintStyle: TextStyle(
                                              color: Colors.black38,
                                            ),
                                            border: OutlineInputBorder(),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      //ボタン　戻る　追加する
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: ElevatedButton(
                                child: Align(
                                    alignment: Alignment(0, -0.2),
                                    child: Murecho('戻る', 20)
                                ),
                                onPressed: () async {
                                  Navigator.of(context).pop();
                                },
                                style: BlackButtonStyle(
                                    _width * 0.45, _height * 0.07)
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: ElevatedButton(
                                child: Align(
                                    alignment: Alignment(0, -0.2),
                                    child: Murecho('追加する', 20)
                                ),
                                onPressed:
                                model.title == null ||
                                    model.title == '' ||
                                    model.title!.length > 100 ||
                                    truePoint == null ||
                                    truePoint == 0 ||
                                    truePoint.toString().length > 4 ||
                                    falsePoint.toString().length > 4||
                                    (selectType == '選択問題' &&
                                        wordList.length < 3 == true) ||
                                    (selectType == '選択問題' && wordList.length < 3)? null :
                                    () async {
                                  setState(() {
                                    addQue['count'] = widget.length! + 1;
                                    print('count: ${addQue['count']}');
                                    model.title == null || model.title == '' ?
                                    addQue['title'] = '問題文なし' :
                                    addQue['title'] = model.title;
                                    truePoint == null ?
                                    addQue['truePoint'] = 0 :
                                    addQue['truePoint'] = truePoint;
                                    falsePoint == null ?
                                    addQue['falsePoint'] = 0 :
                                    addQue['falsePoint'] = falsePoint;

                                    addQue['type'] = selectType;

                                    if (selectType == '選択問題') {
                                      addQue['wordList'] = wordList;
                                      addQue['answer'] = choiceType;
                                    } else {
                                      model.answer == null || model.answer == ''
                                          ?
                                      addQue['answer'] = '未入力'
                                          :
                                      addQue['answer'] = model.answer;
                                      model.carful == null || model.carful == ''
                                          ?
                                      addQue['carful'] = '注意なし'
                                          :
                                      addQue['carful'] = model.carful;
                                    }
                                  });
                                  Navigator.of(context).pop(addQue);
                                },
                                style: BlueButtonStyle(
                                    _width * 0.45, _height * 0.07)
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: _height * 0.02,
                      )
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