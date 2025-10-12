import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/que/make/saves/que_save_check_page.dart';
import 'package:qganizer/que/make/saves/que_save_rule_model.dart';
import 'package:qganizer/stock/stock_button_page.dart';

class QueSaveRulePage extends StatefulWidget {
  QueSaveRulePage({
    required this.openlimit,
    required this.roomname,
    required this.icon,
    required this.title,
    required this.sub,
    required this.queLimit,
    required this.queCount,
    required this.startTime,
    required this.timeLimit,
    required this.peopleCount,
    required this.peopleLimit,
    required this.myid,
    required this.roomid,
    required this.queid,
    required this.queList,
    required this.startTimeFree,
    required this.endTimeFree,
  });

  final String? openlimit;
  final String? roomname;
  final String? icon;
  final String? title;
  final String? sub;
  final int? queLimit;
  final int? queCount;
  final Timestamp? startTime;
  final Timestamp? timeLimit;
  final int? peopleCount;
  final int? peopleLimit;
  final String? myid;
  final String? roomid;
  final String? queid;
  List<Map<String, dynamic>> queList;
  final bool? startTimeFree;
  final bool? endTimeFree;

  @override
  State<QueSaveRulePage> createState() => _QueSaveRulePageState(
    openlimit: openlimit,
    startTime: startTime,
    timeLimit: timeLimit,
    startTimeFree: startTimeFree,
    endTimeFree: endTimeFree,
    queList: queList
  );
}

class _QueSaveRulePageState extends State<QueSaveRulePage> {
  var _mydatetime = new DateTime.now();
  // 日時を指定したフォーマットで指定するためのフォーマッター

  _QueSaveRulePageState({
    required this.openlimit,
    required this.startTime,
    required this.timeLimit,
    required this.startTimeFree,
    required this.endTimeFree,
    required this.queList,
});

  String? openlimit;
  Timestamp? startTime;
  Timestamp? timeLimit;
  bool? queYesShow;
  bool? queNoShow;
  bool? startTimeFree;
  bool? endTimeFree;
  List<Map<String, dynamic>> queList;

  DateTime? startSelectedDate;
  TimeOfDay? startSelectedTime;
  DateTime? starttime;
  DateTime? endSelectedDate;
  TimeOfDay? endSelectedTime;
  DateTime? endtime;


  String announce = '';
  List backUpList = [];

