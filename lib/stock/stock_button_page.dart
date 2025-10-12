
import 'package:flutter/material.dart';

Text Murecho(String? title, double? fontSize){
  return Text(
    textAlign: TextAlign.center,
    '$title',
    style: TextStyle(
      fontFamily: 'Murecho',//カスタムフォント
      fontWeight: FontWeight.w700,
      fontSize: fontSize,
    ),
  );
}

ButtonStyle MainColorButtonStyle(buttonwidth, buttonheight){
  return ElevatedButton.styleFrom(
fixedSize: Size(
    buttonwidth,
    buttonheight
),
elevation: 9,
foregroundColor: Colors.white, // 文字色変更
backgroundColor: Color.fromRGBO(190, 2, 255, 1), // 背景色変更
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(15), // 角丸設定
),
);
}
ButtonStyle MainColorReverseButtonStyle(buttonwidth, buttonheight){
  return ElevatedButton.styleFrom(
    fixedSize: Size(
      buttonwidth,
      buttonheight,
    ),
    elevation: 9,
    side: BorderSide(
        color: Color.fromRGBO(190, 2, 255, 1),
        width: 5
    ),
    foregroundColor: Color.fromRGBO(190, 2, 255, 1), // 文字色変更
    backgroundColor: Colors.white, // 背景色変更
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15), // 角丸設定
    ),
  );
}
ButtonStyle CircleMainColorButtonStyle(buttonwidth, buttonheight){
  return ElevatedButton.styleFrom(
    fixedSize: Size(
      buttonwidth,
      buttonheight,
    ),
    elevation: 9,
    foregroundColor: Colors.white, // 文字色変更
    backgroundColor: Color.fromRGBO(190, 2, 255, 1), // 背景色変更
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(50), // 角丸設定
    ),
  );
}

ButtonStyle BlackButtonStyle(buttonwidth, buttonheight) {
  return ElevatedButton.styleFrom(
    fixedSize: Size(
        buttonwidth,
        buttonheight
    ),
    elevation: 9,
    foregroundColor: Colors.black,
    // 文字色変更
    backgroundColor: Colors.white,
    // 背景色変更
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15), // 角丸設定
    ),
  );
}
ButtonStyle PurpleButtonStyle(buttonwidth, buttonheight){
  return ElevatedButton.styleFrom(
    fixedSize: Size(
        buttonwidth,
        buttonheight
    ),
    elevation: 9,
    foregroundColor: Colors.white, // 文字色変更
    backgroundColor: Color.fromRGBO(131, 6, 255, 1), // 背景色変更
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15), // 角丸設定
    ),
  );
}
ButtonStyle PurpleReverseButtonStyle(buttonwidth, buttonheight){
  return ElevatedButton.styleFrom(
    fixedSize: Size(
      buttonwidth,
      buttonheight,
    ),
    elevation: 9,
    side: BorderSide(
        color: Color.fromRGBO(131, 6, 255, 1),
        width: 5
    ),
    foregroundColor: Color.fromRGBO(131, 6, 255, 1), // 文字色変更
    backgroundColor: Colors.white, // 背景色変更
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15), // 角丸設定
    ),
  );
}

ButtonStyle BlueButtonStyle(buttonwidth, buttonheight){
  return ElevatedButton.styleFrom(
    fixedSize: Size(
        buttonwidth,
        buttonheight
    ),
    elevation: 9,
    foregroundColor: Colors.white, // 文字色変更
    backgroundColor: Color.fromRGBO(36, 7, 255, 1), // 背景色変更
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15), // 角丸設定
    ),
  );
}
ButtonStyle BlueReverseButtonStyle(buttonwidth, buttonheight){
  return ElevatedButton.styleFrom(
    fixedSize: Size(
      buttonwidth,
      buttonheight,
    ),
    elevation: 9,
    side: BorderSide(
        color: Color.fromRGBO(36, 7, 255, 1),
        width: 5
    ),
    foregroundColor: Color.fromRGBO(36, 7, 255, 1), // 文字色変更
    backgroundColor: Colors.white, // 背景色変更
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15), // 角丸設定
    ),
  );
}