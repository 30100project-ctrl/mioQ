import 'package:flutter/material.dart';

class rankMakePage extends StatefulWidget {

  @override
  State<rankMakePage> createState() => _rankMakePageState();
}

class _rankMakePageState extends State<rankMakePage> {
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