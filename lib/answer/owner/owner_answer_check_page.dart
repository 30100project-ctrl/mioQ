import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';
import 'owner_answer_check_model.dart';

class OwnerAnswerCheckPage extends StatefulWidget {
  OwnerAnswerCheckPage({
    required this.openlimit,
    required this.roomname,
    required this.title,
    required this.list,
    required this.myid,
    required this.roomid,
    required this.queid,
    required this.cancel,
    required this.myname,
  });

  String? openlimit;
  String? roomname;
  String? title;
  String? myid;
  String? roomid;
  String? queid;
  String? myname;
  var list;
  bool? cancel;

  @override
  State<OwnerAnswerCheckPage> createState() => _OwnerAnswerCheckPageState(
    openlimit: openlimit ,roomname: roomname,
    title:title, list: list, myid:myid,
    roomid: roomid, queid: queid,cancel: cancel,myname: myname,
  );
}

class _OwnerAnswerCheckPageState extends State<OwnerAnswerCheckPage> {
  _OwnerAnswerCheckPageState({
    required this.roomname,
    required this.openlimit,
    required this.title,
    required this.list,
    required this.myid,
    required this.roomid,
    required this.queid,
    required this.cancel,
    required this.myname,
  });

  String? roomname;
  String? openlimit;
  String? title;
  String? myid;
  String? roomid;
  String? queid;
  String? myname;
  bool? cancel;
  var list;

  bool now = true;
  bool timeset = false;
  bool _isProcessing = false; // 連打ガード

