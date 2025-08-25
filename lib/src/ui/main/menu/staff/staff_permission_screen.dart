import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/permission_bloc.dart';
import 'package:nserp/src/dialog/center_dialog.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/client/staff_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/model/permission/permission_model.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/widget/button_widget.dart';
import 'package:nserp/src/widget/textfield_widget.dart';

class StaffPermissionScreen extends StatefulWidget {
  final StaffResult data;
  const StaffPermissionScreen({super.key, required this.data});

  @override
  State<StaffPermissionScreen> createState() => _StaffPermissionScreenState();
}

class _StaffPermissionScreenState extends State<StaffPermissionScreen> {
  List<StaffPermissionResult> permissionList = [];

  @override
  void initState() {
    staffPermission.getAllStaffPermission(widget.data.id);
    super.initState();
  }
  TextEditingController pas = TextEditingController();


  @override
  Widget build(BuildContext context) {
    Repository repository = Repository();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.data.name,style: AppStyle.medium(Colors.black),),
        actions: [
          IconButton(onPressed: (){
            showDialog(context: context, builder: (builder){
              return AlertDialog(
                  contentPadding: EdgeInsets.zero,
                  title: Text("Parolni o'zgartirish",style: AppStyle.medium(Colors.black),),
                  content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFiledWidget(hinText: "Yangi parol", controller: pas),
                        SizedBox(height: 16.h,),
                        ButtonWidget(text: "Yangilash", onTap: ()async{
                          var data = {
                            "ID": widget.data.id,
                            "NAME": widget.data.name,
                            "FIO": widget.data.fio,
                            "TEL": widget.data.tel,
                            "TIP": widget.data.tip,
                            "PAS": pas.text,
                            "OKLAD": widget.data.oklad,
                            "OYLIK": widget.data.oylik,
                            "SKL": widget.data.skl,
                            "ID_SKL": widget.data.idSkl,
                            "ST": widget.data.st,
                            "SHTR": widget.data.shtr,
                            "SMS": widget.data.sms,
                            "VAQT": widget.data.vaqt.toString(),
                          };
                          HttpResult res = await repository.updateStaff(data);
                          if(res.result['status']){
                            if(context.mounted) Navigator.pop(context);
                            ToastDialog.showSuccessToast(context, res.result['message']);
                          }
                          else{
                            if(context.mounted) Navigator.pop(context);
                            ToastDialog.showErrorToast(context, res.result['message'],res.code);
                          }
                        }),
                        SizedBox(height: 16.h,),
                      ]
                  )
              );
            });
          }, icon: Icon(Icons.lock_open,color: AppColors.green,))
        ],
      ),
      body: StreamBuilder<List<StaffPermissionResult>>(
        stream: staffPermission.getStaffPermissionStream,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            var data = snapshot.data!;
            return widget.data.name == "Admin"?Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Center(child: Icon(Icons.lock,color: AppColors.red,size: 50.h,)),
                SizedBox(height: 12,),
                Text("Admin ruxsatlarni o'zgartirib bo'lmaydi",style: AppStyle.medium(Colors.red),),
              ],
            ):Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: data.length,
                    itemBuilder: (ctx, index) {
                      return _buildPermissionTile(data[index]);
                    },
                  ),
                ),
                ButtonWidget(
                  onTap: () async {
                    CenterDialog.showLoadingDialog(context);
                    for (int i = 0; i < data.length; i++) {
                      permissionList.add(StaffPermissionResult(
                        p1: data[i].p1,
                        p2: data[i].p2,
                        p3: data[i].p3,
                        p4: data[i].p4,
                        p5: data[i].p5,
                        tp: data[i].tp,
                      ));
                    }
                    HttpResult res = await repository.postStaffPermission(permissionList, widget.data.id);
                    if (res.result["status"] == true) {
                      staffPermission.getAllStaffPermission(CacheService.getIdAgent());
                      permissionList.clear();
                      Navigator.pop(context);
                      Navigator.pop(context);
                      ToastDialog.showSuccessToast(context, res.result["message"]);
                    } else {
                      permissionList.clear();
                      Navigator.pop(context);
                    }
                  },
                  text: "Ruxsatlarni saqlash",
                ),
                SizedBox(height: 34.h),
              ],
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  Widget _buildPermissionTile(StaffPermissionResult data) {
    return Card(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
        ),
        child: ExpansionTile(
          shape: const Border(),
          title: Text(_getTitle(data.tp), style: AppStyle.medium(Colors.black)),
          children: _buildPermissionList(data),
        ),
      ),
    );
  }

  List<Widget> _buildPermissionList(StaffPermissionResult data) {
    return [
      _buildListTile("Куриш", data.p1, (value) => data.p1 = value),
      _buildListTile("Янги киритиш", data.p2, (value) => data.p2 = value),
      _buildListTile("Тахрирлаш", data.p3, (value) => data.p3 = value),
      _buildListTile("Ўчириш", data.p4, (value) => data.p4 = value),
      if (data.tp == 2 || data.tp == 3 || data.tp == 4 || data.tp == 5 || data.tp == 19 || data.tp == 20)
        _buildListTile("Кирим Нархи", data.p5, (value) => data.p5 = value),
    ];
  }

  Widget _buildListTile(String title, int permissionValue, Function(int) onChanged) {
    return ListTile(
      title: Text(title, style: AppStyle.caption(Colors.black)),
      onTap: () {
        setState(() {
          onChanged(permissionValue == 1 ? 0 : 1);
        });
      },
      trailing: Icon(Icons.radio_button_checked, color: permissionValue == 1 ? Colors.green : Colors.grey),
    );
  }

  String _getTitle(int tp) {
    switch (tp) {
      case 1:
        return 'Kartoteka';
      case 2:
        return 'Omborga kirim';
      case 3:
        return 'Ombordan chiqim';
      case 4:
        return 'Ombordan xarajat';
      case 5:
        return 'Asosiy ombor';
      case 6:
        return 'Xaridorlar ro‘yxati';
      case 7:
        return 'Mol yetkazib beruvchilar ro‘yxati';
      case 8:
        return 'Xaridorlar qarzlari';
      case 9:
        return 'Mol yetkazib beruvchilar qarzlari';
      case 10:
        return 'To‘lovlarni qabul qilish';
      case 11:
        return 'To‘lovlarni chiqim qilish';
      case 12:
        return 'To‘lov xarajatlari va konvertatsiya';
      case 13:
        return 'Oyliklar bilan ishlash';
      case 14:
        return 'Dastur foydalanuvchilari oynasi';
      case 15:
        return 'Balans oynasi';
      case 16:
        return 'Tovarlar haqida qo‘shimcha ma’lumot';
      case 17:
        return 'Hisob raqamlar qoldig‘i';
      case 18:
        return 'Harakatlar tarixi';
      case 19:
        return 'Masofadagi kassa';
      case 20:
        return 'Omborga qaytarish';
      case 21:
        return 'Ombor harakati';
      case 22:
        return 'Valyuta kurslari tarixi';
      case 23:
        return 'Bron hujjatlari';
      case 24:
        return 'Reviziya';
      case 25:
        return 'Qayta baxolash';
      case 26:
        return 'Xisobotlarni boshqarish';
      default:
        return '';
    }
  }
}