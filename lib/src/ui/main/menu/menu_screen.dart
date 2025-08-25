import 'package:flutter/material.dart';
import 'package:flutter_sales_graph/flutter_sales_graph.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:nserp/main.dart';
import 'package:nserp/src/bloc/gettovarstat_bloc.dart';
import 'package:nserp/src/bloc/statistics/chart_bloc.dart';
import 'package:nserp/src/model/all_model.dart';
import 'package:nserp/src/model/chart/chart_model.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/ui/main/menu/cash/cash_screen.dart';
import 'package:nserp/src/ui/main/menu/client/client_screen.dart';
import 'package:nserp/src/ui/main/menu/cost/cost_screen.dart';
import 'package:nserp/src/ui/main/menu/incomeproduct/income_screen.dart';
import 'package:nserp/src/ui/main/menu/outcome/outcome_screen.dart';
import 'package:nserp/src/ui/main/menu/product/product_screen.dart';
import 'package:nserp/src/ui/main/menu/revision/revision_screen.dart';
import 'package:nserp/src/ui/main/menu/staff/staff_screen.dart';
import 'package:nserp/src/ui/main/menu/tarnsaction/transaction_screen.dart';
import 'package:nserp/src/ui/main/menu/warehouse/warehouse_screen.dart';

import '../../../bloc/permission_bloc.dart';
import '../../../utils/cache.dart';
import 'additions/additions_screen.dart';
import 'income/income_screen.dart';
import 'order/order_screen.dart';
import 'return_order/return_order_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  @override
  void initState() {
    CacheService.init();
    chartBloc.getAllChart(
      CacheService.getDb(),
      DateFormat('yyyy-MM-dd').format(date),
      DateFormat('yyyy-MM-dd').format(DateTime(date.year, date.month - 1, date.day)),
    );
    gettovarstat.getAllStart(DateFormat('yyyy').format(date), DateFormat('M').format(date), selectedValue);
    staffPermission.getAllStaffPermission(CacheService.getIdAgent());
    super.initState();
  }

  @override
  void dispose() {
    staffPermission.getAllStaffPermission(CacheService.getIdAgent());
    super.dispose();
  }

  DateTime date = DateTime.now();
  double payment = 0 ,cost = 0,outcome = 0;
  int selectedValue = 0;

  final List<String> dropdownItems = [
    "Soni bo‘yicha eng ko‘p sotilgan mahsulotlar",
    "Summasi bo‘yicha eng ko‘p sotilgan mahsulotlar",
    "Eng ko‘p foyda keltirgan mahsulotlar",
    "Soni bo‘yicha eng oz sotilgan mahsulotlar",
    "Summasi bo‘yicha eng oz sotilgan mahsulotlar",
    "Foydasi eng oz mahsulotlar",
  ];


  Future<void> _selectDate(BuildContext context) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null && pickedDate != date) {
      setState(() {
        date = pickedDate;
        chartBloc.getAllChart(
          CacheService.getDb(),
          DateFormat('yyyy-MM-dd').format(date),
          DateFormat('yyyy-MM-dd').format(DateTime(date.year, date.month - 1, date.day)),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        leading: IconButton(onPressed: (){
          setState(() {});
          _scaffoldKey.currentState!.openDrawer();
          // Scaffold.of(context).openDrawer();
        }, icon: Icon(Icons.menu)),
        centerTitle: true,
        title: Text(CacheService.getName(), style: AppStyle.heading3(Colors.black)),
        bottom: PreferredSize(preferredSize: Size.fromHeight(kTextTabBarHeight),child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Card(
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
                onPressed: () {
                  setState(() {
                    date = date.subtract(const Duration(days: 1));
                    chartBloc.getAllChart(
                      CacheService.getDb(),
                      DateFormat('yyyy-MM-dd').format(date),
                      DateFormat('yyyy-MM-dd').format(DateTime(date.year, date.month - 1, date.day)),
                    );
                    gettovarstat.getAllStart(DateFormat('yyyy').format(date), DateFormat('M').format(date), selectedValue);
                  });
                },
              ),
            ),
            GestureDetector(
              onTap: () => _selectDate(context),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('yyyy-dd-MMM').format(date),
                    style: AppStyle.medium(Colors.black),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.calendar_month, color: AppColors.green),
                ],
              ),
            ),
            Card(
              child: IconButton(
                icon: const Icon(Icons.arrow_forward_ios, color: Colors.black),
                onPressed: () {
                  setState(() {
                    date = date.add(const Duration(days: 1));
                    chartBloc.getAllChart(
                      CacheService.getDb(),
                      DateFormat('yyyy-MM-dd').format(date),
                      DateFormat('yyyy-MM-dd').format(DateTime(date.year, date.month - 1, date.day)),
                    );
                    gettovarstat.getAllStart(DateFormat('yyyy').format(date), DateFormat('M').format(date), selectedValue);
                  });
                },
              ),
            ),
          ],
        ),),
      ),
      body: StreamBuilder<ChartModel>(
          stream: chartBloc.getChartStream,
          builder: (context, snapshot) {
            if(snapshot.hasData){
              var data = snapshot.data!;
              payment = 0;
              cost = 0;
              outcome = 0;
              payment += (data.data[0]['K_VAL'] ?? 0);
              cost += (data.data[0]['H_VAL'] ?? 0);
              outcome += (data.data[0]['C_VAL'] ?? 0);
              return ListView(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0.spMin),
                    child: Card(
                      child: Container(
                        padding: EdgeInsets.all(16.spMin),
                        width:double.infinity,
                        child: Column(
                          children: [
                            Text("Savdo summasi",style: AppStyle.heading3(Colors.grey),),
                            // Text("${priceFormat(data.sm)} so'm",style: AppStyle.heading3(Colors.black),),
                            Text("${priceFormat(data.smS)} \$",style: AppStyle.heading3(Colors.black),),
                            FlutterSalesGraph(
                              salesData: [data.smS.toDouble(), payment,cost,outcome],
                              labels: ['Savdo\n${priceFormat(data.smS)}', "To'lov \n${priceFormat(payment)}", 'Xarajat\n${priceFormat(cost)}', "Chiqim\n${priceFormat(outcome)}"],
                              maxBarHeight: 200.spMin,
                              barWidth: 90.spMin,
                              colors: [Colors.blue, Colors.green, Colors.orange,Colors.red],
                              dateLineHeight: 100.spMin,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // _buildCard(
                  //   context,
                  //   title: "Kassadagi pul",
                  //   amountUZS:priceFormat( data.data[0].length.isNaN ? 0 : data.data[0]['K_NAQD']),
                  //   amountUSD: priceFormat( data.data[0].length.isNaN ? 0 : data.data[0]['K_VAL']),
                  // ),
                  Row(
                    children: [
                      Expanded(
                        child: _buildCard(
                          context,
                          title: "To'lov kirim",
                          color: AppColors.green,
                          amountUSD: priceFormat(safeValue(data.data[0], 'K_VAL')),
                          amountUSDDetail: priceFormat(safeValue(data.data[0], 'K_KARTA')),
                          // amountUZSDetail:priceFormat( data.data[0].length.isNaN ? 0 : data.data[0]['K_KARTA']),
                          // amountUSDDetail: priceFormat( data.data[0].length.isNaN ? 0 : data.data[0]['K_BANK']),
                          switcher: true,
                        ),
                      ),
                      Expanded(
                        child: _buildCard(
                          context,
                          title: "To'lov chiqim",
                          color: AppColors.red,
                          amountUSD: priceFormat(safeVal(data.data[0], 'C_VAL')),
                          amountUSDDetail: priceFormat(safeVal(data.data[0], 'C_BANK')),
                          switcher: true,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _buildCard(
                          context,
                          title: "To'lov xarajat",
                          color: Colors.orange,
                          amountUSD: priceFormat(safeValue(data.data[0], 'H_VAL')),
                          amountUSDDetail: priceFormat(data.data[0]['H_BANK'] ?? 0),
                          switcher: true,
                        ),
                      ),
                      Expanded(
                        child: _buildCard(
                          context, title: "Qarzdorlar",
                          color: AppColors.green,
                          amountUSD: priceFormat(data.qarzS), switcher: true,
                        ),
                      ),
                    ],
                  ),
                  StreamBuilder<List<AllResult>>(
                    stream: gettovarstat.getAll,
                    builder: (context, snapshot) {
                      if(snapshot.hasData){
                        var datas = snapshot.data!;
                        return Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.0.spMin),
                          child: Card(
                            child: Container(
                              padding: EdgeInsets.all(16.spMin),
                              width:double.infinity,
                              child: Column(
                                children: [
                                  DropdownButton<int>(
                                    value: selectedValue,
                                    isExpanded: true,
                                    items: List.generate(dropdownItems.length, (index) {
                                      return DropdownMenuItem(
                                        onTap: (){
                                        },
                                        value: index,
                                        child: Text(dropdownItems[index]),
                                      );
                                    }),
                                    onChanged: (value) {
                                      setState(() {
                                        selectedValue = value!;
                                      });
                                      gettovarstat.getAllStart(DateFormat('yyyy').format(date), DateFormat('M').format(date), value);
                                    },
                                  ),
                                  // Text("${priceFormat(data.smS)} \$",style: AppStyle.heading3(Colors.black),),
                                 ListView.builder(
                                   shrinkWrap: true,
                                   physics: NeverScrollableScrollPhysics(),
                                   itemCount: datas.length,
                                     itemBuilder: (ctx,index){
                                   return  ListTile(
                                     leading: Text("${index+1}"),
                                     title: Text(datas[index].name),
                                     subtitle: text(selectedValue,datas[index]),
                                   );
                                 })
                                ],
                              ),
                            ),
                          ),
                        );
                      }
                      else{
                        gettovarstat.getAllStart(DateFormat('yyyy').format(date), DateFormat('M').format(date), selectedValue);
                        return SizedBox();
                      }
                    }
                  ),
                ],
              );
            }
            return SizedBox();
          }
      ),
      drawer: Drawer(
        backgroundColor: AppColors.backgroundLight,
        child: ListView(
          children: [
            DrawerHeader(
                child:Image.asset("assets/images/logo_transparent.png",color: AppColors.green,)
            ),
            // List items:
            CacheService.getPermissionMainWarehouse1() == 0?SizedBox():_buildDrawerItem(
              title: 'Omborlar',
              icon: Icons.warehouse,
              enabled: CacheService.getPermissionMainWarehouse1() != 0,
              screen: const WarehouseScreen(),
            ),
            CacheService.getidSkl() == 2?SizedBox():_buildDrawerItem(
              title: 'Ishlab chiqarish',
              icon: Icons.warehouse,
              enabled: CacheService.getPermissionMainWarehouse1() != 0,
              screen: IncomeScreen(),
            ),
           CacheService.getPermissionProduct1()==0?SizedBox():_buildDrawerItem(
              title: 'Tovar nomi',
              icon: Icons.list_alt,
              enabled: CacheService.getPermissionProduct1() != 0,
              screen: const ProductScreen(),
            ),
            CacheService.getPermissionWarehouseIncome1()==0?SizedBox():_buildDrawerItem(
              title: 'Tovar Kirimi',
              icon: Icons.add_shopping_cart,
              enabled: CacheService.getPermissionWarehouseIncome1() != 0,
              screen: const IncomeScreenBase(),
            ),
            CacheService.getPermissionWarehouseAction1()==0?SizedBox(): _buildDrawerItem(
              title: 'Tovar o\'tkazma',
              icon: Icons.repeat,
              screen: const TransactionScreen(),
            ),
            CacheService.getPermissionWarehouseOutcome1()==0?SizedBox():CacheService.getidSkl() == 2?SizedBox(): _buildDrawerItem(
              title: 'Savdolar',
              icon: Icons.shopping_bag,
              enabled: CacheService.getPermissionWarehouseOutcome1() != 0,
              screen: const OrderScreen(),
            ),
            CacheService.getPermissionWarehouseReturn1()==0?SizedBox():_buildDrawerItem(
              title: 'Qaytarish',
              icon: Icons.recycling,
              enabled: CacheService.getPermissionWarehouseReturn1() != 0,
              screen: const ReturnOrderScreen(),
            ),
            CacheService.getPermissionClientList1()==0?SizedBox():_buildDrawerItem(
              title: 'Haridorlar',
              icon: Icons.groups,
              enabled: CacheService.getPermissionClientList1() != 0,
              screen: const ClientScreen(),
            ),
            CacheService.getPermissionCourierList1()==0?SizedBox(): CacheService.getidSkl() == 2?SizedBox():_buildDrawerItem(
              title: 'Hodimlar',
              icon: Icons.people,
              screen: const StaffScreen(),
            ),
            CacheService.getPermissionPaymentIncome1()==0?SizedBox():_buildDrawerItem(
              title: 'To\'lov Kirim',
              icon: Icons.arrow_downward,
              enabled: CacheService.getPermissionPaymentIncome1() != 0,
              screen: const CashScreen(),
            ),
            CacheService.getPermissionPaymentOutcome1()==0?SizedBox(): _buildDrawerItem(
              title: 'To\'lov Chiqim',
              icon: Icons.arrow_upward,
              enabled: CacheService.getPermissionPaymentOutcome1() != 0,
              screen: const OutComeScreen(),
            ),
            CacheService.getPermissionPaymentExpense1()==0?SizedBox(): _buildDrawerItem(
              title: 'Xarajat',
              icon: Icons.account_balance_wallet,
              enabled: CacheService.getPermissionPaymentExpense1() != 0,
              screen: const CostScreenScreen(),
            ),
            CacheService.getPermissionMonth1()==0?SizedBox():CacheService.getidSkl() == 2?SizedBox():_buildDrawerItem(
              title: 'Revizya',
              icon: Icons.fact_check,
              screen: const RevisionScreen(),
            ),
            CacheService.getidSkl() == 2?SizedBox():_buildDrawerItem(
              title: 'Qo\'shimchalar',
              icon: Icons.dashboard_customize_outlined,
              screen: const AdditionsScreen(),
            ),
          ],
        ),
      ),
    );
  }
  Widget text(selectedValue,AllResult datas){
    switch(selectedValue){
      case 0:
        return Text("${priceFormat(datas.SONI)}");
      case 1:
        return Text("${priceFormat(datas.SM_S)}");
      case 2:
        return Text("${priceFormat(datas.FR_S)}");
      case 3:
        return Text("${priceFormat(datas.SONI)}");
      case 4:
        return Text("${priceFormat(datas.SM_S)}");
      case 5:
        return Text("${priceFormat(datas.FR_S)}");
      default:
        return Text("${priceFormat(datas.SONI)}");
    }
  }
  Widget _buildCard(
      BuildContext context, {
        required String title,
        required String amountUSD,
        String? amountUSDDetail,
        required Color color,
        Widget? child,
        bool switcher = false,
      }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 2.spMin, vertical: 2.spMin),
      child: Card(
        child: Padding(
          padding: EdgeInsets.all(16.spMin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (switcher)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: AppStyle.heading3(color)),
                  ],
                )
              else
                Text(title, style: AppStyle.heading3(color)),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: "$amountUSD ",
                          style: AppStyle.heading3(Colors.black),
                        ),
                        TextSpan(
                          text: "\$",
                          style: AppStyle.heading3(Colors.black).copyWith(fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              child ?? SizedBox()
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildDrawerItem({
    required String title,
    required IconData icon,
    required Widget screen,
    bool enabled = true,
  }) {
    return ListTile(
      leading: Icon(icon, color: enabled ? AppColors.green : AppColors.green),
      title: Text(title, style: AppStyle.bodyTex(enabled ? AppColors.green : Colors.grey)),
      enabled: enabled,
      onTap: enabled
          ? () {
        Navigator.pop(context); // Drawer yopiladi
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => screen),
        );
      }
          : null,
    );
  }
  int safeValue(Map data, String key) {
    return data[key] ?? 0;
  }
  num safeVal(Map<String, dynamic> map, String key) {
    return (map[key] ?? 0) as num;
  }
}
