import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nserp/main.dart';
import 'package:nserp/src/bloc/cart/income_cart_bloc.dart';
import 'package:nserp/src/bloc/income/get_income_bloc.dart';
import 'package:nserp/src/bloc/product_bloc.dart';
import 'package:nserp/src/dialog/bottom_dialog.dart';
import 'package:nserp/src/dialog/center_dialog.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/income/get_income_model.dart';
import 'package:nserp/src/model/income/income_model.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/theme/app_theme.dart';
import 'package:nserp/src/ui/main/menu/income/income_doc_screen.dart';
import 'package:nserp/src/ui/main/menu/income/income_product_update_screen.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/utils/utils.dart';
import 'package:nserp/src/widget/button_widget.dart';
import 'package:nserp/src/widget/empty_widget.dart';
import 'package:provider/provider.dart';

class IncomeScreen extends StatefulWidget {
  const IncomeScreen({super.key});

  @override
  State<IncomeScreen> createState() => _IncomeScreenState();
}

class _IncomeScreenState extends State<IncomeScreen> with TickerProviderStateMixin{
  DateTime selectedDate = DateTime.now();
  int productCount = 0;
  double incomePriceUzs = 0, incomePriceUsd = 0, salesPrice1Uzs = 0, salePrice1Usd = 0, benefitUzs = 0, benefitUsd = 0,monthIncomeUzs = 0, monthIncomeUsd = 0;

  @override
  void initState() {
    super.initState();
    _fetchIncomeData();
    _loadProducts();
  }

  void _loadProducts({String query = '', bool isSearch = false}) {
    productBloc.getProductAll(query, isSearch);
  }

  Future<void> _fetchIncomeData() async {

    incomeBloc.getAllIncome(context, selectedDate.year, selectedDate.month, CacheService.getidSkl());
  }
  @override
  Widget build(BuildContext context) {
    ThemeProvider provider = Provider.of(context);
    return Scaffold(
      floatingActionButton: Padding(
        padding: EdgeInsets.only(left: 24.spMin),
        child: CacheService.getPermissionWarehouseIncome1()==0?SizedBox():ButtonWidget(
          text: "Ishalb chiqarish hujjati",
          onTap: () async {
            BottomDialog.showBottomDialog(context, IncomeDocumentScreen(), this, 630);
          },
        ),
      ),
      appBar: AppBar(
        title: Text("Ishlab chiqarish", style: AppStyle.heading3(provider.themeMode().textColor)),
        actions: [
          IconButton(
              icon: Icon(Icons.calendar_month, color: AppColors.green),
              onPressed: () => _selectDate(context)
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchIncomeData,
        child: StreamBuilder<IncomeModel>(
          stream: incomeBloc.getIncomeStream,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              var data = snapshot.data!.data;
              _calculateIncomeData(data);
              if (data.isEmpty) {
                return EmptyWidget();
              } else {
                return Column(
                  children: [
                    _buildIncomeSummaryCard(),
                    Expanded(
                      child: ListView.builder(
                        padding: EdgeInsets.only(bottom: 100.spMin),
                        itemCount: data.length,
                        itemBuilder: (ctx, index) {
                          return _buildIncomeItem(data[index]);
                        },
                      ),
                    ),
                  ],
                );
              }
            } else if (snapshot.hasError) {
              return Center(child: Text(snapshot.error.toString()));
            } else {
              return CenterDialog.showLoadingScreen(context);
            }
          },
        ),
      ),
    );
  }

