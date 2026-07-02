import 'package:flutter/widgets.dart';

class AppLifecycle {
  static bool isForeground = false;
}

class AppLifecycleObserver with WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    AppLifecycle.isForeground = state == AppLifecycleState.resumed;
  }
}
