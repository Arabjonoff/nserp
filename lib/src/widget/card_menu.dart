import 'package:flutter/material.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/theme/app_theme.dart';
import 'package:provider/provider.dart';
class CardMenuWidget extends StatelessWidget {
  final Function() onTap;
  final String name;
  final IconData icon;
  const CardMenuWidget({super.key, required this.onTap, required this.name, required this.icon});

  @override
  Widget build(BuildContext context) {
    ThemeProvider provider = Provider.of(context);
    return Card(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Icon(icon,size: 34,color: AppColors.green,),
              Text(name,textAlign:TextAlign.center,style: AppStyle.bodyTex(provider.themeMode().textColor),)
            ],
          ),
        ),
      ),
    );
  }
}
