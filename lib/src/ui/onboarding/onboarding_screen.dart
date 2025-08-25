import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nserp/src/ui/auth/login_screen.dart';
import 'package:nserp/src/widget/button_widget.dart';

class OnBoardingScreen extends StatelessWidget {
  const OnBoardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Center(child: Image.asset("assets/images/logo_inline.png",width: 250.h,)),
            Text("N-Savdo 2.0 Ilovasiga hush kelibsiz !",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 20),textAlign: TextAlign.center,),
            SizedBox(height: 44.h,),
            ButtonWidget(text: 'Hisobga kirish', onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (ctx){
                return LoginScreen();
              }));
            },
              radius: 50,
            )
          ],
        ),
      ),
    );
  }
}
