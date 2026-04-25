import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/domain/quesaveinfo.dart';
import 'package:qganizer/que/make/saves/que_make_save_model.dart';
import 'package:qganizer/que/make/saves/que_save_subscribe_page.dart';
import 'package:qganizer/stock/stock_button_page.dart';
import 'package:qganizer/stock/stock_event_page.dart';

class QueMakeSavePage extends StatefulWidget {
  QueMakeSavePage({
    required this.openlimit,
    required this.queCount,
    required this.queLimit,
    required this.roomname,
    required this.icon,
    required this.roomid,
});
  final String? openlimit;
  final int? queCount;
  final int? queLimit;
  final String? roomname;
  final String? icon;
  final String? roomid;
  @override
  State<QueMakeSavePage> createState() => _QueMakeSavePageState();
}

class _QueMakeSavePageState extends State<QueMakeSavePage> {
  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Color.fromRGBO(36, 7, 255, 1),
        title: Text(
          textAlign: TextAlign.center,
          '保存しているイベントを選択',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Murecho',//カスタムフォント
            fontWeight: FontWeight.w400,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: ChangeNotifierProvider<QueMakeSaveModel>(
        create: (_) => QueMakeSaveModel(id: '${widget.roomid}')..fetchQueList(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                child: Center(
                    child: Consumer<QueMakeSaveModel>(builder: (context, model, child){
                      final List<QueSaveInfo>? quesaveinfo = model.quesaveinfo;
                      if (quesaveinfo == null || quesaveinfo.isEmpty){
                        if(model.isLoading){
                          return Container(
                            color: Colors.white,
                            child: Center(
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }else{
                          return Container(
                            width: _width,
                            height: _height * 0.8,
                            color: Colors.white,
                            child: Center(
                              child: Text('保存されているイベントはありません'),
                            ),
                          );
                        }
                      }
                      final List<Widget>widgets = quesaveinfo
                          .map(
                            (myref) =>
                            QSelectEvent(
                              myid: uid,
                              roomid: '${widget.roomid}',
                              queid: '${myref.id}',
                              title: '${myref.title}',
                              mode: '${myref.openmode}',
                              startTime: myref.startTime,
                              timeLimit: myref.endTime,
                              qCount: myref.queCount,
                              onPressed: () async{
                                await Navigator.of(context).push(MaterialPageRoute(
                                  settings: RouteSettings(name: '/QueSaveSubscribePage'),
                                  builder: (context) => QueSaveSubscribePage(
                                    openlimit: widget.openlimit,
                                    openmode: myref.openmode,
                                    roomname: widget.roomname,
                                    icon: widget.icon,
                                    title:'${myref.title}',
                                    sub:'${myref.sub}',
                                    queLimit: widget.queLimit,
                                    queCount: widget.queCount,
                                    startTime:myref.startTime,
                                    timeLimit: myref.endTime,
                                    peopleLimit: 0,
                                    peopleCount: myref.peopleCount!,
                                    myid: uid,
                                    roomid: '${widget.roomid}',
                                    queid: '${myref.id}',
                                    startTimeFree: myref.startTimeFree,
                                    endTimeFree: myref.endTimeFree,
                                  ),
                                ));
                              },
                              sub: '${myref.sub}',
                             ),

                      ).toList();
                      return ListView(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        children: widgets,
                      );
                    })
                ),
              ),
            ),
            ElevatedButton(
                child:Align(
                    alignment: Alignment(0, -0.2),
                    child: Murecho('キャンセル', 20)
                ),
                onPressed: ()async{
                  Navigator.of(context).pop();
                },
                style: BlackButtonStyle(_width * 0.95 , _height * 0.07)
            ),
            SizedBox(
              height: _height * 0.02,
            )
          ],
        ),
      ),
    );
  }
}