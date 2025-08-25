import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/theme/app_theme.dart';
import 'package:provider/provider.dart';
class CenterDialog{
  static void showLoadingDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Center(
        child: Card(
          child: Container(
            width: 60.0,
            height: 60.0,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4.0),
            ),
            child: const Padding(
              padding: EdgeInsets.all(12.0),
              child: CupertinoActivityIndicator(),
            ),
          ),
        ),
      ),
    );
  }
  static void showDeleteDialog(BuildContext context,Function() onTap,bool isLoad) {
    showDialog(
      context: context,
      builder: (context){
        ThemeProvider provider = Provider.of(context);
        return AlertDialog(
          insetPadding: EdgeInsets.zero,
          title: Text("Rostanham o'chirmoqchimisz",style: AppStyle.heading3(provider.themeMode().textColor),),
          actions: [
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: ()=>Navigator.pop(context),
                    child: Card(
                      child: Container(
                        alignment: Alignment.center,
                        height: 42.h,
                        child: Text("Orqaga",style: AppStyle.medium(provider.themeMode().textColor),),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: onTap,
                    child: Card(
                      color: AppColors.red,
                      child: Container(
                        alignment: Alignment.center,
                        height: 42.h,
                        child: Text("O'chirish",style: AppStyle.medium(Colors.white),),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  static void showLogOutDialog(BuildContext context,Function() onTap) {
    showDialog(
      context: context,
      builder: (context){
        ThemeProvider provider = Provider.of(context);
        return AlertDialog(
          insetPadding: EdgeInsets.zero,
          title: Text("Rostanham xisobdan chiqmoqchimisz?",
            textAlign: TextAlign.center,style: AppStyle.heading3(provider.themeMode().textColor),),
          actions: [
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: ()=>Navigator.pop(context),
                    child: Card(
                      child: Container(
                        alignment: Alignment.center,
                        height: 42.h,
                        child: Text("Yo'q chiqmiman",style: AppStyle.medium(provider.themeMode().textColor),),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: onTap,
                    child: Card(
                      color: AppColors.red,
                      child: Container(
                        alignment: Alignment.center,
                        height: 42.h,
                        child: Text("Xa chiqaman",style: AppStyle.medium(Colors.white),),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }


  static  showLoadingScreen(BuildContext context) {
    return Center(
      child: Card(
        child: Container(
          width: 60.0,
          height: 60.0,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4.0),
          ),
          child: const Padding(
            padding: EdgeInsets.all(12.0),
            child: CupertinoActivityIndicator(),
          ),
        ),
      ),
    );
  }

  static void showInternetDialog(BuildContext context,) {
    showDialog(
      context: context,
      builder: (context){
        ThemeProvider provider = Provider.of(context);
        return AlertDialog(
          insetPadding: EdgeInsets.zero,
          title: Text("Intenet bilan ulanishda xatolik yuz berdi iltimos internetni tekshirib qaytadan urinib ko'ring",style: AppStyle.heading3(provider.themeMode().textColor),),
        );
      },
    );
  }

}