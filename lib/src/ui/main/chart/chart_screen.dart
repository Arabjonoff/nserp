// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_sales_graph/flutter_sales_graph.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:intl/intl.dart';
// import 'package:nadmin/main.dart';
// import 'package:nadmin/src/bloc/statistics/chart_bloc.dart';
// import 'package:nadmin/src/model/chart/chart_model.dart';
// import 'package:nadmin/src/theme/app_colors.dart';
// import 'package:nadmin/src/theme/app_fonts.dart';
// import 'package:nadmin/src/ui/main/menu/settings/settingsScreen.dart';
// import 'package:nadmin/src/utils/cache.dart';
//
// class ChartScreen extends StatefulWidget {
//   const ChartScreen({super.key});
//
//   @override
//   State<ChartScreen> createState() => _ChartScreenState();
// }
//
// class _ChartScreenState extends State<ChartScreen> {
//   DateTime date = DateTime.now();
//   double payment = 0 ,cost = 0,outcome = 0;
//
//   @override
//   void initState() {
//     super.initState();
//     chartBloc.getAllChart(
//       CacheService.getDb(),
//       DateFormat('yyyy-MM-dd').format(date),
//       DateFormat('yyyy-MM-dd').format(DateTime(date.year, date.month - 1, date.day)),
//     );
//   }
//
//   Future<void> _selectDate(BuildContext context) async {
//     final pickedDate = await showDatePicker(
//       context: context,
//       initialDate: date,
//       firstDate: DateTime(2000),
//       lastDate: DateTime(2100),
//     );
//
//     if (pickedDate != null && pickedDate != date) {
//       setState(() {
//         date = pickedDate;
//         chartBloc.getAllChart(
//           CacheService.getDb(),
//           DateFormat('yyyy-MM-dd').format(date),
//           DateFormat('yyyy-MM-dd').format(DateTime(date.year, date.month - 1, date.day)),
//         );
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         centerTitle: true,
//         title: Text(CacheService.getName(), style: AppStyle.heading3(Colors.black)),
//         bottom: PreferredSize(preferredSize: Size.fromHeight(kTextTabBarHeight),child: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceAround,
//           children: [
//             Card(
//               child: IconButton(
//                 icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
//                 onPressed: () {
//                   setState(() {
//                     date = date.subtract(const Duration(days: 1));
//                     chartBloc.getAllChart(
//                       CacheService.getDb(),
//                       DateFormat('yyyy-MM-dd').format(date),
//                       DateFormat('yyyy-MM-dd').format(DateTime(date.year, date.month - 1, date.day)),
//                     );
//                   });
//                 },
//               ),
//             ),
//             GestureDetector(
//               onTap: () => _selectDate(context),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Text(
//                     DateFormat('yyyy-dd-MMM').format(date),
//                     style: AppStyle.medium(Colors.black),
//                   ),
//                   const SizedBox(width: 8),
//                   Icon(Icons.calendar_month, color: AppColors.green),
//                 ],
//               ),
//             ),
//             Card(
//               child: IconButton(
//                 icon: const Icon(Icons.arrow_forward_ios, color: Colors.black),
//                 onPressed: () {
//                   setState(() {
//                     date = date.add(const Duration(days: 1));
//                     chartBloc.getAllChart(
//                       CacheService.getDb(),
//                       DateFormat('yyyy-MM-dd').format(date),
//                       DateFormat('yyyy-MM-dd').format(DateTime(date.year, date.month - 1, date.day)),
//                     );
//                   });
//                 },
//               ),
//             ),
//           ],
//         ),),
//       ),
//       body: StreamBuilder<ChartModel>(
//         stream: chartBloc.getChartStream,
//         builder: (context, snapshot) {
//           if(snapshot.hasData){
//             var data = snapshot.data!;
//             payment = 0;
//             cost = 0;
//             outcome = 0;
//             payment+=data.data[0]['K_NAQD']+data.data[0]['K_KARTA']+data.data[0]['K_BANK'];
//             cost+=data.data[0]['H_NAQD']+data.data[0]['H_KARTA']+data.data[0]['H_BANK'];
//             outcome+=data.data[0]['C_NAQD']+data.data[0]['C_KARTA']+data.data[0]['C_BANK'];
//             return SingleChildScrollView(
//               child: Column(
//                 children: [
//                   Padding(
//                     padding: EdgeInsets.symmetric(horizontal: 16.0.spMin),
//                     child: Card(
//                       child: Container(
//                         padding: EdgeInsets.all(16.spMin),
//                         width:double.infinity,
//                         child: Column(
//                           children: [
//                             Text("Savdo summasi",style: AppStyle.heading3(Colors.grey),),
//                             Text("${priceFormat(data.sm)} so'm",style: AppStyle.heading3(Colors.black),),
//                             Text("${priceFormat(data.smS)} \$",style: AppStyle.heading3(Colors.black),),
//                             FlutterSalesGraph(
//                               salesData: [data.sm.toDouble(), payment,cost,outcome],
//                               labels: ['Savdo\n${priceFormat(data.sm)}', "To'lovlar \n${priceFormat(payment)}", 'Xarajat\n${priceFormat(cost)}', "Chiqimlar\n${priceFormat(outcome)}"],
//                               maxBarHeight: 200.spMin,
//                               barWidth: 100.spMin,
//                               colors: [Colors.blue, Colors.green, Colors.orange,Colors.red],
//                               dateLineHeight: 100.spMin,
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                   // _buildCard(
//                   //   context,
//                   //   title: "Kassadagi pul",
//                   //   amountUZS:priceFormat( data.data[0].length.isNaN ? 0 : data.data[0]['K_NAQD']),
//                   //   amountUSD: priceFormat( data.data[0].length.isNaN ? 0 : data.data[0]['K_VAL']),
//                   // ),
//                   SizedBox(
//                     width: MediaQuery.of(context).size.width,
//                     child: _buildCard(
//                       context,
//                       title: "To'lovl kirim",
//                       color: AppColors.green,
//                       amountUZS: priceFormat( data.data[0].length.isNaN ? 0 : data.data[0]['K_NAQD']),
//                       amountUSD: priceFormat( data.data[0].length.isNaN ? 0 : data.data[0]['K_VAL']),
//                       amountUZSDetail:priceFormat( data.data[0].length.isNaN ? 0 : data.data[0]['K_KARTA']),
//                       amountUSDDetail: priceFormat( data.data[0].length.isNaN ? 0 : data.data[0]['K_BANK']),
//                       switcher: true,
//                     ),
//                   ),
//                   SizedBox(
//                     width: MediaQuery.of(context).size.width,
//                     child: _buildCard(
//                       context,
//                       title: "To'lov chiqim",
//                       color: AppColors.red,
//                       amountUZS: priceFormat( data.data[0].length.isNaN ? 0 : data.data[0]['C_NAQD']),
//                       amountUSD: priceFormat( data.data[0].length.isNaN ? 0 : data.data[0]['C_VAL']),
//                       amountUZSDetail:priceFormat( data.data[0].length.isNaN ? 0 : data.data[0]['C_KARTA']),
//                       amountUSDDetail: priceFormat( data.data[0].length.isNaN?0 : data.data[0]['C_BANK']),
//                       switcher: true,
//                     ),
//                   ),
//                   SizedBox(
//                     width: MediaQuery.of(context).size.width,
//                     child: _buildCard(
//                       context,
//                       title: "To'lov xarajat",
//                       color: Colors.orange,
//                       amountUZS: priceFormat( data.data[0].length.isNaN ? 0 : data.data[0]['H_NAQD']),
//                       amountUSD: priceFormat( data.data[0].length.isNaN ? 0 : data.data[0]['H_VAL']),
//                       amountUZSDetail:priceFormat( data.data[0].length.isNaN ? 0 : data.data[0]['H_KARTA']),
//                       amountUSDDetail: priceFormat( data.data[0].length.isNaN?0 : data.data[0]['H_BANK']),
//                       switcher: true,
//                     ),
//                   ),
//                   _buildCard(context, title: "Qarzdorlar",
//                     color: AppColors.green,
//                     amountUZS: priceFormat(data.qarz), amountUSD: priceFormat(data.qarzS), switcher: true,),
//                 ],
//               ),
//             );
//           }
//           return SizedBox();
//         }
//       ),
//       drawer: Drawer(
//         backgroundColor: AppColors.backgroundLight,
//         child: ListView(
//           children: [
//             DrawerHeader(
//                 child:Image.asset("assets/images/logo_transparent.png",color: AppColors.green,)
//             ),
//             // List items:
//             _buildDrawerItem(
//               title: 'Omborlar',
//               icon: Icons.warehouse,
//               enabled: CacheService.getPermissionMainWarehouse1() != 0,
//               screen: const WarehouseScreen(),
//             ),
//             _buildDrawerItem(
//               title: 'Ishlab chiqarih',
//               icon: Icons.warehouse,
//               enabled: CacheService.getPermissionMainWarehouse1() != 0,
//               screen: IncomeScreen(),
//             ),
//             _buildDrawerItem(
//               title: 'Tovar nomi',
//               icon: Icons.list_alt,
//               enabled: CacheService.getPermissionProduct1() != 0,
//               screen: const ProductScreen(),
//             ),
//             // _buildDrawerItem(
//             //   title: 'Tovar Kirimi',
//             //   icon: Icons.add_shopping_cart,
//             //   enabled: CacheService.getPermissionWarehouseIncome1() != 0,
//             //   screen: const IncomeScreen(),
//             // ),
//             _buildDrawerItem(
//               title: 'Tovar o\'tkazma',
//               icon: Icons.repeat,
//               screen: const TransactionScreen(),
//             ),
//             _buildDrawerItem(
//               title: 'Savdolar',
//               icon: Icons.shopping_bag,
//               enabled: CacheService.getPermissionWarehouseOutcome1() != 0,
//               screen: const OrderScreen(),
//             ),
//             _buildDrawerItem(
//               title: 'Qaytarish',
//               icon: Icons.recycling,
//               enabled: CacheService.getPermissionWarehouseReturn1() != 0,
//               screen: const ReturnOrderScreen(),
//             ),
//             _buildDrawerItem(
//               title: 'Haridorlar',
//               icon: Icons.groups,
//               enabled: CacheService.getPermissionClientList1() != 0,
//               screen: const ClientScreen(),
//             ),
//             _buildDrawerItem(
//               title: 'Hodimlar',
//               icon: Icons.people,
//               screen: const StaffScreen(),
//             ),
//             _buildDrawerItem(
//               title: 'To\'lov Kirim',
//               icon: Icons.arrow_downward,
//               enabled: CacheService.getPermissionPaymentIncome1() != 0,
//               screen: const CashScreen(),
//             ),
//             _buildDrawerItem(
//               title: 'To\'lov Chiqim',
//               icon: Icons.arrow_upward,
//               enabled: CacheService.getPermissionPaymentOutcome1() != 0,
//               screen: const OutComeScreen(),
//             ),
//             _buildDrawerItem(
//               title: 'Xarajat',
//               icon: Icons.account_balance_wallet,
//               enabled: CacheService.getPermissionPaymentExpense1() != 0,
//               screen: const CostScreenScreen(),
//             ),
//             _buildDrawerItem(
//               title: 'Revizya',
//               icon: Icons.fact_check,
//               screen: const RevisionScreen(),
//             ),
//             _buildDrawerItem(
//               title: 'Qo\'shimchalar',
//               icon: Icons.dashboard_customize_outlined,
//               screen: const AdditionsScreen(),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//   Widget _buildCard(
//       BuildContext context, {
//         required String title,
//         required String amountUZS,
//         required String amountUSD,
//         String? amountUZSDetail,
//         String? amountUSDDetail,
//         required Color color,
//         Widget? child,
//         bool switcher = false,
//       }) {
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: 16.spMin, vertical: 8.spMin),
//       child: Card(
//         child: Padding(
//           padding: EdgeInsets.all(16.spMin),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               if (switcher)
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(title, style: AppStyle.heading3(color)),
//                   ],
//                 )
//               else
//                 Text(title, style: AppStyle.heading3(color)),
//               const SizedBox(height: 8),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   RichText(
//                     text: TextSpan(
//                       children: [
//                         TextSpan(
//                           text: "$amountUZS ",
//                           style: AppStyle.heading3(Colors.black),
//                         ),
//                         TextSpan(
//                           text: "so'm",
//                           style: AppStyle.heading3(Colors.black).copyWith(fontSize: 14),
//                         ),
//                       ],
//                     ),
//                   ),
//                   RichText(
//                     text: TextSpan(
//                       children: [
//                         TextSpan(
//                           text: "$amountUSD ",
//                           style: AppStyle.heading3(Colors.black),
//                         ),
//                         TextSpan(
//                           text: "\$",
//                           style: AppStyle.heading3(Colors.black).copyWith(fontSize: 14),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//               if (amountUZSDetail != null && amountUSDDetail != null)
//                 Column(
//                   children: [
//                     const SizedBox(height: 8),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         RichText(
//                           text: TextSpan(
//                             children: [
//                               TextSpan(
//                                 text: "$amountUZSDetail ",
//                                 style: AppStyle.heading3(Colors.black),
//                               ),
//                               TextSpan(
//                                 text: "karta",
//                                 style: AppStyle.heading3(Colors.black).copyWith(fontSize: 14),
//                               ),
//                             ],
//                           ),
//                         ),
//                         RichText(
//                           text: TextSpan(
//                             children: [
//                               TextSpan(
//                                 text: "$amountUSDDetail ",
//                                 style: AppStyle.heading3(Colors.black),
//                               ),
//                               TextSpan(
//                                 text: "bank",
//                                 style: AppStyle.heading3(Colors.black).copyWith(fontSize: 14),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               child ?? SizedBox()
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
