import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/answer/make/answer_make_new_check_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';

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

  DateTime? startSelectedDate;
  TimeOfDay? startSelectedTime;

  String announce = '';

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return ChangeNotifierProvider<AnswerMakeNewCheckModel>(
      create: (_) => AnswerMakeNewCheckModel(),
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Color.fromRGBO(36, 7, 255, 1),
          title: Text(
            textAlign: TextAlign.center,
            '正解の確認',
            style: TextStyle(
              fontFamily: 'Murecho',//カスタムフォント
              fontWeight: FontWeight.w400,
              fontSize: 20,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
        ),
        body: Consumer<AnswerMakeNewCheckModel>(
            builder: (context, model, child) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    SizedBox(
                      height: _height * 0.02,
                    ),
                    Row(
                      children: [
                        SizedBox(
                          width: _width * 0.02,
                        ),
                        Text(
                          textAlign: TextAlign.left,
                          'すぐ発表する',
                          style: TextStyle(
                            fontFamily: 'Murecho',//カスタムフォント
                            fontWeight: FontWeight.w400,
                            fontSize: 20,
                          ),
                        ),
                        Expanded(child: SizedBox()),
                        FittedBox(
                          fit:BoxFit.fill,
                          child: IconButton(
                            alignment: Alignment.topLeft,
                            padding: EdgeInsets.zero,
                            onPressed: (){
                              setState(() {
                                if(now == false){
                                  now = true;
                                  timeset = false;
                                }
                              });
                            },
                            icon:
                            now == false ?
                            Icon(
                              Icons.check_box_outline_blank,
                              color: Colors.black26,
                              size: 50,
                            ) :
                            Icon(
                              Icons.check_box,
                              color: Color.fromRGBO(36, 7, 255, 1),
                              size: 50,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: _width * 0.02,
                        )
                      ],
                    ),
                    Row(
                      children: [
                        SizedBox(
                          width: _width * 0.02,
                        ),
                        Text(
                          textAlign: TextAlign.left,
                          '発表時間を指定する',
                          style: TextStyle(
                            fontFamily: 'Murecho',//カスタムフォント
                            fontWeight: FontWeight.w400,
                            fontSize: 20,
                          ),
                        ),
                        Expanded(child: SizedBox()),
                        FittedBox(
                          fit:BoxFit.fill,
                          child: IconButton(
                            alignment: Alignment.topLeft,
                            padding: EdgeInsets.zero,
                            onPressed: (){
                              setState(() {
                                if(timeset == false){
                                  timeset = true;
                                  now = false;
                                }
                              });
                            },
                            icon:
                            timeset == false ?
                            Icon(
                              Icons.check_box_outline_blank,
                              color: Colors.black26,
                              size: 50,
                            ) :
                            Icon(
                              Icons.check_box,
                              color: Color.fromRGBO(36, 7, 255, 1),
                              size: 50,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: _width * 0.02,
                        )
                      ],
                    ),
                    SizedBox(
                      width: _width * 0.02,
                    ),
                    //チテキストフィールド　回答開始
                    Visibility(
                      visible: timeset == true,
                      child: Row(
                        children: [
                          SizedBox(
                            width: _width * 0.08,
                          ),
                          //テキスト　回答開始
                          Text(
                            textAlign: TextAlign.center,
                            '発表時間',
                            style: TextStyle(
                              fontFamily: 'Murecho',//カスタムフォント
                              fontWeight: FontWeight.w400,
                              fontSize: 18,
                            ),
                          ),
                          //日付選択
                          Expanded(
                            child: SizedBox(
                            ),
                          ),
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: _width * 0.3,
                                height: _height * 0.06,
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.black38),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),
                              TextButton(
                                onPressed: () => _startPickDate(context),
                                child: Text(
                                  textAlign: TextAlign.left,
                                  startSelectedDate != null ?
                                  '${startSelectedDate?.year}/'
                                      '${startSelectedDate?.month}/'
                                      '${startSelectedDate?.day}' :
                                  '日付を選択',
                                  style: TextStyle(
                                    fontFamily: 'Murecho',//カスタムフォント
                                    fontWeight: FontWeight.w400,
                                    fontSize: 20,
                                    color: Color.fromRGBO(36, 7, 255, 1),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Expanded(child: SizedBox()),
                          //時刻選択
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: _width * 0.3,
                                height: _height * 0.06,
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.black38),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),
                              TextButton(
                                onPressed: () => _startPickTime(context),
                                child: Text(
                                  textAlign: TextAlign.left,
                                  startSelectedTime != null ?
                                  '${startSelectedTime?.hour}:'
                                      '${startSelectedTime?.minute}' :
                                  '時刻を選択',
                                  style: TextStyle(
                                    fontFamily: 'Murecho',//カスタムフォント
                                    fontWeight: FontWeight.w400,
                                    fontSize: 20,
                                    color: Color.fromRGBO(36, 7, 255, 1),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(
                            width: _width * 0.033,
                          )
                        ],
                      ),
                    ),
                    SizedBox(
                      height: _height * 0.02,
                    ),
                    Visibility(
                      visible: announce != '',
                      child: Text(
                        textAlign: TextAlign.left,
                        announce,
                        style: TextStyle(
                          fontFamily: 'Murecho',//カスタムフォント
                          fontWeight: FontWeight.w400,
                          fontSize: 20,
                          color: Colors.red,
                        ),
                      ),
                    ),
                    Visibility(
                      visible: announce != '',
                      child: SizedBox(
                        height: _height * 0.02,
                      ),
                    ),
                    Row(
                      children: [
                        SizedBox(
                          width: _width * 0.05,
                        ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'キュータイトル:',
                            style: TextStyle(
                              fontFamily: 'Murecho',//カスタムフォント
                              fontWeight: FontWeight.w400,
                              fontSize: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        SizedBox(
                          width: _width * 0.05,
                        ),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '$title',
                              style: TextStyle(
                                fontFamily: 'Murecho',//カスタムフォント
                                fontWeight: FontWeight.w400,
                                fontSize: 20,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Divider(
                      color:  Color.fromRGBO(36, 7, 255, 1),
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
                                physics: NeverScrollableScrollPhysics(),
                                itemCount: list.length,
                                itemBuilder: (BuildContext context, int index) {
                                  var item = list[index];
                                  return ListTile(
                                    title:Column(
                                      children: [
                                        SizedBox(
                                          height: _height * 0.01,
                                        ),
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            'キュー:',
                                            style: TextStyle(
                                              fontFamily: 'Murecho',//カスタムフォント
                                              fontWeight: FontWeight.w400,
                                              fontSize: 20,
                                            ),
                                          ),
                                        ),
                                        //　テキスト　タイトル
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            '${item['title']}',
                                            style: TextStyle(
                                              fontFamily: 'Murecho',//カスタムフォント
                                              fontWeight: FontWeight.w400,
                                              fontSize: 20,
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          height: _height * 0.02,
                                        ),
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            '正解:',
                                            style: TextStyle(
                                              fontFamily: 'Murecho',//カスタムフォント
                                              fontWeight: FontWeight.w400,
                                              fontSize: 20,
                                            ),
                                          ),
                                        ),
                                        //　テキスト　あなたの答え
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            textAlign: TextAlign.left,
                                            item['type'] == '選択問題' ?
                                            "${item['vote']}" + " : " + "${item['guess']}" :
                                            "${item['guess']}",
                                            style: TextStyle(
                                              fontFamily: 'Murecho',//カスタムフォント
                                              fontWeight: FontWeight.w400,
                                              fontSize: 20,
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          height: _height * 0.02,
                                        ),
                                        //線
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
                                  );
                                }
                            ),
                          ],
                        ),
                      ),
                    ),
                    //ボタン　戻る　編集する
                    Align(
                      alignment: Alignment.bottomCenter,
                      child:
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton(
                              child:Align(
                                  alignment: Alignment(0, -0.2),
                                  child: Murecho('戻る', 20)
                              ),
                              onPressed: () {
                                Navigator.of(context).pop();

                              },
                              style: BlackButtonStyle(_width * 0.45 , _height * 0.07)
                          ),
                          SizedBox(
                            width: _width * 0.02,
                          ),
                          ElevatedButton(
                              child:Align(
                                  alignment: Alignment(0, -0.2),
                                  child: Murecho('確定する', 15)
                              ),
                              onPressed: (){
                                if(timeset == true){
                                  if(startSelectedTime != null &&
                                      startSelectedDate != null
                                  ){
                                    setState(() {
                                      announce = '';
                                    });
                                    DateTime starttime = DateTime(
                                      startSelectedDate!.year,
                                      startSelectedDate!.month,
                                      startSelectedDate!.day,
                                      startSelectedTime!.hour,
                                      startSelectedTime!.minute,
                                    );
                                    showDialog<void>(
                                        context: context,
                                        builder: (_) {
                                          return
                                            OwnerAnswerDialog(
                                              openlimit: openlimit,
                                              roomname: roomname,
                                              title:title,
                                              list: list,
                                              myid: myid,
                                              roomid: roomid,
                                              queid: queid,
                                              now: now,
                                              timeset: timeset,
                                              time: Timestamp.fromDate(starttime),
                                              myname: myname,
                                              cancel: cancel,
                                            );
                                        });
                                  }else{
                                    setState(() {
                                      announce = '発表日付を入力してください';
                                    });
                                  }
                                }else if(timeset == false){
                                  showDialog<void>(
                                      context: context,
                                      builder: (_) {
                                        return
                                          OwnerAnswerDialog(
                                            openlimit: openlimit,
                                            roomname: roomname,
                                            title:title,
                                            list: list,
                                            myid: myid,
                                            roomid: roomid,
                                            queid: queid,
                                            now: now,
                                            timeset: timeset,
                                            time: null,
                                            cancel: cancel,
                                            myname: myname,
                                          );
                                      });
                                }
                              },
                              style: BlueButtonStyle(_width * 0.45, _height * 0.07)
                          ),
                        ],
                      ),

                    ),
                    SizedBox(
                      height: _height * 0.02,
                    ),
                  ],
                ),
              );
            }
        ),
      ),
    );
  }
  Future _startPickDate(BuildContext context) async {
    //DatePickerの初期値
    final initialDate = DateTime.now();
    //DatePickerを表示し、選択されたら変数に格納する
    final newDate = await showDatePicker(
        context: context,
        //初期値を設定
        initialDate: initialDate,
        //選択できる日付の上限
        firstDate: DateTime(DateTime.now().year),
        lastDate: DateTime(DateTime.now().year + 10),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Color.fromRGBO(36, 7, 255, 1),// 背景色のテーマや選択時の背景色、キャンセル,OKボタンの色
              onPrimary: Colors.white, // 選択時のテキストカラー
              onSurface: Colors.black, // カレンダーのテキストカラー
              surfaceTint:Color.fromRGBO(36, 7, 255, 1), // カレンダーにうっすらかかる色
            ),
          ),
          child: child!,
        );
      },);


    //nullチェック
    if (newDate != null) {
      //選択された日付を変数に格納
      setState(() => startSelectedDate = newDate);
    } else {
      //nullならば何もしない
      return;
    }
  }
  Future _startPickTime(BuildContext context) async {
    final initialTime = TimeOfDay(hour: 10, minute: 0);

    //TimePickerを呼び出す
    final newTime =
    await showTimePicker(context: context, initialTime: initialTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Color.fromRGBO(36, 7, 255, 1),// 背景色のテーマや選択時の背景色、キャンセル,OKボタンの色
              onPrimary: Colors.white, // 選択時のテキストカラー
              onSurface: Colors.black, // カレンダーのテキストカラー
              surfaceTint:Color.fromRGBO(36, 7, 255, 1), // カレンダーにうっすらかかる色
            ),
          ),
          child: child!,
        );
      },);

    //nullチェック
    if (newTime != null) {
      //変数に選択した時刻を格納
      setState(() => startSelectedTime = newTime);
    } else {
      return;
    }
  }
}