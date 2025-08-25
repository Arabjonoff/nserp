import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/theme/app_theme.dart';
import 'package:nserp/src/ui/main/menu/warehouse/warehouse_detail.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:provider/provider.dart';
import '../../main.dart';
import '../model/warehouse/warehouse_model.dart';

class WarehouseCard extends StatefulWidget {
  final bool isLoad, isButton,isReturn,warehouse;
  final WarehouseResult data;
  final int idPrice, typeIndex, priceType;

  const WarehouseCard({
    super.key,
    required this.data,
    required this.idPrice,
    required this.typeIndex,
    required this.priceType,
    this.isLoad = false,
    this.isButton = false,
    this.isReturn = false,
    this.warehouse = false,
  });

  @override
  State<WarehouseCard> createState() => _WarehouseCardState();
}

class _WarehouseCardState extends State<WarehouseCard> with TickerProviderStateMixin {
  num price = 0;
  int priceType = 0;

  @override
  Widget build(BuildContext context) {
    ThemeProvider provider = Provider.of(context);
    if(widget.isReturn == true){
      if (widget.typeIndex == widget.data.idTip || priceType == 1) {
        return GestureDetector(
          onDoubleTap: () => setPrice(),
          onTap: () {
            setPrice();
            Navigator.push(context, MaterialPageRoute(builder: (ctx){
              return WarehouseDetailScreen(
                data: widget.data,
                price: price,
                priceType: priceType, idPrice: widget.idPrice,);
            }));
          },
          child: buildCard(provider),
        );
      } else if (widget.typeIndex == -1) {
        return GestureDetector(
          onTap: () {
            setPrice();
            Navigator.push(context, MaterialPageRoute(builder: (ctx){
              return WarehouseDetailScreen(
                isReturn: widget.isReturn,
                data: widget.data,
                price: price,
                priceType: priceType, idPrice: widget.idPrice,
              );
            }));
          },
          child: buildCard(provider),
        );
      } else {
        return const SizedBox();
      }
    }
    else{
      if (widget.typeIndex == widget.data.idTip || widget.typeIndex == widget.data.idFirma && widget.data.osoni > 0 || priceType == 1) {
        return GestureDetector(
          onDoubleTap: () => setPrice(),
          onTap: () {
            setPrice();
            if(widget.warehouse == false){
              Navigator.push(context, MaterialPageRoute(builder: (ctx){
                return WarehouseDetailScreen(
                  data: widget.data,
                  price: price,
                  priceType: priceType, idPrice: widget.idPrice,);
              }));
            }
          },
          child: buildCard(provider),
        );
      } else if (widget.typeIndex == -1 && widget.data.osoni > 0) {
        return GestureDetector(
          onTap: () {
            if(widget.warehouse == false){
              setPrice();
              Navigator.push(context, MaterialPageRoute(builder: (ctx){
                return WarehouseDetailScreen(
                  isReturn: widget.isReturn,
                  data: widget.data,
                  price: price,
                  priceType: priceType, idPrice: widget.idPrice,
                );
              }));
            }
          },
          child: buildCard(provider),
        );
      } else {
        return const SizedBox();
      }
    }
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
              GestureDetector(
                onTap: (){
                  showDialog(context: context, builder: (builder){
                    return GestureDetector(
                      onTap: (){
                        Navigator.pop(context);
                      },
                      child: CachedNetworkImage(
                        imageUrl: "${CacheService.getBaseUrl()}images/${CacheService.getDb()}/${widget.data.photo}",
                        placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                        errorWidget: (context, url, error) => const Icon(Icons.error),
                        fit: BoxFit.contain,
                      ),
                    );
                  });
                },
                child: Container(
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
}