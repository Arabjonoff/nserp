import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nserp/main.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/cart/cart_bloc.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/cart/cart_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/model/warehouse/warehouse_model.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/theme/app_theme.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/widget/button_widget.dart';
import 'package:nserp/src/widget/textfield_widget.dart';
import 'package:provider/provider.dart';


class WarehouseDetailScreen extends StatefulWidget {
  final WarehouseResult data;
  final num price;
  final int priceType, idPrice;
  final bool isReturn;

  const WarehouseDetailScreen({
    super.key,
    required this.data,
    required this.price,
    required this.priceType,
    this.isReturn = false,
    required this.idPrice,
  });

  @override
  State<WarehouseDetailScreen> createState() => _WarehouseDetailScreenState();
}

class _WarehouseDetailScreenState extends State<WarehouseDetailScreen>
    with TickerProviderStateMixin {
  late TextEditingController _controllerCount;
  late TextEditingController _controllerPrice;
  late TabController _tabController;
  int priceType = 0, currency = 12650, onTap = -1, doubleTap = 0;
  num totalPrice = 0;
  bool isLoad = false;
  String inputText = '';
  final Repository _repository = Repository();

  @override
  void initState() {
    priceType = CacheService.getCurrencyType();
    _controllerCount = TextEditingController(text: numberFormat(1));
    _controllerPrice = TextEditingController(text: priceFormat(widget.price));
    _tabController = TabController(length: 2, vsync: this);
    _tabController.index = priceType;
    currency = CacheService.getCurrency();
    _calculateTotalPrice();
    super.initState();
  }

  @override
  void dispose() {
    _controllerCount.dispose();
    _controllerPrice.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _calculateTotalPrice() {
    if (priceType == 0 && widget.priceType == 0) {
      _controllerPrice.text = priceFormat(widget.price * 1);
      totalPrice = widget.price * num.parse(_controllerCount.text);
    } else if (priceType == 0 && widget.priceType == 1) {
      _controllerPrice.text = priceFormat(widget.price * currency * 1);
      totalPrice = (widget.price * currency) * num.parse(_controllerCount.text);
    } else if (priceType == 1 && widget.priceType == 1) {
      _controllerPrice.text = priceFormat(widget.price * 1);
      totalPrice = widget.price * num.parse(_controllerCount.text);
    } else if (priceType == 1 && widget.priceType == 0) {
      _controllerPrice.text = priceFormat((widget.price / currency) * 1);
      totalPrice = (widget.price / currency) * num.parse(_controllerCount.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    ThemeProvider provider = Provider.of(context);
    return GestureDetector(
      onTap: () => FocusScope.of(context).requestFocus(FocusNode()),
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.data.name,style: AppStyle.medium(Colors.white),),
        ),

        body: SingleChildScrollView(
          child: Column(
            children: [
              _buildImageSection(),
              SizedBox(height: 8.h),
              _buildProductInfo(provider),
              _buildPriceInputSection(provider),
              _buildTotalPriceSection(),
             // SizedBox(height: 290.spMin,),
              SizedBox(
                height: 200,
                  child: CarouselView(
                    scrollDirection: Axis.horizontal,
                      itemExtent: 2, children: [
                    Container(
                      width: 100,
                      height: 100,
                      color: Colors.red,
                    ),
                    Container(
                      width: 100,
                      height: 100,
                      color: Colors.green,
                    ),
                  ],

                  )),

             _buildSaveButton(provider),
            ],
          ),
        ),
        // floatingActionButton: _buildBackButton(provider),
      ),
    );
  }
  Widget _buildProductInfo(ThemeProvider provider) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.0.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 14.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Narxi:", style: AppStyle.caption(provider.themeMode().textColor)),
              priceCheck(widget.idPrice, widget.data),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Miqdor:", style: AppStyle.caption(provider.themeMode().textColor)),
              Text(priceFormat(widget.data.osoni), style: AppStyle.caption(provider.themeMode().textColor)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriceInputSection(ThemeProvider provider) {
    return Column(
      children: [
        SizedBox(height: 14.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.0.w),
          child: TabBar(
            dividerColor: Colors.transparent,
            indicatorSize: TabBarIndicatorSize.tab,
            labelStyle: AppStyle.bodyTex(Colors.white),
            labelColor: Colors.white,
            indicator: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: AppColors.green,
            ),
            controller: _tabController,
            onTap: (i) {
              doubleTap++;
              priceType = i;
              onTap = i;
              if (onTap == 0) {
                callBackUzs(_controllerCount);
              } else {
                callBackUsd(_controllerCount);
              }
              setState(() {});
            },
            tabs: const [
              Tab(text: "So'm"),
              Tab(text: "Valyuta"),
            ],
          ),
        ),
        Row(
          children: [
            Expanded(
              child: TextFiledWidget(
                onChanged: (i) => _updateTotalPrice(i, _controllerCount.text),
                hinText: 'Narxi',
                keyboardType: true,
                controller: _controllerPrice,
              ),
            ),
            Expanded(
              child: TextFiledWidget(
                keyboardType: true,
                onChanged: (i) => _updateTotalPrice(_controllerPrice.text, i),
                hinText: 'Miqdori',
                autoFocus: true,
                controller: _controllerCount,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTotalPriceSection() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.0.w, vertical: 10),
      child: Align(
        alignment: Alignment.bottomRight,
        child: Text(
          priceFormat(num.parse(totalPrice.toStringAsFixed(3))),
          style: AppStyle.heading3(AppColors.green),
        ),
      ),
    );
  }

  Widget _buildSaveButton(ThemeProvider provider) {
    return ButtonWidget(
      isLoad: isLoad,
      text: "Saqlash",
      onTap: () async {
        setState(() => isLoad = true);
       if(widget.isReturn == false){
         Map data = {
           "ID_SKL_RS": int.parse(CacheService.getNdoc()),
           "NAME": widget.data.name,
           "ID_SKL2": widget.data.idSkl2.toString(),
           "SONI": num.parse(_controllerCount.text),
           "NARHI": widget.data.narhi,
           "NARHI_S": widget.data.narhiS,
           "SM": num.parse(_controllerCount.text) * widget.data.narhi,
           "SM_S": num.parse(_controllerCount.text) * widget.data.narhiS,
           "ID_TIP": widget.data.idTip.toInt(),
           "ID_FIRMA": widget.data.idFirma.toInt(),
           "ID_EDIZ": widget.data.idEdiz.toInt(),
           "SNARHI": priceType == 0 ? num.parse(_controllerPrice.text.replaceAll(RegExp(r'\s+'), "")) : 0,
           "SNARHI_S": priceType == 1 ? num.parse(_controllerPrice.text.replaceAll(RegExp(r'\s+'), "")) : 0,
           "SSM": priceType == 0 ? totalPrice : 0,
           "SSM_S": priceType == 1 ? totalPrice : 0,
           "FR": '0',
           "FR_S": priceType,
           "VZ": widget.data.vz,
           "SHTR": '',
           "YIL": DateTime.now().year,
           "OY": DateTime.now().month,
         };
         HttpResult res = await _repository.addOrderItemSklRs(data, CacheService.getidSkl());
         if (res.result['status'] == true) {
           CartModel cart = CartModel(
             id: int.parse(res.result['id']),
             soni: num.parse(_controllerCount.text),
             snarhi: priceType == 0 ? num.parse(_controllerPrice.text.replaceAll(RegExp(r'\s+'), "")) : 0,
             snarhiS: priceType == 1 ? num.parse(_controllerPrice.text.replaceAll(RegExp(r'\s+'), "")) : 0,
             name: widget.data.name,
             idSkl2: widget.data.idSkl2,
             narhi: widget.data.narhi,
             narhiS: widget.data.narhiS,
             sm: num.parse(_controllerCount.text) * widget.data.narhi,
             smS: num.parse(_controllerCount.text) * widget.data.narhiS,
             idTip: widget.data.idTip,
             idFirma: widget.data.idFirma,
             idEdiz: widget.data.idEdiz,
             ssm: priceType == 0 ? totalPrice : 0,
             ssmS: priceType == 1 ? totalPrice : 0,
             fr: 0,
             frS: 0,
             vz: priceType,
             shtr: '',
           );
           cartBloc.saveCart(cart, widget.data, num.parse(_controllerCount.text));
           setState(() => isLoad = true);
           Navigator.pop(context);
         } else {
           setState(() => isLoad = false);
           ToastDialog.showErrorToast(context, res.result['message'], res.code);
         }
       }
       else{
         Map data = {
           "ID_SKL_VZ": int.parse(CacheService.getNdoc()),
           "NAME": widget.data.name,
           "ID_SKL2": widget.data.idSkl2.toString(),
           "SONI": num.parse(_controllerCount.text),
           "NARHI": widget.data.narhi,
           "NARHI_S": widget.data.narhiS,
           "SM": num.parse(_controllerCount.text) * widget.data.narhi,
           "SM_S": num.parse(_controllerCount.text) * widget.data.narhiS,
           "ID_TIP": widget.data.idTip.toInt(),
           "ID_FIRMA": widget.data.idFirma.toInt(),
           "ID_EDIZ": widget.data.idEdiz.toInt(),
           "SNARHI": priceType==0?num.parse(_controllerPrice.text.replaceAll(RegExp('[^0-9]'), '')):0,
           "SNARHI_S": priceType==1?num.parse(_controllerPrice.text):0,
           "SSM": priceType == 0 ? totalPrice : 0,
           "SSM_S": priceType == 1 ? totalPrice : 0,
           "FR": '0',
           "FR_S": priceType,
           "VZ": widget.data.vz,
           "SHTR": '',
         };
         HttpResult res = await _repository.returnAddOrderItemSklRs(data);
         if(res.result['status'] == true){
           CartModel cart = CartModel(
             id: int.parse(res.result['id']),
             soni: num.parse(_controllerCount.text),
             snarhi: priceType==0?num.parse(_controllerPrice.text.replaceAll(RegExp(r'\s+'),"")):0,
             snarhiS: priceType==1?num.parse(_controllerPrice.text.replaceAll(RegExp(r'\s+'),"")):0,
             name: widget.data.name,
             idSkl2: widget.data.idSkl2,
             narhi: widget.data.narhi,
             narhiS: widget.data.narhiS,
             sm: num.parse(_controllerCount.text) * widget.data.narhi,
             smS: num.parse(_controllerCount.text) * widget.data.narhiS,
             idTip: widget.data.idTip,
             idFirma: widget.data.idFirma,
             idEdiz: widget.data.idEdiz,
             ssm: priceType == 0 ? totalPrice : 0,
             ssmS: priceType == 1 ? totalPrice : 0,
             fr: 0,
             frS: 0,
             vz: priceType,
             shtr: '',
           );
           cartBloc.saveCart(cart,widget.data,num.parse(_controllerCount.text));
           setState(() => isLoad = true);
           Navigator.pop(context);
         }else{
           setState(() => isLoad = false);
           ToastDialog.showErrorToast(context, res.result['message'], res.code);
         }
       }
      },
    );
  }

  Widget priceCheck(idPrice, data) {
    switch (idPrice) {
      case 0:
        return data.snarhiS != 0
            ? Text("${priceFormat(data.snarhiS)} \$", style: AppStyle.medium(AppColors.green))
            : Text("${priceFormat(data.snarhi)} so'm", style: AppStyle.medium(AppColors.green));
      case 1:
        return data.snarhi1S != 0
            ? Text("${priceFormat(data.snarhi1S)} \$", style: AppStyle.medium(AppColors.green))
            : Text("${priceFormat(data.snarhi1)} so'm", style: AppStyle.medium(AppColors.green));
      case 2:
        return data.snarhi2S != 0
            ? Text("${priceFormat(data.snarhi2S)} \$", style: AppStyle.medium(AppColors.green))
            : Text("${priceFormat(data.snarhi2)} so'm", style: AppStyle.medium(AppColors.green));
      default:
        return const Text("");
    }
  }

  void callBackUzs(controllerCount) async {
    if (widget.priceType == 0) {
      _controllerPrice.text = priceFormat(widget.price);
      totalPrice = num.parse(_controllerPrice.text.replaceAll(RegExp(r'\s+'), "")) * num.parse(controllerCount.text);
    } else {
      _controllerPrice.text = priceFormat(num.parse(_controllerPrice.text.replaceAll(RegExp(r'\s+'), "")) * currency);
      totalPrice = num.parse(_controllerPrice.text.replaceAll(RegExp(r'\s+'), "")) * num.parse(controllerCount.text);
    }
  }

  void callBackUsd(controllerCount) async {
    if (widget.priceType == 0) {
      if (onTap == 1) {
        _controllerPrice.text = priceFormat(num.parse(_controllerPrice.text.replaceAll(RegExp(r'\s+'), "")) / currency);
        totalPrice = num.parse(_controllerCount.text) * num.parse(_controllerPrice.text.replaceAll(RegExp(r'\s+'), ""));
      }
    } else {
      _controllerPrice.text = priceFormat(widget.price);
      totalPrice = num.parse(_controllerCount.text) * widget.price;
    }
  }

  void _updateTotalPrice(String price, String count) {
    try {
      if (priceType == 0 && widget.priceType == 0) {
        totalPrice = num.parse(price.replaceAll(RegExp(r'\s+'), "")) * num.parse(count.replaceAll(RegExp(r'\s+'), ""));
      } else if (priceType == 0 && widget.priceType == 1) {
        totalPrice = num.parse(price.replaceAll(RegExp(r'\s+'), "")) * num.parse(count.replaceAll(RegExp(r'\s+'), ""));
      } else if (priceType == 1 && widget.priceType == 1) {
        totalPrice = num.parse(price.replaceAll(RegExp(r'\s+'), "")) * num.parse(count.replaceAll(RegExp(r'\s+'), ""));
      } else if (priceType == 1 && widget.priceType == 0) {
        totalPrice = num.parse(price.replaceAll(RegExp(r'\s+'), "")) * num.parse(count.replaceAll(RegExp(r'\s+'), ""));
      }
      setState(() {});
    } catch (e) {
      print(e);
    }
  }
  Widget _buildImageSection() {
    return Card(
      child: SizedBox(
        height: 150.sm,
        width: double.infinity,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: CachedNetworkImage(
            fit: BoxFit.contain,
            imageUrl: "${CacheService.getBaseUrl()}images/${CacheService.getDb()}/${widget.data.photo}",
            placeholder: (context, url) =>
            const Center(child: CircularProgressIndicator()),
            errorWidget: (context, url, error) => const Icon(Icons.image),
          ),
        ),
      ),
    );
  }
}