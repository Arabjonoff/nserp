import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nserp/main.dart';
import 'package:nserp/src/bloc/rehabilitation_bloc.dart';
import 'package:nserp/src/bloc/revision/cart_revision_bloc.dart';
import 'package:nserp/src/bloc/revision/revision_bloc.dart';
import 'package:nserp/src/dialog/center_dialog.dart';
import 'package:nserp/src/model/revision/revision_model.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/ui/main/menu/revision/revision_product_screen.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/widget/button_widget.dart';

class RevisionScreen extends StatefulWidget {
  const RevisionScreen({super.key});

  @override
  State<RevisionScreen> createState() => _RevisionScreenState();
}

class _RevisionScreenState extends State<RevisionScreen> {
  DateTime date = DateTime.now();
  @override
  void initState() {
    revisionBloc.getAllRevision(date, CacheService.getidSkl());
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Revizya"),
      ),
      body: Column(
        children: [
          Expanded(child: StreamBuilder<RevisionModel>(
            stream: revisionBloc.getRevisionStream,
            builder: (context, snapshot) {
              if(snapshot.hasData){
                var data = snapshot.data!.data;
                return ListView.builder(
                  itemCount: data.length,
                    itemBuilder: (ctx,index){
                  return GestureDetector(
                    onTap: (){
                      showCupertinoModalPopup(context: context, builder: (ctx){
                        return CupertinoActionSheet(
                          title: Text("Revizya raqami: #${data[index].ndoc}",style: AppStyle.bodyTexBold(Colors.white),),
                          cancelButton: CupertinoActionSheetAction(
                              onPressed: (){
                                Navigator.pop(context);
                              },
                              child: Text("Yopish",style: AppStyle.medium(Colors.white),)),
                          actions: [
                            CupertinoActionSheetAction(onPressed: (){
                              rehabilitationBloc.sendRehabilitationBloc(data[index].sklRevTov,context);
                              revisionBloc.lockRevision(data[index].id,1,context);
                            },
                            child: Text("Quluflash",style: AppStyle.medium(Colors.white),),),
                            CupertinoActionSheetAction(onPressed: (){
                              revisionBloc.lockRevision(data[index].id,0,context);
                            },
                            child: Text("Qulufdan ochish",style: AppStyle.medium(Colors.white),),),
                            CupertinoActionSheetAction(onPressed: (){
                              data[index].pr ==1?null:CenterDialog.showDeleteDialog(context, (){
                               revisionBloc.deleteRevision(data[index].id,context);
                              }, false);
                            },
                            child: Text("O'chirish",style: AppStyle.medium(Colors.red),),),
                          ],
                        );
                      });
                    },
                    child: Card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                  decoration: BoxDecoration(
                                  color: data[index].pr ==1?Colors.red:AppColors.green,
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(8.r),
                                    bottomRight: Radius.circular(8.r),
                                  ),
                                ),
                                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                                  child: Text("#${data[index].ndoc}",style: AppStyle.medium(Colors.white),),
                              ),
                              Text(data[index].vaqt),
                            ],
                          ),
                          SizedBox(height: 8.h,),
                          Text("Ombor summasi:",style: AppStyle.bodyTexBold(AppColors.white),),
                          Wrap(
                            children: [
                              Text("${priceFormat(data[index].sm)} so'm | ",style: AppStyle.medium(AppColors.green),),
                              Text("${priceFormat(data[index].smS)} \$",style: AppStyle.medium(AppColors.green),),
                            ],
                          ),
                          Divider(),
                          SizedBox(height: 8.h,),
                          Text("Qayta hisoblangan summa:",style: AppStyle.bodyTexBold(AppColors.white),),
                          Wrap(
                            children: [
                              Text("${priceFormat(data[index].nSm)} so'm | ",style: AppStyle.medium(AppColors.red),),
                              Text("${priceFormat(data[index].nSmS)} \$",style: AppStyle.medium(AppColors.red),),
                            ],
                          ),
                          Divider(),
                          SizedBox(height: 8.h,),
                          Text("Faqr summa:",style: AppStyle.bodyTexBold(AppColors.white),),
                          Wrap(
                            children: [
                              Text("${priceFormat(data[index].sm - data[index].nSm)} so'm | ",style: AppStyle.medium(Colors.orange),),
                              Text("${priceFormat(data[index].smS - data[index].nSmS)} \$",style: AppStyle.medium(Colors.orange),),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                  });
              }
              else{
                return Center(child: CircularProgressIndicator());
              }
            }
          )),
          ButtonWidget(text: "Revizya qo'shish", onTap: (){
            Navigator.push(context, MaterialPageRoute(builder: (ctx){
              return RevisionProductsScreen();
            }));
          }),
          SizedBox(height: 34.h,)
        ],
      ),
    );
  }
}
