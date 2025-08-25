import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nserp/main.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/cart/income_cart_bloc.dart';
import 'package:nserp/src/bloc/income/przhome_bloc.dart';
import 'package:nserp/src/dialog/center_dialog.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/model/income/income_model.dart';
import 'package:nserp/src/model/income/prz_hom_model.dart';
import 'package:nserp/src/model/product/product_model.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/widget/button_widget.dart';
import 'package:nserp/src/widget/textfield_widget.dart';

class IncomeAddScreen extends StatefulWidget {
  final ProductResult product;
  const IncomeAddScreen({super.key, required this.product});
  @override
  State<IncomeAddScreen> createState() => _IncomeAddScreenState();
}

class _IncomeAddScreenState extends State<IncomeAddScreen> {
  final Repository _repository = Repository();
  String currency = "\$";
  bool isLoad = false;
  TextEditingController incomeController = TextEditingController(text: "0");
  TextEditingController
  incomePriceController = TextEditingController(text: "0");
  TextEditingController totalPriceIncome = TextEditingController(text: "0");
  TextEditingController priceController1 = TextEditingController(text: "0");
  TextEditingController totalPriceController1 = TextEditingController(text: "0");
  TextEditingController priceController2 = TextEditingController(text: "0");
  TextEditingController totalPriceController2 = TextEditingController(text: "0");
  TextEditingController priceController3 = TextEditingController(text: "0");
  TextEditingController totalPriceController3 = TextEditingController(text: "0");

