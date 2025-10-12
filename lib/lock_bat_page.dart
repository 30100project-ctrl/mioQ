
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';
import 'package:qganizer/my/my_home_model.dart';
import 'package:qganizer/my/my_home_page.dart';
import 'package:qganizer/start/start_home_page.dart';

class LockBarPage extends StatefulWidget {
  LockBarPage({
    required this.pushId,
  });
  final int pushId;
  @override
  _LockBarPageState createState() => _LockBarPageState(
    pushId: pushId,
  );
}

class _LockBarPageState extends State<LockBarPage> {
  _LockBarPageState({
    required this.pushId,
  });
  final int pushId;
  late PersistentTabController _controller;
  var _pages = <Widget>[
    StartHomePage(),
    MyHomePage(pushId: 1,),
  ];

  @override
  void initState() {
    super.initState();
    setState(() {
      _controller = PersistentTabController(initialIndex: 0);
    });
  }

  Widget build(BuildContext context) {
    return ChangeNotifierProvider<MyHomeModel>(
      create: (_) => MyHomeModel()..fetchUser(),
      child: Scaffold(
        body: Consumer<MyHomeModel>(builder: (context, model, child){
            return PersistentTabView(
                controller: _controller,
                // stateManagement: _controller.index == 2 ? true : false,
                  tabs: [
                    PersistentTabConfig(
                      item: ItemConfig(icon: Icon(Icons.home),
                        iconSize: 40,
                        activeForegroundColor: Color.fromRGBO(190, 2, 255, 1),
                        inactiveForegroundColor: Colors.black, ),
                      screen: StartHomePage(),
                      onSelectedTabPressWhenNoScreensPushed: (){
                      },
                    ),
                    PersistentTabConfig(
                      item: ItemConfig(icon: Icon(Icons.add),
                        iconSize: 40,
                        activeForegroundColor: Color.fromRGBO(190, 2, 255, 1),
                        inactiveForegroundColor: Colors.black, ),
                      screen: MyHomePage(pushId: pushId,),
                      onSelectedTabPressWhenNoScreensPushed: (){
                      },
                    ),
                  ],

              navBarBuilder: (navBarConfig) => Style1BottomNavBar(
                navBarConfig: navBarConfig,
              ),
            );
          }
        ),
      ),
    );
  }
}

class _controller {
}