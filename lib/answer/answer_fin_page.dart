import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/answer/answer_fin_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';

import '../domain/quecontentinfo.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'answer_fin_model.dart';

class AnswerFinPage extends StatefulWidget {
  AnswerFinPage({super.key,
    required this.myid, required this.roomid, required this.queid,
    required this.title, required this.sub, required this.timeLimit,
    required this.timeset, required this.startTime,
  });

  final String myid, roomid, queid, title, sub;
  final dynamic timeLimit, timeset, startTime;

  @override
  State<AnswerFinPage> createState() => _AnswerFinPageState();
}

class _AnswerFinPageState extends State<AnswerFinPage> {
  bool _isProcessing = false;

  void _showRetryDialog(BuildContext context, OwnerAnswerFinModel model) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('通信エラー', style: TextStyle(fontFamily: 'Murecho')),
        content: const Text('サーバーとの通信に失敗しました。電波の良い環境で再度お試しください。',
            style: TextStyle(fontFamily: 'Murecho')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('キャンセル')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              model.fetchUser();
            },
            child: const Text('再読み込み'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    return ChangeNotifierProvider<OwnerAnswerFinModel>(
      create: (_) => OwnerAnswerFinModel(myid: widget.myid, roomid: widget.roomid, queid: widget.queid)..fetchUser(),
      child: Consumer<OwnerAnswerFinModel>(builder: (context, model, child) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: const Color.fromRGBO(36, 7, 255, 1),
            automaticallyImplyLeading: false,
            title: const Text('結果を確認', style: TextStyle(fontFamily: 'Murecho', color: Colors.white, fontSize: 20)),
            centerTitle: true,
          ),
          body: Center(
            child: model.status == FetchStatus.loading
                ? const CircularProgressIndicator()
                : model.status == FetchStatus.error
                ? ElevatedButton(onPressed: () => model.fetchUser(), child: const Text('エラーが発生しました。再試行'))
                : SingleChildScrollView(
              child: Column(
                children: [
                  _buildHeader(_width, _height),
                  if (model.userAnswers.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Text('あなたは答えていません', style: TextStyle(fontFamily: 'Murecho', fontSize: 20)),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: model.quecontentinfo?.length ?? 0,
                      itemBuilder: (context, index) {
                        final myref = model.quecontentinfo![index];
                        final answerData = model.userAnswers[myref.id];
                        if (answerData == null) return const SizedBox();

                        return _buildResultItem(context, myref, answerData, _width, _height);
                      },
                    ),
                  _buildFooter(model, _width, _height),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildHeader(double _width, double _height) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Container(
        width: _width * 0.9,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black26),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('イベント:', style: TextStyle(fontFamily: 'Murecho', fontSize: 20)),
            Text(widget.title, style: const TextStyle(fontFamily: 'Murecho', fontSize: 20)),
            if (widget.sub.isNotEmpty) ...[
              const SizedBox(height: 10),
              const Text('説明:', style: TextStyle(fontFamily: 'Murecho', fontSize: 20)),
              Text(widget.sub, style: const TextStyle(fontFamily: 'Murecho', fontSize: 20)),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildResultItem(BuildContext context, dynamic myref, Map<String, dynamic> answerData, double _width, double _height) {
    final bool result = answerData['result'] ?? false;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      child: Column(
        children: [
          Text('${myref.title}', style: const TextStyle(fontFamily: 'Murecho', fontSize: 20)),
          const SizedBox(height: 10),
          _buildInfoRow('あなたの回答:', '${answerData['guess']}', _width),
          _buildInfoRow('正解:', '${myref.answer}', _width),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('判定: ', style: TextStyle(fontFamily: 'Murecho', fontSize: 20)),
              Text(result ? '◯' : '❌',
                  style: TextStyle(
                    color: result ? Colors.blue : Colors.red,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  )),
              const Spacer(),
              const Text('得点: ', style: TextStyle(fontFamily: 'Murecho', fontSize: 20)),
              Text('${answerData['point']}', style: const TextStyle(fontFamily: 'Murecho', fontSize: 20)),
            ],
          ),
          const Divider(color: Color.fromRGBO(36, 7, 255, 1), thickness: 2, indent: 20, endIndent: 20),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, double _width) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontFamily: 'Murecho', fontSize: 20)),
          Text(value, style: const TextStyle(fontFamily: 'Murecho', fontSize: 20), softWrap: true),
        ],
      ),
    );
  }

  Widget _buildFooter(OwnerAnswerFinModel model, double _width, double _height) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('獲得した得点', style: TextStyle(fontFamily: 'Murecho', fontSize: 30, fontWeight: FontWeight.w500)),
              Text(model.sum == null ? '0' : '${model.sum}', style: const TextStyle(fontFamily: 'Murecho', fontSize: 30, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
        ElevatedButton(
          style: BlackButtonStyle(_width * 0.95, _height * 0.07),
          onPressed: () => Navigator.pop(context),
          child: Murecho('戻る', 20),
        ),
        const SizedBox(height: 40),
      ],
    );
  }
}