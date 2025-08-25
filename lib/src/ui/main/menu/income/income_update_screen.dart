import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nserp/main.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/cart/income_cart_bloc.dart';
import 'package:nserp/src/bloc/income/przhome_bloc.dart';
import 'package:nserp/src/dialog/center_dialog.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/income/income_model.dart';
import 'package:nserp/src/model/income/prz_hom_model.dart';
import 'package:nserp/src/model/incomeproductmodel/income_model.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/widget/button_widget.dart';
import 'package:nserp/src/widget/textfield_widget.dart';

class IncomeUpdateScreen extends StatefulWidget {
  final IncomeAddModel product;
  const IncomeUpdateScreen({super.key, required this.product});

  @override
  State<IncomeUpdateScreen> createState() => _IncomeUpdateScreenState();
}

class _IncomeUpdateScreenState extends State<IncomeUpdateScreen> {
  final Repository _repository = Repository();
  final Map<String, TextEditingController> _controllers = {
    'income': TextEditingController(),
    'incomePrice': TextEditingController(),
    'totalPriceIncome': TextEditingController(text: "0"),
    'price1': TextEditingController(),
    'totalPrice1': TextEditingController(text: "0"),
    'price2': TextEditingController(),
    'totalPrice2': TextEditingController(text: "0"),
    'price3': TextEditingController(),
    'totalPrice3': TextEditingController(text: "0"),
  };

