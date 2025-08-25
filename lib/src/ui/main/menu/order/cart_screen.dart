import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:nserp/main.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/cart/cart_bloc.dart';
import 'package:nserp/src/dialog/center_dialog.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/cart/cart_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/theme/app_theme.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/widget/button_widget.dart';
import 'package:nserp/src/widget/textfield_widget.dart';
import 'package:provider/provider.dart';

class CartScreen extends StatefulWidget {
  final dynamic ndocId;
  final bool isUpdate,isReturn;
  final ScrollController scrollController;

  const CartScreen({super.key, required this.scrollController, this.ndocId, this.isUpdate = false,this.isReturn = false});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> with TickerProviderStateMixin{
  final Repository _repository = Repository();
  final TextEditingController _controller = TextEditingController();
  final TextEditingController _controllerPlastik = TextEditingController();
  final TextEditingController _controllerBank = TextEditingController();
  final TextEditingController _controllerValuta = TextEditingController();
  final TextEditingController controllerCount = TextEditingController();

  double _priceUzs = 0;
  double _priceUsd = 0;
  int _totalCount = 0;
  bool _isLoad = false,switched = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    cartBloc.clearCart();
    super.dispose();
  }

  void _calculatePrices(List<CartModel> data) {
    _priceUsd = 0;
    _priceUzs = 0;
    for (var item in data) {
      if (item.snarhi == 0) {
        _priceUsd += item.snarhiS * item.soni;
      } else {
        _priceUzs += item.snarhi * item.soni;
      }
    }
    _totalCount = data.length;
  }

  Map<String, dynamic> _createUpdateData(CartModel item, num sm) {
    if(widget.isReturn){
      return {
        "ID": item.id,
        "ID_SKL_VZ": CacheService.getNdoc(),
        "NAME": item.name,
        "ID_SKL2": item.idSkl2,
        "SONI": sm,
        "NARHI": item.narhi,
        "NARHI_S": item.narhiS,
        "SM": item.narhi * sm,
        "SM_S": item.narhiS * sm,
        "ID_TIP": item.idTip,
        "ID_FIRMA": item.idFirma,
        "ID_EDIZ": item.idEdiz,
        "SNARHI": item.vz == '0' ? item.snarhi : 0,
        "SNARHI_S": item.vz == '1' ? item.snarhiS : 0,
        "SSM": item.vz == '0' ? item.snarhi * sm : 0,
        "SSM_S": item.vz == '1' ? item.snarhiS * sm : 0,
        "FR": '0',
        "FR_S": '0',
        "VZ": item.vz,
        "SHTR": '',
      };
    }
    else{
      return {
        "ID": item.id,
        "ID_SKL_RS": CacheService.getNdoc(),
        "NAME": item.name,
        "ID_SKL2": item.idSkl2,
        "SONI": sm,
        "NARHI": item.narhi,
        "NARHI_S": item.narhiS,
        "SM": item.narhi * sm,
        "SM_S": item.narhiS * sm,
        "ID_TIP": item.idTip,
        "ID_FIRMA": item.idFirma,
        "ID_EDIZ": item.idEdiz,
        "SNARHI": item.vz == '0' ? item.snarhi : 0,
        "SNARHI_S": item.vz == '1' ? item.snarhiS : 0,
        "SSM": item.vz == '0' ? item.snarhi * sm : 0,
        "SSM_S": item.vz == '1' ? item.snarhiS * sm : 0,
        "FR": '0',
        "FR_S": '0',
        "VZ": item.vz,
        "SHTR": '',
      };

    }
  }

  Future<void> _updateCartItem(CartModel item, num sm) async {
    CenterDialog.showLoadingDialog(context);
    if(widget.isReturn){
      Map<String, dynamic> updateData = _createUpdateData(item, sm);
      HttpResult res = await _repository.returnUpdateOrderItemSklRs(updateData);
      if (res.result['status'] == true) {
        await cartBloc.updateCart(item.copyWith(soni: sm.toInt()));
        Navigator.pop(context);
      } else {
        ToastDialog.showErrorToast(context, res.result['message'], res.code);
        Navigator.pop(context);
      }
    }else{
      Map<String, dynamic> updateData = _createUpdateData(item, sm);
      HttpResult res = await _repository.updateOrderItemSklRs(updateData);
      if (res.result['status'] == true) {
        await cartBloc.updateCart(item.copyWith(soni: sm.toInt()));
        Navigator.pop(context);
      } else {
        ToastDialog.showErrorToast(context, res.result['message'], res.code);
        Navigator.pop(context);
      }
    }
  }

