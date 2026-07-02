import 'package:flutter/material.dart';
import 'Support.dart';

class AppNavigator {
  AppNavigator._();
}

navigatePushAndRemoveUntil(context, screen) {
  hideKeyboard(context);
  Navigator.pushAndRemoveUntil(
      context, MaterialPageRoute(builder: (context) => screen), (r) {
    return false;
  });
}

navigatePushReplacement(context, screen) {
  hideKeyboard(context);
  Navigator.pushReplacement(
      context, MaterialPageRoute(builder: (context) => screen));
}

navigatePushNormal(context, screen) {
  hideKeyboard(context);
  Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
}

navigatePush(BuildContext context, Widget screen) {
  hideKeyboard(context);
  Navigator.push(
    context,
    PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => screen,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0); // Slide from right
        const end = Offset.zero;
        const curve = Curves.easeInOut;

        final tween =
            Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
    ),
  );
}

// navigatePush(context, screen) {
//   hideKeyboard(context);
//   Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
// }

Future navigatePushCallBack(context, screen) {
  hideKeyboard(context);
  return Navigator.push(
      context, MaterialPageRoute(builder: (context) => screen));
}

navigatePop(context) {
  Navigator.pop(context);
}

navigatePopCallBack(context, value) {
  Navigator.pop(context, value);
}
