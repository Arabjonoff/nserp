import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/permission_bloc.dart';
import 'package:nserp/src/dialog/center_dialog.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/ui/auth/pincode_screen.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/widget/button_widget.dart';
import 'package:nserp/src/widget/textfield_widget.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  TextEditingController controllerName = TextEditingController(text: '');
  TextEditingController controllerPassword = TextEditingController(text: '');
  TextEditingController controllerBase = TextEditingController(text: '');
  String server = "Server-1",url="https://www.ndastur.icu/";
  final Repository _repository = Repository();
  @override
  void initState() {
    controllerName.text = CacheService.getName();
    controllerPassword.text = CacheService.getPassword();
    controllerBase.text = CacheService.getDb();
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Center(child: Image.asset("assets/images/logo_inline.png",width: 250.h,)),
            TextFiledWidget(hinText: 'Ismi ', controller: controllerName,),
            TextFiledWidget(hinText: 'Parol ', controller: controllerPassword,),
            TextFiledWidget(hinText: 'Baza raqami', controller: controllerBase,),
            SizedBox(height: 24.h,),
            ButtonWidget(text: "Kirish", onTap: ()async{
              CenterDialog.showLoadingDialog(context);
              try{
                HttpResult res = await _repository.login(controllerName.text, controllerPassword.text, controllerBase.text,url);
                if(res.result["status"] == true && res.result["tip"] != 1){
                  CacheService.saveName(controllerName.text);
                  CacheService.savePassword(controllerPassword.text);
                  CacheService.saveDb(controllerBase.text);
                  CacheService.saveToken(res.result["jwt"]);
                  CacheService.saveIdAgent(res.result["id"]);
                  CacheService.saveidSkl(res.result['skl']+1);
                  staffPermission.getAllStaffPermission(res.result["id"]);
                  Future.delayed(const Duration(seconds: 2)).then((i){
                    Navigator.popUntil(context, (predicate) =>predicate.isFirst);
                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (ctx){
                      return PinCodeScreen();
                    }));
                    ToastDialog.showSuccessToast(context, res.result["message"],);
                  });
                }
                else if(res.result["status"] == true && res.result["tip"] == 1){
                  Navigator.pop(context);
                  ToastDialog.showWarringToast(context, "Kirishga ruxast yo'q");
                }
                else{
                  Navigator.pop(context);
                  ToastDialog.showErrorToast(context, res.result["message"], res.code);
                }
              }catch(e){
                print(e);
                Navigator.pop(context);
                ToastDialog.showErrorToast(context, e.toString(), '');
              }
            }),
            SizedBox(height: 12.h,),
            // PopupMenuButton<String>(
            //   child: Text("Server tanlang | $server"),
            //   onSelected: (String result) {
            //     setState(() {});
            //     if(result == '1'){
            //       CacheService.saveBaseUrl("https://www.naqshsoft.site/");
            //       server = "Server-1";
            //       url = "https://naqshsoft.site/";
            //     }else if(result == '2'){
            //       CacheService.saveBaseUrl("https://www.ndastur.icu/");
            //       server = "Server-2";
            //       url = "https://www.ndastur.icu/";
            //     }else if(result == '3'){
            //       server = "Server-3";
            //       url = "https://ndastur.site/";
            //       CacheService.saveBaseUrl("https://ndastur.site/");
            //     }
            //     setState(() {});
            //   },
            //   itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
            //     PopupMenuItem<String>(
            //       value: '1',
            //       child: Text('Server-1'),
            //     ),
            //     PopupMenuItem<String>(
            //       value: '2',
            //       child: Text('Server-2'),
            //     ),
            //     PopupMenuItem<String>(
            //       value: '3',
            //       child: Text('Server-3'),
            //     ),
            //   ],
            // ),
          ],
        ),
      ),
    );
  }
}

