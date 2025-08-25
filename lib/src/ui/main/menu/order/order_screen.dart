import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:nserp/main.dart';
import 'package:nserp/src/bloc/cart/cart_bloc.dart';
import 'package:nserp/src/bloc/client/client_bloc.dart';
import 'package:nserp/src/bloc/client/debt_client.dart';
import 'package:nserp/src/bloc/client/staff_bloc.dart';
import 'package:nserp/src/bloc/order/order_bloc.dart';
import 'package:nserp/src/bloc/warehouse/warehouse_list_bloc.dart';
import 'package:nserp/src/dialog/bottom_dialog.dart';
import 'package:nserp/src/dialog/center_dialog.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/cart/cart_model.dart';
import 'package:nserp/src/model/client/staff_model.dart';
import 'package:nserp/src/model/order/order_model.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/theme/app_theme.dart';
import 'package:nserp/src/ui/main/menu/order/create_document.dart';
import 'package:nserp/src/ui/main/menu/order/payment_screen.dart';
import 'package:nserp/src/ui/main/menu/order/update/order_update.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/utils/utils.dart';
import 'package:provider/provider.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  int day = 1, staffId = -1,count = 0,productCount = 0;
  String staffName = "";
  double totalPriceUzs = 0,totalPriceUsd = 0,totalPaymentUzs = 0,totalPaymentUsd = 0,totalPaymentBank = 0,totalPaymentKarta = 0;

  DateTimeRange selectedDateRange = DateTimeRange(start: DateTime.now(), end: DateTime.now());

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    staffBloc.getAllStaff();
    orderBloc.getAllOrder(DateFormat("yyyy-MM-dd").format(DateTime.now()), DateFormat("yyyy-MM-dd").format(DateTime.now()), CacheService.getidSkl());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _pickDateRange() async {
    final DateTimeRange? pickedRange = await showDateRangePicker(
      saveText: "Saqlash",
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      initialDateRange: selectedDateRange,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
                primary: AppColors.green,
                onPrimary: Colors.white,
                secondary: AppColors.green.withOpacity(0.3)
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Colors.green, // Button color
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (pickedRange != null) {
      setState(() {
        selectedDateRange = pickedRange;
        orderBloc.getAllOrder(DateFormat("yyyy-MM-dd").format(pickedRange.start), DateFormat("yyyy-MM-dd").format(pickedRange.end), CacheService.getidSkl());
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    ThemeProvider provider = Provider.of<ThemeProvider>(context);
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Savdolar"),
        bottom: PreferredSize(preferredSize: Size.fromHeight(50.h), child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: SizedBox(
              height: 50,
              child: StreamBuilder<List<StaffResult>>(
                  stream: staffBloc.getStaffStream,
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      var data = snapshot.data!;
                      return ListView.builder(
                          itemCount: data.length + 1,
                          scrollDirection: Axis.horizontal,
                          itemBuilder: (ctx, index) {
                            if (index == 0) {
                              return Card(
                                color: staffId == -1 ? AppColors.green : null,
                                child: TextButton(onPressed: () {
                                  setState(() {
                                    staffId = -1;
                                    staffName = '';
                                  });
                                }, child: Text("Barchasi", style: AppStyle.caption(staffId == -1 ? Colors.white : Colors.grey))),
                              );
                            }
                            return Card(
                              color: staffId == data[index - 1].id ? AppColors.green : null,
                              child: TextButton(onPressed: () {
                                staffId = data[index - 1].id;
                                staffName = data[index - 1].name;
                                setState(() {
                                });
                              }, child: Text(data[index - 1].name, style: AppStyle.caption(staffId == data[index - 1].id ? Colors.white : Colors.grey))),
                            );
                          });
                    }
                    return CenterDialog.showLoadingScreen(context);
                  }
              ),
            )
        )),
        actions: [
          Card(
            child: PopupMenuButton(
              icon: Icon(Icons.calendar_month, color: AppColors.green),
              onSelected: (value) async {
                if (value == '/date') {
                  _pickDateRange();
                } else if (value == '/three') {
                  selectedDateRange = DateTimeRange(start: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day - 2), end: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day));
                  await orderBloc.getAllOrder(DateFormat("yyyy-MM-dd").format(selectedDateRange.start), DateFormat("yyyy-MM-dd").format(selectedDateRange.end), CacheService.getidSkl());
                } else if (value == '/weekday') {
                  selectedDateRange = DateTimeRange(start: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day - 6), end: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day));
                  await orderBloc.getAllOrder(DateFormat("yyyy-MM-dd").format(selectedDateRange.start), DateFormat("yyyy-MM-dd").format(selectedDateRange.end), CacheService.getidSkl());
                } else if (value == '/month') {
                  selectedDateRange = DateTimeRange(start: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day - 29), end: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day));
                  await orderBloc.getAllOrder(DateFormat("yyyy-MM-dd").format(selectedDateRange.start), DateFormat("yyyy-MM-dd").format(selectedDateRange.end), CacheService.getidSkl());
                }
              },
              itemBuilder: (BuildContext bc) {
                return const [
                  PopupMenuItem(
                    value: '/three',
                    child: Text("3 kunlik"),
                  ),
                  PopupMenuItem(
                    value: '/weekday',
                    child: Text("1 Haftalik"),
                  ),
                  PopupMenuItem(
                    value: '/month',
                    child: Text("1 Oylik"),
                  ),
                  PopupMenuItem(
                    value: '/date',
                    child: Text("Sana tanlash"),
                  )
                ];
              },
            ),
          ),
        ],
      ),
      body: StreamBuilder<List<OrderResult>>(
          stream: orderBloc.getOrderStream,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              var data = snapshot.data!;
              totalPriceUzs = 0;
              totalPriceUsd = 0;
              totalPaymentUzs = 0;
              totalPaymentUsd = 0;
              totalPaymentBank = 0;
              totalPaymentKarta = 0;
              count = 0;
              productCount = 0;
              for(int i = 0;i<data.length;i++){
                if(data[i].idAgent == staffId || staffId == -1){
                  count++;
                  productCount += data[i].sklRsTov.length;
                  totalPriceUzs += data[i].sm;
                  totalPriceUsd += data[i].smS;
                  totalPaymentUzs += data[i].tlNaqd;
                  totalPaymentUsd += data[i].tlVal;
                  totalPaymentBank += data[i].tlBank;
                  totalPaymentKarta += data[i].tlKarta;
                }
              }
              return Scrollbar(
                child: RefreshIndicator(
                  onRefresh: () async {
                    await orderBloc.getAllOrder(DateFormat("yyyy-MM-dd").format(DateTime.now()), DateFormat("yyyy-MM-dd").format(DateTime.now()), CacheService.getidSkl());
                    await clientBloc.clearClient();
                    await debtClientBloc.getAllDebt();
                  },
                  child:Column(
                    children: [
                      DottedBorder(
                        color: Colors.grey,
                        strokeWidth: 1,
                        dashPattern: const [8, 8],
                        borderType: BorderType.RRect,
                        radius: const Radius.circular(8),
                        child: ExpansionTile(
                          backgroundColor: AppColors.cardDark,
                          shape: RoundedRectangleBorder(),
                          title: Text("Savdo ma'lumotlarini ko'rish",style: AppStyle.medium(Colors.black),),
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                              child: Column(
                                children: [
                                  _buildSectionTitle("Savdo"),
                                  const Divider(),
                                  staffId==-1?const SizedBox(): _buildAmountRow("Agent", staffName, AppColors.green),
                                  const Divider(),
                                  _buildAmountRow("Hujjat soni", "${count} dona", AppColors.green),
                                  const Divider(),
                                  _buildAmountRow("Sotilgan tovar soni", "${productCount} dona", AppColors.green),
                                  const Divider(),
                                  _buildAmountRow("So'mda", "${priceFormat(totalPriceUzs)} so'm", AppColors.green),
                                  const Divider(),
                                  _buildAmountRow("Valyuta", "${priceFormat(totalPriceUsd)} \$", AppColors.green),
                                  SizedBox(height: 8,),
                                  _buildSectionTitle("To'lovlar"),
                                  _buildAmountRow("Naqd", "${priceFormat(totalPaymentUzs)} so'm", Colors.white),
                                  const Divider(),
                                  _buildAmountRow("Plastik", "${priceFormat(totalPaymentKarta)} so'm", Colors.white),
                                  const Divider(),
                                  _buildAmountRow("Bank", "${priceFormat(totalPaymentBank)} so'm", Colors.white),
                                  const Divider(),
                                  _buildAmountRow("Valyuta", "${priceFormat(totalPaymentUsd)} \$", Colors.white),
                                ],
                              ),
                            )
                          ],),
                      ),
                      Expanded(
                        child: ListView.builder(
                          itemCount: data.length,
                          padding: EdgeInsets.only(bottom: 100.h, top: 0),
                          itemBuilder: (ctx, index) {
                            return _buildOrderItem(provider, data[index]);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            return CenterDialog.showLoadingScreen(context);
          }
      ),
      floatingActionButton: CacheService.getPermissionWarehouseOutcome1()==0?SizedBox():Container(
        margin: EdgeInsets.only(left: 20.h),
        height: 68,
        width: MediaQuery.of(context).size.width,
        child: Card(
          color: AppColors.green,
          child: TextButton(
            onPressed: () {
              BottomDialog.showBottomDialog(context, const CreateDocumentScreen(), this, 540.r);
            },
            child: Text("Savdo qo'shish", style: AppStyle.medium(Colors.white)),
          ),
        ),
      ),
    );
  }

  Widget _buildOrderItem(provider, OrderResult data) {
    if (data.idAgent == staffId || staffId == -1) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8),
        child: Card(
          child: InkWell(
            onDoubleTap: () async {
              if(CacheService.getPermissionWarehouseOutcome3() == 0){
                ToastDialog.showErrorToast(context, "Ruxsat yo'q", 0);
              }
              else{
                if (data.pr == 1) {
                  await orderBloc.lockOrder(context, data.id, 0);
                } else if (data.pr == 0) {
                }
                if (data.pr == 0) {
                  await orderBloc.lockOrder(context, data.id, 1);
                } else if (data.pr == 1) {
                }
              }
            },
            onTap: () {
              showCupertinoModalPopup(
                context: context,
                builder: (BuildContext context) => CupertinoActionSheet(
                  title: Text("Hujjat № ${data.ndoc}", style: AppStyle.medium(Colors.grey)),
                  actions: <Widget>[
                    CupertinoActionSheetAction(
                      child: const Text("Chek chiqarish"),
                      onPressed: () {
                        wareHouseListBloc.getAllWarehouseList(context);
                        Utils().printReceipt(data, context);
                      },
                    ),
                    CupertinoActionSheetAction(
                      child: const Text("To'lov qilish"),
                      onPressed: () {
                        if (data.pr == 1) {
                          ToastDialog.showErrorToast(context, "Hujjat yopilgan", 0);
                        } else {
                          Navigator.pop(context);
                          Navigator.push(context, MaterialPageRoute(builder: (ctx) {
                            return PaymentScreen(data: data,);
                          }));
                        }
                      },
                    ),
                    CacheService.getPermissionWarehouseOutcome3() ==0?SizedBox():CupertinoActionSheetAction(
                      child: Text("Tahrirlash"),
                      onPressed: () {
                        if (data.pr == 1) {
                          ToastDialog.showErrorToast(context, "Hujjat yopilgan", 0);
                        } else {
                          CacheService.saveNdoc(data.id.toString());
                          data.sklRsTov.forEach((element) async => await cartBloc.saveCart(CartModel.fromJson(element.toJson()), data, element.soni));
                          Navigator.push(context, MaterialPageRoute(builder: (ctx) {
                            return OrderUpdateScreen(ndocId: data.id,);
                          }));
                        }
                      },
                    ),
                    CupertinoActionSheetAction(
                      child: const Text("Mahsulotlarni ko'rish"),
                      onPressed: () {
                        Utils().createPdf(data);
                      },
                    ),
                    CacheService.getPermissionWarehouseOutcome4() ==0?SizedBox(): CupertinoActionSheetAction(
                      child: const Text("O'chirish", style: TextStyle(color: Colors.red)),
                      onPressed: () {
                        if (selectedDateRange.start.day == DateTime.now().day) {
                          CenterDialog.showDeleteDialog(context, () async {
                            await orderBloc.deleteOrderItem(context, data.id,);
                          }, false);
                        } else {
                          ToastDialog.showWarringToast(context, "Ushubui kunni hujjati yopilgan");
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
            },
            child: SizedBox(
              width: MediaQuery.of(context).size.width,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8.w),
                        decoration: BoxDecoration(
                          color: AppColors.green,
                          borderRadius: const BorderRadius.only(
                            bottomRight: Radius.circular(5),
                            topLeft: Radius.circular(5),
                          ),
                        ),
                        child: Text(data.staff, style: AppStyle.caption(Colors.white)),
                      ),
                      Text(data.vaqt.toString().substring(0, 19), style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(data.name, style: AppStyle.bodyTex(provider.themeMode().textColor)),
                        Align(
                          alignment: Alignment.topRight,
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 5.r, horizontal: 8.r),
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
                  ),
                  SizedBox(height: 12.h),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Jami", style: AppStyle.bodyTex(Colors.grey)),
                        Text("${priceFormat(data.sm.toInt())} so'm  ${priceFormat(data.smS)} \$", style: AppStyle.bodyTex(AppColors.black)),
                      ],
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Row(
                      children: [
                        Text("To'lov", style: AppStyle.caption(Colors.grey)),
                        Expanded(
                          child: Text(
                            _buildPaymentSummary(data.tlNaqd, data.tlBank, data.tlKarta, data.tlVal),
                            style: AppStyle.caption(AppColors.green), textAlign: TextAlign.end,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Padding(
                    padding: const EdgeInsets.only(left: 8.0, bottom: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Izohi", style: AppStyle.caption(Colors.grey)),
                        Text(data.izoh, style: AppStyle.caption(Colors.grey)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    else {
      return SizedBox();
    }
  }

  String _buildPaymentSummary(num naqd, num bank, num karta, num val) {
    final List<String> payments = [];
    if (naqd > 0) {
      payments.add("${priceFormat(naqd)} So'm");
    }
    if (bank > 0) {
      payments.add("${priceFormat(bank)} Bank");
    }
    if (karta > 0) {
      payments.add("${priceFormat(karta)} Karta");
    }
    if (val > 0) {
      payments.add("${priceFormat(val)} \$");
    }
    return payments.join("  ");
  }
  Widget _buildSectionTitle(String title) {
    return Text(title, style: AppStyle.medium(Colors.white));
  }
  Widget _buildAmountRow(String label, String amount, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppStyle.caption(Colors.black)),
        Text(amount, style: AppStyle.bodyTexBold(color)),
      ],
    );
  }
}