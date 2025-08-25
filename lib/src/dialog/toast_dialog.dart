import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:toastification/toastification.dart';

class ToastDialog{
  static showSuccessToast(BuildContext context,String text){
    return  toastification.show(
      showProgressBar: false,
      applyBlurEffect: true,
      backgroundColor: AppColors.green,
      alignment: Alignment.topCenter,
      borderSide: const BorderSide(color: Colors.transparent),
      context: context, // optional if you use ToastificationWrapper
      title: Text("Muvaffaqiyatli",style: AppStyle.medium(Colors.white),),
      icon:  const Icon(Icons.check_circle_sharp,color: Colors.white,),
      description: RichText(text: TextSpan(text: text)),
      autoCloseDuration: const Duration(seconds: 5),
    );
  }
  static showErrorToast(BuildContext context,String text,errorCode){
    return  toastification.show(
      showIcon: true,
      dragToClose: true,
      showProgressBar: false,
      closeOnClick: true,
      applyBlurEffect: true,
      backgroundColor: Colors.red,
      context: context, // optional if you use ToastificationWrapper
      title: Text("Xatolik",style: AppStyle.medium(Colors.white),),
      icon:  const Icon(Icons.error,color: Colors.white,),
      description: RichText(text: TextSpan(text: text)),
      borderSide: const BorderSide(color: Colors.transparent),
      alignment: Alignment.topCenter,
      autoCloseDuration: const Duration(seconds: 3),
    );
  }
  static showWarringToast(BuildContext context,String text){
    return  toastification.show(
      showProgressBar: false,
      applyBlurEffect: true,
      alignment: Alignment.topCenter,
      backgroundColor: Colors.orange,
      borderSide: const BorderSide(color: Colors.transparent),
      context: context, // optional if you use ToastificationWrapper
      title: Text("Ogohlantirish",style: AppStyle.medium(Colors.white),),
      icon:  const Icon(Icons.warning_rounded,color: Colors.white,),
      description: RichText(text: TextSpan(text: text)),
      autoCloseDuration: const Duration(seconds: 5),
    );
  }
}