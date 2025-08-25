import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
class AppStyle{
  static TextStyle printerText(FontWeight weight){
    return TextStyle(
      fontSize: 8,
      fontWeight: weight,
      color: Colors.black,
    );
  }
  static TextStyle small(Color color){
    return GoogleFonts.poppins(
        fontSize: 13.spMin,
        fontWeight: FontWeight.w400,
        color: color,
        letterSpacing: 0.9
    );
  }
  static TextStyle caption(Color color){
    return GoogleFonts.poppins(
        fontSize: 14.spMin,
        fontWeight: FontWeight.w400,
        color: color,
        letterSpacing: 0.9
    );
  }
  static TextStyle medium(Color? color){
    return GoogleFonts.poppins(
      fontSize: 16.spMin,
      fontWeight: FontWeight.w700,
      color: color,
    );
  }
  static TextStyle bodyTex(Color? color){
    return GoogleFonts.poppins(
        fontSize: 14.spMin,
        fontWeight: FontWeight.normal,
        color: color,
        letterSpacing: 0.9
    );
  }
  static TextStyle bodyTexBold(Color? color){
    return GoogleFonts.poppins(
        fontSize: 14.spMin,
        fontWeight: FontWeight.w500,
        color: color,
        letterSpacing: 0.9
    );
  }
  static TextStyle heading3(Color color){
    return GoogleFonts.poppins(
        fontSize: 20.spMin,
        fontWeight: FontWeight.bold,
        color: color,
    );
  }
  static TextStyle heading2(Color color){
    return GoogleFonts.poppins(
        fontSize: 24.spMin,
        fontWeight: FontWeight.w500,
        color: color,
        letterSpacing: 0.9
    );
  }
  static TextStyle heading1(Color color){
    return GoogleFonts.poppins(
        fontSize: 32.spMin,
        fontWeight: FontWeight.w700,
        color: color,
        letterSpacing: 0.9
    );
  }
}