import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nserp/src/bloc/all_bloc.dart';
import 'package:nserp/src/bloc/idDate/id_date_bloc.dart';
import 'package:nserp/src/bloc/product_bloc.dart';
import 'package:nserp/src/model/all_model.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/theme/app_theme.dart';
import 'package:nserp/src/ui/auth/login_screen.dart';
import 'package:nserp/src/ui/main/main_screen.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/utils/rx_bus.dart';
import 'package:nserp/src/widget/button_widget.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BottomDialog {
  static void showBottomDialog(BuildContext context, Widget screen, TickerProvider vsync, double height) {
    showModalBottomSheet(transitionAnimationController: AnimationController(duration: const Duration(milliseconds: 300), vsync: vsync,),
      isScrollControlled: true,
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: EdgeInsets.only(bottom: 8.h),
              width: 133.w,
              height: 5.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: Colors.grey,
              ),
            ),
            SizedBox(
                height: height,
                child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(30),
                        topLeft: Radius.circular(30)),
                    child: screen)),
          ],
        );
      },
    );
  }

  static void showClientTypeDialog(BuildContext context, List<AllResult> data, int st, id) {
    showModalBottomSheet(
        context: context,
        builder: (ctx) {
          ThemeProvider provider = Provider.of(context);
          return SizedBox(
            height: 350.r,
            width: MediaQuery.of(context).size.width,
            child: ListView.builder(
                itemCount: data.length,
                itemBuilder: (ctx, index) {
                  return ListTile(
                    onTap: () {
                      id = data[index].id;
                      if (st == 1) {
                        RxBus.post(data[index].name, tag: "activeName");
                        RxBus.post(data[index].id.toString(), tag: "activeId");
                      } else {
                        RxBus.post(data[index].name, tag: "regionName");
                        RxBus.post(data[index].id.toString(), tag: "regionId");
                      }
                      Navigator.pop(context);
                    },
                    leading: const Icon(
                      Icons.menu_sharp,
                      size: 18,
                    ),
                    title: Text(
                      data[index].name,
                      style: AppStyle.bodyTex(provider.themeMode().textColor),
                    ),
                    trailing: Icon(
                      Icons.radio_button_checked,
                      color:
                      id == data[index].id ? AppColors.green : Colors.grey,
                    ),
                  );
                }),
          );
        });
  }

  static showBottomProductFilterDialog(BuildContext context, String type) {
    showModalBottomSheet(
      backgroundColor: Colors.transparent,
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      isScrollControlled: true,
      builder: (context) {
        return _BottomProductFilterContent(type: type);
      },
    );
  }

  static shoRefreshToken(BuildContext context){
    showModalBottomSheet(context: context, builder: (builder){
      return Container(
        height: 300,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline,color: AppColors.red,size: 50.r,),
            SizedBox(height: 32,),
            Text("Ishlatuvchi tokeni eskirgan bo‘lishi mumkin tokenni yangilab oling",textAlign: TextAlign.center,style: AppStyle.medium(Colors.grey),),
            SizedBox(height: 32,),
            ButtonWidget(text: "Yangilash", onTap: ()async{
              SharedPreferences pref = await SharedPreferences.getInstance();
              pref.remove("token");
              Navigator.popUntil(context, (predicate) => predicate.isFirst);
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (ctx){
                return LoginScreen();
              }));
            }),
            SizedBox(height: 32,),
          ],
        )
      );
    });
  }
}

class _BottomProductFilterContent extends StatefulWidget {
  final String type;

  const _BottomProductFilterContent({Key? key, required this.type}) : super(key: key);

  @override
  State<_BottomProductFilterContent> createState() => _BottomProductFilterContentState();
}
class _BottomProductFilterContentState extends State<_BottomProductFilterContent> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller =
    AnimationController(vsync: this, duration: Duration(milliseconds: 1000))
      ..repeat(reverse: true);
    _animation = Tween<double>(begin: 0, end: 4.h).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          height: 350.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
          ),
          margin: EdgeInsets.only(top: 15.h), // Indicator bilan chalg‘ishmasligi uchun
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 8.h), // Harakatlanuvchi indikator bilan orasida bo‘sh joy
              Expanded(
                child: StreamBuilder<List<AllResult>>(
                  stream: allBloc.getAllStream,
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      List<AllResult> all = snapshot.data!;
                      return Card(
                        margin: EdgeInsets.zero,
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  filterText(widget.type),
                                  TextButton(onPressed: (){
                                    productBloc.getProductAll('', true);
                                    Navigator.pop(context);
                                  }, child: Text("Tozalash",style: AppStyle.bodyTex(Colors.red),)),
                                ],
                              ),
                            ),
                            Expanded(
                              child: ListView.builder(
                                itemCount: all.length,
                                itemBuilder: (context, index) {
                                  return ListTile(
                                    title: Text(all[index].name),
                                    onTap: () {
                                      if (widget.type == "turi") {
                                        RxBus.post(all[index].id.toString(),tag: "turi");
                                        RxBus.post(all[index].name,tag: "turiName");
                                        productBloc.productFilter(all[index].id.toString());
                                      }
                                      if (widget.type == "ediz") {
                                        RxBus.post(all[index].id.toString(),tag: "ediz");
                                        RxBus.post(all[index].name,tag: "edizName");
                                        productBloc.productFilterEdiz(all[index].id.toString());
                                      }
                                      if (widget.type == "firma") {
                                        RxBus.post(all[index].id.toString(),tag: "firma");
                                        RxBus.post(all[index].name,tag: "firmaName");
                                        productBloc.productFilterFirma(all[index].id.toString());
                                      }
                                      Navigator.pop(context);
                                    },
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      );
                    } else {
                      if (widget.type == "turi") {
                        allBloc.getProductAll();
                      }
                      if (widget.type == "ediz") {
                        allBloc.getzQuantityAll();
                      }
                      if (widget.type == "firma") {
                        allBloc.getFrimaAll();
                      }
                      return SizedBox();
                    }
                  },
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: 8.h,
          left: 0,
          right: 0,
          child: AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              return Padding(
                padding: EdgeInsets.only(top: _animation.value),
                child: Center(
                  child: Container(
                    width: 60.w,
                    height: 5.h,
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
  Widget filterText(String name){
    switch(name){
      case "turi":
        return Text("Mahsulot turi",style: AppStyle.medium(Colors.white),);
      case "ediz":
        return Text("O'lchov birligi",style: AppStyle.medium(Colors.white),);
      case "firma":
        return Text("Ishlab chiqaruvchi firmasi",style: AppStyle.medium(Colors.white),);
      default:
        return Text("Mahsulot turi",style: AppStyle.medium(Colors.white),);
    }
  }
}


