import 'package:flutter/material.dart';

class AppColors{
  static const LinearGradient homeLinearGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF3D56F0),
      Color(0xFF5B72FF),
    ],
  );
  static Color green = const Color(0xFF004E86);
  static Color backgroundDark = const Color(0xFF1F1F1F); //white //FAFAFA dark 1F1F1F
  static Color black = const Color(0xFF000000); // dark 0xFF383838
  static Color white = const Color(0xFFFFFFFF);
  static Color dialog = const Color(0xFFFAFAFA);
  static Color cardDark = const Color(0xFFC9D6DF);
  static Color textDark = const Color(0xFFFFFFFF);
  static Color red = Colors.red;

  /// Theme Light Mode
  static Color backgroundLight = const Color(0xFFF0f4Fc); //white //FAFAFA dark 1F1F1F
  static Color cardLight = const Color(0xFFC9D6DF);
  static Color textLight = const Color(0xFF222021);
  static Color textBoldLight = const Color(0xFF000000);


  ///shimmer
  static const Color shimmerBaseColor = Color(0xFFE0E0E0);
  static const Color shimmerHighColor = Color(0xFFF5F5F5);

  static const Color shimmerBaseColorDark = Color(0xFF2d2d2d);
  static const Color shimmerHighColorDark = Color(0xFF1F1F1F);


}