import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/rank/rank_make_rule_model.dart';
import 'package:qganizer/rank/rank_qcheck_page.dart';
import 'package:qganizer/stock/stock_button_page.dart';

class RankMakeRulePage extends StatefulWidget {

  RankMakeRulePage({
    required this.roomname,
    required this.roomid,
    required this.queList,
    required this.rankplan,
});
  final String? roomname;
  final String? roomid;
  final Map queList;
  final String? rankplan;
  @override
  State<RankMakeRulePage> createState() => _RankMakeRulePageState();
}

class _RankMakeRulePageState extends State<RankMakeRulePage> {
  bool rankYesShow = true;
  bool rankNoShow = false;

  bool rankin = false;
  bool rankFriendin = false;
  bool rankLockin = false;

  bool pointYesView = true;
  bool pointNewView = false;
  bool pointNoView = false;

  bool rankYesView = true;
  bool rankNewView = false;
  bool rankNoView = false;

  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Color.fromRGBO(131, 6, 255, 1),
        title: Text(
          textAlign: TextAlign.center,
          'ランキングの設定',
          style: TextStyle(
            fontFamily: 'Murecho',//カスタムフォント
            fontWeight: FontWeight.w400,
            fontSize: 20,
              color: Colors.white
          ),
        ),
        centerTitle: true,
      ),
      body: ChangeNotifierProvider<RankMakeRuleModel>(
        create: (_) => RankMakeRuleModel(),
        child: Consumer<RankMakeRuleModel>(
            builder: (context, model, child) {
            return Stack(
              children: [
                Form(
                  key: formKey,
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          //テキストフィールド　ランキングタイトル
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Row(
                                children: [
                                  SizedBox(
                                    width: _width * 0.025,
                                  ),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      textAlign: TextAlign.right,
                                      'ランキングタイトル',
                                      style: TextStyle(
                                        fontFamily: 'Murecho',//カスタムフォント
                                        fontWeight: FontWeight.w400,
                                        fontSize: 18,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(
                                height: _height * 0.01,
                              ),
                              SizedBox(
                                width: _width * 0.95,
                                child: TextFormField(
                                  validator: (text){
                                    if(text == null || text.isEmpty){
                                      return 'ランキングタイトルを入力してください'; // エラーメッセージとして表示される
                                    }
                                  },
                                  onChanged: (text){
                                    setState(() {
                                      model.setName(text);
                                    });
                                  },
                                  cursorColor:Color.fromRGBO(131, 6, 255, 1),
                                  maxLength: 50,
                                  controller: model.ranknameController,
                                  decoration: InputDecoration(
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                          color: Color.fromRGBO(131, 6, 255, 1)
                                      ),
                                    ),
                                    hintText: '50字以内で入力',
                                    hintStyle: TextStyle(
                                      color: Colors.black38,
                                    ),
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(
                            height: _height * 0.02,
                          ),
                          //チェックボックス　公開を制限する
                          Row(
                            children: [
                              SizedBox(
                                width: _width * 0.02,
                              ),
                              Text(
                                textAlign: TextAlign.center,
                                '公開を制限する',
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
                                      if(rankin == false) {
                                        if (rankFriendin == true){
                                          model.openlimit = 'allow';
                                        }else if(rankLockin == true){
                                          model.openlimit = 'password';
                                        }
                                        rankin = true;
                                      }else if(rankin == true){
                                        model.openlimit = '';
                                        rankin = false;
                                      }
                                    });
                                  },
                                  icon:
                                  rankin == false ?
                                  Icon(
                                    Icons.check_box_outline_blank,
                                    color: Colors.black26,
                                    size: 50,
                                  ) :
                                  Icon(
                                    Icons.check_box,
                                    color: Color.fromRGBO(131, 6, 255, 1),
                                    size: 50,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: _width * 0.02,
                              ),
                            ],
                          ),
                          //チェックボックス　許可したプレイヤーにのみ公開
                          Visibility(
                            visible: rankin,
                            child: Row(
                              children: [
                                SizedBox(
                                  width: _width * 0.08,
                                ),
                                Text(
                                  textAlign: TextAlign.center,
                                  '許可したプレイヤーにのみ公開',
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
                                        if(rankFriendin == false){
                                          model.openlimit = 'allow';
                                          rankFriendin = true;
                                          rankLockin = false;
                                        }
                                      });
                                    },
                                    icon:
                                    rankFriendin == false ?
                                    Icon(
                                      Icons.check_box_outline_blank,
                                      color: Colors.black26,
                                      size: 50,
                                    ) :
                                    Icon(
                                      Icons.check_box,
                                      color: Color.fromRGBO(131, 6, 255, 1),
                                      size: 50,
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: _width * 0.02,
                                ),
                              ],
                            ),
                          ),
                          //チェックボックス　合言葉を入力する
                          Visibility(
                            visible: rankin,
                            child: Row(
                              children: [
                                SizedBox(
                                  width: _width * 0.08,
                                ),
                                Text(
                                  textAlign: TextAlign.center,
                                  '合言葉を入力する',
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
                                        if(rankLockin == false){
                                          model.openlimit = 'password';
                                          rankLockin = true;
                                          rankFriendin = false;
                                        }
                                      });
                                    },
                                    icon:
                                    rankLockin == false ?
                                    Icon(
                                      Icons.check_box_outline_blank,
                                      color: Colors.black26,
                                      size: 50,
                                    ) :
                                    Icon(
                                      Icons.check_box,
                                      color: Color.fromRGBO(131, 6, 255, 1),
                                      size: 50,
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: _width * 0.02,
                                ),
                              ],
                            ),
                          ),
                          //テキストフィールド　合言葉
                          Visibility(
                            visible: rankLockin,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Row(
                                  children: [
                                    SizedBox(
                                      width: _width * 0.025,
                                    ),
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        textAlign: TextAlign.right,
                                        '合言葉',
                                        style: TextStyle(
                                          fontFamily: 'Murecho',//カスタムフォント
                                          fontWeight: FontWeight.w400,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(
                                  height: _height * 0.01,
                                ),
                                SizedBox(
                                  width: _width * 0.95,
                                  child: TextFormField(
                                    validator: (text){
                                      if(rankLockin == true && (text == null || text.isEmpty)){
                                        return '合言葉を入力してください'; // エラーメッセージとして表示される
                                      }
                                    },
                                    onChanged: (text){
                                      setState(() {
                                        model.setRoompassword(text);
                                      });
                                    },
                                    cursorColor:Color.fromRGBO(131, 6, 255, 1),
                                    maxLength: 50,
                                    controller: model.rankpasswordController,
                                    decoration: InputDecoration(
                                      focusedBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                            color: Color.fromRGBO(131, 6, 255, 1)
                                        ),
                                      ),
                                      hintText: '20字以内で入力',
                                      hintStyle: TextStyle(
                                        color: Colors.black38,
                                      ),
                                      border: OutlineInputBorder(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: _width * 0.02,
                          ),
                          SizedBox(
                            height: _height * 0.02,
                          ),
                          //テキスト　参加者自身の順位の表示方法
                          //チェックボックス　随時更新
                          Row(
                            children: [
                              SizedBox(
                                width: _width * 0.08,
                              ),
                              Text(
                                textAlign: TextAlign.center,
                                '随時更新',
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
                                      if(rankYesView == false){
                                        model.playerRank = '随時更新';
                                        rankYesView = true;
                                        rankNewView = false;
                                        rankNoView = false;
                                      }
                                    });
                                  },
                                  icon:
                                  rankYesView == false ?
                                  Icon(
                                    Icons.check_box_outline_blank,
                                    color: Colors.black26,
                                    size: 50,
                                  ) :
                                  Icon(
                                    Icons.check_box,
                                    color: Color.fromRGBO(131, 6, 255, 1),
                                    size: 50,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: _width * 0.02,
                              ),
                            ],
                          ),
                          //チェックボックス　新たなランキングを閲覧後に更新
                          Row(
                            children: [
                              SizedBox(
                                width: _width * 0.08,
                              ),
                              Text(
                                textAlign: TextAlign.center,
                                '新たなランキングを閲覧後に更新',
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
                                      if(rankNewView == false){
                                        model.playerRank = '更新されたランキングを閲覧後に更新';
                                        rankNewView = true;
                                        rankNoView = false;
                                        rankYesView = false;
                                      }
                                    });
                                  },
                                  icon:
                                  rankNewView == false ?
                                  Icon(
                                    Icons.check_box_outline_blank,
                                    color: Colors.black26,
                                    size: 50,
                                  ) :
                                  Icon(
                                    Icons.check_box,
                                    color: Color.fromRGBO(131, 6, 255, 1),
                                    size: 50,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: _width * 0.02,
                              ),
                            ],
                          ),
                          //チェックボックス　非公開
                          Row(
                            children: [
                              SizedBox(
                                width: _width * 0.08,
                              ),
                              Text(
                                textAlign: TextAlign.center,
                                '非公開',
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
                                      if(rankNoView == false){
                                        model.playerRank = '非公開';
                                        rankNoView = true;
                                        rankYesView = false;
                                        rankNewView = false;
                                      }
                                    });
                                  },
                                  icon:
                                  rankNoView == false ?
                                  Icon(
                                    Icons.check_box_outline_blank,
                                    color: Colors.black26,
                                    size: 50,
                                  ) :
                                  Icon(
                                    Icons.check_box,
                                    color: Color.fromRGBO(131, 6, 255, 1),
                                    size: 50,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: _width * 0.02,
                              ),
                            ],
                          ),
                          SizedBox(
                            height: _height * 0.02,
                          ),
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
                                      child: Murecho('確認する', 20)
                                  ),
                                  onPressed: () async {
                                    if(formKey.currentState!.validate()){
                                      model.roomInfoPreSet();
                                      await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            settings: RouteSettings(name: '/RankCheckPage'),
                                            builder: (BuildContext context) =>
                                                RankCheckPage(
                                                  roomname: widget.roomname,
                                                  roomid: widget.roomid,
                                                  queList: widget.queList,
                                                  rankname: '${model.rankname}',
                                                  rankpassword:'${
                                                      rankin == true && model.openlimit == 'password' ?
                                                      model.rankpassword : ''}',
                                                  openmode: '${model.openmode}',
                                                  openlimit: '${model.openlimit}',
                                                  playerPoint: '${model.playerPoint}',
                                                  playerRank: '${model.playerRank}',
                                                  plan: widget.rankplan == 'qrank' ?
                                                  'イベントランキング' : 'ルームランキング',
                                                ),
                                          )
                                      );
                                    }
                                  },
                                  style: PurpleButtonStyle(_width * 0.45, _height * 0.07)
                              ),
                            ],
                          ),

                          SizedBox(
                            height: _height * 0.02,
                          ),
                        ],
                      ),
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
}