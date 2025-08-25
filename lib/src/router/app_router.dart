import 'package:flutter/material.dart';
import 'package:nserp/src/ui/auth/pincode_screen.dart';
import 'package:nserp/src/ui/main/menu/menu_screen.dart';
import 'package:nserp/src/ui/onboarding/onboarding_screen.dart';

abstract class RouterName {
  static const splash = 'splash';
  static const login = '/login';
  static const cost = '/cost';
  static const onBoarding = '/onBoarding';
  static const pinCode = '/pinCode';
  static const main = '/main';
  static const home = '/home';
  static const order = '/order';
  static const addOrder = '/addOrder';
  static const base = '/base';
  static const users = '/users';
  static const profile = '/profile';
  static const theme = '/theme';
  static const banner = '/banner';
  static const addClient = '/addClient';
  static const addMap = '/addMap';
  static const updateClient = '/updateClient';
  static const payment = '/payment';
  static const addPayment = '/addPayment';
  static const updatePayment = '/updatePayment';
  static const searchClient = '/searchClient';
  static const settings = '/settings';
  static const expense = '/expense';
  static const addExpense = '/addExpense';
  static const orderBase = '/orderBase';
  static const cart = '/cart';
  static const cartPayment = '/cartPayment';
  static const orderUpdate = '/orderUpdate';
  static const expenseUpdate = '/expenseUpdate';
  static const orderBackBase = '/orderBackBase';
  static const orderReturn = '/orderReturn';
  static const agent = '/agent';
  static const agentTabBar = '/agentMap';
}

class AppRouter {
  static Route routes(RouteSettings settings) {
    var args = settings.arguments;
    switch (settings.name) {
      case RouterName.onBoarding:
        return PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => const OnBoardingScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(-1.0, 0.0); // Sahifa qayerdan chiqishini belgilaydi
            const end = Offset.zero;
            const curve = Curves.easeOutSine;
            var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
            return SlideTransition(
              position: animation.drive(tween),
              child: child,
            );
          },
        );
      case RouterName.pinCode:
        return PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => const PinCodeScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(-1.0, 0.0);
            const end = Offset.zero;
            const curve = Curves.easeOutSine;
            var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
            return SlideTransition(
              position: animation.drive(tween),
              child: child,
            );
          },
        );
      case RouterName.login:
        return PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => const OnBoardingScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(-1.0, 0.0); // Sahifa qayerdan chiqishini belgilaydi
            const end = Offset.zero;
            const curve = Curves.easeOutSine;
            var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
            return SlideTransition(
              position: animation.drive(tween),
              child: child,
            );
          },
        );
      case RouterName.main:
        return PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => MenuScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(-1.0, 0.0); // Sahifa qayerdan chiqishini belgilaydi
            const end = Offset.zero;
            const curve = Curves.easeOutSine;
            var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
            return SlideTransition(
              position: animation.drive(tween),
              child: child,
            );
          },
        );
      default:
        return MaterialPageRoute(builder: (_) => const Scaffold());
    }
  }
}
_navigate(Widget screen) {
  return MaterialPageRoute(builder: (context) => screen);
}
