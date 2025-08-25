import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nserp/main.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/product_bloc.dart';
import 'package:nserp/src/bloc/skl2tar/skl2tar_bloc.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/model/product/product_model.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/theme/app_theme.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/widget/button_widget.dart';
import 'package:nserp/src/widget/textfield_widget.dart';
import 'package:provider/provider.dart';

import '../../../../model/skl2tar_model/skl2tar_model.dart';

class NormaAddScreen extends StatefulWidget {
  final ProductResult product;
  const NormaAddScreen({super.key, required this.product});

  @override
  State<NormaAddScreen> createState() => _NormaAddScreenState();
}

class _NormaAddScreenState extends State<NormaAddScreen> {
  List<Skl2TarModel> skl2TarModels = [];
  num totalNorma = 0;
  num totalMiqdori = 0;
  @override
  void initState() {
    getSkl2Tar(widget.product.id);
    // skl2TarBloc.getSkl2Tar(widget.product.id);
    productBloc.getProductAll("",false);
    super.initState();
  }
  ScrollController scrollController = ScrollController();
  @override
  Widget build(BuildContext context) {
    ThemeProvider provider = Provider.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        centerTitle: true,
        title: Text(widget.product.name),
      ),
      body: Stack(
        children: [
          Scrollbar(
            child:StreamBuilder<List<ProductResult>>(
              stream: productBloc.getProductStream,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  totalNorma = 0;
                  totalMiqdori = 0;
                  List<ProductResult> products = snapshot.data!;
                  for(int i=0;i<skl2TarModels.length;i++){
                    totalNorma += skl2TarModels[i].nr;
                    totalMiqdori += skl2TarModels[i].soni;
                  }
                  return ListView.builder(
                    controller: scrollController,
                    padding: EdgeInsets.only(left: 12.0.w, right: 12.0.w, bottom: 84.h, top: 12),
                    itemCount: products.length,
                    itemBuilder: (ctx, index) {
                      return _buildProductCard(products[index], provider);
                    },
                  );
                }
                return const Center(
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.all(34.0),
                      child: CircularProgressIndicator.adaptive(),),),);
              }
            ),
          ),
          DraggableScrollableSheet(
            initialChildSize: 0.3,
            minChildSize: 0.3,
            maxChildSize: 0.8,
            builder: (BuildContext context, ScrollController scrollController) {
            return Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: provider.themeMode().cardColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),),
              ),
              child: Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      padding: EdgeInsets.only(top: 20.sp),
                      controller: scrollController,
                      itemCount: skl2TarModels.length,
                        itemBuilder: (ctx,index){
                      return Card(
                        child: ListTile(
                          title: Text(skl2TarModels[index].name,style: AppStyle.medium(Colors.black),),
                          subtitle: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Norma: ${skl2TarModels[index].nr}",style: AppStyle.bodyTexBold(Colors.black),),
                              Text("Midori: "+skl2TarModels[index].soni.toString(),style: AppStyle.bodyTexBold(Colors.black),),
                            ],
                          ),
                          trailing: Wrap(
                            direction: Axis.vertical,
                            children: [
                              IconButton(onPressed: ()async{
                                Repository repository = Repository();
                                HttpResult res = await repository.skl2_tar_delete({"ID": skl2TarModels[index].id,"NAME": skl2TarModels[index].name},skl2TarModels[index].id,);
                                if(res.result['status'] == true){
                                  skl2TarModels.removeAt(index);
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.result['message']),));
                                }
                                setState(() {
                                });
                              }, icon: Icon(Icons.delete_forever,color: AppColors.red,)),

                            ],
                          ),
                          // trailing: Text(skl2TarModels[index].soni.toString()),

                        ),
                      );
                    }),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0,vertical: 10),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text("Jami Norma: ${priceFormat(totalNorma)}",style: AppStyle.medium(Colors.black),),
                            Text("Jami Miqdor: ${priceFormat(totalMiqdori)}",style: AppStyle.medium(Colors.black),),
                          ],
                        ),
                      ),
                    ),
                  ),
                  ButtonWidget(text: "Saqlash", onTap: ()async{
                    Repository repository = Repository();
                    List<Map> data = [];
                    for(int i=0;i<skl2TarModels.length;i++){
                      data.add({
                        "ID_SKL20": widget.product.id,
                        "ID_SKL2": skl2TarModels[i].idSkl2,
                        "NAME": skl2TarModels[i].name,
                        "SONI": skl2TarModels[i].soni,
                        "NR": skl2TarModels[i].nr,
                      });
                    }
                    HttpResult res = await repository.skl2_tar_batch(data);
                    if(res.result['status'] == true){
                      Navigator.pop(context);
                    }else{
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.result['message']),));
                    }
                  }),
                  SizedBox(height: 20.h,)
                ],
              ),
            );
          },)
        ],
      ),
    );
  }
  Widget _buildProductCard(ProductResult product, ThemeProvider provider) {
    return GestureDetector(
      onTap: (){
        showCenterDialog(context,product);
      },
      child: Card(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          padding: EdgeInsets.symmetric(vertical: 8.h),
          width: double.infinity,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: (){
                  showDialog(context: context, builder: (builder){
                    return GestureDetector(
                      onTap: (){
                        Navigator.pop(context);
                      },
                      child: CachedNetworkImage(
                        imageUrl: "${CacheService.getBaseUrl()}images/${CacheService.getDb()}/${product.photo}",
                        placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                        errorWidget: (context, url, error) => const Icon(Icons.error),
                        fit: BoxFit.contain,
                      ),
                    );
                  });
                },
                child: Container(
                  height: 80.h,
                  width: 80.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: AppColors.backgroundLight,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: CachedNetworkImage(
                      imageUrl: "${CacheService.getBaseUrl()}images/${CacheService.getDb()}/${product.photo}",
                      placeholder: (context, url) =>
                      const Center(child: CircularProgressIndicator()),
                      errorWidget: (context, url, error) => const Icon(Icons.error),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name,
                        style: AppStyle.medium(provider.themeMode().textColor)),
                    SizedBox(height: 4.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("O'lchov birligi:",
                            style: AppStyle.small(Colors.grey)),
                        Text(product.edizName,
                            style: AppStyle.small(Colors.grey)),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Firmasi:",
                            style: AppStyle.small(Colors.grey)),
                        Text(product.firmaName,
                            style: AppStyle.small(Colors.grey)),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Minimal soni:",
                            style: AppStyle.small(Colors.grey)),
                        Text(product.msoni.toString(),
                            style: AppStyle.small(Colors.grey)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  showCenterDialog(BuildContext context,ProductResult product) {
    TextEditingController controllerCount = TextEditingController();
    TextEditingController controllerNorma = TextEditingController();
    showDialog(context: context, builder: (builder){
      return AlertDialog(
        backgroundColor: AppColors.backgroundLight,
        insetPadding: EdgeInsets.symmetric(horizontal: 16.sp),
        contentPadding: EdgeInsets.zero,
        title: Text(product.name,style: AppStyle.medium(AppColors.black),),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFiledWidget(hinText: "Norma kiriting", controller:controllerCount),
            TextFiledWidget(hinText: "Miqdori kiriting", controller:controllerNorma),
          ],
        ),
        actions: [
          TextButton(onPressed: (){
            skl2TarModels.add(
              Skl2TarModel(
                idSkl20: widget.product.id,
                idSkl2: product.id,
                name: product.name,
                soni: double.parse(controllerCount.text),
                nr: double.parse(controllerNorma.text),
              ),
            );
            setState(() {

            });
            Navigator.pop(context);
          }, child: Text("Qo'shish",style: AppStyle.small(AppColors.green),))
        ],
      );
    });
  }

  getSkl2Tar(int id)async{
    Repository repository = Repository();
    HttpResult res = await repository.skl2_tar();
    if(res.result['status'] == true){
      Skl2TarModel2 data = Skl2TarModel2.fromJson(res.result);
      for(int i = 0;i<data.data.length;i++){
        if(data.data[i].idSkl20 == id){
          print(data.data[i].name);
          skl2TarModels.add(
            Skl2TarModel.fromJson(data.data[i].toJson()),
          );
        }
      }
      setState(() {});
      // _skl2TarInfo.sink.add(data.data);
    }

  }


}


class Skl2TarModel {
  final int id;
  final int idSkl20;
  final int id_tip;
  final int idSkl2;
  final String name;
  final num soni;
  final double nr;

  Skl2TarModel({
    required this.idSkl20,
    required this.idSkl2,
    required this.name,
    required this.soni,
    required this.nr,
    this.id_tip =0,
    this.id =0,
  });

  factory Skl2TarModel.fromJson(Map<String, dynamic> json) {
    return Skl2TarModel(
      idSkl20: json['ID_SKL20'],
      idSkl2: json['ID_SKL2'],
      name: json['NAME'],
      soni: json['SONI'],
      id: json['ID'],
      id_tip: json['ID_TIP'],
      nr: (json['NR'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ID_SKL20': idSkl20,
      'ID_SKL2': idSkl2,
      'NAME': name,
      'SONI': soni,
      'NR': nr,
    };
  }
}