  final formKey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context, ) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;

    return ChangeNotifierProvider<QueSaveRuleModel>(
      create: (_) => QueSaveRuleModel(
         widget.roomname,widget.icon,
          widget.title, widget.sub,widget.queLimit,widget.queCount,
          widget.timeLimit,widget.peopleLimit,widget.peopleLimit,widget.myid,
          widget.roomid, widget.queid, widget.queList,
      ),
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Color.fromRGBO(36, 7, 255, 1),
          title: Text(
            textAlign: TextAlign.center,
            '出題方法の設定',
            style: TextStyle(
              fontFamily: 'Murecho',//カスタムフォント
              fontWeight: FontWeight.w400,
              fontSize: 20,
              color: Colors.white
            ),
          ),
          centerTitle: true,
        ),
        body: Consumer<QueSaveRuleModel>(
            builder: (context, model, child) {
              return Form(
                key: formKey,
                child: Stack(
                  children: [
                    SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          //テキスト　回答期限を設定する
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8.0),
                            child: Container(
                              width: double.infinity,
                              child: Text(
                                textAlign: TextAlign.left,
                                '回答期限を設定する',
                                style: TextStyle(
                                  fontFamily: 'Murecho',//カスタムフォント
                                  fontWeight: FontWeight.w400,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            height: _height * 0.02,
                          ),
                          //テキスト　回答開始
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8.0),
                            child: Container(
                              width: double.infinity,
                              child: Text(
                                textAlign: TextAlign.left,
                                '回答開始',
                                style: TextStyle(
                                  fontFamily: 'Murecho',//カスタムフォント
                                  fontWeight: FontWeight.w400,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                          ),
                          //テキストフィールド　キュー作成直後から回答開始
                          Row(
                            children: [
                              SizedBox(
                                width: _width * 0.04,
                              ),
                              Text(
                                textAlign: TextAlign.center,
                                'キュー作成直後から回答開始',
                                style: TextStyle(
                                  fontFamily: 'Murecho',//カスタムフォント
                                  fontWeight: FontWeight.w400,
                                  fontSize: 18,
                                ),
                              ),
                              Expanded(
                                  child: SizedBox()
                              ),
                              FittedBox(
                                fit:BoxFit.fill,
                                child: IconButton(
                                  alignment: Alignment.topLeft,
                                  padding: EdgeInsets.zero,
                                  onPressed: (){
                                    setState(() {
                                      if (startTimeFree == false){
                                     startTimeFree = true;
                                      }
                                    });
                                  },
                                  icon:
                                  startTimeFree == false ?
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
                              ),
                            ],
                          ),
                          //テキストフィールド　回答開始時間を指定
                          Row(
                            children: [
                              SizedBox(
                                width: _width * 0.04,
                              ),
                              Text(
                                textAlign: TextAlign.center,
                                '回答開始時間を指定',
                                style: TextStyle(
                                  fontFamily: 'Murecho',//カスタムフォント
                                  fontWeight: FontWeight.w400,
                                  fontSize: 18,
                                ),
                              ),
                              Expanded(
                                  child: SizedBox()
                              ),
                              FittedBox(
                                fit:BoxFit.fill,
                                child: IconButton(
                                  alignment: Alignment.topLeft,
                                  padding: EdgeInsets.zero,
                                  onPressed: (){
                                    setState(() {
                                      if (startTimeFree == true){
                                       startTimeFree = false;
                                      }
                                    });
                                  },
                                  icon:
                                  startTimeFree == true ?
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
                              ),
                            ],
                          ),
                          //チテキストフィールド　回答開始
                          Visibility(
                            visible: startTimeFree == false,
                            child: Row(
                              children: [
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
                                        startTime != null ?
                                        '${startTime?.toDate().year}/'
                                            '${startTime?.toDate().month}/'
                                            '${startTime?.toDate().day}':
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
                                SizedBox(
                                  width: _width * 0.05,
                                ),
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
                                            startTime != null?
                                        '${startTime?.toDate().hour}:'
                                            '${startTime?.toDate().minute}' :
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
                          //テキスト　回答終了
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8.0),
                            child: Container(
                              width: double.infinity,
                              child: Text(
                                textAlign: TextAlign.left,
                                '回答終了',
                                style: TextStyle(
                                  fontFamily: 'Murecho',//カスタムフォント
                                  fontWeight: FontWeight.w400,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                          ),
                          //テキストフィールド　主催者の手動で終了する
                          Row(
                            children: [
                              SizedBox(
                                width: _width * 0.04,
                              ),
                              Text(
                                textAlign: TextAlign.center,
                                'キューナーの手動で終了する',
                                style: TextStyle(
                                  fontFamily: 'Murecho',//カスタムフォント
                                  fontWeight: FontWeight.w400,
                                  fontSize: 18,
                                ),
                              ),
                              Expanded(
                                  child: SizedBox()
                              ),
                              FittedBox(
                                fit:BoxFit.fill,
                                child: IconButton(
                                  alignment: Alignment.topLeft,
                                  padding: EdgeInsets.zero,
                                  onPressed: (){
                                    setState(() {
                                      if (endTimeFree == false){
                                        endTimeFree = true;
                                      }
                                    });
                                  },
                                  icon:
                                  endTimeFree == false ?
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
                              ),
                            ],
                          ),
                          //テキストフィールド　回答開始時間を指定
                          Row(
                            children: [
                              SizedBox(
                                width: _width * 0.04,
                              ),
                              Text(
                                textAlign: TextAlign.center,
                                '回答開始時間を指定',
                                style: TextStyle(
                                  fontFamily: 'Murecho',//カスタムフォント
                                  fontWeight: FontWeight.w400,
                                  fontSize: 18,
                                ),
                              ),
                              Expanded(
                                  child: SizedBox()
                              ),
                              FittedBox(
                                fit:BoxFit.fill,
                                child: IconButton(
                                  alignment: Alignment.topLeft,
                                  padding: EdgeInsets.zero,
                                  onPressed: (){
                                    setState(() {
                                      if (endTimeFree == true){
                                        endTimeFree = false;
                                      }
                                    });
                                  },
                                  icon:
                                  endTimeFree == true ?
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
                              ),
                            ],
                          ),
                          //チテキストフィールド　回答終了
                          Visibility(
                            visible: endTimeFree == false,
                            child: Row(
                              children: [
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
                                      onPressed: () => _endPickDate(context),
                                      child: Text(
                                        textAlign: TextAlign.left,
                                        endSelectedDate != null ?
                                        '${endSelectedDate?.year}/'
                                            '${endSelectedDate?.month}/'
                                            '${endSelectedDate?.day}' :
                                        timeLimit != null ?
                                        '${timeLimit?.toDate().year}/'
                                            '${timeLimit?.toDate().month}/'
                                            '${timeLimit?.toDate().day}' :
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
                                SizedBox(
                                  width: _width * 0.04,
                                ),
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
                                      onPressed: () => _endPickTime(context),
                                      child: Text(
                                        textAlign: TextAlign.left,
                                        endSelectedTime != null ?
                                        '${endSelectedTime?.hour}:'
                                            '${endSelectedTime?.minute}' :
                                            timeLimit != null ?
                                            '${timeLimit?.toDate().hour}:'
                                                '${timeLimit?.toDate().minute}' :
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
                          SizedBox(
                            height: _height * 0.1,
                          )
                        ],
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton(
                                child:Align(
                                    alignment: Alignment(0, -0.2),
                                    child: Murecho('戻る', 20)
                                ),
                                onPressed: () {
                                  if(startTimeFree == true){
                                    starttime = DateTime.now();
                                  }else if(startTimeFree == false){
                                    if(startSelectedDate == null && startSelectedTime != null){
                                      if(startTime != null){
                                        starttime = DateTime(
                                          startTime!.toDate().year,
                                          startTime!.toDate().month,
                                          startTime!.toDate().day,
                                          startSelectedTime!.hour,
                                          startSelectedTime!.minute,
                                        );
                                      }else{
                                        starttime = null;
                                      }
                                    }else if(startSelectedDate != null && startSelectedTime == null){
                                      if(startTime != null){
                                        starttime = DateTime(
                                          startSelectedDate!.year,
                                          startSelectedDate!.month,
                                          startSelectedDate!.day,
                                          startTime!.toDate().hour,
                                          startTime!.toDate().minute,
                                        );
                                      }else{
                                        starttime = null;
                                      }
                                    }else if(
                                    startSelectedDate == null && startSelectedTime == null){
                                      if(startTime != null){
                                        starttime = DateTime(
                                          startTime!.toDate().year,
                                          startTime!.toDate().month,
                                          startTime!.toDate().day,
                                          startTime!.toDate().hour,
                                          startTime!.toDate().minute,
                                        );
                                      }else{
                                        starttime = null;
                                      }
                                    }else if(
                                    startSelectedDate != null && startSelectedTime != null){
                                      starttime = DateTime(
                                        startSelectedDate!.year,
                                        startSelectedDate!.month,
                                        startSelectedDate!.day,
                                        startSelectedTime!.hour,
                                        startSelectedTime!.minute,
                                      );
                                    }
                                  }

                                  if(endTimeFree == true){
                                    endtime = DateTime.now();
                                  }else if(endTimeFree == false){
                                    if(endSelectedDate == null && endSelectedTime != null){
                                      if(timeLimit != null){
                                        endtime = DateTime(
                                          timeLimit!.toDate().year,
                                          timeLimit!.toDate().month,
                                          timeLimit!.toDate().day,
                                          endSelectedTime!.hour,
                                          endSelectedTime!.minute,
                                        );
                                      }else{
                                        endtime = null;
                                      }
                                    }else if(endSelectedDate != null && endSelectedTime == null){
                                      if(timeLimit != null){
                                        endtime = DateTime(
                                          endSelectedDate!.year,
                                          endSelectedDate!.month,
                                          endSelectedDate!.day,
                                          timeLimit!.toDate().hour,
                                          timeLimit!.toDate().minute,
                                        );
                                      }else{
                                        endtime = null;
                                      }
                                    }else if(
                                    endSelectedDate == null && endSelectedTime == null){
                                      if(timeLimit != null){
                                        endtime = DateTime(
                                          timeLimit!.toDate().year,
                                          timeLimit!.toDate().month,
                                          timeLimit!.toDate().day,
                                          timeLimit!.toDate().hour,
                                          timeLimit!.toDate().minute,
                                        );
                                      }else{
                                        endtime = null;
                                      }
                                    }else if(
                                    endSelectedDate != null && endSelectedTime != null){
                                      endtime = DateTime(
                                        endSelectedDate!.year,
                                        endSelectedDate!.month,
                                        endSelectedDate!.day,
                                        endSelectedTime!.hour,
                                        endSelectedTime!.minute,
                                      );
                                    }
                                  }
                                  backUpList.insertAll(0,[{
                                    'quelist':queList,
                                    'startTimeFree': startTimeFree,
                                    'endTimeFree': endTimeFree,
                                    'starttime': starttime == null ? null : Timestamp.fromDate(starttime!),
                                    'endtime': endtime == null ? null : Timestamp.fromDate(endtime!),
                                  }]);
                                  Navigator.of(context).pop(backUpList);
                                },
                                style: BlackButtonStyle(_width * 0.45 , _height * 0.07)
                            ),
                            SizedBox(
                              width: _width * 0.02,
                            ),
                            ElevatedButton(
                                child:Align(
                                    alignment: Alignment(0, -0.2),
                                    child: Murecho('確認する', 20)
                                ),
                                onPressed: () async {
                                  if(formKey.currentState!.validate()){
                                    setState(() {
                                      announce = '';
                                    });
                                    if(startTimeFree == true){
                                      starttime = DateTime.now();
                                    }else if(startTimeFree == false){
                                      if(startSelectedDate == null && startSelectedTime != null){
                                        starttime = DateTime(
                                          startTime!.toDate().year,
                                          startTime!.toDate().month,
                                          startTime!.toDate().day,
                                          startSelectedTime!.hour,
                                          startSelectedTime!.minute,
                                        );
                                      }else if(startSelectedDate != null && startSelectedTime == null){
                                        starttime = DateTime(
                                          startSelectedDate!.year,
                                          startSelectedDate!.month,
                                          startSelectedDate!.day,
                                          startTime!.toDate().hour,
                                          startTime!.toDate().minute,
                                        );
                                      }else if(
                                      startSelectedDate == null && startSelectedTime == null){
                                        starttime = DateTime(
                                          startTime!.toDate().year,
                                          startTime!.toDate().month,
                                          startTime!.toDate().day,
                                          startTime!.toDate().hour,
                                          startTime!.toDate().minute,
                                        );
                                      }else if(
                                      startSelectedDate != null && startSelectedTime != null){
                                        starttime = DateTime(
                                          startSelectedDate!.year,
                                          startSelectedDate!.month,
                                          startSelectedDate!.day,
                                          startSelectedTime!.hour,
                                          startSelectedTime!.minute,
                                        );
                                      }
                                    }

                                    if(endTimeFree == true){
                                      endtime = DateTime.now();
                                    }else if(endTimeFree == false){
                                      if(endSelectedDate == null && endSelectedTime != null){
                                        endtime = DateTime(
                                          timeLimit!.toDate().year,
                                          timeLimit!.toDate().month,
                                          timeLimit!.toDate().day,
                                          endSelectedTime!.hour,
                                          endSelectedTime!.minute,
                                        );
                                      }else if(endSelectedDate != null && endSelectedTime == null){
                                        endtime = DateTime(
                                          endSelectedDate!.year,
                                          endSelectedDate!.month,
                                          endSelectedDate!.day,
                                          timeLimit!.toDate().hour,
                                          timeLimit!.toDate().minute,
                                        );
                                      }else if(
                                      endSelectedDate == null && endSelectedTime == null){
                                        endtime = DateTime(
                                          timeLimit!.toDate().year,
                                          timeLimit!.toDate().month,
                                          timeLimit!.toDate().day,
                                          timeLimit!.toDate().hour,
                                          timeLimit!.toDate().minute,
                                        );
                                      }else if(
                                      endSelectedDate != null && endSelectedTime != null){
                                        endtime = DateTime(
                                          endSelectedDate!.year,
                                          endSelectedDate!.month,
                                          endSelectedDate!.day,
                                          endSelectedTime!.hour,
                                          endSelectedTime!.minute,
                                        );
                                      }
                                    }
                                    if(startTimeFree == false && endTimeFree == false){
                                      if(starttime?.isAfter(endtime!) == false &&
                                          starttime != endtime){
                                        var backupList = await Navigator.of(context).push(MaterialPageRoute(
                                          settings: RouteSettings(name: '/QueSaveCheckPage'),
                                          builder: (context) =>  QueSaveCheckPage(
                                            openlimit: widget.openlimit,
                                            icon: widget.icon,
                                            roomname: widget.roomname!,
                                            title: widget.title!,
                                            sub: widget.sub!,
                                            roomid: widget.roomid!,
                                            queid: widget.queid!,
                                            queList: widget.queList,
                                            starttime: Timestamp.fromDate(starttime!),
                                            endtime: Timestamp.fromDate(endtime!),
                                            startTimeFree: startTimeFree!,
                                            endTimeFree: endTimeFree!,
                                          ),
                                        ));
                                        if(backupList != null){
                                          widget.queList = backupList;
                                        }
                                      }else if(starttime?.isAfter(endtime!) == true ||
                                          starttime == endtime){
                                        setState(() {
                                          announce = '回答開始日時が回答期限より遅いです';
                                        });
                                      }
                                    }else if(startTimeFree == true && endTimeFree == false){
                                      if(starttime != null && endtime != null){
                                        if(endtime?.isAfter(DateTime.now()) == true){
                                          var backupList = await Navigator.of(context).push(MaterialPageRoute(
                                          settings: RouteSettings(name: '/QueSaveCheckPage'),
                                            builder: (context) =>  QueSaveCheckPage(
                                              openlimit: widget.openlimit,
                                              icon: widget.icon,
                                              roomname: widget.roomname!,
                                              title: widget.title!,
                                              sub: widget.sub!,
                                              roomid: widget.roomid!,
                                              queid: widget.queid!,
                                              queList: widget.queList,
                                              starttime: Timestamp.fromDate(starttime!),
                                              endtime: Timestamp.fromDate(endtime!),
                                              startTimeFree: startTimeFree!,
                                              endTimeFree: endTimeFree!,
                                            ),
                                          ));
                                          if(backupList != null){
                                            widget.queList = backupList;
                                          }
                                        }else if(starttime?.isAfter(endtime!) == true){
                                          setState(() {
                                            announce = '回答期限が現在より前です';
                                          });
                                        }
                                      }else{
                                        setState(() {
                                          announce = '日付が正しく入力されていません';
                                        });
                                      }
                                    }else if(startTimeFree == false && endTimeFree == true){
                                      if(starttime != null){
                                        var backupList = await Navigator.of(context).push(MaterialPageRoute(
                                          settings: RouteSettings(name: '/QueSaveCheckPage'),
                                          builder: (context) =>  QueSaveCheckPage(
                                            openlimit: widget.openlimit,
                                            icon: widget.icon,
                                            roomname: widget.roomname!,
                                            title: widget.title!,
                                            sub: widget.sub!,
                                            roomid: widget.roomid!,
                                            queid: widget.queid!,
                                            queList: widget.queList,
                                            starttime: Timestamp.fromDate(starttime!),
                                            endtime: Timestamp.fromDate(starttime!),
                                            startTimeFree: startTimeFree!,
                                            endTimeFree: endTimeFree!,
                                          ),
                                        ));
                                        if(backupList != null){
                                          widget.queList = backupList;
                                        }
                                      }else{
                                        setState(() {
                                          announce = '日付が正しく入力されていません';
                                        });
                                      }
                                    }else if(startTimeFree == true && endTimeFree == true){
                                      var backupList = await Navigator.of(context).push(MaterialPageRoute(
                                        settings: RouteSettings(name: '/QueSaveCheckPage'),
                                        builder: (context) =>  QueSaveCheckPage(
                                          openlimit: widget.openlimit,
                                          icon: widget.icon,
                                          roomname: widget.roomname!,
                                          title: widget.title!,
                                          sub: widget.sub!,
                                          roomid: widget.roomid!,
                                          queid: widget.queid!,
                                          queList: widget.queList,
                                          starttime: Timestamp.fromDate(starttime!),
                                          endtime: Timestamp.fromDate(starttime!),
                                          startTimeFree: startTimeFree!,
                                          endTimeFree: endTimeFree!,
                                        ),
                                      ));
                                        if(backupList != null){
                                          widget.queList = backupList;
                                        }
                                    }
                                  }
                                },
                                style: BlueButtonStyle(_width * 0.45, _height * 0.07)
                            ),
                          ],
                        ),
                        SizedBox(
                          height: _height * 0.02,
                        )
                      ],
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
        firstDate: DateTime(DateTime.now().year - 2),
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
  Future _endPickDate(BuildContext context) async {
    var e = timeLimit!.toDate();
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
      setState(() => endSelectedDate = newDate);
    } else {
      //nullならば何もしない
      return;
    }
  }
  Future _endPickTime(BuildContext context) async {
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
      setState(() => endSelectedTime = newTime);
    } else {
      return;
    }
  }
}