  String currency = "\$";
  bool isLoad = false;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    przHomBloc.getAllPrzHom(widget.product.id);
    _updateTotalPrice();
  }

  void _initializeControllers() {
    final product = widget.product;
      _controllers['income']!.text = priceFormat(product.soni);
      _controllers['incomePrice']!.text = priceFormat(product.narhiS);
      _controllers['price1']!.text = priceFormat(product.snarhiS);
      _controllers['price2']!.text = priceFormat(product.snarhi1S);
      _controllers['price3']!.text = priceFormat(product.snarhi2S);
  }

  void _updateTotalPrice() {
    setState(() {
      final income = double.tryParse(_controllers['income']!.text.replaceAll(RegExp(r'\s+'), "")) ?? 0;
      final incomePrice = double.tryParse(_controllers['incomePrice']!.text.replaceAll(RegExp(r'\s+'), "")) ?? 0;
      final price1 = double.tryParse(_controllers['price1']!.text.replaceAll(RegExp(r'\s+'), "")) ?? 0;
      final price2 = double.tryParse(_controllers['price2']!.text.replaceAll(RegExp(r'\s+'), "")) ?? 0;
      final price3 = double.tryParse(_controllers['price3']!.text.replaceAll(RegExp(r'\s+'), "")) ?? 0;

      _controllers['totalPrice1']!.text = priceFormat(price1 * income);
      _controllers['totalPrice2']!.text = priceFormat(price2 * income);
      _controllers['totalPrice3']!.text = priceFormat(price3 * income);
      _controllers['totalPriceIncome']!.text = priceFormat(incomePrice * income);
    });
  }
  double count = 0,norma = 0;


  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: (){
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          title: Text(widget.product.name, style: AppStyle.medium(Colors.black)),
          centerTitle: true,
          actions: [
            IconButton(onPressed: (){
              CenterDialog.showDeleteDialog(context, ()async{
                await cartIncome.deleteIncomeCart(widget.product.id);
                await cartIncome.deleteIncomeSklPr(widget.product.id, CacheService.getNdoc(), widget.product.idSkl2,DateTime.now().day, DateTime.now().month);
                Navigator.pop(context);
                Navigator.pop(context);
              }, false);
      }, icon: Icon(Icons.delete,color: Colors.red,),)
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildInputRow("Kirim soni", "Kirim narxi", _controllers['income']!, _controllers['incomePrice']!),
                    _buildTotalPriceDisplay(_controllers['totalPriceIncome']!.text),
                    _buildExpansionTile("Sotish narxi yangilang", _controllers['price1']!, _controllers['totalPrice1']!),
                    ListTile(
                        title: Text("birga qollaniladigon mahsulotlar",style: AppStyle.bodyTexBold(Colors.black),),
                        trailing: Icon(Icons.keyboard_arrow_down_outlined,color: AppColors.green,)
                    ),
                    StreamBuilder<List<PrzHomeResult>>(
                        stream: przHomBloc.getPrzHomeStream,
                        builder: (context, snapshot) {
                          norma = 0;
                          count = 0;
                          if(snapshot.hasData){
                            var data = snapshot.data!;
                            for(int i=0;i<data.length;i++){
                              norma += data[i].nr;
                              count += data[i].soni;

                            }
                            return ListView.builder(
                                physics: NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                itemCount: data.length+1,
                                itemBuilder: (ctx,index){
                                  if(index==0){
                                    return     Padding(
                                      padding: const EdgeInsets.only(bottom: 0.0,top: 12,right: 16,left: 16),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text("Jami norma: ${priceFormat(norma)}",style: AppStyle.medium(Colors.black),),
                                          Text("Jami miqdori: ${priceFormat(count)}",style: AppStyle.medium(Colors.black),),
                                        ],
                                      ),
                                    );
                                  }
                                  return Card(
                                    child: ListTile(
                                      style: ListTileStyle.drawer,
                                      title: Text(data[index-1].name,style: AppStyle.medium(Colors.black),),
                                      subtitle: Column(
                                        mainAxisAlignment: MainAxisAlignment.start,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text("Narxi: ${priceFormat(data[index-1].narhiS)} \$",style: AppStyle.bodyTexBold(AppColors.green),),
                                          Text("Jami: ${priceFormat(data[index-1].smS)} \$",style: AppStyle.bodyTexBold(AppColors.green),),
                                        ],
                                      ),
                                      trailing: Column(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text("Miqdor: ${priceFormat(data[index-1].soni)}",textAlign: TextAlign.end,style: AppStyle.bodyTexBold(AppColors.black),),
                                          Text("Norma: ${priceFormat(data[index-1].nr)}",textAlign: TextAlign.end,style: AppStyle.bodyTexBold(AppColors.black),),
                                        ],
                                      ),
                                    ),
                                  );
                                });
                          }else{
                            return Container();
                          }
                        }
                    ),
                  ],
                ),
              ),
            ),
            ButtonWidget(
              isLoad: isLoad,
              text: "Yangilash",
              onTap: () async {
                setState(() => isLoad = true);
                await saveIncome();
                setState(() => isLoad = false);
              },
            ),
            SizedBox(height: 34.h),
          ],
        ),
      ),
    );
  }

  Widget _buildInputRow(String hint1, String hint2, TextEditingController controller1, TextEditingController controller2) {
    return Row(
      children: [
        Expanded(
          child: TextFiledWidget(
            hinText: hint1,
            controller: controller1,
            inputFormatters: true,
            keyboardType: true,
            onChanged: (val) => _updateTotalPrice(),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: TextFiledWidget(
            hinText: hint2,
            inputFormatters: true,
            controller: controller2,
            keyboardType: true,
            onChanged: (val) => _updateTotalPrice(),
          ),
        ),
      ],
    );
  }

  Widget _buildTotalPriceDisplay(String totalPrice) {
    return Padding(
      padding: EdgeInsets.only(right: 16.0.w, top: 5.h),
      child: Align(
        alignment: Alignment.centerRight,
        child: Text(
          "Jami: $totalPrice $currency",
          style: AppStyle.bodyTex(AppColors.green),
        ),
      ),
    );
  }

  Widget _buildExpansionTile(String title, TextEditingController priceController, TextEditingController totalPriceController) {
    return ExpansionTile(
      initiallyExpanded: true,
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
        _buildTotalPriceDisplay(totalPriceController.text),
      ],
    );
  }

  Future<void> saveIncome() async {
    final data = {
      "ID": widget.product.id,
      "ID_SKL_ISH": CacheService.getNdoc(),
      "ID_SKL2": widget.product.idSkl2,
      "NAME": widget.product.name,
      "ID_TIP": widget.product.idTip,
      "ID_FIRMA": widget.product.idFirma,
      "ID_EDIZ": widget.product.idEdiz,
      "SONI": num.tryParse(_controllers['income']!.text.replaceAll(RegExp(r'\s+'), "")),
      "NARHI": currency == "so'm" ? int.tryParse(_controllers['incomePrice']!.text.replaceAll(RegExp(r'\s+'), "")) : 0,
      "NARHI_S": currency != "so'm" ? num.tryParse(_controllers['incomePrice']!.text.replaceAll(RegExp(r'\s+'), "")) : 0,
      "SM": currency == "so'm" ? int.tryParse(_controllers['totalPriceIncome']!.text.replaceAll(RegExp(r'\s+'), "")) : 0,
      "SM_S": currency != "so'm" ? double.tryParse(_controllers['totalPriceIncome']!.text.replaceAll(RegExp(r'\s+'), "")) : 0,
      "SNARHI": currency == "so'm" ? int.tryParse(_controllers['price1']!.text.replaceAll(RegExp(r'\s+'), "")) : 0,
      "SNARHI_S": currency != "so'm" ? num.tryParse(_controllers['price1']!.text.replaceAll(RegExp(r'\s+'), "")) : 0,
      "TNARHI": 0,
      "TNARHI_S": 0,
      "TSM": 0,
      "TSM_S": 0,
      "SHTR": "",
      "SANA": DateTime.now().toString(),
      "YIL": DateTime.now().year.toString(),
      "OY": DateTime.now().month.toString(),
    };

    final result = await _repository.prz1_upd(data);
    if (result.result['status']) {
      Navigator.pop(context);
      ToastDialog.showSuccessToast(context, "Tovar yangilandi");
      _repository.updateIncomeProductBase(IncomeAddModel.fromJson(data));
      cartIncome.getIncomeCart();
    } else {
      ToastDialog.showErrorToast(context, result.result['message'], 0);
    }
  }
}