  Future<void> _deleteCartItem(CartModel item) async {
    setState(() => _isLoad = true);
    if(widget.isReturn){
      HttpResult res = await _repository.returnDeleteOrderItemSklRs(item.id, CacheService.getNdoc(), item.idSkl2);
      if (res.result['status'] == true) {
        await cartBloc.deleteCart(item.id);
        Navigator.pop(context);
      } else {
        setState(() => _isLoad = false);
        ToastDialog.showErrorToast(context, res.result['message'], res.code);
      }
    }else{
      HttpResult res = await _repository.deleteOrderSklRs(item.id, CacheService.getNdoc(), item.idSkl2);
      if (res.result['status'] == true) {
        await cartBloc.deleteCart(item.id);
        Navigator.pop(context);
      } else {
        setState(() => _isLoad = false);
        ToastDialog.showErrorToast(context, res.result['message'], res.code);
      }
    }
  }

  Widget _buildCartItem(CartModel item, ThemeProvider provider) {
    final themeTextColor = provider.themeMode().textColor;
    return ListTile(
      onTap: (){
        controllerCount.text = priceFormat(item.soni);
        showModalBottomSheet(
            isScrollControlled: true,
            useRootNavigator: true,
            context: context, builder: (ctx){
          return SingleChildScrollView(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFiledWidget(hinText: "Mahsulot sonini yangilang", controller: controllerCount),
                  SizedBox(height: 12.h,),
                  ButtonWidget(text: "Yangilash", onTap: (){
                    if(controllerCount.text.isNotEmpty){
                      _updateCartItem(item, double.parse(controllerCount.text.replaceAll(RegExp(r'\s+'), '')));
                      Navigator.pop(context);
                      ToastDialog.showSuccessToast(context, "Yangilandi");
                      controllerCount.clear();
                    }
                    else{
                      ToastDialog.showErrorToast(context, "Son kiritilmagan", 0);
                    }
                  }),
                  SizedBox(height: 34.h,),
                ]
            ),
          );
        });
      },
      contentPadding: EdgeInsets.symmetric(horizontal: 12.w),
      title: Text(item.name, style: AppStyle.medium(themeTextColor)),
      subtitle: Text(
        item.snarhi == 0
            ? "${priceFormat(item.soni)} x ${priceFormat(item.snarhiS)}  = ${priceFormat(item.snarhiS * item.soni)} \$"
            : "${priceFormat(item.snarhi.toInt())} x ${priceFormat(item.soni)} = ${priceFormat(item.snarhi.toInt() * item.soni)} so'm",
        style: AppStyle.bodyTex(AppColors.green),
      ),
      trailing: SizedBox(
        width: 100.w,
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              InkWell(
                child: Icon(Icons.delete_forever_rounded, size: 16.r),
                onTap: () async {
                  CenterDialog.showDeleteDialog(context, () async {
                    await _deleteCartItem(item);
                  }, _isLoad);
                },
              ),
              SizedBox(height: 2.r),
              Row(
                children: [
                  _buildQuantityButton(Icons.remove, () async {
                    final newQuantity = item.soni - 1;
                    if (newQuantity <= 0) {
                      CenterDialog.showDeleteDialog(context, () async {
                        await _deleteCartItem(item);
                      }, _isLoad);
                    } else {
                      await _updateCartItem(item, newQuantity);
                    }
                  }),
                  Expanded(
                    child: Center(
                      child: Text(priceFormat(item.soni),style: AppStyle.caption(Colors.black),),
                    ),),
                  _buildQuantityButton(Icons.add, () async {
                    final newQuantity = item.soni + 1;
                    await _updateCartItem(item, newQuantity);
                  }),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuantityButton(IconData icon, VoidCallback onTap) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      child: Padding(
        padding: EdgeInsets.all(2.5.r),
        child: InkWell(
          onTap: onTap,
          child: Icon(icon),
        ),
      ),
    );
  }

  Widget _buildPaymentFields() {
    if(widget.isUpdate || widget.isReturn){
      return const SizedBox();
    }
    else{
      return Card(
        child: ExpansionTile(
          initiallyExpanded: true,
          shape: Border.all(color: Colors.transparent),
          title: Text("To'lov olish", style: AppStyle.medium(Colors.white)),
          children: [
            Row(
              children: [
                _buildTextField("Naqd", _controller, () {
                  _controllerPlastik.clear();
                  _controllerBank.clear();
                  _controllerValuta.clear();
                  _controller.text = priceFormat(_priceUzs);
                }),
                _buildTextField("Plastik", _controllerPlastik, () {
                  _controller.clear();
                  _controllerBank.clear();
                  _controllerValuta.clear();
                  _controllerPlastik.text = priceFormat(_priceUzs);
                }),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildTextField("Bank", _controllerBank, () {
                  _controllerPlastik.clear();
                  _controller.clear();
                  _controllerBank.text = priceFormat(_priceUzs);
                }),
                _buildTextField("Valyuta", _controllerValuta, () {
                  _controllerBank.clear();
                  _controllerPlastik.clear();
                  _controller.clear();
                  _controllerValuta.text = priceFormat(_priceUsd);
                }),
              ],
            ),
            SizedBox(height: 24.h),
            ButtonWidget(
                isLoad: _isLoad,
                text: "Saqlash", onTap: (){
              setState(() {
                _isLoad = true;
              });
              _savePayment();
            })
          ],
        ),
      );
    }
  }

  Widget _buildTextField(String hintText, TextEditingController controller,Function() onTap) {
    return Expanded(
      child: TextFiledWidget(
        icon: true,
        onTap2: onTap,
        keyboardType: true,
        inputFormatters: true,
        hinText: hintText,
        controller: controller,
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ThemeProvider>(context);
    return Scaffold(
      backgroundColor: provider.themeMode().cardColor,
      body: StreamBuilder<List<CartModel>>(
        stream: cartBloc.getCartStream,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            final data = snapshot.data!;
            _calculatePrices(data);
            if (data.isEmpty) {
              return _buildEmptyCartView();
            } else {
              return _buildCartListView(data, provider);
            }
          } else if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Ma'lumot yo'q"));
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  Widget _buildEmptyCartView() {
    return ListView(
      primary: false,
      controller: widget.scrollController,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 0.3.sw),
          child: Container(
            margin: EdgeInsets.only(top: 10.r),
            width: 133.w,
            height: 5.h,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        const SizedBox(height: 30),
        Center(child: Text("Ma'lumot yo'q", style: AppStyle.heading3(Colors.grey))),
      ],
    );
  }

  Widget _buildCartListView(List<CartModel> data, ThemeProvider provider) {
    return ListView(
      primary: false,
      controller: widget.scrollController,
      children: [
        Row(
          children: [
            const Spacer(),
            Container(
              margin: EdgeInsets.only(top: 10.r),
              width: 133.w,
              height: 5.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const Spacer(),
          ],
        ),
        ListView.separated(
          primary: false,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: data.length,
          itemBuilder: (context, index){
            return _buildCartItem(data[index], provider);
          },
          separatorBuilder: (context, index) => const Divider(),
        ),
        const Divider(height: 20, indent: 16, thickness: 2, endIndent: 16, color: Colors.grey),
        _buildCartSummary(provider),
        _buildPaymentFields(),
      ],
    );
  }

  Widget _buildCartSummary(ThemeProvider provider) {
    final themeTextColor = provider.themeMode().textColor;
    return Column(
      children: [
        ListTile(
          minLeadingWidth: 0,
          minVerticalPadding: 0,
          minTileHeight: 0,
          title: Text("Soni", style: AppStyle.caption(themeTextColor)),
          trailing: Text(priceFormat(_totalCount), style: AppStyle.caption(themeTextColor)),
        ),
        ListTile(
          minLeadingWidth: 0,
          minVerticalPadding: 0,
          minTileHeight: 0,
          title: Text("So'mda", style: AppStyle.caption(themeTextColor)),
          trailing: Text("${priceFormat(_priceUzs.toInt())} so'm", style: AppStyle.medium(AppColors.green)),
        ),
        ListTile(
          minLeadingWidth: 0,
          minVerticalPadding: 0,
          minTileHeight: 0,
          title: Text("Valyutada", style: AppStyle.caption(themeTextColor)),
          trailing: Text("${priceFormat(_priceUsd)} \$", style: AppStyle.medium(AppColors.green)),
        ),
      ],
    );
  }
  Future<void> _savePayment() async {
    final paymentTypes = [
      {"controller": _controller, "type": 0},
      {"controller": _controllerValuta, "type": 1},
      {"controller": _controllerPlastik, "type": 2},
      {"controller": _controllerBank, "type": 3},
    ];

    bool isAnyPaymentAdded = false;

    for (var payment in paymentTypes) {
      final controller = payment["controller"] as TextEditingController;
      final paymentType = payment["type"] as int;

      if (controller.text.isNotEmpty && controller.text != '0') {
        final amount = controller.text.replaceAll(RegExp(r'\s+'), '');
        Map<String, dynamic> paymentData = {
          "SANA": DateFormat('yyyy-MM-dd').format(DateTime.now()),
          "ID_TOCH": CacheService.getClientIdT(),
          "NAME": CacheService.getClientName(),
          "SM": amount,
          "TP": paymentType,
          "FOIZ": 100,
          "SM0": amount,
          "ID_HODIMLAR": CacheService.getClientHodim(),
          "TIP": 1,
          "KURS": CacheService.getCurrency(),
          "ID_AGENT": CacheService.getIdAgent(),
          "ID_VALUTA": 0,
          "ID_SANA": CacheService.getDateId(),
          "IZOH": "",
          "OY": DateTime.now().month,
          "YIL": DateTime.now().year,
          "ID_SKL_RS": CacheService.getNdoc(),
          "TULOVNAME": "",
        };

        HttpResult result = await _repository.addPayment(paymentData);
        if (result.result["status"] == true) {
          isAnyPaymentAdded = true;
          _isLoad = false;
        } else {
          ToastDialog.showErrorToast(context, result.result["message"], result.code);
          return;
        }
      }
    }

    if (isAnyPaymentAdded) {
      ToastDialog.showSuccessToast(context, "Muvaffaqiyatli saqlandi");
      Navigator.pop(context);
    } else {
      Navigator.pop(context);
    }
  }
}