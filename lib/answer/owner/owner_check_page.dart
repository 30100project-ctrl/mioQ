import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/answer/owner/owner_check_model.dart';
import 'package:qganizer/domain/voteinfo.dart';
import 'package:qganizer/stock/stock_button_page.dart';

import '../../stock/stock_event_page.dart';

class OwnerCheckPage extends StatefulWidget {

  OwnerCheckPage({
    required this.title,
    required this.sub,
    required this.startTime,
    required this.timeLimit,
    required this.peopleCount,
    required this.peopleLimit,
    required this.myid,
    required this.roomid,
    required this.queid,
    required this.finhand,
    required this.myname,
  });
  final String? title;
  final String? sub;
  final Timestamp? startTime;
  final Timestamp? timeLimit;
  final int? peopleCount;
  final int? peopleLimit;
  final String? myid;
  final String? roomid;
  final String? queid;
  final bool? finhand;
  final String? myname;

  @override
  State<OwnerCheckPage> createState() => _OwnerCheckPageState();
}

class _OwnerCheckPageState extends State<OwnerCheckPage> {
  bool _isProcessing = false; // 連打防止フラグ

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    return Scaffold(
        appBar: AppBar(
          backgroundColor: const Color.fromRGBO(36, 7, 255, 1),
          automaticallyImplyLeading: false,
          title: const Text('回答状況を確認', style: TextStyle(fontFamily: 'Murecho', fontSize: 20, color: Colors.white)),
          centerTitle: true,
        ),
        body: ChangeNotifierProvider(
          create: (_) => OwnerCheckModel(
              myid: widget.myid, roomid: widget.roomid,
              queid: widget.queid, myname: widget.myname, title: widget.title)..fetchUser(),
          child: Consumer<OwnerCheckModel>(builder: (context, model, child) {
            // 通信エラー時の再試行UI
            if (model.isError) {
              return Center(child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('データの取得に失敗しました'),
                  ElevatedButton(onPressed: () => model.fetchUser(), child: const Text('再試行')),
                ],
              ));
            }
            if (model.isLoading) return const Center(child: CircularProgressIndicator());

            final List<VoteInfo>? voteinfo = model.voteinfo;
            if (voteinfo == null || voteinfo.isEmpty) return const Center(child: Text('クイズを追加しましょう'));

            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        // 回答受付終了ボタン（連打防止。条件に合致しない場合もグラフは下に続く）
                        if (widget.startTime == widget.timeLimit && widget.finhand == false) ...[
                          ElevatedButton(
                            onPressed: _isProcessing ? null : () async {
                              setState(() => _isProcessing = true);
                              await showDialog(
                                  context: context,
                                  builder: (_) => QueFinhandDialog(
                                      myid: widget.myid,
                                      roomid: widget.roomid,
                                      queid: widget.queid,
                                      title: widget.title,
                                      myname: widget.myname
                                  )
                              );
                              if (mounted) setState(() => _isProcessing = false);
                            },
                            style: BlueReverseButtonStyle(_width * 0.9, _height * 0.07),
                            child: Murecho('回答受付を終了する', 20),
                          ),
                          const SizedBox(height: 20),
                        ],
                        // クイズリスト表示（Visibilityやifの外にあるため常に表示される）
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: voteinfo.length,
                          itemBuilder: (context, index) {
                            final myref = voteinfo[index];
                            return Padding(
                              padding: const EdgeInsets.all(10.0),
                              child: Column(
                                children: [
                                  Text('${myref.title}', style: const TextStyle(fontFamily: 'Murecho', fontSize: 20)),
                                  const SizedBox(height: 10),
                                  // 選択問題のグラフ
                                  if (myref.type == '選択問題')
                                    ListView.builder(
                                      shrinkWrap: true,
                                      physics: const NeverScrollableScrollPhysics(),
                                      itemCount: myref.contentList.length,
                                      itemBuilder: (context, cIndex) {
                                        if (cIndex == 0) return const SizedBox();
                                        final vote = myref.voteCount[cIndex];
                                        final sum = myref.voteCount.fold<int>(0, (int p, int c) => p + c);
                                        final double ratio = sum == 0 ? 0 : vote / sum;

                                        return ListTile(
                                          title: Stack(
                                            alignment: Alignment.centerLeft,
                                            children: [
                                              // グラフバー
                                              FractionallySizedBox(
                                                widthFactor: ratio * 0.8,
                                                child: Container(
                                                  height: 35,
                                                  decoration: BoxDecoration(
                                                    color: const Color.fromRGBO(36, 7, 255, 1).withOpacity(0.2),
                                                    borderRadius: BorderRadius.circular(10),
                                                  ),
                                                ),
                                              ),
                                              // テキスト情報
                                              Row(
                                                children: [
                                                  Expanded(child: Text('$cIndex: ${myref.contentList[cIndex]}', style: const TextStyle(fontSize: 18))),
                                                  Text('$vote票 : ${(ratio * 100).round()}%', style: const TextStyle(fontSize: 18)),
                                                ],
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  const Divider(color: Color.fromRGBO(36, 7, 255, 1), thickness: 2, indent: 20, endIndent: 20),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                // 削除・戻るボタン
                ElevatedButton(
                    onPressed: _isProcessing ? null : () => showDialog(context: context, builder: (_) => QueRemoveDialog(myid: widget.myid, roomid: widget.roomid, queid: widget.queid, title: widget.title, sub: widget.sub)),
                    style: BlueButtonStyle(_width * 0.9, _height * 0.07),
                    child: Murecho('イベントを削除する', 20)
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: BlackButtonStyle(_width * 0.9, _height * 0.07),
                  child: Murecho('戻る', 20),
                ),
                const SizedBox(height: 20),
              ],
            );
          }),
        ));
  }
}