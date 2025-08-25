import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nserp/main.dart';
import 'package:nserp/src/bloc/remove_base.dart';
import 'package:nserp/src/bloc/warehouse/warehouse_bloc.dart';
import 'package:nserp/src/bloc/warehouse/warehouse_list_bloc.dart';
import 'package:nserp/src/dialog/center_dialog.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/all_model.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/theme/app_theme.dart';
import 'package:nserp/src/theme/icons.dart';
import 'package:nserp/src/ui/onboarding/onboarding_screen.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';


class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  File? _avatarImage; // Avatar rasmi
  File? _backgroundImage; // Fon rasmi
  final ImagePicker _picker = ImagePicker();
  int currencySave = 0;

  @override
  void initState() {
    currencySave = CacheService.getCurrencyType();
    super.initState();
    _loadSavedImages(); // Saqlangan rasmlarni yuklash
  }

  // Rasmni tanlash funksiyasi
  Future<void> _pickImage(String key) async {
    final XFile? pickedFile =
    await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final File savedImage = await _saveImage(File(pickedFile.path), key);
      setState(() {
        if (key == 'avatar') {
          _avatarImage = savedImage;
        } else if (key == 'background') {
          _backgroundImage = savedImage;
        }
      });
    }
  }

  // Tanlangan rasmni saqlash
  Future<File> _saveImage(File image, String key) async {
    final Directory appDir = await getApplicationDocumentsDirectory();
    final String fileName = basename(image.path);
    final String savedPath = join(appDir.path, fileName);
    final File savedImage = await image.copy(savedPath);

    // Fayl yo'lini saqlash
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, savedPath);

    return savedImage;
  }

  // Saqlangan rasmlarni yuklash
  Future<void> _loadSavedImages() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? avatarPath = prefs.getString('avatar');
    final String? backgroundPath = prefs.getString('background');

    setState(() {
      if (avatarPath != null) {
        _avatarImage = File(avatarPath);
      }
      if (backgroundPath != null) {
        _backgroundImage = File(backgroundPath);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    ThemeProvider provider = Provider.of(context);
    return Scaffold(
      body: Stack(
        children: [
          // Orqa fon rasmi
          if (_backgroundImage != null) GestureDetector(
            onTap: () => _pickImage('background'),
            child: Container(
              width: double.infinity,
              height: 230.h,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: FileImage(_backgroundImage!),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ) else Container(
            width: double.infinity,
            height: 230.h,
            color: Colors.grey.withOpacity(0.3),
            child: GestureDetector(
              onTap: () => _pickImage('background'),
              child: const Icon(Icons.add_a_photo, color: Colors.white),
            ),
          ),
          Column(
            children: [
              SizedBox(height: 200.h),
              Container(
                height: 80.r,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 30.r,
                      offset: Offset(0, -20)
                    ),
                  ]
                ),
                width: MediaQuery.of(context).size.width,
                child: Card(
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: GestureDetector(
                          onTap: () => _pickImage('avatar'), // Avatar tanlash
                          child: Container(
                            alignment: Alignment.center,
                            width: 80.w,
                            height: 80.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.grey.withOpacity(0.2),
                              image: _avatarImage != null
                                  ? DecorationImage(
                                image: FileImage(_avatarImage!),
                                fit: BoxFit.cover,
                              )
                                  : null,
                            ),
                            child: _avatarImage == null
                                ? SvgPicture.asset(
                              "assets/icons/user.svg", // Faylingizga mos yo'l
                              width: 40,
                              color: Colors.grey,
                            )
                                : null,
                          ),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(CacheService.getName(),style: AppStyle.heading3(provider.themeMode().textColor),),
                          Text("id ${CacheService.getIdAgent()}"),
                        ],
                      )
                    ],
                  ),
                ),
              ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [Column(
                children: [
                  Card(
                    child: ListTile(
                      leading: SvgPicture.asset(AppIcons.base,color: AppColors.green,),
                      title: Text("Baza raqami",style: AppStyle.bodyTex(provider.themeMode().textColor),),
                      trailing: Text(CacheService.getDb().toString(),style: AppStyle.bodyTex(provider.themeMode().textColor),),
                    ),
                  ),
                  Card(
                    child: ListTile(
                      leading: SvgPicture.asset(AppIcons.base,color: AppColors.green,),
                      onTap: (){
                        showBottomSheetWarehouse(context);
                      },
                      title: Text("Ombor nomi",style: AppStyle.bodyTex(provider.themeMode().textColor),),
                      trailing: Text(CacheService.getIdSklName(),style: AppStyle.bodyTex(provider.themeMode().textColor),),
                    ),
                  ),
                  Card(
                    child: ListTile(
                      leading: SvgPicture.asset(AppIcons.money,color: AppColors.green,),
                      title: Text("Valyuta kursi",style: AppStyle.bodyTex(provider.themeMode().textColor),),
                      trailing: Text("${priceFormat(CacheService.getCurrency())} so'm",style: AppStyle.bodyTex(provider.themeMode().textColor),),
                    ),
                  ),
                  // Card(
                  //   child: ListTile(
                  //     leading: Icon(Icons.lock,color: AppColors.green,),
                  //     onTap: (){},
                  //     title: Text("Pincode yangilash",style: AppStyle.bodyTex(provider.themeMode().textColor),),
                  //   ),
                  // ),
                  Card(
                    child: ListTile(
                      leading: Icon(Icons.notifications_active,color: AppColors.green,),
                      title: Text("Bildirishnomalar",style: AppStyle.bodyTex(provider.themeMode().textColor),),
                      trailing: Text("Jarayonda",style: AppStyle.bodyTex(provider.themeMode().textColor),),
                    ),
                  ),
                  Card(
                    child: ListTile(
                      leading: Icon(Icons.money,color: AppColors.green,),
                      title: Row(
                        children: [
                          Text("Pul birligi",style: AppStyle.bodyTex(Colors.white),),
                          const Spacer(),
                          TextButton(
                            autofocus: true,
                            onPressed: (){
                              setState(() {});
                              currencySave=0;
                              CacheService.saveCurrencyType(0);
                            }, child:Text("So'm",style: AppStyle.bodyTex(currencySave == 0?Colors.green:Colors.grey),),),
                          TextButton(onPressed: (){
                            setState(() {});
                            currencySave=1;
                            CacheService.saveCurrencyType(1);
                          }, child:Text("Valyuta",style: AppStyle.bodyTex(currencySave == 1 ?Colors.green:Colors.grey),),)
                        ],
                      ),
                    ),
                  ),
                  Card(
                    child: ListTile(
                      leading: Icon(Icons.info_outline_rounded,color: AppColors.green,),
                      onTap: (){
                        showBottomSheet(context);
                      },
                      title: Text("Ilova haqida",style: AppStyle.bodyTex(provider.themeMode().textColor),),
                    ),
                  ),
                  Card(
                    child: ListTile(
                      onTap: (){
                        Share.share(Platform.isIOS?'https://apps.apple.com/uz/app/n-savdo-agent/id6739755955':'', subject: 'N-Savdo Agent 2.0 Mobile');
                      },
                      leading: Icon(Icons.share,color: AppColors.green,),
                      title: Text("Ulashish",style: AppStyle.bodyTex(provider.themeMode().textColor),),
                    ),
                  ),
                  Card(
                    child: ListTile(
                      onTap: (){
                        Share.share(Platform.isIOS?'https://apps.apple.com/uz/app/n-savdo-agent/id6739755955':'', subject: 'N-Savdo Agent 2.0 Mobile');
                      },
                      leading: Icon(Icons.wifi,color: AppColors.green,),
                      title: TextField(
                        onSubmitted: (i){
                          CacheService.saveIpAddress(i);
                        },
                        decoration: InputDecoration(
                          hintText: "IP manzil ${CacheService.getIpAddress()}",
                          hintStyle: AppStyle.bodyTex(Colors.grey),
                          border: InputBorder.none,
                        ),
                      )
                    ),
                  ),
                  Card(
                    child: ListTile(
                      leading: Icon(Icons.delete_forever,color: AppColors.red,),
                      onTap: ()async{
                        await removeBase.getRemoveBase();
                        ToastDialog.showSuccessToast(context, "Kesh tozalandi");
                      },
                      title: Text("Keshni tozalash",style: AppStyle.bodyTex(Colors.red),),
                    ),
                  ),
                  Card(
                    child: ListTile(
                      leading: Icon(Icons.logout,color: AppColors.red,),
                      onTap: (){
                        CenterDialog.showLogOutDialog(context, ()async{
                          CacheService.clear();
                          await removeBase.getRemoveBase();
                          Navigator.popUntil(context, (predicate) => predicate.isFirst);
                          Navigator.pushReplacement(context, MaterialPageRoute(builder: (ctx){
                            return OnBoardingScreen();
                          }));
                        });
                      },
                      title: Text("Hisobdan chiqish",style: AppStyle.bodyTex(Colors.red),),
                    ),
                  ),
                ],
              ),]
            ),
          )
            ],
          ),
        ],
      ),
    );
  }
  showBottomSheet(context){
    showModalBottomSheet(context: context, builder: (builder){
      return Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            alignment: Alignment.topCenter,
            width: double.infinity,
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: AppColors.green,
                    blurRadius: 320,
                    offset: Offset(0, 310)
                  )
                ]
              ),
              height: 300,
              child: Image.asset("assets/images/logo_inline.png",fit: BoxFit.fitHeight,)),
          Text("N-Admin 2.0 Ilovasi",style: AppStyle.heading2(AppColors.white),),
          Text("Verisya: 1.0.0",style: AppStyle.medium(AppColors.white),)
        ],
      );
    });
  }
  showBottomSheetWarehouse(context){
    showModalBottomSheet(context: context, builder: (builder){
      return StreamBuilder<AllModel>(
        stream: wareHouseListBloc.getWarehousLIstStream,
        builder: (context, snapshot) {
          if(snapshot.hasData){
            var data = snapshot.data!.data;
            return ListView.builder(
              itemCount: data.length,
                itemBuilder: (ctx,index){
              return ListTile(
                onTap: (){
                  warehouseBloc.clearWarehouse(data[index].id);
                  CacheService.saveidSklName(data[index].name);
                  CacheService.saveidSkl(data[index].id);
                  setState(() {

                  });
                  Navigator.pop(context);
                },
                leading: Text("${data[index].id}"),
                title: Text(data[index].name),
              );
            });
          }else{
            wareHouseListBloc.getAllWarehouseList(context);
            return const Center(child: CircularProgressIndicator());
          }
        }
      );
    });
  }
}
