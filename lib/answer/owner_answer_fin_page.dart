import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// 不要な重複インポート（answer_fin_model.dart）を削除し、専用のモデルのみを読み込みます
import 'package:qganizer/answer/owner_answer_fin_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';

class OwnerAnswerFinPage extends StatefulWidget {
  OwnerAnswerFinPage({super.key,
    required this.myid, required this.roomid, required this.queid,
    required this.title, required this.sub, required this.timeLimit,
    required this.timeset, required this.startTime,
  });

  final String myid, roomid, queid, title, sub;
  final Timestamp? timeLimit, timeset, startTime;

  @override
  State<OwnerAnswerFinPage> createState() => _OwnerAnswerFinPageState();
}

class _OwnerAnswerFinPageState extends State<OwnerAnswerFinPage> {
  bool _isProcessing = false;

  // 時刻表示を整形する関数（例: 9:5 -> 09:05）
  String _formatTime(DateTime dt) {
    String hour = dt.hour.toString().padLeft(2, '0');
    String minute = dt.minute.toString().padLeft(2, '0');
    return "${dt.year}/${dt.month}/${dt.day} $hour:$minute";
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
            child: model.status == OwnerFetchStatus.loading
                ? const CircularProgressIndicator()
                : model.status == OwnerFetchStatus.error
                ? _buildErrorView(model)
                : SingleChildScrollView(
              child: Column(
                children: [
                  _buildHeader(_width),
                  _buildAnnouncementSection(context, _width, _height),
                  if (model.userAnswers.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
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
                        return _buildResultItem(myref, answerData, _width);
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

  Widget _buildErrorView(OwnerAnswerFinModel model) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('通信エラーが発生しました', style: TextStyle(fontFamily: 'Murecho')),
        const SizedBox(height: 10),
        ElevatedButton(onPressed: () => model.fetchUser(), child: const Text('再試行')),
      ],
    );
  }

  Widget _buildHeader(double _width) {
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
              const SizedBox(height: 15),
              const Text('説明:', style: TextStyle(fontFamily: 'Murecho', fontSize: 20)),
              Text(widget.sub, style: const TextStyle(fontFamily: 'Murecho', fontSize: 20)),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildAnnouncementSection(BuildContext context, double _width, double _height) {
    if (widget.timeset == null) return const SizedBox();
    final a = widget.timeset!.toDate();
    if (a.isBefore(DateTime.now())) return const SizedBox();

    return Column(
      children: [
        Text(
          textAlign: TextAlign.center,
          'プレイヤーには\n${_formatTime(a)}\nに答えを発表する予定です。',
          style: const TextStyle(fontFamily: 'Murecho', fontSize: 20),
        ),
        const SizedBox(height: 15),
        ElevatedButton(
          style: BlueReverseButtonStyle(_width * 0.9, _height * 0.07),
          onPressed: _isProcessing ? null : () {
            showDialog(context: context, builder: (_) => QueTimesetCancelDialog(
              myid: widget.myid, roomid: widget.roomid, queid: widget.queid, title: widget.title,
            ));
          },
          child: const Text('答えの発表を中止する', style: TextStyle(fontFamily: 'Murecho', fontSize: 20)),
        ),
        const Divider(color: Color.fromRGBO(36, 7, 255, 1), thickness: 2, indent: 20, endIndent: 20),
      ],
    );
  }

  Widget _buildResultItem(dynamic myref, Map<String, dynamic> answerData, double _width) {
    final bool result = answerData['result'] ?? false;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Text('${myref.title}', style: const TextStyle(fontFamily: 'Murecho', fontSize: 20))),
          const SizedBox(height: 10),
          _buildInfoText('あなたの回答:', '${answerData['guess']}'),
          _buildInfoText('正解:', '${myref.answer}'),
          const SizedBox(height: 10),
          Row(
            children: [
              const Text('判定: ', style: TextStyle(fontFamily: 'Murecho', fontSize: 20)),
              Text(result ? '◯' : '❌', style: TextStyle(color: result ? Colors.blue : Colors.red, fontSize: 30, fontWeight: FontWeight.bold)),
              const Spacer(),
              const Text('得点: ', style: TextStyle(fontFamily: 'Murecho', fontSize: 20)),
              Text('${answerData['point']}', style: const TextStyle(fontFamily: 'Murecho', fontSize: 20)),
            ],
          ),
          const Divider(color: Color.fromRGBO(36, 7, 255, 1), thickness: 2),
        ],
      ),
    );
  }

  Widget _buildInfoText(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontFamily: 'Murecho', fontSize: 20)),
        Text(value, style: const TextStyle(fontFamily: 'Murecho', fontSize: 20), softWrap: true),
      ],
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