  DateTime? startSelectedDate;
  TimeOfDay? startSelectedTime;
  String announce = '';

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<OwnerAnswerCheckModel>(
      create: (_) => OwnerAnswerCheckModel(
        roomname: roomname,
        openlimit: openlimit,
        myid: myid,
        roomid: roomid,
        queid: queid,
        guessList: list,
        title: title,
        myname: myname,
      ),
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Color.fromRGBO(36, 7, 255, 1),
          title: Text(
            '正解の確認',
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 20, color: Colors.white),
          ),
          centerTitle: true,
        ),
        body: Consumer<OwnerAnswerCheckModel>(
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
                            SizedBox(width: _width * 0.02),
                            Text('すぐ発表する', style: TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 20)),
                            Expanded(child: SizedBox()),
                            IconButton(
                              onPressed: _isProcessing ? null : (){
                                setState(() {
                                  if(now == false){
                                    now = true;
                                    timeset = false;
                                  }
                                });
                              },
                              icon: Icon(
                                now == false ? Icons.check_box_outline_blank : Icons.check_box,
                                color: now == false ? Colors.black26 : Color.fromRGBO(36, 7, 255, 1),
                                size: 50,
                              ),
                            ),
                            SizedBox(width: _width * 0.02)
                          ],
                        ),
                        Row(
                          children: [
                            SizedBox(width: _width * 0.02),
                            Text('発表時間を指定する', style: TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 20)),
                            Expanded(child: SizedBox()),
                            IconButton(
                              onPressed: _isProcessing ? null : (){
                                setState(() {
                                  if(timeset == false){
                                    timeset = true;
                                    now = false;
                                  }
                                });
                              },
                              icon: Icon(
                                timeset == false ? Icons.check_box_outline_blank : Icons.check_box,
                                color: timeset == false ? Colors.black26 : Color.fromRGBO(36, 7, 255, 1),
                                size: 50,
                              ),
                            ),
                            SizedBox(width: _width * 0.02)
                          ],
                        ),
                        Visibility(
                          visible: timeset == true,
                          child: Row(
                            children: [
                              SizedBox(width: _width * 0.08),
                              Text('発表時間', style: TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 18)),
                              Expanded(child: SizedBox()),
                              // 日付選択（高さ固定を廃止）
                              _buildDatePickerBox(_width * 0.3, startSelectedDate != null ? '${startSelectedDate?.year}/${startSelectedDate?.month}/${startSelectedDate?.day}' : '日付を選択', () => _startPickDate(context)),
                              Expanded(child: SizedBox()),
                              // 時刻選択（高さ固定を廃止）
                              _buildDatePickerBox(_width * 0.3, startSelectedTime != null ? '${startSelectedTime?.hour}:${startSelectedTime?.minute.toString().padLeft(2, '0')}' : '時刻を選択', () => _startPickTime(context)),
                              SizedBox(width: _width * 0.033)
                            ],
                          ),
                        ),
                        SizedBox(height: _height * 0.02),
                        if (announce != '') Text(announce, style: TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 20, color: Colors.red)),
                        if (announce != '') SizedBox(height: _height * 0.02),
                        Row(
                          children: [
                            SizedBox(width: _width * 0.05),
                            Align(alignment: Alignment.centerLeft, child: Text('イベント:', style: TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 20))),
                          ],
                        ),
                        Row(
                          children: [
                            SizedBox(width: _width * 0.05),
                            Expanded(child: Align(alignment: Alignment.centerLeft, child: Text('$title', style: TextStyle(fontFamily: 'Murecho', fontWeight: FontWeight.w400, fontSize: 20)))),
                          ],
                        ),
                        Divider(color: Color.fromRGBO(36, 7, 255, 1), thickness: 2, height: _height * 0.02, indent: 20, endIndent: 20),
                        Expanded(
                          child: SingleChildScrollView(
                            child: ListView.builder(
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                itemCount: list.length,
                                itemBuilder: (BuildContext context, int index) {
                                  var item = list[index];
                                  return ListTile(
                                    title:Column(
                                      children: [
                                        SizedBox(height: _height * 0.01),
                                        Align(alignment: Alignment.centerLeft, child: Text('クイズ:', style: TextStyle(fontFamily: 'Murecho', fontSize: 20))),
                                        Align(alignment: Alignment.centerLeft, child: Text('${item['title']}', style: TextStyle(fontFamily: 'Murecho', fontSize: 20))),
                                        SizedBox(height: _height * 0.02),
                                        Align(alignment: Alignment.centerLeft, child: Text('正解:', style: TextStyle(fontFamily: 'Murecho', fontSize: 20))),
                                        Align(alignment: Alignment.centerLeft, child: Text(item['type'] == '選択問題' ? "${item['vote']} : ${item['guess']}" : "${item['guess']}", style: TextStyle(fontFamily: 'Murecho', fontSize: 20))),
                                        SizedBox(height: _height * 0.02),
                                        Divider(color: Color.fromRGBO(36, 7, 255, 1), thickness: 2, height: _height * 0.02, indent: 20, endIndent: 20),
                                      ],
                                    ),
                                  );
                                }
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ElevatedButton(
                                  onPressed: _isProcessing ? null : () => Navigator.of(context).pop(),
                                  style: BlackButtonStyle(_width * 0.45 , _height * 0.07),
                                  child: Align(alignment: Alignment(0, -0.2), child: Murecho('戻る', 20))
                              ),
                              SizedBox(width: _width * 0.02),
                              ElevatedButton(
                                  onPressed: _isProcessing ? null : () => _confirmAction(model),
                                  style: BlueButtonStyle(_width * 0.45, _height * 0.07),
                                  child: Align(alignment: Alignment(0, -0.2), child: Murecho('確定する', 20))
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
                      color: Colors.black45,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(color: Colors.white),
                            SizedBox(height: 10),
                            Text(model.loadingMessage, style: TextStyle(color: Colors.white, fontFamily: 'Murecho', fontSize: 16)),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            }
        ),
      ),
    );
  }

  // レイアウト崩れ防止用の日時ボックスビルダ
  Widget _buildDatePickerBox(double width, String text, VoidCallback onTap) {
    return InkWell(
      onTap: _isProcessing ? null : onTap,
      child: Container(
        width: width,
        padding: EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(border: Border.all(color: Colors.black38), borderRadius: BorderRadius.circular(5)),
        child: Text(text, textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Murecho', fontSize: 16, color: Color.fromRGBO(36, 7, 255, 1))),
      ),
    );
  }

  void _confirmAction(OwnerAnswerCheckModel model) async {
    if(timeset == true && (startSelectedTime == null || startSelectedDate == null)){
      setState(() => announce = '発表日付を入力してください');
      return;
    }

    setState(() {
      announce = '';
      _isProcessing = true;
    });

    DateTime? starttime;
    if (timeset) {
      starttime = DateTime(startSelectedDate!.year, startSelectedDate!.month, startSelectedDate!.day, startSelectedTime!.hour, startSelectedTime!.minute);
    }

    try {
      await showDialog<void>(
          context: context,
          builder: (_) => OwnerAnswerDialog(
            openlimit: widget.openlimit,
            roomname: widget.roomname,
            title: widget.title,
            list: widget.list,
            myid: widget.myid,
            roomid: widget.roomid,
            queid: widget.queid,
            now: now,
            timeset: timeset,
            time: starttime != null ? Timestamp.fromDate(starttime) : null,
            myname: widget.myname,
            cancel: widget.cancel,
          )
      );
    } catch (e) {
      // ★ 通信エラーやタイムアウトが発生した場合のダイアログを表示
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('通信エラー', style: TextStyle(fontFamily: 'Murecho')),
            content: const Text('サーバーとの通信に失敗しました。電波の良い環境で再度お試しください。', style: TextStyle(fontFamily: 'Murecho')),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('了解'),
              ),
            ],
          ),
        );
      }
    } finally {
      // ★ 成功しても失敗しても、ボタンを再度押せるようにする
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  Future _startPickDate(BuildContext context) async {
    final initialDate = DateTime.now();
    final newDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(DateTime.now().year),
      lastDate: DateTime(DateTime.now().year + 10),
      builder: (context, child) => Theme(data: Theme.of(context).copyWith(colorScheme: ColorScheme.light(primary: Color.fromRGBO(36, 7, 255, 1))), child: child!),
    );
    if (newDate != null) setState(() => startSelectedDate = newDate);
  }

  Future _startPickTime(BuildContext context) async {
    final initialTime = TimeOfDay(hour: 10, minute: 0);
    final newTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) => Theme(data: Theme.of(context).copyWith(colorScheme: ColorScheme.light(primary: Color.fromRGBO(36, 7, 255, 1))), child: child!),
    );
    if (newTime != null) setState(() => startSelectedTime = newTime);
  }
}