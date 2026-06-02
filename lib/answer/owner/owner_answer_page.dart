import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'owner_answer_model.dart';
import 'owner_answer_check_page.dart';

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
  final String? roomname;
  final String? openlimit;
  final String? title;
  final int? queCount;
  final String? myid;
  final String? roomid;
  final String? queid;
  final bool? cancel;
  final String? myname;

  @override
  State<OwnerAnswerPage> createState() => _OwnerAnswerPageState();
}

class _OwnerAnswerPageState extends State<OwnerAnswerPage> {
  final checkFormKey = GlobalKey<FormState>();
  bool _isNavigating = false; // 二重遷移防止フラグ

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    return ChangeNotifierProvider<OwnerAnswerModel>(
      create: (_) => OwnerAnswerModel(
        myid: widget.myid!,
        roomid: widget.roomid!,
        queid: widget.queid!,
      )..fetchContentinfo(),
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: const Color.fromRGBO(36, 7, 255, 1),
          title: const Text(
            '正解を入力',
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
        body: Consumer<OwnerAnswerModel>(builder: (context, model, child) {
          // 通信エラー時の表示
          if (model.status == FetchStatus.error) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('データの読み込みに失敗しました'),
                  ElevatedButton(
                    onPressed: () => model.fetchContentinfo(),
                    child: const Text('再試行'),
                  )
                ],
              ),
            );
          }

          // 読み込み中の表示
          if (model.status == FetchStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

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
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: model.list.length,
                                itemBuilder: (BuildContext context, int index) {
                                  var item = model.list[index];
                                  if (item['type'] == '選択問題') {
                                    return _buildSelectQuestion(context, model, item, index, _height, _width);
                                  } else {
                                    return _buildTextQuestion(context, model, item, index, _height, _width);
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
                            onPressed: () => Navigator.of(context).pop(),
                            child: Align(alignment: Alignment(0, -0.2), child: Murecho('キャンセル', 18))),
                        SizedBox(width: _width * 0.02),
                        ElevatedButton(
                            style: BlueButtonStyle(_width * 0.45, _height * 0.07),
                            // 回答数チェックと遷移ガード
                            onPressed: (!model.isAllAnswered(widget.queCount) || _isNavigating)
                                ? null
                                : () async {
                              if (checkFormKey.currentState!.validate()) {
                                setState(() => _isNavigating = true);
                                await Navigator.of(context).push(MaterialPageRoute(
                                  settings: const RouteSettings(name: '/OwnerAnswerCheckPage'),
                                  builder: (context) => OwnerAnswerCheckPage(
                                    openlimit: widget.openlimit,
                                    roomname: widget.roomname,
                                    title: widget.title,
                                    list: model.list, // 型を維持したまま渡す
                                    myid: widget.myid,
                                    roomid: widget.roomid,
                                    queid: widget.queid,
                                    cancel: widget.cancel,
                                    myname: widget.myname,
                                  ),
                                ));
                                if (mounted) setState(() => _isNavigating = false);
                              }
                            },
                            child: Align(alignment: Alignment(0, -0.2), child: Murecho('確認する', 20))),
                      ],
                    ),
                  ),
                  SizedBox(height: _height * 0.02),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  // 選択問題のウィジェット
  Widget _buildSelectQuestion(BuildContext context, OwnerAnswerModel model, dynamic item, int itemIndex, double _height, double _width) {
    return Column(
      children: [
        SizedBox(height: _height * 0.02),
        Text('${item['title']}', style: const TextStyle(fontFamily: 'Murecho', fontSize: 20)),
        SizedBox(height: _height * 0.02),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('正解:\n${item['truePoint']}pt', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Murecho', fontSize: 20)),
            const Spacer(),
            Text('不正解:\n${item['falsePoint']}pt', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Murecho', fontSize: 20)),
          ],
        ),
        SizedBox(height: _height * 0.02),
        ListView.builder(
          itemCount: item['contentList'].length,
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemBuilder: (context, optIndex) {
            final optionKey = item['contentList'].keys.elementAt(optIndex);
            final bool isSelected = item['contentList'].values.elementAt(optIndex);
            if (optionKey == '消す' || optionKey == '未入力') return const SizedBox();

            return ListTile(
              title: Row(
                children: [
                  Expanded(
                    child: Text("$optIndex : $optionKey", style: const TextStyle(fontFamily: 'Murecho', fontSize: 18)),
                  ),
                  IconButton(
                    onPressed: () => model.updateSelection(itemIndex, optionKey, optIndex),
                    icon: Icon(
                      isSelected ? Icons.check_box : Icons.check_box_outline_blank,
                      color: isSelected ? const Color.fromRGBO(36, 7, 255, 1) : Colors.black26,
                      size: 50,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const Divider(color: Color.fromRGBO(36, 7, 255, 1), thickness: 2, indent: 20, endIndent: 20),
      ],
    );
  }

  // 記述問題のウィジェット
  Widget _buildTextQuestion(BuildContext context, OwnerAnswerModel model, dynamic item, int itemIndex, double _height, double _width) {
    return Column(
      children: [
        Text('${item['title']}', style: const TextStyle(fontFamily: 'Murecho', fontSize: 20)),
        SizedBox(height: _height * 0.02),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('正解:\n${item['truePoint']}pt', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Murecho', fontSize: 20)),
            const Spacer(),
            Text('不正解:\n${item['falsePoint']}pt', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Murecho', fontSize: 20)),
          ],
        ),
        SizedBox(height: _height * 0.02),
        Text('注意:\n${item['carful']}', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Murecho', fontSize: 20)),
        SizedBox(height: _height * 0.02),
        TextFormField(
          maxLength: 50,
          onChanged: (text) => model.updateTextGuess(itemIndex, text),
          validator: (text) => (text != null && text.length > 50) ? '文字数の上限を超えています' : null,
          decoration: InputDecoration(
            hintText: '答えを50字以内で入力してください',
            border: const OutlineInputBorder(),
            focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: Color.fromRGBO(36, 7, 255, 1))),
          ),
        ),
        const Divider(color: Color.fromRGBO(36, 7, 255, 1), thickness: 2, indent: 20, endIndent: 20),
      ],
    );
  }
}