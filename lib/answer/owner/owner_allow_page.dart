import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/answer/owner/owner_allow_model.dart';
import 'package:qganizer/my/my_home_page.dart';
import 'package:qganizer/my/player_home_page.dart';
import 'package:qganizer/stock/stock_button_page.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/answer/owner/owner_allow_model.dart';
import 'package:qganizer/my/my_home_page.dart';
import 'package:qganizer/my/player_home_page.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class OwnerAllowPage extends StatefulWidget {
  OwnerAllowPage({
    required this.pushId,
    required this.roomid,
    required this.queid,
  });
  final int pushId;
  final String? roomid;
  final String? queid;

  @override
  State<OwnerAllowPage> createState() => _OwnerAllowPageState();
}

class _OwnerAllowPageState extends State<OwnerAllowPage> {
  final myuid = FirebaseAuth.instance.currentUser!.uid;
  bool _isProcessing = false; // ボタン連打ガード用

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    return ChangeNotifierProvider<QueAllowModel>(
      create: (_) => QueAllowModel(roomid: widget.roomid, queid: widget.queid)..fetchDataList(),
      child: Scaffold(
        appBar: AppBar(
          iconTheme: const IconThemeData(color: Colors.white),
          backgroundColor: const Color.fromRGBO(36, 7, 255, 1),
          title: const Text(
            '回答許可申請一覧',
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
        body: Consumer<QueAllowModel>(
          builder: (context, model, child) {
            // 初期読み込み中の表示
            if (model.isLoading && model.list.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            // 通信エラー時の表示
            if (model.hasError && model.list.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('データの取得に失敗しました'),
                    TextButton(
                      onPressed: () => model.fetchDataList(),
                      child: const Text('再試行'),
                    ),
                  ],
                ),
              );
            }

            return Stack(
              children: [
                CustomScrollView(
                  slivers: [
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                            (BuildContext context, int index) {
                          var item = model.list[index];
                          return Padding(
                            padding: const EdgeInsets.all(5.0),
                            child: ElevatedButton(
                              onPressed: _isProcessing ? null : () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    settings: item['id'] == myuid
                                        ? const RouteSettings(name: '/MyHomePage')
                                        : const RouteSettings(name: '/PlayerHomePage'),
                                    builder: (context) => item['id'] == myuid
                                        ? MyHomePage(pushId: widget.pushId)
                                        : PlayerHomePage(pushId: widget.pushId, id: item['id'], idList: const []),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                elevation: 9,
                                foregroundColor: Colors.black,
                                backgroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8.0),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      height: 50,
                                      width: 50,
                                      child: item['icon'] != '' && item['icon'] != null
                                          ? CircleAvatar(
                                        backgroundColor: Colors.white,
                                        backgroundImage: NetworkImage('${item['icon']}'),
                                      )
                                          : const Icon(Icons.account_circle, color: Colors.grey, size: 55),
                                    ),
                                    SizedBox(width: _width * 0.02),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${item['name']}',
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 15),
                                          ),
                                          Text(
                                            '${item['username']}',
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 15),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        ElevatedButton(
                                          style: BlackButtonStyle(_width * 0.2, _height * 0.035),
                                          onPressed: _isProcessing ? null : () async {
                                            setState(() => _isProcessing = true);
                                            await model.deleteItem(item['id']);
                                            if (mounted) setState(() => _isProcessing = false);
                                          },
                                          child: const Text(
                                            '削除',
                                            style: TextStyle(fontFamily: 'Murecho', fontSize: 15),
                                          ),
                                        ),
                                        SizedBox(width: _width * 0.02),
                                        ElevatedButton(
                                          style: item['requestBool'] == false
                                              ? BlueButtonStyle(_width * 0.2, _height * 0.035)
                                              : BlueReverseButtonStyle(_width * 0.2, _height * 0.035),
                                          onPressed: _isProcessing ? null : () async {
                                            setState(() => _isProcessing = true);
                                            await model.chengebool(!item['requestBool'], item['id']);
                                            if (mounted) setState(() => _isProcessing = false);
                                          },
                                          child: Text(
                                            item['requestBool'] == false ? '許可' : '解除',
                                            style: const TextStyle(fontFamily: 'Murecho', fontSize: 15),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                        childCount: model.list.length,
                      ),
                    ),
                    if (model.dataCount != model.list.length && model.list.isNotEmpty)
                      SliverToBoxAdapter(
                        child: Center(
                          child: model.isMoreLoading
                              ? const Padding(padding: EdgeInsets.all(16.0), child: CircularProgressIndicator())
                              : TextButton(
                            onPressed: () => model.fetchReDataList(),
                            child: const Text('さらに読み込む', style: TextStyle(fontFamily: 'Murecho', fontSize: 20)),
                          ),
                        ),
                      ),
                    const SliverToBoxAdapter(child: SizedBox(height: 40)),
                  ],
                ),
                if (model.list.isEmpty && !model.isLoading)
                  const Center(
                    child: Text(
                      '回答許可が申請されていません',
                      style: TextStyle(color: Colors.black38, fontFamily: 'Murecho', fontWeight: FontWeight.w600, fontSize: 15),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}