import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/revision/cart_revision_bloc.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/revision/revision_model.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/theme/app_theme.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/widget/button_widget.dart';
import 'package:nserp/src/widget/textfield_widget.dart';
import 'package:provider/provider.dart';
import '../../main.dart';
import '../model/warehouse/warehouse_model.dart';

class RevisionCard extends StatefulWidget {
  final bool isLoad, isButton,isReturn;
  final WarehouseResult data;
  final int idPrice, typeIndex, priceType;

  const RevisionCard({
    super.key,
    required this.data,
    required this.idPrice,
    required this.typeIndex,
    required this.priceType,
    this.isLoad = false,
    this.isButton = false,
    this.isReturn = false,
  });

  @override
  State<RevisionCard> createState() => _RevisionCardState();
}

class _RevisionCardState extends State<RevisionCard> with TickerProviderStateMixin {
  num price = 0;
  int priceType = 0;

  @override
  Widget build(BuildContext context) {
    ThemeProvider provider = Provider.of(context);
    return GestureDetector(
      onTap: () {
        _showModalBottomSheet(widget.data);
        setPrice();
      },
      child: buildCard(provider),
    );
  }

  void setPrice() {
    if(widget.idPrice == 0){
      if(widget.data.snarhi != 0){
        price = widget.data.snarhi;
      }else{
        price = widget.data.snarhiS;
        priceType = 1;
      }
    }
    else if(widget.idPrice == 1){
      if(widget.data.snarhi1 != 0){
        price = widget.data.snarhi1;
      }else{
        price = widget.data.snarhi1S;
        priceType = 1;
      }
    }
    else if(widget.idPrice == 2){
      if(widget.data.snarhi2 != 0){
        price = widget.data.snarhi2;
      }else{
        price = widget.data.snarhi2S;
        priceType = 1;
      }
    }
  }

  Widget buildCard(ThemeProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Card(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
          width: MediaQuery.of(context).size.width,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(15)),
          child: Row(
            children: [
              Container(
                margin: EdgeInsets.only(right: 8.r),
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    fit: BoxFit.cover,
                    imageUrl: "${CacheService.getBaseUrl()}images/${CacheService.getDb()}/${widget.data.photo}",
                    placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                    errorWidget: (context, url, error) => const Icon(Icons.image),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.data.name,
                      style: AppStyle.bodyTex(provider.themeMode().textColor),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Miqdori:", style: AppStyle.caption(Colors.grey)),
                        Text(
                          priceFormat(widget.data.osoni),
                          style: AppStyle.caption(provider.themeMode().textColor),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Narxi:", style: AppStyle.caption(Colors.grey)),
                        priceCheck(widget.idPrice, widget.data, priceType),
                      ],
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget priceCheck(idPrice, data, priceType) {
    switch (idPrice) {
      case 0:
        return Text(
          data.snarhi != 0
              ? "${priceFormat(data.snarhi)} so'm"
              : "${priceFormat(data.snarhiS)} \$",
          style: AppStyle.medium(AppColors.green),
        );
      case 1:
        return Text(
          data.snarhi1 != 0
              ? "${priceFormat(data.snarhi1)} so'm"
              : "${priceFormat(data.snarhi1S)} \$",
          style: AppStyle.medium(AppColors.green),
        );
      case 2:
        return Text(
          data.snarhi2 != 0
              ? "${priceFormat(data.snarhi2)} so'm"
              : "${priceFormat(data.snarhi2S)} \$",
          style: AppStyle.medium(AppColors.green),
        );
      default:
        return const Text("");
    }
  }
  _showModalBottomSheet(WarehouseResult data)async{
    showModalBottomSheet(
        isScrollControlled: true,
        context: context, builder: (builder){
      TextEditingController controller = TextEditingController();
      return SizedBox(
        height: 550.h,
        child: Column(
          children: [
            Text(data.name,style: AppStyle.medium(Colors.white),),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Mahsulot soni",style: AppStyle.bodyTex(Colors.white),),
                  Text(priceFormat(data.osoni),style: AppStyle.medium(Colors.white),),
                ],
              ),
            ),
            TextFiledWidget(
                autoFocus: true,
                keyboardType: true,
                hinText: "Qolgan soni", controller:controller),
            SizedBox(height: 8.h,),
            ButtonWidget(text: "Saqlash", onTap: ()async{
              Map<String,dynamic> data = {
                "ID": widget.data.id,
                "NAME": widget.data.name,
                "ID_SKL2": widget.data.idSkl2,
                "SONI": widget.data.osoni,
                "N_SONI": num.parse(controller.text),
                "F_SONI": num.parse(controller.text)-widget.data.osoni,
                "NARHI": widget.data.narhi,
                "NARHI_S": widget.data.narhiS,
                "SNARHI": widget.data.snarhi,
                "SNARHI_S": widget.data.snarhiS,
                "SNARHI1": widget.data.snarhi1,
                "SNARHI1_S": widget.data.snarhi1S,
                "SNARHI2": widget.data.snarhi2,
                "SNARHI2_S": widget.data.snarhi2S,
                "SANA": DateTime.now().toString(),
              };
              try{
                await revisionCartBloc.saveRevision(SklRevTov.fromJson(data));
                Navigator.pop(context);
              }catch(e){
                ToastDialog.showErrorToast(context, e.toString(), 0);
              }
            }),
            SizedBox(height: 34.h,)
          ],
        ),
      );
    });
  }
}