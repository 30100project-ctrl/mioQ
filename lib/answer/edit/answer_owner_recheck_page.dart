// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:qganizer/answer/edit/answer_owner_recheck_model.dart';
// import 'package:qganizer/stock/stock_button_page.dart';
// import 'package:qganizer/stock/stock_event_page.dart';
//
// // ★★★★★【最終・完全・決定版修正】★★★★★
// // 1. StatefulWidgetのクラス定義をFlutterの正しい作法に修正
// class AnswerOwnerRecheckPage extends StatefulWidget {
//   // コンストラクタは`const`にし、keyを受け取る
//   const AnswerOwnerRecheckPage({
//     super.key,
//     required this.title,
//     required this.startTime,
//     required this.timeLimit,
//     required this.list,
//     required this.myid,
//     required this.roomid,
//     required this.queid,
//   });
//
//   // フィールドはすべて `final` にする
//   final String? title;
//   final Timestamp? startTime;
//   final Timestamp? timeLimit;
//   final String? myid;
//   final String? roomid;
//   final String? queid;
//   final dynamic list;
//
//   @override
//   // `createState`は引数を取らず、シンプルにStateオブジェクトを返す
//   State<AnswerOwnerRecheckPage> createState() => _AnswerOwnerRecheckPageState();
// }
//
// // ★★★★★【最終・完全・決定版修正】★★★★★
// // 2. Stateクラスの定義をFlutterの正しい作法に修正
// class _AnswerOwnerRecheckPageState extends State<AnswerOwnerRecheckPage> {
//   // Stateクラスはコンストラクタを持たず、重複するフィールドも持たない
//
//   @override
//   Widget build(BuildContext context) {
//     DateTime nowtime;
//     // Stateクラスからは `widget.` を使ってStatefulWidgetのデータにアクセスする
//     final e = widget.timeLimit?.toDate();
//     double _height = MediaQuery.of(context).size.height;
//     double _width = MediaQuery.of(context).size.width;
//     return ChangeNotifierProvider<AnswerOwnerRecheckModel>(
//       create: (_) => AnswerOwnerRecheckModel(),
//       child: Scaffold(
//         appBar: AppBar(
//           automaticallyImplyLeading: false,
//           backgroundColor: Color.fromRGBO(36, 7, 255, 1),
//           title: Text(
//             textAlign: TextAlign.center,
//             '回答の確認',
//             style: TextStyle(
//               fontFamily: 'Murecho',//カスタムフォント
//               fontWeight: FontWeight.w400,
//               fontSize: 20,
//               color: Colors.white,
//             ),
//           ),
//           centerTitle: true,
//         ),
//         body: Consumer<AnswerOwnerRecheckModel>(
//             builder: (context, model, child) {
//               return Stack(
//                 children: [
//                   Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: <Widget>[
//                         SizedBox(
//                           height: _height * 0.02,
//                         ),
//                         Row(
//                           children: [
//                             SizedBox(
//                               width: _width * 0.05,
//                             ),
//                             Align(
//                               alignment: Alignment.centerLeft,
//                               child: Text(
//                                 'キュータイトル:',
//                                 style: TextStyle(
//                                   fontFamily: 'Murecho',//カスタムフォント
//                                   fontWeight: FontWeight.w400,
//                                   fontSize: 20,
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                         Row(
//                           children: [
//                             SizedBox(
//                               width: _width * 0.05,
//                             ),
//                             Expanded(
//                               child: Align(
//                                 alignment: Alignment.centerLeft,
//                                 child: Text(
//                                   // `widget.` を使ってアクセス
//                                   '${widget.title}',
//                                   style: TextStyle(
//                                     fontFamily: 'Murecho',//カスタムフォント
//                                     fontWeight: FontWeight.w400,
//                                     fontSize: 20,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                         Divider(
//                           color:  Color.fromRGBO(36, 7, 255, 1),
//                           thickness: 2,
//                           height: _height * 0.02,
//                           indent: 20,
//                           endIndent: 20,
//                         ),
//                         Expanded(
//                           child: SingleChildScrollView(
//                             child: Column(
//                               children: [
//                                 ListView.builder(
//                                     shrinkWrap: true,
//                                     physics: NeverScrollableScrollPhysics(),
//                                     // `widget.` を使ってアクセス
//                                     itemCount: widget.list.length,
//                                     itemBuilder: (BuildContext context, int index) {
//                                       var item = widget.list[index];
//                                       return ListTile(
//                                         title:Column(
//                                           children: [
//                                             SizedBox(
//                                               height: _height * 0.01,
//                                             ),
//                                             Align(
//                                               alignment: Alignment.centerLeft,
//                                               child: Text(
//                                                 'キュー:',
//                                                 style: TextStyle(
//                                                   fontFamily: 'Murecho',//カスタムフォント
//                                                   fontWeight: FontWeight.w400,
//                                                   fontSize: 20,
//                                                 ),
//                                               ),
//                                             ),
//                                             Align(
//                                               alignment: Alignment.centerLeft,
//                                               child: Text(
//                                                 '${item['title']}',
//                                                 style: TextStyle(
//                                                   fontFamily: 'Murecho',//カスタムフォント
//                                                   fontWeight: FontWeight.w400,
//                                                   fontSize: 20,
//                                                 ),
//                                               ),
//                                             ),
//                                             SizedBox(
//                                               height: _height * 0.02,
//                                             ),
//                                             Align(
//                                               alignment: Alignment.centerLeft,
//                                               child: Text(
//                                                 'あなたの回答',
//                                                 style: TextStyle(
//                                                   fontFamily: 'Murecho',//カスタムフォント
//                                                   fontWeight: FontWeight.w400,
//                                                   fontSize: 20,
//                                                 ),
//                                               ),
//                                             ),
//                                             Align(
//                                               alignment: Alignment.centerLeft,
//                                               child: Text(
//                                                 textAlign: TextAlign.left,
//                                                 item['type'] == '選択問題' ?
//                                                 "${item['vote']}" + " : " + "${item['guess']}" :
//                                                 "${item['guess']}",
//                                                 style: TextStyle(
//                                                   fontFamily: 'Murecho',//カスタムフォント
//                                                   fontWeight: FontWeight.w400,
//                                                   fontSize: 20,
//                                                 ),
//                                               ),
//                                             ),
//                                             SizedBox(
//                                               height: _height * 0.02,
//                                             ),
//                                             Divider(
//                                               color:  Color.fromRGBO(36, 7, 255, 1),
//                                               thickness: 2,
//                                               height: _height * 0.02,
//                                               indent: 20,
//                                               endIndent: 20,
//                                             ),
//                                             SizedBox(
//                                               height: _height * 0.02,
//                                             ),
//                                           ],
//                                         ),
//                                       );
//                                     }
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                         Align(
//                           alignment: Alignment.bottomCenter,
//                           child:
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               ElevatedButton(
//                                   child:Align(
//                                       alignment: Alignment(0, -0.2),
//                                       child: Murecho('戻る', 20)
//                                   ),
//                                   onPressed: () {
//                                     Navigator.of(context).pop();
//
//                                   },
//                                   style: BlackButtonStyle(_width * 0.45 , _height * 0.07)
//                               ),
//                               SizedBox(
//                                 width: _width * 0.02,
//                               ),
//                               ElevatedButton(
//                                   child:Align(
//                                       alignment: Alignment(0, -0.2),
//                                       child: Murecho('回答する', 20)
//                                   ),
//                                   onPressed: () async{
//                                     // `widget.` を使ってアクセス
//                                     model.myid = widget.myid;
//                                     model.roomid = widget.roomid;
//                                     model.queid = widget.queid;
//                                     model.guessList = widget.list;
//                                     nowtime = DateTime.now();
//                                     await model.gudgefinhand(widget.myid, widget.roomid, widget.queid);
//
//                                     if (!mounted) return;
//
//                                     if(nowtime.isBefore(e!) == false &&
//                                         widget.startTime != widget.timeLimit ||
//                                         model.finhand == true){
//                                       showDialog<void>(
//                                           context: context,
//                                           builder: (_) {
//                                             return
//                                               FinhandDialog(
//                                               );
//                                           });
//                                     }else if(model.delete == true){
//                                       showDialog<void>(
//                                           context: context,
//                                           builder: (_) {
//                                             return
//                                               DeleteDialog(
//                                               );
//                                           });
//                                     }else{
//                                       if(widget.startTime != widget.timeLimit ||
//                                           nowtime.isBefore(e!) == true
//                                       ){
//                                         await model.finalTimeGudge1(widget.timeLimit!);
//
//                                         if (!mounted) return;
//
//                                         if(model.finalGudgeBool == false){
//                                           showDialog<void>(
//                                               context: context,
//                                               barrierDismissible: false,
//                                               builder: (_) {
//                                                 return
//                                                   TimeOverDialog(
//                                                   );
//                                               });
//                                         }else{
//                                           model.startLoading();
//                                           bool success = false;
//                                           try{
//                                             await model.makeanswer();
//                                             success = true;
//                                           } finally {
//                                             model.endingLoading();
//                                           }
//                                           if (mounted && success) {
//                                             Navigator.of(context).popUntil(ModalRoute.withName('/RoomMyPage'));
//                                           }
//                                         }
//                                       }else if(widget.startTime == widget.timeLimit &&
//                                           model.finhand == true){
//                                         showDialog<void>(
//                                             context: context,
//                                             barrierDismissible: false,
//                                             builder: (_) {
//                                               return
//                                                 TimeOverDialog(
//                                                 );
//                                             });
//                                       }else{
//                                         model.startLoading();
//                                         bool success = false;
//                                         try{
//                                           await model.makeanswer();
//                                           success = true;
//                                         }finally{
//                                           model.endingLoading();
//                                         }
//
//                                         if (mounted && success) {
//                                           Navigator.of(context).popUntil(ModalRoute.withName('/RoomMyPage'));
//                                         }
//                                       }
//                                     }
//                                   },
//                                   style: BlueButtonStyle(_width * 0.45, _height * 0.07)
//                               ),
//                             ],
//                           ),
//
//                         ),
//                         SizedBox(
//                           height: _height * 0.02,
//                         ),
//                       ],
//                     ),
//                   ),
//                   if(model.isLoading)
//                     Container(
//                       color: Colors.black38,
//                       child: Center(
//                         child: CircularProgressIndicator(),
//                       ),
//                     ),
//                 ],
//               );
//             }
//         ),
//       ),
//     );
//   }
// }
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/answer/edit/answer_owner_recheck_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';

class AnswerOwnerRecheckPage extends StatefulWidget {
  const AnswerOwnerRecheckPage({
    super.key,
    required this.title,
    required this.startTime,
    required this.timeLimit,
    required this.list,
    required this.myid,
    required this.roomid,
    required this.queid,
  });

  final String? title;
  final Timestamp? startTime;
  final Timestamp? timeLimit;
  final String? myid;
  final String? roomid;
  final String? queid;
  final dynamic list;

  @override
  State<AnswerOwnerRecheckPage> createState() => _AnswerOwnerRecheckPageState();
}

class _AnswerOwnerRecheckPageState extends State<AnswerOwnerRecheckPage> {
  @override
  Widget build(BuildContext context) {
    final e = widget.timeLimit?.toDate();
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    return ChangeNotifierProvider<AnswerOwnerRecheckModel>(
      create: (_) => AnswerOwnerRecheckModel(),
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: const Color.fromRGBO(36, 7, 255, 1),
          title: const Text(
            '回答の確認',
            style: TextStyle(
              fontFamily: 'Murecho',
              fontWeight: FontWeight.w400,
              fontSize: 20,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
        ),
        body: Consumer<AnswerOwnerRecheckModel>(
          builder: (context, model, child) {
            return Stack(
              children: [
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      SizedBox(height: _height * 0.02),
                      Row(
                        children: [
                          SizedBox(width: _width * 0.05),
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'キュータイトル:',
                              style: TextStyle(
                                fontFamily: 'Murecho',
                                fontWeight: FontWeight.w400,
                                fontSize: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          SizedBox(width: _width * 0.05),
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '${widget.title}',
                                style: const TextStyle(
                                  fontFamily: 'Murecho',
                                  fontWeight: FontWeight.w400,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Divider(
                        color: const Color.fromRGBO(36, 7, 255, 1),
                        thickness: 2,
                        height: _height * 0.02,
                        indent: 20,
                        endIndent: 20,
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: widget.list.length,
                                itemBuilder: (BuildContext context, int index) {
                                  var item = widget.list[index];
                                  return ListTile(
                                    title: Column(
                                      children: [
                                        SizedBox(height: _height * 0.01),
                                        const Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            'キュー:',
                                            style: TextStyle(
                                              fontFamily: 'Murecho',
                                              fontWeight: FontWeight.w400,
                                              fontSize: 20,
                                            ),
                                          ),
                                        ),
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            '${item['title']}',
                                            style: const TextStyle(
                                              fontFamily: 'Murecho',
                                              fontWeight: FontWeight.w400,
                                              fontSize: 20,
                                            ),
                                          ),
                                        ),
                                        SizedBox(height: _height * 0.02),
                                        const Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            'あなたの回答',
                                            style: TextStyle(
                                              fontFamily: 'Murecho',
                                              fontWeight: FontWeight.w400,
                                              fontSize: 20,
                                            ),
                                          ),
                                        ),
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            item['type'] == '選択問題'
                                                ? "${item['vote']} : ${item['guess']}"
                                                : "${item['newGuess']}",
                                            style: const TextStyle(
                                              fontFamily: 'Murecho',
                                              fontWeight: FontWeight.w400,
                                              fontSize: 20,
                                            ),
                                          ),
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
                            ],
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton(
                              child: Align(
                                alignment: const Alignment(0, -0.2),
                                child: Murecho('戻る', 20),
                              ),
                              onPressed: () {
                                Navigator.of(context).pop();
                              },
                              style: BlackButtonStyle(_width * 0.45, _height * 0.07),
                            ),
                            SizedBox(width: _width * 0.02),
                            ElevatedButton(
                              child: Align(
                                alignment: const Alignment(0, -0.2),
                                child: Murecho('回答する', 20),
                              ),
                              onPressed: () async {
                                model.myid = widget.myid;
                                model.roomid = widget.roomid;
                                model.queid = widget.queid;
                                model.guessList = widget.list;

                                // 1. サーバーの最新ステータス（削除や手動終了）を念のため確認
                                await model.gudgefinhand(widget.myid, widget.roomid, widget.queid);
                                if (!mounted) return;

                                // 2. 削除済みチェック
                                if (model.delete == true) {
                                  showDialog<void>(context: context, builder: (_) => DeleteOwnerDialog());
                                  return;
                                }

                                // 3. 回答処理を実行（サーバー側で厳格な時刻判定が行われる）
                                try {
                                  // contextを渡してダイアログ表示をmodelに任せる
                                  await model.makeanswer(context, widget.timeLimit!);

                                  // 成功時のみ画面を戻す
                                  if (mounted && model.finalGudgeBool != false) {
                                    Navigator.of(context).popUntil(ModalRoute.withName('/RoomMyPage'));
                                  }
                                } catch (e) {
                                  // ここでのエラーはmodel側のcatchで処理され、ダイアログが出る
                                  print("回答ボタン押下後のエラー: $e");
                                }
                              },
                              style: BlueButtonStyle(_width * 0.45, _height * 0.07),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: _height * 0.02),
                    ],
                  ),
                ),
                if (model.isLoading)
                  Container(
                    color: Colors.black38,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}