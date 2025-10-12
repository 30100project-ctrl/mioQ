import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class StockTextPage extends StatelessWidget {

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
          ],
        ),
      ),
    );
  }
}
class StockTextField extends StatelessWidget {

   StockTextField({
    required this.height,
    required this.cursorColor,
    required this.controller,
    required this.hintText,
    required this.maxlength,
     required this.errorMassege,
  });

  final double height;
  final int cursorColor;
  final controller;
  final String hintText;
  final maxlength;
  final String errorMassege;

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return Column(
      children: [
        SizedBox(
          width: _width * 0.95,
          height: height,
          child: TextFormField(
            validator: (value){
              if (value == null || value.isEmpty) {
                return errorMassege;
              }
            },
            cursorColor:
            cursorColor == 1 ? Color.fromRGBO(190, 2, 255, 1) :
            cursorColor == 2 ? Color.fromRGBO(131, 6, 255, 1) :
                    Color.fromRGBO(36, 7, 255, 1),
            maxLength: maxlength,
            controller: controller,
            decoration: InputDecoration(
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color:
                  cursorColor == 1 ? Color.fromRGBO(190, 2, 255, 1) :
                  cursorColor == 2 ? Color.fromRGBO(131, 6, 255, 1) :
                  Color.fromRGBO(36, 7, 255, 1),
                ),
              ),
              hintText: hintText,
              hintStyle: TextStyle(
                color: Colors.black38,
              ),
              border: OutlineInputBorder(),
            ),
          ),
        ),
      ],
    );
  }
}
class StockTextRegField extends StatelessWidget {

  StockTextRegField({
    required this.height,
    required this.cursorColor,
    required this.controller,
    required this.hintText,
    required this.maxlength,
    required this.errorMassege,
    required this.regExp,
  });

  final double height;
  final int cursorColor;
  final controller;
  final String hintText;
  final maxlength;
  final String errorMassege;
  final regExp;

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return Column(
      children: [
        SizedBox(
          width: _width * 0.95,
          height: height,
          child: TextFormField(
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                  RegExp(regExp)//英数字、@、_、.、-のみ入力可にする
              ),
            ],
            validator: (value){
              if (value == null || value.isEmpty) {
                return errorMassege;
              }
            },
            cursorColor:
            cursorColor == 1 ? Color.fromRGBO(190, 2, 255, 1) :
            cursorColor == 2 ? Color.fromRGBO(131, 6, 255, 1) :
            Color.fromRGBO(36, 7, 255, 1),
            maxLength: maxlength,
            controller: controller,
            decoration: InputDecoration(
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color:
                  cursorColor == 1 ? Color.fromRGBO(190, 2, 255, 1) :
                  cursorColor == 2 ? Color.fromRGBO(131, 6, 255, 1) :
                  Color.fromRGBO(36, 7, 255, 1),
                ),
              ),
              hintText: hintText,
              hintStyle: TextStyle(
                color: Colors.black38,
              ),
              border: OutlineInputBorder(),
            ),
          ),
        ),
      ],
    );
  }
}
class StockInitField extends StatelessWidget {

  StockInitField({
    required this.height,
    required this.cursorColor,
    required this.initialValue,
    required this.hintText,
    required this.maxlength,
    required this.errorMassege,
  });

  final double height;
  final int cursorColor;
  final String initialValue;
  final String hintText;
  final maxlength;
  final String errorMassege;

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return Column(
      children: [
        SizedBox(
          width: _width * 0.95,
          height: height,
          child: TextFormField(
            validator: (value){
              if (value == null || value.isEmpty) {
                return errorMassege;
              }
            },
            cursorColor:
            cursorColor == 1 ? Color.fromRGBO(190, 2, 255, 1) :
            cursorColor == 2 ? Color.fromRGBO(131, 6, 255, 1) :
            Color.fromRGBO(36, 7, 255, 1),
            maxLength: maxlength,
            initialValue: initialValue,
            decoration: InputDecoration(
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color:
                  cursorColor == 1 ? Color.fromRGBO(190, 2, 255, 1) :
                  cursorColor == 2 ? Color.fromRGBO(131, 6, 255, 1) :
                  Color.fromRGBO(36, 7, 255, 1),
                ),
              ),
              hintText: hintText,
              hintStyle: TextStyle(
                color: Colors.black38,
              ),
              border: OutlineInputBorder(),
            ),
          ),
        ),
      ],
    );
  }
}
class StockPasswordField extends StatefulWidget {

  StockPasswordField({
    required this.height,
    required this.cursorColor,
    required this.controller,
    required this.hintText,
    required this.maxlength,
    required this.isDisplay,
    required this.regExp,
  });

  final double height;
  final int cursorColor;
  final controller;
  final String hintText;
  final maxlength;
  bool isDisplay;
  final regExp;

