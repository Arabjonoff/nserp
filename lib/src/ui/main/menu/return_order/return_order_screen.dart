import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:nserp/main.dart';
import 'package:nserp/src/bloc/cart/cart_bloc.dart';
import 'package:nserp/src/bloc/client/client_bloc.dart';
import 'package:nserp/src/bloc/client/debt_client.dart';
import 'package:nserp/src/bloc/order/order_bloc.dart';
import 'package:nserp/src/bloc/return_order/return_order_bloc.dart';
import 'package:nserp/src/bloc/warehouse/warehouse_list_bloc.dart';
import 'package:nserp/src/dialog/bottom_dialog.dart';
import 'package:nserp/src/dialog/center_dialog.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/cart/cart_model.dart';
import 'package:nserp/src/model/order/order_model.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/theme/app_theme.dart';
import 'package:nserp/src/ui/main/menu/return_order/return_create_document.dart';
import 'package:nserp/src/ui/main/menu/return_order/update/order_update.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/utils/utils.dart';
import 'package:provider/provider.dart';

class ReturnOrderScreen extends StatefulWidget {
  const ReturnOrderScreen({super.key});

  @override
  State<ReturnOrderScreen> createState() => _ReturnOrderScreenState();
}

class _ReturnOrderScreenState extends State<ReturnOrderScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  int day = 1;

  DateTimeRange selectedDateRange = DateTimeRange(start: DateTime.now(), end: DateTime.now());

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    returnOrderBloc.getAllOrder(DateFormat("yyyy-MM-dd").format(DateTime.now()), DateFormat("yyyy-MM-dd").format(DateTime.now()), CacheService.getidSkl());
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
        returnOrderBloc.getAllOrder(DateFormat("yyyy-MM-dd").format(pickedRange.start), DateFormat("yyyy-MM-dd").format(pickedRange.end), CacheService.getidSkl());
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    ThemeProvider provider = Provider.of<ThemeProvider>(context);
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Qaytib kelgan mahsulot"),
        actions: [
          Card(
            child: PopupMenuButton(
              icon: Icon(Icons.calendar_month, color: AppColors.green),
              onSelected: (value) async{
                if(value == '/date'){
                  _pickDateRange();
                }
                else if(value == '/three'){
                  selectedDateRange = DateTimeRange(start: DateTime(DateTime.now().year,DateTime.now().month,DateTime.now().day -3), end: DateTime(DateTime.now().year,DateTime.now().month,DateTime.now().day));
                  await returnOrderBloc.getAllOrder(DateFormat("yyyy-MM-dd").format(selectedDateRange.start), DateFormat("yyyy-MM-dd").format(selectedDateRange.end), CacheService.getidSkl());
                }
                else if(value == '/weekday'){
                  selectedDateRange = DateTimeRange(start: DateTime(DateTime.now().year,DateTime.now().month,DateTime.now().day -7), end: DateTime(DateTime.now().year,DateTime.now().month,DateTime.now().day));
                  await returnOrderBloc.getAllOrder(DateFormat("yyyy-MM-dd").format(selectedDateRange.start), DateFormat("yyyy-MM-dd").format(selectedDateRange.end), CacheService.getidSkl());
                }
                else if(value == '/month'){
                  selectedDateRange = DateTimeRange(start: DateTime(DateTime.now().year,DateTime.now().month,DateTime.now().day -30), end: DateTime(DateTime.now().year,DateTime.now().month,DateTime.now().day));
                  await returnOrderBloc.getAllOrder(DateFormat("yyyy-MM-dd").format(selectedDateRange.start), DateFormat("yyyy-MM-dd").format(selectedDateRange.end), CacheService.getidSkl());
                }
              },
              itemBuilder: (BuildContext bc) {
                return const [
                  PopupMenuItem(
                    child: Text("3 kunlik"),
                    value: '/three',
                  ),
                  PopupMenuItem(
                    child: Text("1 Haftalik"),
                    value: '/weekday',
                  ),
                  PopupMenuItem(
                    child: Text("1 Oylik"),
                    value: '/month',
                  ),
                  PopupMenuItem(
                    child: Text("Sana tanlash"),
                    value: '/date',
                  )
                ];
              },
            ),
          ),
        ],
      ),
      body: StreamBuilder<List<OrderResult>>(
        stream: returnOrderBloc.getOrderStream,
        builder: (context, snapshot) {
          if(snapshot.hasData){
            var data = snapshot.data!;
            return Scrollbar(
              child: RefreshIndicator(
                onRefresh: ()async{
                  await returnOrderBloc.getAllOrder(DateFormat("yyyy-MM-dd").format(DateTime.now()), DateFormat("yyyy-MM-dd").format(DateTime.now()), CacheService.getidSkl());
                  await clientBloc.clearClient();
                  await debtClientBloc.getAllDebt();
                },
                child: ListView.builder(
                  itemCount: data.length, // Replace with actual data count
                  padding: EdgeInsets.only(bottom: 100.h, top: 0),
                  itemBuilder: (ctx, index) {
                    return _buildOrderItem(provider,data[index]);
                  },
                ),
              ),
            );
          }
          return CenterDialog.showLoadingScreen(context);
        }
      ),
      floatingActionButton: CacheService.getPermissionWarehouseReturn2()==0?SizedBox():Container(
        margin: EdgeInsets.only(left: 20.h),
        height: 68,
        width: MediaQuery.of(context).size.width,
        child: Card(
          color: AppColors.green,
          child: TextButton(
            onPressed: () {
              BottomDialog.showBottomDialog(context, const ReturnCreateDocumentScreen(), this, 540.r);
            },
            child: Text("Tovarni qaytarish", style: AppStyle.medium(Colors.white)),
          ),
        )
      ),
    );
  }
  Widget _buildOrderItem(provider,OrderResult data) {
   if(data.idAgent == CacheService.getIdAgent()){
     return Padding(
       padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8),
       child: Card(
         child: InkWell(
           onDoubleTap: ()async{
             if(data.pr ==1 && selectedDateRange.start.day == DateTime.now().day ){
               await returnOrderBloc.lockOrder(context, data.id, 0);
             }
             else if(data.pr ==0 && selectedDateRange.start.day != DateTime.now().day ){
               ToastDialog.showWarringToast(context, "Ushubui kunni hujjatini o'zgartirb bo'lmaydi");
             }
             if(data.pr ==0 && selectedDateRange.start.day == DateTime.now().day ){
               await returnOrderBloc.lockOrder(context, data.id, 1);
             }
             else if(data.pr ==1 && selectedDateRange.start.day != DateTime.now().day ){
               ToastDialog.showWarringToast(context, "Ushubui kunni hujjatini o'zgartirb bo'lmaydi");
             }
           },
           onTap: () {
             showCupertinoModalPopup(
               context: context,
               builder: (BuildContext context) => CupertinoActionSheet(
                 title: Text("Hujjat № ${data.ndoc}", style: AppStyle.medium(Colors.grey)),
                 actions: <Widget>[
                   CacheService.getPermissionWarehouseReturn3()==0?SizedBox():CupertinoActionSheetAction(
                     child:  Text("Tahrirlash"),
                     onPressed: () {
                       if(data.pr ==1){
                         ToastDialog.showErrorToast(context, "Hujjat yopilgan", 0);
                       }else{
                         CacheService.saveNdoc(data.id.toString());
                         data.sklVzTov.forEach((element) async => await cartBloc.saveCart(CartModel.fromJson(element.toJson()), data, element.soni));
                         Navigator.push(context, MaterialPageRoute(builder: (ctx){
                           return OrderUpdateScreen(ndocId: data.id,isReturn: true,);
                         }));
                       }
                     },
                   ),
                   // CupertinoActionSheetAction(
                   //   child: const Text("Mahsulotlarni ko'rish"),
                   //   onPressed: () {
                   //     Utils().createPdf(data);
                   //   },
                   // ),
                   CacheService.getPermissionWarehouseReturn4()==0?SizedBox():CupertinoActionSheetAction(
                     child: const Text("O'chirish",style: TextStyle(color: Colors.red),),
                     onPressed: () {
                       if(selectedDateRange.start.day == DateTime.now().day){
                         CenterDialog.showDeleteDialog(context, ()async{
                           await returnOrderBloc.deleteOrderItem(context, data.id,);
                         },false);
                       }else{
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
                     Text(data.vaqt.toString().substring(0,19), style: const TextStyle(color: Colors.grey)),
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
                           child: data.pr==1?const Icon(Icons.lock,color: Colors.red,):Text("№ ${data.ndoc}", style: AppStyle.medium(AppColors.green)),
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
                       Text("${priceFormat(data.sm.toInt())} so'm  ${priceFormat(data.smS)} \$", style: AppStyle.bodyTex(AppColors.white)),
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
                           style: AppStyle.caption(AppColors.green),textAlign: TextAlign.end,
                         ),
                       ),
                     ],
                   ),
                 ),
                 SizedBox(height: 4.h),
                 Padding(
                   padding: const EdgeInsets.only(left: 8.0,bottom: 8),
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
   else{
     return const SizedBox();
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
}


