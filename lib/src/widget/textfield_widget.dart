import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/theme/app_theme.dart';
import 'package:provider/provider.dart';

class TextFiledWidget extends StatelessWidget {
  final String hinText;
  final bool label,enable,keyboardType,inputFormatters,icon,autoFocus,textAlign;
  final Function()? onTap;
  final ValueChanged<String>? onSubmitted;
  final Function()? onTap2;
  final ValueChanged<String>? onChanged;
  final IconData? suffixIcon;
  final TextEditingController controller;
  const TextFiledWidget({super.key, required this.hinText, this.textAlign = false,this.onTap2,this.onSubmitted, required this.controller, this.label =true,this.autoFocus =false ,this.icon=false,this.inputFormatters=false,this.keyboardType=false,this.enable =true, this.onTap, this.suffixIcon, this.onChanged});

  @override
  Widget build(BuildContext context) {
    ThemeProvider provider = Provider.of(context);
    return Wrap(
      children: [
        if (label) Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Padding(
              padding: EdgeInsets.only(left: 16.0.w,bottom: 8.h,top: 8.h),
              child: Text(hinText,style: AppStyle.bodyTex(provider.themeMode().textColor),),
            ),
            if(icon)IconButton(onPressed: onTap2, icon: Icon(Icons.price_change_outlined,color: AppColors.green,))
            else const SizedBox(),
          ],
        ) else const SizedBox(),
        GestureDetector(
          onTap: onTap,
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 12.spMin),
            width: MediaQuery.of(context).size.width,
            height: 60.spMin,
            child: Card(
              child: TextField(
                textInputAction: TextInputAction.done,
                textAlign: textAlign?TextAlign.center:TextAlign.start,
                onSubmitted: (s){
                  FocusScope.of(context).unfocus(); // Klaviaturani yopadi
                },
                autofocus: autoFocus,
                onChanged: onChanged,
                // keyboardType: TextInputType.number,
                keyboardType: keyboardType?TextInputType.numberWithOptions(signed: Platform.isIOS?true:false):TextInputType.text,
                style:  TextStyle(color: provider.themeMode().textColor),
                enabled: enable,
                controller: controller,
                inputFormatters: [
                  inputFormatters?NumericTextFormatter():TextFormatter(),
                ],
                decoration: InputDecoration(
                  suffixIcon: Icon(suffixIcon),
                  hintText: hinText,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15)
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide(color: AppColors.green, width: 2.0), // Fokusdagi chegara rangi
                  ),
                  disabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Colors.grey, width: 1.0), // Fokusdagi chegara rangi
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class NumericTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) {
      return newValue.copyWith(text: '');
    } else if (newValue.text.compareTo(oldValue.text) != 0) {
      final int selectionIndexFromTheRight =
          newValue.text.length - newValue.selection.end;
      final f = NumberFormat('#,##0',"ru");
      final number =
      int.parse(newValue.text.replaceAll(f.symbols.GROUP_SEP, ''));
      final newString = f.format(number);
      return TextEditingValue(
        text: newString,
        selection: TextSelection.collapsed(
            offset: newString.length - selectionIndexFromTheRight),
      );
    } else {
      return newValue;
    }
  }
}
class TextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    return newValue;
  }
}