  @override
  State<StockPasswordField> createState() => _StockPasswordFieldState();
}
class _StockPasswordFieldState extends State<StockPasswordField> {

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return Column(
      children: [
        SizedBox(
          width: _width * 0.95,
          height: widget.height,
          child: TextFormField(
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                  RegExp(widget.regExp)//英数字、@、_、.、-のみ入力可にする
              ),
            ],
            validator: (value){
              if (value == null || value.isEmpty) {
                return 'パスワードが入力されていません';
              }else if(value.length < 8){
                return '8文字以上で入力してください';
              }else if (value.contains(RegExp(r'[a-z]')) == false){
                return '英小文字が含まれていません';
              }else if (value.contains(RegExp(r'[A-Z]')) == false){
                return '英大文字が含まれていません';
              }else if (value.contains(RegExp(r'[0-9]')) == false){
                return '数字が含まれていません';
              }
            },
            cursorColor:
            widget.cursorColor == 1 ? Color.fromRGBO(190, 2, 255, 1) :
            widget.cursorColor == 2 ? Color.fromRGBO(131, 6, 255, 1) :
            Color.fromRGBO(36, 7, 255, 1),
            obscureText: widget.isDisplay,
            maxLength: widget.maxlength,
            controller: widget.controller,
            decoration: InputDecoration(
              suffixIcon: widget.isDisplay != true
                  ? IconButton(
                   icon: Icon(
                       Icons.visibility,
                     color:
                     widget.cursorColor == 1 ? Color.fromRGBO(190, 2, 255, 1) :
                     widget.cursorColor == 2 ? Color.fromRGBO(131, 6, 255, 1) :
                     Color.fromRGBO(36, 7, 255, 1),
                   ),
                    onPressed: () {
                     setState(() {
                     widget.isDisplay = !widget.isDisplay;
                    });
                   },
                  )
                  : IconButton(
                    icon: Icon(
                      Icons.visibility_off,
                      color:
                      widget.cursorColor == 1 ? Color.fromRGBO(190, 2, 255, 1) :
                      widget.cursorColor == 2 ? Color.fromRGBO(131, 6, 255, 1) :
                      Color.fromRGBO(36, 7, 255, 1),
                    ),
                     onPressed: () {
                      setState(() {
                        widget.isDisplay = !widget.isDisplay;
                    });
                   },
                  ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color:
                  widget.cursorColor == 1 ? Color.fromRGBO(190, 2, 255, 1) :
                  widget.cursorColor == 2 ? Color.fromRGBO(131, 6, 255, 1) :
                  Color.fromRGBO(36, 7, 255, 1),
                ),
              ),
              hintText: widget.hintText,
              hintStyle: TextStyle(
                color: Colors.black38,
              ),
              border: OutlineInputBorder(),
            ),
          ),
        ),
      ],
    );
  }
}
class StockTextLimitField extends StatelessWidget {

  StockTextLimitField({
    required this.cursorColor,
    required this.controller,
    required this.hintText,
    required this.maxlength,
    required this.errorMassege,
    required this.regExp
  });

  final int cursorColor;
  final controller;
  final String hintText;
  final maxlength;
  final errorMassege;
  final regExp;

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return Column(
      children: [
        SizedBox(
          width: _width * 0.95,
          child: TextFormField(
            validator: (value){
              if(value == null || value.isEmpty){
                return errorMassege; // エラーメッセージとして表示される
              }else if (value.length < 6){
                return '6文字以上で入力してください';
              }
            },
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                  RegExp(regExp)//英数字、@、_、.、-のみ入力可にする
              ),
            ],
            cursorColor:
            cursorColor == 1 ? Color.fromRGBO(190, 2, 255, 1) :
            cursorColor == 2 ? Color.fromRGBO(131, 6, 255, 1) :
            Color.fromRGBO(36, 7, 255, 1),
            maxLength: maxlength,
            controller: controller,
            decoration: InputDecoration(
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color:
                  cursorColor == 1 ? Color.fromRGBO(190, 2, 255, 1) :
                  cursorColor == 2 ? Color.fromRGBO(131, 6, 255, 1) :
                  Color.fromRGBO(36, 7, 255, 1),
                ),
              ),
              hintText: hintText,
              hintStyle: TextStyle(
                color: Colors.black38,
              ),
              border: OutlineInputBorder(),
            ),
          ),
        ),
        Visibility(
          visible: maxlength == null,
          child: SizedBox(
            height: _height * 0.025,
          ),
        )
      ],
    );
  }
}
class StockTextLimitPlanField extends StatefulWidget {

  StockTextLimitPlanField({
    required this.cursorColor,
    required this.controller,
    required this.hintText,
    required this.maxlength,
    required this.errorMassege,
    required this.cap,
    required this.regExp
  });

  final int cursorColor;
  final controller;
  final String hintText;
  final maxlength;
  final errorMassege;
  var cap;
  final regExp;

  @override
  State<StockTextLimitPlanField> createState() => _StockTextLimitPlanFieldState();
}

class _StockTextLimitPlanFieldState extends State<StockTextLimitPlanField> {
  var stringCap;

  @override
  Widget build(BuildContext context) {
    double _height = MediaQuery.of(context).size.height;
    double _width = MediaQuery.of(context).size.width;
    return Column(
      children: [
        SizedBox(
          width: _width * 0.95,
          child: TextFormField(
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                  RegExp(widget.regExp)//英数字、@、_、.、-のみ入力可にする
              ),
            ],
            onChanged: (text){
              stringCap = text;
              widget.cap = int.parse(stringCap);
              print('${widget.cap}');
            },
            cursorColor:
            widget.cursorColor == 1 ? Color.fromRGBO(190, 2, 255, 1) :
            widget.cursorColor == 2 ? Color.fromRGBO(131, 6, 255, 1) :
            Color.fromRGBO(36, 7, 255, 1),
            maxLength: widget.maxlength,
            controller: widget.controller,
            decoration: InputDecoration(
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color:
                  widget.cursorColor == 1 ? Color.fromRGBO(190, 2, 255, 1) :
                  widget.cursorColor == 2 ? Color.fromRGBO(131, 6, 255, 1) :
                  Color.fromRGBO(36, 7, 255, 1),
                ),
              ),
              hintText: widget.hintText,
              hintStyle: TextStyle(
                color: Colors.black38,
              ),
              border: OutlineInputBorder(),
            ),
          ),
        ),
        Visibility(
          visible: widget.maxlength == null,
          child: SizedBox(
            height: _height * 0.025,
          ),
        )
      ],
    );
  }
}