  void _updateTotalPrice() {
    setState(() {
      double sm = double.tryParse(incomePriceController.text.replaceAll(RegExp(r'\s+'), "")) ?? 0;
      double income = double.tryParse(incomeController.text.replaceAll(RegExp(r'\s+'), "")) ?? 0;
      double price1 = double.tryParse(priceController1.text.replaceAll(RegExp(r'\s+'), "")) ?? 0;
      double price2 = double.tryParse(priceController2.text.replaceAll(RegExp(r'\s+'), "")) ?? 0;
      double price3 = double.tryParse(priceController3.text.replaceAll(RegExp(r'\s+'), "")) ?? 0;
      totalPriceController1.text = priceFormat(price1 * income);
      totalPriceController2.text = priceFormat(price2 * income);
      totalPriceController3.text = priceFormat(price3 * income);
      totalPriceIncome.text = priceFormat(sm * income);
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: (){
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        floatingActionButton: ButtonWidget(
            isLoad: isLoad,
            text: "Qo'shish", onTap: (){
          if(incomeController.text.isEmpty||incomePriceController.text.isEmpty||priceController1.text.isEmpty||priceController2.text.isEmpty||priceController3.text.isEmpty){
            ToastDialog.showErrorToast(context, "Ma'lumotlarni to'ldiring", 0);
          }else{
            setState(() => isLoad = true);
            saveIncome();
          }}),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          title: Text(widget.product.name, style: AppStyle.medium(Colors.black)),
          centerTitle: true,
          actions: [
            PopupMenuButton<int>(
              icon: Icon(Icons.currency_exchange_sharp, color: AppColors.green),
              onSelected: (value) async{
                if (value == 1) {
                  setState(() {
                    currency = "so'm";
                  });
                } else if (value == 2) {
                  setState(() {
                    currency = "\$";
                  });
                }else if (value == 3){
                  CenterDialog.showLoadingDialog(context);
                  HttpResult res = await _repository.getIncomePrice(widget.product.id,CacheService.getNdoc());
                  if (res.result['status']){
                    setState(() {
                      if(currency == "so'm"){
                        incomePriceController.text = priceFormat(res.result['narhi']);
                        priceController1.text = priceFormat(res.result['snarhi']);
                        priceController2.text = priceFormat(res.result['snarhi1']);
                        priceController3.text = priceFormat(res.result['snarhi2']);
                      }else{
                        incomePriceController.text = priceFormat(res.result['narhi_s']);
                        priceController1.text = priceFormat(res.result['snarhi_s']);
                        priceController2.text = priceFormat(res.result['snarhi1_s']);
                        priceController3.text = priceFormat(res.result['snarhi2_s']);
                        _updateTotalPrice();
                      }
                    });
                    Navigator.pop(context);
                  }else{
                    Navigator.pop(context);
                    ToastDialog.showErrorToast(context, res.result['message'], 0);
                  }
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 1,
                  child: Text("Sotish narxini so'm"),
                ),
                PopupMenuItem(
                  value: 2,
                  child: Text("Sotish narxi valyuta"),
                ),
              ],
            ),
          ],

        ),
        body: ListView(
          children: [
            SizedBox(
              width: double.infinity,
              height: 250,
              child: CachedNetworkImage(
                fit: BoxFit.fitHeight,
                imageUrl: "${CacheService.getBaseUrl()}images/${CacheService.getDb()}/${widget.product.photo}",
                placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                errorWidget: (context, url, error) => const Icon(Icons.error),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: TextFiledWidget(
                    inputFormatters: true,
                    hinText: "Kirim soni",
                    controller: incomeController,
                    keyboardType: true,
                    onChanged: (val) => _updateTotalPrice(),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: TextFiledWidget(
                    inputFormatters: true,
                    hinText: "Kirim narxi",
                    controller: incomePriceController,
                    keyboardType: true,
                    onChanged: (val) => _updateTotalPrice(),
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.only(right: 16.0.w, top: 5.h),
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  "Jami: ${totalPriceIncome.text} $currency",
                  style: AppStyle.bodyTex(AppColors.green),
                ),
              ),
            ),
            _buildExpansionTile("Sotish narxi belgilang", priceController1, totalPriceController1,true),
            // ListTile(
            //   title: Text("birga qollaniladigon mahsulotlar",style: AppStyle.bodyTexBold(Colors.black),),
            //   trailing: Icon(Icons.keyboard_arrow_down_outlined,color: AppColors.green,)
            // ),
            // StreamBuilder<List<PrzHomeResult>>(
            //   stream: przHomBloc.getPrzHomeStream,
            //   builder: (context, snapshot) {
            //     if(snapshot.hasData){
            //       var data = snapshot.data!;
            //       norma = 0;
            //       count = 0;
            //       for(int i=0;i<data.length;i++){
            //         norma += data[i].nr;
            //         count += data[i].soni;
            //       }
            //       return ListView.builder(
            //           physics: NeverScrollableScrollPhysics(),
            //           shrinkWrap: true,
            //           itemCount: data.length,
            //           itemBuilder: (ctx,index){
            //             return Card(
            //               child: ListTile(
            //                 style: ListTileStyle.drawer,
            //                 title: Text(data[index].name,style: AppStyle.medium(Colors.black),),
            //                 subtitle: Column(
            //                   mainAxisAlignment: MainAxisAlignment.start,
            //                   crossAxisAlignment: CrossAxisAlignment.start,
            //                   children: [
            //                     Text("Narxi: ${priceFormat(data[index].narhiS)} \$",style: AppStyle.bodyTexBold(AppColors.green),),
            //                     Text("Jami: ${priceFormat(data[index].smS)} \$",style: AppStyle.bodyTexBold(AppColors.green),),
            //                   ],
            //                 ),
            //                 trailing: Column(
            //                   mainAxisAlignment: MainAxisAlignment.end,
            //                   crossAxisAlignment: CrossAxisAlignment.end,
            //                   children: [
            //                     Text("Miqdor: ${priceFormat(data[index].soni)}",textAlign: TextAlign.end,style: AppStyle.bodyTexBold(AppColors.black),),
            //                     Text("Norma: ${priceFormat(data[index].nr)}",textAlign: TextAlign.end,style: AppStyle.bodyTexBold(AppColors.black),),
            //                   ],
            //                 ),
            //               ),
            //             );
            //           });
            //     }else{
            //       return Container();
            //     }
            //   }
            // ),
            // Padding(
            //   padding: const EdgeInsets.only(bottom: 42.0,top: 12,right: 16,left: 16),
            //   child: Row(
            //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //     children: [
            //       Text("Jami norma:${priceFormat(norma)}",style: AppStyle.medium(Colors.black),),
            //       Text("Jami miqdori:${priceFormat(count)}",style: AppStyle.medium(Colors.black),),
            //     ],
            //   ),
            // ),
            SizedBox(height: 34.h,)
          ],
        ),
      ),
    );
  }
  saveIncome() async {
    Repository repository = Repository();
    Map<String, dynamic> data = {
      "ID_SKL_ISH": CacheService.getNdoc(),
      "ID_SKL2": widget.product.id,
      "NAME": widget.product.name,
      "ID_TIP": widget.product.idTip,
      "ID_FIRMA": widget.product.idFirma,
      "ID_EDIZ": widget.product.idEdiz,
      "SONI": num.parse(incomeController.text.replaceAll(RegExp(r'\s+'), "")),
      "NARHI": currency=="so'm"?int.parse(incomePriceController.text.replaceAll(RegExp(r'\s+'), "")):0,
      "NARHI_S": currency != "so'm"?num.parse(incomePriceController.text.replaceAll(RegExp(r'\s+'), "")):0,
      "SM": currency == "so'm"?int.parse(totalPriceIncome.text.replaceAll(RegExp(r'\s+'), "")):0,
      "SM_S": currency != "so'm"?double.parse(totalPriceIncome.text.replaceAll(RegExp(r'\s+'), "")):0,
      "SNARHI": currency == "so'm"?int.parse(priceController1.text.replaceAll(RegExp(r'\s+'), "")):0,
      "SNARHI_S": currency != "so'm"?num.parse(priceController1.text.replaceAll(RegExp(r'\s+'), "")):0,
      "TNARHI": 0,
      "TNARHI_S": 0,
      "TSM": 0,
      "TSM_S": 0,
      "YIL": DateTime.now().year,
      "OY": DateTime.now().month
    };
    HttpResult result = await repository.prz1_ins(data);
    if (result.result['status']) {
      ToastDialog.showSuccessToast(context, "Tovar qoshildi");
      // Navigator.pop(context);
      setState((){
        isLoad = false;
        incomePriceController.text = result.result["tnarhi_s"].toString();
      });
      data['NARHI_S'] = num.parse(result.result["tnarhi_s"]);
      data.addAll({'ID': int.parse(result.result['id'].toString())});
      _repository.saveIncomeProductBase(IncomeAddModel.fromJson(data));
      cartIncome.getIncomeCart();
      Navigator.pop(context);
      // przHomBloc.getAllPrzHom(result.result['id']);
    } else {
      ToastDialog.showErrorToast(context, result.result['message'], 0);
    }
  }
  Widget _buildExpansionTile(
      String title,
      TextEditingController priceController,
      TextEditingController totalPriceController,
      bool initiallyExpanded,
      ) {
    return ExpansionTile(
      initiallyExpanded: initiallyExpanded,
      iconColor: AppColors.green,
      shape: Border.all(color: Colors.transparent),
      title: Text(title, style: AppStyle.bodyTexBold(Colors.black)),
      children: [
        TextFiledWidget(
          inputFormatters: true,
          hinText: title,
          label: false,
          controller: priceController,
          keyboardType: true,
          onChanged: (val) => _updateTotalPrice(),
        ),
        _buildPriceDifferenceRow(priceController, totalPriceController),
      ],
    );
  }

  Widget _buildPriceDifferenceRow(
      TextEditingController priceController,
      TextEditingController totalPriceController,
      ) {
    final price = double.tryParse(priceController.text.replaceAll(RegExp(r'\s+'), "")) ?? 0;
    final incomePrice = double.tryParse(incomePriceController.text.replaceAll(RegExp(r'\s+'), "")) ?? 0;
    final difference = price - incomePrice;
    final differenceText = "F: ${priceFormat(difference)} $currency";
    final differenceStyle = difference.isNegative
        ? AppStyle.bodyTex(AppColors.red)
        : AppStyle.bodyTex(AppColors.green);
    return Row(
      children: [
        SizedBox(width: 12),
        Text(differenceText, style: differenceStyle),
        Spacer(),
        Text(
          "${totalPriceController.text} $currency",
          style: AppStyle.bodyTex(AppColors.green),
        ),
        SizedBox(width: 12),
      ],
    );
  }}

