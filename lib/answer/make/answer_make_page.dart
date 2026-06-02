import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/answer/make/answer_make_model.dart';
import 'package:qganizer/answer/make/answer_make_new_check_page.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AnswerMakePage extends StatefulWidget {
  const AnswerMakePage({
    super.key,
    required this.title,
    required this.queCount,
    required this.peopleLimit,
    required this.startTime,
    required this.timeLimit,
    required this.list,
    required this.myid,
    required this.roomid,
    required this.queid,
  });

  final String? title;
  final int? queCount;
  final int? peopleLimit;
  final Timestamp? startTime;
  final Timestamp? timeLimit;
  final dynamic list;
  final String? myid;
  final String? roomid;
  final String? queid;

  @override
  State<AnswerMakePage> createState() => _AnswerMakePageState();
}

class _AnswerMakePageState extends State<AnswerMakePage> {
  // 二重遷移ガード
  bool _isNavigating = false;
  final checkFormKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    return ChangeNotifierProvider<AnswerMakeModel>(
      create: (_) => AnswerMakeModel(
        myid: widget.myid,
        roomid: widget.roomid,
        queid: widget.queid,
        initialList: widget.list,
      ),
      child: Scaffold(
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
        body: Consumer<AnswerMakeModel>(
          builder: (context, model, child) {
            // 通信状態（status）に基づいた表示
            if (model.status == AnswerMakeStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (model.status == AnswerMakeStatus.error) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Murecho('データの取得に失敗しました', 18),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      style: BlueButtonStyle(_width * 0.4, _height * 0.06),
                      onPressed: () => model.fetchQueList(),
                      child: Murecho('再試行する', 16),
                    ),
                  ],
                ),
              );
            }

            return Form(
              key: checkFormKey,
              child: Column(
                children: <Widget>[
                  Expanded(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: model.list.length,
                          itemBuilder: (BuildContext context, int index) {
                            var item = model.list[index];
                            if (item['type'] == '選択問題') {
                              return _buildSelectQuestion(model, index, item, _height, _width);
                            } else {
                              return _buildWordQuestion(model, index, item, _height, _width);
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                  // 下部ボタンエリア
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton(
                            style: BlackButtonStyle(_width * 0.45, _height * 0.07),
                            onPressed: _isNavigating ? null : () => Navigator.of(context).pop(),
                            child: Align(
                              alignment: const Alignment(0, -0.2),
                              child: Murecho('キャンセル', 20),
                            ),
                          ),
                          SizedBox(width: _width * 0.02),
                          ElevatedButton(
                            style: BlueButtonStyle(_width * 0.45, _height * 0.07),
                            onPressed: (model.answerCount != widget.queCount || _isNavigating)
                                ? null
                                : () async {
                              if (checkFormKey.currentState!.validate()) {
                                setState(() => _isNavigating = true);
                                await Navigator.of(context).push(MaterialPageRoute(
                                  settings: const RouteSettings(name: '/AnswerMakeNewCheckPage'),
                                  builder: (context) => AnswerMakeNewCheckPage(
                                    title: widget.title,
                                    peopleLimit: widget.peopleLimit,
                                    list: model.list,
                                    myid: widget.myid,
                                    roomid: widget.roomid,
                                    queid: widget.queid,
                                    startTime: widget.startTime,
                                    timeLimit: widget.timeLimit,
                                  ),
                                ));
                                if (mounted) setState(() => _isNavigating = false);
                              }
                            },
                            child: Align(
                              alignment: const Alignment(0, -0.2),
                              child: Murecho('確認する', 20),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: _height * 0.02),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // --- 選択問題ウィジェット ---
  Widget _buildSelectQuestion(AnswerMakeModel model, int itemIndex, dynamic item, double height, double width) {
    // contentListをList<dynamic>として取得（Firestoreの保存形式に合わせる）
    final List<dynamic> options = item['contentList'] is List ? item['contentList'] : [];

    return Column(
      children: [
        SizedBox(height: height * 0.02),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            '${item['title']}',
            softWrap: true, // はみ出し防止
            style: const TextStyle(
              fontFamily: 'Murecho',
              fontWeight: FontWeight.w400,
              fontSize: 20,
            ),
          ),
        ),
        SizedBox(height: height * 0.02),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '正解:\n${item['truePoint']}pt',
                textAlign: TextAlign.center,
                style: const TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 20),
              ),
              const Expanded(child: SizedBox()),
              Text(
                '不正解:\n${item['falsePoint']}pt',
                textAlign: TextAlign.center,
                style: const TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 20),
              ),
            ],
          ),
        ),
        ListView.builder(
          itemCount: options.length,
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemBuilder: (BuildContext context, int index) {
            final String optionText = options[index].toString();

            // 管理用ワードの除外（リスト形式でも必要であれば）
            if (optionText == '消す' || optionText == '未入力') return const SizedBox.shrink();

            final isSelected = item['guess'] == optionText;

            return ListTile(
              contentPadding: EdgeInsets.zero,
              title: Row(
                children: [
                  Flexible(
                    child: SizedBox(
                      width: width * 0.9,
                      child: Text(
                        "$index : $optionText",
                        softWrap: true, // はみ出し防止
                        style: const TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 18),
                      ),
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.fill,
                    child: IconButton(
                      onPressed: () => model.toggleSelectAnswer(itemIndex, optionText, index),
                      icon: Icon(
                        isSelected ? Icons.check_box : Icons.check_box_outline_blank,
                        color: isSelected ? const Color.fromRGBO(36, 7, 255, 1) : Colors.black26,
                        size: 50,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        Divider(
          color: const Color.fromRGBO(36, 7, 255, 1),
          thickness: 2,
          height: height * 0.02,
          indent: 20,
          endIndent: 20,
        ),
        SizedBox(height: height * 0.02),
      ],
    );
  }

  // --- 記述問題ウィジェット ---
  Widget _buildWordQuestion(AnswerMakeModel model, int itemIndex, dynamic item, double height, double width) {
    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            '${item['title']}',
            softWrap: true, // はみ出し防止
            style: const TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 20),
          ),
        ),
        SizedBox(height: height * 0.02),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '正解:\n${item['truePoint']}pt',
                textAlign: TextAlign.center,
                style: const TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 20),
              ),
              const Expanded(child: SizedBox()),
              Text(
                '不正解:\n${item['falsePoint']}pt',
                textAlign: TextAlign.center,
                style: const TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 20),
              ),
            ],
          ),
        ),
        SizedBox(height: height * 0.02),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            '注意:\n${item['carful']}',
            softWrap: true, // はみ出し防止
            style: const TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 20),
          ),
        ),
        SizedBox(height: height * 0.02),
        SizedBox(
          width: width * 0.95,
          child: TextFormField(
            maxLength: 50,
            controller: model.controllers[item['id']],
            cursorColor: const Color.fromRGBO(36, 7, 255, 1),
            onChanged: (text) => model.updateWordAnswer(itemIndex, text),
            validator: (text) {
              if (text != null && text.length > 50) return '文字数の上限を超えています';
              return null;
            },
            decoration: InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.symmetric(horizontal: width * 0.025, vertical: height * 0.025),
              focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: Color.fromRGBO(36, 7, 255, 1))),
              hintText: '回答を入力してください',
              hintStyle: const TextStyle(color: Colors.black38),
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        SizedBox(height: height * 0.02),
        Divider(
          color: const Color.fromRGBO(36, 7, 255, 1),
          thickness: 2,
          height: height * 0.02,
          indent: 20,
          endIndent: 20,
        ),
        SizedBox(height: height * 0.02),
      ],
    );
  }
}