import 'package:flutter/material.dart';
import 'package:qganizer/stock/stock_button_page.dart';

class RoomMakeSavePage extends StatefulWidget {

  @override
  State<RoomMakeSavePage> createState() => _RoomMakeSavePageState();
}

class _RoomMakeSavePageState extends State<RoomMakeSavePage> {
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
          '保存したルームを探す',
          style: TextStyle(
            fontFamily: 'Murecho',//カスタムフォント
            fontWeight: FontWeight.w400,
            fontSize: 20,
              color: Colors.white
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
            child: ElevatedButton(
              child: Text(
                textAlign: TextAlign.left,
                'サカナクションがワイワイやる部屋',
                style: TextStyle(
                  fontFamily: 'Murecho',//カスタムフォント
                  fontWeight: FontWeight.w400,
                  fontSize: 30,
                ),
              ),
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.black, backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: (){
                Navigator.of(context,
                    rootNavigator: true).pushNamed('/RoomMakeRulePage');
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
            child: ElevatedButton(
              child: Text(
                textAlign: TextAlign.left,
                'サカナクションがワイワイやる部屋',
                style: TextStyle(
                  fontFamily: 'Murecho',//カスタムフォント
                  fontWeight: FontWeight.w400,
                  fontSize: 30,
                ),
              ),
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.black, backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: (){
                Navigator.of(context,
                    rootNavigator: true).pushNamed('/RoomMakeRulePage');
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
            child: ElevatedButton(
              child: Text(
                textAlign: TextAlign.left,
                'サカナクションがワイワイやる部屋',
                style: TextStyle(
                  fontFamily: 'Murecho',//カスタムフォント
                  fontWeight: FontWeight.w400,
                  fontSize: 30,
                ),
              ),
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.black, backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: (){
                Navigator.of(context,
                    rootNavigator: true).pushNamed('/RoomMakeRulePage');
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
            child: ElevatedButton(
              child: Text(
                textAlign: TextAlign.left,
                'サカナクションがワイワイやる部屋',
                style: TextStyle(
                  fontFamily: 'Murecho',//カスタムフォント
                  fontWeight: FontWeight.w400,
                  fontSize: 30,
                ),
              ),
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.black, backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: (){
                Navigator.of(context,
                    rootNavigator: true).pushNamed('/RoomMakeRulePage');
              },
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
        ],
      ),
    );
  }
}