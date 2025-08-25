import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nserp/main.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/cartincome/income_cart_bloc.dart';
import 'package:nserp/src/dialog/center_dialog.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/incomeproductmodel/income_model.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/widget/button_widget.dart';
import 'package:nserp/src/widget/textfield_widget.dart';

class IncomeUpdateScreen extends StatefulWidget {
  final IncomeAddModelProduct product;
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

  String currency = "so'm";
  bool isLoad = false;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _updateTotalPrice();
  }

  void _initializeControllers() {
    final product = widget.product;
    if (product.snarhi == 0) {
      _controllers['income']!.text = priceFormat(product.soni);
      _controllers['incomePrice']!.text = priceFormat(product.narhiS);
      _controllers['price1']!.text = priceFormat(product.snarhiS);
      _controllers['price2']!.text = priceFormat(product.snarhi1S);
      _controllers['price3']!.text = priceFormat(product.snarhi2S);
    } else {
      _controllers['income']!.text = priceFormat(product.soni);
      _controllers['incomePrice']!.text = priceFormat(product.narhi);
      _controllers['price1']!.text = priceFormat(product.snarhi);
      _controllers['price2']!.text = priceFormat(product.snarhi1);
      _controllers['price3']!.text = priceFormat(product.snarhi2);
    }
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
                await cartIncome.deleteIncomeSklPr(widget.product.id, CacheService.getNdoc(), widget.product.idSkl2);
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
                    _buildExpansionTile("1 - Sotish narxi belgilang", _controllers['price1']!, _controllers['totalPrice1']!),
                    _buildExpansionTile("2 - Sotish narxi belgilang", _controllers['price2']!, _controllers['totalPrice2']!),
                    _buildExpansionTile("3 - Sotish narxi belgilang", _controllers['price3']!, _controllers['totalPrice3']!),
                    SizedBox(height: 100.h,),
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
      "ID_SKL_PR": CacheService.getNdoc(),
      "ID_SKL2": widget.product.id,
      "NAME": widget.product.name,
      "ID_TIP": widget.product.idTip,
      "ID_FIRMA": widget.product.idFirma,
      "ID_EDIZ": widget.product.idEdiz,
      "SONI": num.parse(_controllers['income']!.text.replaceAll(RegExp(r'\s+'), "")),
      "NARHI": currency == "so'm" ? int.parse(_controllers['incomePrice']!.text.replaceAll(RegExp(r'\s+'), "")) : 0,
      "NARHI_S": currency != "so'm" ? num.parse(_controllers['incomePrice']!.text.replaceAll(RegExp(r'\s+'), "")) : 0,
      "SM": currency == "so'm" ? int.parse(_controllers['totalPriceIncome']!.text.replaceAll(RegExp(r'\s+'), "")) : 0,
      "SM_S": currency != "so'm" ? double.parse(_controllers['totalPriceIncome']!.text.replaceAll(RegExp(r'\s+'), "")) : 0,
      "SNARHI": currency == "so'm" ? int.parse(_controllers['price1']!.text.replaceAll(RegExp(r'\s+'), "")) : 0,
      "SNARHI_S": currency != "so'm" ? num.parse(_controllers['price1']!.text.replaceAll(RegExp(r'\s+'), "")) : 0,
      "SNARHI1": currency == "so'm" ? int.parse(_controllers['price2']!.text.replaceAll(RegExp(r'\s+'), "")) : 0,
      "SNARHI1_S": currency != "so'm" ? num.parse(_controllers['price2']!.text.replaceAll(RegExp(r'\s+'), "")) : 0,
      "SNARHI2": currency == "so'm" ? int.parse(_controllers['price3']!.text.replaceAll(RegExp(r'\s+'), "")) : 0,
      "SNARHI2_S": currency != "so'm" ? num.parse(_controllers['price3']!.text.replaceAll(RegExp(r'\s+'), "")) : 0,
      "TNARHI": 0,
      "TNARHI_S": 0,
      "TSM": 0,
      "TSM_S": 0,
      "SHTR": "",
      "SANA": DateTime.now().toString(),
    };

    final result = await _repository.updateIncomeSklPr(data);
    if (result.result['status']) {
      Navigator.pop(context);
      ToastDialog.showSuccessToast(context, "Tovar yangilandi");
      _repository.updateIncomeProductBase(IncomeAddModelProduct.fromJson(data));
      cartIncome.getIncomeCart();
    } else {
      ToastDialog.showErrorToast(context, result.result['message'], 0);
    }
  }
}