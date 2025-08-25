import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:nserp/src/bloc/cart/cart_bloc.dart';
import 'package:nserp/src/bloc/order/order_bloc.dart';
import 'package:nserp/src/bloc/warehouse/warehouse_bloc.dart';
import 'package:nserp/src/bloc/warehouse/warehouse_type_bloc.dart';
import 'package:nserp/src/model/all_model.dart';
import 'package:nserp/src/model/warehouse/warehouse_model.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_theme.dart';
import 'package:nserp/src/ui/main/menu/order/cart_screen.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/widget/warehouse_card.dart';
import 'package:provider/provider.dart';

class OrderUpdateScreen extends StatefulWidget {
  final dynamic ndocId;
  final bool isReturn;
  const OrderUpdateScreen({super.key, this.ndocId,this.isReturn = false});

  @override
  State<OrderUpdateScreen> createState() => _OrderUpdateScreenState();
}

class _OrderUpdateScreenState extends State<OrderUpdateScreen> with TickerProviderStateMixin{
  late final TabController _tabController = TabController(length: 3, vsync: this);
  int idPrice = 0,priceType=0;
  int typeIndex = -1;
  final _sheet = GlobalKey();
  final _controller = DraggableScrollableController();
  DraggableScrollableSheet get sheet => (_sheet.currentWidget as DraggableScrollableSheet);
  @override
  void initState() {
    warehouseBloc.getAllWarehouse(CacheService.getidSkl(),'',false);
    warehouseTypeBloc.getAllWarehouseType();
    cartBloc.getAllCart('');
    super.initState();
  }
  @override
  void dispose() {
    orderBloc.getAllOrder(DateFormat("yyyy-MM-dd").format(DateTime.now()), DateFormat("yyyy-MM-dd").format(DateTime.now()), CacheService.getidSkl());
    cartBloc.clearCart();
    super.dispose();
    _controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ThemeProvider>(context);
    final themeTextColor = provider.themeMode().textColor;
    // FloatingActionButtondagi SVG-ni qayta yuklashdan saqlanish uchun bir marta yuklaymiz
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: CupertinoSearchTextField(
          onChanged: (i){
            warehouseBloc.getAllWarehouse(CacheService.getidSkl(),i,true);
          },
          style: TextStyle(color: themeTextColor),
          placeholder: "Qidiruv...",
        ),
        actions: [
          Card(
            child: IconButton(
              onPressed: () {
                _tabController.index = idPrice;
                _showFilterBottomSheet();
              },
              icon: Icon(Icons.filter_list_alt, color: AppColors.green),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Scrollbar(
            child: StreamBuilder<List<WarehouseResult>>(
              stream: warehouseBloc.getWareHouseStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Xato: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('Ma\'lumot mavjud emas'));
                }
                var data = snapshot.data!;
                return RefreshIndicator(
                  onRefresh: () async {
                    warehouseBloc.clearWarehouse(CacheService.getidSkl());
                  },
                  child: ListView.builder(
                    padding: EdgeInsets.only(bottom: 100.h, top: 16.h),
                    itemCount: data.length,
                    itemBuilder: (ctx, index) {
                      if (data[index].osoni < 0) {
                        return const SizedBox();
                      } else {
                        return WarehouseCard(
                          isReturn: widget.isReturn,
                          data: data[index],
                          isButton: true,
                          isLoad: true,
                          idPrice: idPrice,
                          typeIndex: typeIndex,
                          priceType: priceType,
                        );
                      }
                    },
                  ),
                );
              },
            ),
          ),
          DraggableScrollableSheet(
            controller: _controller,
            initialChildSize: 1,
            minChildSize: 0.15,
            maxChildSize: 1,
            builder: (BuildContext context, ScrollController scrollController) {
              return ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  child: CartScreen(scrollController: scrollController,isUpdate: true,isReturn: widget.isReturn,));
            },
          ),
        ],
      ),
    );
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      transitionAnimationController: AnimationController(
        duration: const Duration(milliseconds: 600),
        vsync: this,
      ),
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        warehouseTypeBloc.getAllWarehouseType();
        return SizedBox(
          height: 570.h,
          width: MediaQuery.of(context).size.width,
          child: Column(
            children: [
              Container(
                margin: EdgeInsets.only(bottom: 8.h),
                width: 133.w,
                height: 5.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.grey,
                ),
              ),
              Expanded(
                child: Card(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w,vertical: 16.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Narxi boyicha filter',
                          style: TextStyle(fontSize: 18.h, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 16.h),
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: Colors.black.withOpacity(0.3),
                          ),
                          child: TabBar(
                              onTap: (i){
                                idPrice = i;
                                setState((){});
                              },
                              indicator: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: AppColors.green
                              ),
                              indicatorSize: TabBarIndicatorSize.tab,
                              indicatorColor: AppColors.green,
                              labelColor: Colors.white,
                              dividerColor: Colors.transparent,
                              controller: _tabController,
                              tabs: const [
                                Tab(text: "1 - Narx",),
                                Tab(text: "2 - Narx",),
                                Tab(text: "3 - Narx",),
                              ]),
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          "Mahsulot turi bo'yicha filter",
                          style: TextStyle(fontSize: 18.w, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 16.h),
                        Expanded(
                          child: StreamBuilder<List<AllResult>>(
                              stream: warehouseTypeBloc.getWareHouseTypeStream,
                              builder: (context, snapshot) {
                                if(snapshot.hasData){
                                  var data = snapshot.data!;
                                  return Column(
                                    children: [
                                      ListTile(
                                        onTap: (){
                                          typeIndex = -1;
                                          setState(() {});
                                          Navigator.pop(context);
                                        },
                                        title: const Text("Barchasi"),
                                        trailing: Icon(Icons.radio_button_checked_sharp,color: typeIndex ==-1?AppColors.green:Colors.grey),
                                      ),
                                      Expanded(
                                        child: ListView.builder(
                                            itemCount: data.length,
                                            itemBuilder: (ctx,index){
                                              return ListTile(
                                                onTap: (){
                                                  typeIndex = data[index].id;
                                                  setState(() {});
                                                  Navigator.pop(context);
                                                },
                                                title: Text(data[index].name),
                                                trailing: Icon(Icons.radio_button_checked_sharp,color: typeIndex == data[index].id?AppColors.green:Colors.grey),
                                              );
                                            }),
                                      ),
                                    ],
                                  );
                                }
                                return const Center(child: CircularProgressIndicator());
                              }),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
