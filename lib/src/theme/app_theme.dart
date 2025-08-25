import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider with ChangeNotifier{
  bool isLightTheme;
  ThemeProvider({required this.isLightTheme});

  getCurrentNavigationBarColor(){
    if(isLightTheme){
      SystemChrome.setSystemUIOverlayStyle(
          const SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarBrightness: Brightness.light,
              statusBarIconBrightness: Brightness.dark,

              systemNavigationBarColor: Colors.white,
              systemNavigationBarIconBrightness:Brightness.dark,

          )
      );
    }
    else{
      SystemChrome.setSystemUIOverlayStyle(
          SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarBrightness: Brightness.light,
              statusBarIconBrightness: Brightness.dark,
              systemNavigationBarColor: AppColors.cardDark,
              systemNavigationBarIconBrightness:Brightness.dark

          )
      );
    }
  }

  toggleThemeData() async {
    if(isLightTheme){
      SharedPreferences preferences = await SharedPreferences.getInstance();
      preferences.setBool('themeMode', false);
      isLightTheme = !isLightTheme;
      notifyListeners();
    }
    else{
      SharedPreferences preferences = await SharedPreferences.getInstance();
      preferences.setBool('themeMode', true);
      isLightTheme = !isLightTheme;
      notifyListeners();
    }
    getCurrentNavigationBarColor();
    notifyListeners();
  }

  ThemeData themeData(){
    return ThemeData(
        useMaterial3: true,
        platform: TargetPlatform.iOS,
        brightness: isLightTheme?Brightness.light:Brightness.dark,
        cardColor: Color(0xFFFFFFFF),
        cardTheme: CardTheme(
          color: Color(0xFFFFFFFF),
          shadowColor: Colors.transparent,
          elevation: 0,
        ),
        appBarTheme: AppBarTheme(
            surfaceTintColor: Colors.transparent,
            backgroundColor: isLightTheme?AppColors.backgroundLight:const Color(0xFFFFFFFF)),
        scaffoldBackgroundColor: isLightTheme?AppColors.backgroundLight:const Color(0xFFF0F5F9)
    );
  }

  ThemeMode themeMode(){
    return ThemeMode(
      cardColor: isLightTheme?AppColors.cardLight:AppColors.cardDark,
      textColor: Colors.black,
      textColorBold:Colors.black,
      shimmerBaseColor: isLightTheme?AppColors.shimmerBaseColor:AppColors.shimmerBaseColorDark,
      shimmerHighColor: isLightTheme?AppColors.shimmerHighColor:AppColors.shimmerHighColorDark,
    );
  }
}

class ThemeMode{
  Color cardColor;
  Color textColor;
  Color textColorBold;
  Color shimmerBaseColor;
  Color shimmerHighColor;
  ThemeMode({required this.cardColor,required this.textColor,required this.textColorBold,required this.shimmerBaseColor,required this.shimmerHighColor});
}