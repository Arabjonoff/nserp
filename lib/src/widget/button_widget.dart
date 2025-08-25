import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';

class ButtonWidget extends StatelessWidget {
  final double radius;
  final String text;
  final bool isLoad;
  final Function() onTap;

  const ButtonWidget({
    super.key,
    required this.text,
    required this.onTap,
    this.radius = 15,
    this.isLoad = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(seconds: 1),
        alignment: Alignment.center,
        margin: EdgeInsets.symmetric(horizontal: 16.spMin),
        width: MediaQuery.of(context).size.width,
        height: 56.spMin,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          color: AppColors.green
        ),
        child: isLoad
            ? const Center(
          child: CircularProgressIndicator(
            color: Colors.white,
          ),
        )
            : Text(
          text,
          style: AppStyle.medium(Colors.white),
        ),
      ),
    );
  }
}