  void _calculateIncomeData(List<IncomeResult> data) {
    incomePriceUzs = 0;
    incomePriceUsd = 0;
    salesPrice1Uzs = 0;
    salePrice1Usd = 0;
    productCount = 0;
    monthIncomeUzs = 0;
    monthIncomeUsd = 0;
    for (var i = 0; i < data.length; i++) {
      if(selectedDate.year == data[i].sana.year && selectedDate.month == data[i].sana.month && selectedDate.day == data[i].sana.day){
        // incomePriceUzs += data[i].smT;
        // incomePriceUsd += data[i].smTS;
        salesPrice1Uzs += data[i].sm;
        salePrice1Usd += data[i].smS;
      }
      // monthIncomeUzs += data[i].smT;
      // monthIncomeUsd += data[i].smTS;
    }
    if(selectedDate.year == DateTime.now().year && selectedDate.month == DateTime.now().month){
      benefitUzs = salesPrice1Uzs - incomePriceUzs;
      benefitUsd = salePrice1Usd - incomePriceUsd;
    }
  }

  Widget _buildIncomeSummaryCard() {
    // return DottedBorder(
    //   color: Colors.grey,
    //   strokeWidth: 1,
    //   dashPattern: const [8, 8],
    //   borderType: BorderType.RRect,
    //   radius: const Radius.circular(8),
    //   child: Card(
    //     child: ExpansionTile(
    //       backgroundColor: AppColors.cardDark,
    //       shape: Border.all(color: Colors.transparent),
    //       title: Text("Kirim ma'lumotlarini ko'rish", style: AppStyle.medium(Colors.white)),
    //       children: [
    //         _buildIncomeSummaryRow("Kirim narxi", "So'm", priceFormat(incomePriceUzs), "so'm"),
    //         _buildIncomeSummaryItem("Valyuta", priceFormat(incomePriceUsd), "\$"),
    //         Divider(),
    //         _buildIncomeSummaryRow("Sotish narxi", "So'm", priceFormat(salesPrice1Uzs), "so'm"),
    //         _buildIncomeSummaryItem("Valyuta", priceFormat(salePrice1Usd), "\$"),
    //         Divider(),
    //         _buildIncomeSummaryRow("Foyda", "So'm", priceFormat(benefitUzs), "so'm"),
    //         _buildIncomeSummaryItem("Valyuta", priceFormat(benefitUsd), "\$"),
    //         Divider(),
    //         _buildIncomeSummaryRow("Bir oylik kirimlar", "So'm", priceFormat(monthIncomeUzs), "so'm"),
    //         _buildIncomeSummaryItem("Valyuta", priceFormat(monthIncomeUsd), "\$"),
    //       ],
    //     ),
    //   ),
    // );
    return SizedBox();
  }

