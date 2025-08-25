import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nserp/src/router/app_router.dart';
import 'package:nserp/src/theme/app_theme.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
  }
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  HttpOverrides.global = MyHttpOverrides();
  WidgetsFlutterBinding.ensureInitialized();
  CacheService.init();
  SharedPreferences preferences = await SharedPreferences.getInstance();
  String token = preferences.getString("token") ?? "";
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    print("Flutter Error: ${details.exceptionAsString()}");
  };
  runApp(AppStart(isLightTheme: true, token: token));
}

String baseUrl() {
  return CacheService.getBaseUrl();
}

String numberFormat(num number) {
  int integerPart = number.toInt();
  num fractionalPart = number - integerPart;
  if (fractionalPart == 0) {
    return integerPart.toString();
  } else {
    return number.toString();
  }
}

String priceFormat(num number) {
  if (number == number.toInt()) {
    return number.toInt().toString().replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (Match match) => '${match[1]} ');
  } else {
    return number.toStringAsFixed(3).replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+\.)'), (Match match) => '${match[1]} ');
  }
}

class AppStart extends StatelessWidget {
  final bool isLightTheme;
  final String token;

  const AppStart({super.key, required this.isLightTheme, required this.token});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => ThemeProvider(isLightTheme: isLightTheme),
          ),
        ],
        child: MyApp(token: token));
  }
}

class MyApp extends StatelessWidget {
  final String token;

  const MyApp({super.key, required this.token});

  @override
  Widget build(BuildContext context) {
    ThemeProvider themeProvider = Provider.of<ThemeProvider>(context);
    return ScreenUtilInit(
      ensureScreenSize: true,
      useInheritedMediaQuery: true,
      designSize: const Size(440, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, child) {
        return MaterialApp(
          navigatorKey: navigatorKey,
          title: 'Naqsh Savdo',
          theme: themeProvider.themeData(),
          onGenerateRoute: AppRouter.routes,
          initialRoute: token.isEmpty ? RouterName.login : RouterName.pinCode,
          debugShowCheckedModeBanner: false,
          builder: (BuildContext context, Widget? child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
              child: child!,
            );
          },
        );
      },
    );
  }
}