  Widget _buildIncomeSummaryRow(String title, String currency, String amount, String unit) {
    return Column(
      children: [
        Text(title, style: AppStyle.medium(Colors.white)),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(currency, style: AppStyle.caption(Colors.white)),
            Text("$amount $unit", style: AppStyle.medium(AppColors.green)),
          ],
        ),
        Divider(),
      ],
    );
  }
  Widget _buildIncomeSummaryItem(String currency, String amount, String unit) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(currency, style: AppStyle.caption(Colors.white)),
        Text("$amount $unit", style: AppStyle.medium(AppColors.green)),
      ],
    );
  }

  Widget _buildIncomeItem(IncomeResult data) {
    if(selectedDate.year == data.sana.year && selectedDate.month == data.sana.month && selectedDate.day == data.sana.day){
      return GestureDetector(
        onTap: () => _showIncomeItemOptions(data),
        child: Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: EdgeInsets.only(bottom: 8.spMin),
                    padding: EdgeInsets.symmetric(horizontal: 12.spMin, vertical: 0.h),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.only(topLeft: Radius.circular(5), bottomRight: Radius.circular(5)),
                        color: AppColors.green
                    ),
                    child: Text(data.staff, style: AppStyle.bodyTexBold(Colors.white)),
                  ),
                  Text(data.vaqt.toString().substring(0, 16), style: AppStyle.small(Colors.grey)),
                ],
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(data.staff, style: AppStyle.medium(Colors.white)),
                      Align(
                        alignment: Alignment.topRight,
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 5.spMin, horizontal: 8.spMin),
                          decoration: BoxDecoration(
                            color: AppColors.cardDark,
                            borderRadius: BorderRadius.horizontal(
                              left: Radius.circular(8.r),
                            ),
                          ),
                          child: data.pr == 1 ? const Icon(Icons.lock, color: Colors.red) : Text("№ ${data.ndoc}", style: AppStyle.medium(AppColors.green)),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  // _buildIncomeItemRow("Kirim narxi:", "${priceFormat(data.smT)} so'm ${priceFormat(data.smTS)} \$", Colors.white),
                  _buildIncomeItemRow("Narxi:", "${priceFormat(data.sm)} so'm ${priceFormat(data.smS)} \$", AppColors.green),
                  SizedBox(height: 4.h),
                  _buildIncomeItemRow("Izohi:", data.izoh, Colors.grey),
                  SizedBox(height: 4.h),
                ],
              )
            ],
          ),
        ),
      );
    }else{
      return SizedBox();
    }
  }

  Widget _buildIncomeItemRow(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppStyle.caption(Colors.grey)),
        Text(value, style: AppStyle.bodyTexBold(color)),
      ],
    );
  }
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
      // Fetch transactions for the newly selected date
      _fetchIncomeForDate(selectedDate);
    }
  }
  void _fetchIncomeForDate(DateTime date) {
    incomeBloc.getAllIncome(context, selectedDate.year, selectedDate.month, CacheService.getidSkl());
  }



  void _showIncomeItemOptions(IncomeResult data) {
    showCupertinoModalPopup(
      context: context,
      builder: (BuildContext context) => CupertinoActionSheet(
        title: Text("Hujjat № ${data.ndoc}", style: AppStyle.medium(Colors.grey)),
        actions: <Widget>[
          CacheService.getPermissionWarehouseIncome3()==0?SizedBox():CupertinoActionSheetAction(
            child: Text("Tahrirlash"),
            onPressed: () {
              if (data.pr == 1) {
                ToastDialog.showErrorToast(context, "Hujjat yopilgan", 0);
              } else {
                data.sklIshTov.forEach((action) async => cartIncome.addIncomeCart(IncomeAddModel.fromJson(action.toJson())));
                CacheService.saveNdoc(data.id.toString());
                CacheService.saveNdocId(data.ndoc.toString());
                Navigator.push(context, MaterialPageRoute(builder: (ctx) {
                  return IncomeProductUpdateScreen(id: data.id);
                }));
              }
            },
          ),
          CacheService.getPermissionWarehouseIncome3()==0?SizedBox():CupertinoActionSheetAction(
            child: const Text("Quluflash"),
            onPressed: () async {
              incomeBloc.lockOrder(context,  {
              "ID":data.id,
              "PROV":1,
              "YIL":selectedDate.year,
              "OY":selectedDate.month,
              }, selectedDate);
            },
          ),
          CacheService.getPermissionWarehouseIncome3()==0?SizedBox():CupertinoActionSheetAction(
            child: const Text("Qulufdan ochish"),
            onPressed: () async {
              incomeBloc.lockOrder(context, {
                "ID":data.id,
                "PROV":0,
                "YIL":selectedDate.year,
                "OY":selectedDate.month,
              }, selectedDate);
            },
          ),
          // CupertinoActionSheetAction(
          //   child: const Text("Mahsulotlarni ko'rish"),
          //   onPressed: () {
          //     Utils().createPdfIncome(data);
          //   },
          // ),
          CacheService.getPermissionWarehouseIncome4()==0?SizedBox(): CupertinoActionSheetAction(
            child: const Text("O'chirish", style: TextStyle(color: Colors.red)),
            onPressed: () {
              if (data.pr == 1) {
                ToastDialog.showErrorToast(context, "Hujjat yopilgan", 0);
              } else {
                CenterDialog.showDeleteDialog(context, () {
                  Navigator.pop(context);
                  incomeBloc.deleteIncome(data.id,selectedDate.year,selectedDate.month, context);
                  _fetchIncomeData();
                }, false);
              }
            },
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          child: const Text('Orqaga'),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
    );
  }
}