import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nserp/main.dart';
import 'package:nserp/src/bloc/all_bloc.dart';
import 'package:nserp/src/bloc/warehouse/warehouse_bloc.dart';
import 'package:nserp/src/bloc/warehouse/warehouse_list_bloc.dart';
import 'package:nserp/src/bloc/warehouse/warehouse_type_bloc.dart';
import 'package:nserp/src/model/all_model.dart';
import 'package:nserp/src/model/warehouse/warehouse_model.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/theme/app_theme.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/widget/warehouse_card.dart';
import 'package:provider/provider.dart';

class WarehouseScreen extends StatefulWidget {
  const WarehouseScreen({super.key});

  @override
  State<WarehouseScreen> createState() => _WarehouseScreenState();
}

class _WarehouseScreenState extends State<WarehouseScreen> with TickerProviderStateMixin {
  late final TabController _tabController;
  int idPrice = 0, priceType = 0, productType = 0,totalCount = 0;
  int typeIndex = -1;
  double totalPriceUzs = 0, totalPriceUsd = 0, productCount = 0,priceSummaUzs = 0,priceSummaUsd = 0;
  bool isSummaryExpanded = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    warehouseBloc.getAllWarehouse(CacheService.getidSkl(), '', false);
    warehouseTypeBloc.getAllWarehouseType();
  }
  @override
  void dispose() {
    CacheService.init();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    final provider = Provider.of<ThemeProvider>(context);
    final themeTextColor = provider.themeMode().textColor;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(CacheService.getIdSklName()),
            IconButton(onPressed: (){
              showModalBottomSheet(context: context, builder: (builder){
                return SizedBox(
                  height: 250,
                  child: StreamBuilder<AllModel>(
                      stream: wareHouseListBloc.getWarehousLIstStream,
                      builder: (context, snapshot) {
                        if(snapshot.hasData){
                          var data = snapshot.data!.data;
                          return ListView.builder(
                              itemCount: data.length,
                              itemBuilder: (ctx,index){
                                return ListTile(
                                  onTap: (){
                                    CacheService.saveidSklName(data[index].name);
                                    CacheService.saveidSkl(data[index].id);
                                    warehouseBloc.clearWarehouse(data[index].id);
                                    setState(() {

                                    });
                                    Navigator.pop(context);
                                  },
                                  leading: Text("${data[index].id}"),
                                  title: Text(data[index].name),
                                );
                              });
                        }else{
                          wareHouseListBloc.getAllWarehouseList(context);
                          return const Center(child: CircularProgressIndicator());
                        }
                      }
                  ),
                );
              });
            }, icon: Icon(Icons.arrow_drop_down))
          ],
        ),
        bottom: PreferredSize(preferredSize: Size.fromHeight(kTextTabBarHeight), child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: CupertinoSearchTextField(
            onChanged: (query) => warehouseBloc.getAllWarehouse(CacheService.getidSkl(), query, true),
            style: TextStyle(color: themeTextColor),
            placeholder: "Qidiruv...",
          ),
        ),),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 8.w),
            child: Card(
              child: IconButton(
                onPressed: _showFilterBottomSheet,
                icon: Icon(Icons.filter_list_alt, color: AppColors.green),
              ),
            ),
          ),
        ],
      ),
      body: Scrollbar(
        child: StreamBuilder<List<WarehouseResult>>(
          stream: warehouseBloc.getWareHouseStream,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Xato: ${snapshot.error}'));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(child: Text('Ma\'lumot mavjud emas'));
            }
            var data = snapshot.data!;
            totalPriceUzs = 0;
            priceSummaUzs = 0;
            priceSummaUsd = 0;
            totalPriceUsd = 0;
            productType = 0;
            productCount = 0;

            for (int i =0;i<data.length; i++) {
              if(typeIndex == data[i].idTip || typeIndex == data[i].idFirma){
                productType++;
                productCount += data[i].osoni;
                priceSummaUsd += data[i].narhiS*data[i].osoni;
                priceSummaUzs += data[i].narhi*data[i].osoni;
                switch (idPrice) {
                  case 0:
                    totalPriceUzs += data[i].osoni * data[i].snarhi;
                    totalPriceUsd += data[i].osoni * data[i].snarhiS;
                    break;
                  case 1:
                    totalPriceUzs += data[i].osoni * data[i].snarhi1;
                    totalPriceUsd += data[i].osoni * data[i].snarhi1S;
                    break;
                  case 2:
                    totalPriceUzs += data[i].osoni * data[i].snarhi2;
                    totalPriceUsd += data[i].osoni * data[i].snarhi2S;
                    break;
                }
              }else if(typeIndex == -1){
                productType++;
                productCount += data[i].osoni;
                priceSummaUsd += data[i].narhiS*data[i].osoni;
                priceSummaUzs += data[i].narhi*data[i].osoni;
                switch (idPrice) {
                  case 0:
                    totalPriceUzs += data[i].osoni * data[i].snarhi;
                    totalPriceUsd += data[i].osoni * data[i].snarhiS;
                    break;
                  case 1:
                    totalPriceUzs += data[i].osoni * data[i].snarhi1;
                    totalPriceUsd += data[i].osoni * data[i].snarhi1S;
                    break;
                  case 2:
                    totalPriceUzs += data[i].osoni * data[i].snarhi2;
                    totalPriceUsd += data[i].osoni * data[i].snarhi2S;
                    break;
                }
              }
            }
            // _calculateTotals(data);
            return RefreshIndicator(
              onRefresh: _refreshData,
              child: Column(
                children: [
                  Expanded(
                    child: _buildProductList(data),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        isSummaryExpanded = !isSummaryExpanded;
                      });
                    },
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: 600),
                      curve: Curves.linear,
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                      height: isSummaryExpanded ?80.h:350.h,
                      width: MediaQuery.of(context).size.width,
                      decoration: BoxDecoration(
                        color: AppColors.cardDark,
                        borderRadius: BorderRadius.horizontal(
                          left: Radius.circular(20.r),
                          right: Radius.circular(20.r),
                        ),
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            Transform.rotate(
                                angle: isSummaryExpanded ? -190 : 190,
                                child: Icon(Icons.double_arrow)),
                            Text("Kirim summasi", style: AppStyle.medium(Colors.black)),
                            _buildSummaryRow("So'm", "${priceFormat(priceSummaUzs)} so'm", AppColors.green),
                            Divider(),
                            _buildSummaryRow("Valyuta", "${priceFormat(priceSummaUsd)} \$", AppColors.green),
                            Text("Mahsulot summasi", style: AppStyle.medium(Colors.black)),
                            if (!isSummaryExpanded) ...[
                              Divider(),
                              _buildSummaryRow("So'm", "${priceFormat(totalPriceUzs)} so'm", AppColors.green),
                              Divider(),
                              _buildSummaryRow("Valyuta", "${priceFormat(totalPriceUsd)} \$", AppColors.green),
                              Text("Mahsulot qoldiq", style: AppStyle.medium(Colors.black)),
                              Divider(),
                              _buildSummaryRow("Mahsulot soni", "${priceFormat(productCount)} dona", AppColors.green),
                              Divider(),
                              _buildSummaryRow("Mahsulot turi", "${priceFormat(productType)} xil", AppColors.green),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _calculateTotals(List<WarehouseResult> data) {
    totalPriceUzs = 0;
    priceSummaUzs = 0;
    priceSummaUsd = 0;
    totalPriceUsd = 0;
    productType = 0;
    productCount = 0;

    for (int i =0;i<data.length; i++) {
      productType++;
      productCount += data[i].osoni;
      typeIndex == data[i].idTip ? priceSummaUzs += data[i].narhi*data[i].osoni:priceSummaUsd += data[i].narhiS*data[i].osoni;
      typeIndex == data[i].idTip ? priceSummaUsd += data[i].narhiS*data[i].osoni:priceSummaUzs += data[i].narhi*data[i].osoni;
      switch (idPrice) {
        case 0:
          totalPriceUzs += data[i].osoni * data[i].snarhi;
          totalPriceUsd += data[i].osoni * data[i].snarhiS;
          break;
        case 1:
          totalPriceUzs += data[i].osoni * data[i].snarhi1;
          totalPriceUsd += data[i].osoni * data[i].snarhi1S;
          break;
        case 2:
          totalPriceUzs += data[i].osoni * data[i].snarhi2;
          totalPriceUsd += data[i].osoni * data[i].snarhi2S;
          break;
      }
    }
  }

  Future<void> _refreshData() async {
    await warehouseBloc.clearWarehouse(CacheService.getidSkl());
  }

  Widget _buildProductList(List<WarehouseResult> data) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isWideScreen = constraints.maxWidth > 500;
        return ListView.builder(
          padding: EdgeInsets.only(bottom: 100.h, top: 16.h),
          itemCount: data.length+1,
          itemBuilder: (ctx, index) {
            if (index ==0) {
              return SizedBox();
            }
            else{
              return WarehouseCard(
              data: data[index-1],
              idPrice: idPrice,
              typeIndex: typeIndex,
              priceType: priceType,
              warehouse: true,
              );
            }
          },
        );
      },
    );
  }

  Widget _buildSummaryRow(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppStyle.caption(Colors.black)),
        Text(value, style: AppStyle.medium(color)),
      ],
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
      builder: (context) {
        warehouseTypeBloc.getAllWarehouseType();
        return SizedBox(
          height: 700.h,
          width: MediaQuery.of(context).size.width,
          child: Column(
            children: [
              Expanded(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Narxi boyicha filter',
                        style: TextStyle(fontSize: 18.h, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 16.h),
                      _buildPriceFilterTabBar(),
                      SizedBox(height: 16.h),
                      Text(
                        "Mahsulot turi bo'yicha filter",
                        style: TextStyle(fontSize: 18.h, fontWeight: FontWeight.bold),
                      ),
                      Expanded(
                        child: _buildProductTypeFilter(),
                      ),
                      Text(
                        "Brand turi bo'yicha filter",
                        style: TextStyle(fontSize: 18.h, fontWeight: FontWeight.bold),
                      ),
                      Expanded(
                        child: _buildBrandTypeFilter(),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 34.h),
            ],
          ),
        );
      },
    );
  }
  Widget _buildPriceFilterTabBar() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Colors.black.withOpacity(0.3),
      ),
      child: TabBar(
        onTap: (index) {
          setState(() => idPrice = index);
        },
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: AppColors.green,
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        indicatorColor: AppColors.green,
        labelColor: Colors.black,
        dividerColor: Colors.transparent,
        controller: _tabController,
        tabs: const [
          Tab(text: "1 - Narx"),
          Tab(text: "2 - Narx"),
          Tab(text: "3 - Narx"),
        ],
      ),
    );
  }

  Widget _buildProductTypeFilter() {
    return StreamBuilder<List<AllResult>>(
      stream: warehouseTypeBloc.getWareHouseTypeStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();

        var data = snapshot.data!;
        return Column(
          children: [
            ListTile(
              onTap: () {
                setState(() => typeIndex = -1);
                Navigator.pop(context);
              },
              title: Text("Barchasi"),
              trailing: Icon(Icons.radio_button_checked_sharp, color: typeIndex == -1 ? AppColors.green : Colors.grey),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: data.length,
                itemBuilder: (ctx, index) {
                  return ListTile(
                    onTap: () {
                      setState(() => typeIndex = data[index].id);
                      Navigator.pop(context);
                    },
                    title: Text(data[index].name),
                    trailing: Icon(Icons.radio_button_checked_sharp, color: typeIndex == data[index].id ? AppColors.green : Colors.grey),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
  Widget _buildBrandTypeFilter() {
    return StreamBuilder<List<AllResult>>(
      stream: allBloc.getAllStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          allBloc.getFrimaAll();
          return const SizedBox();
        }
        var data = snapshot.data!;
        return Column(
          children: [
            ListTile(
              onTap: () {
                setState(() => typeIndex = -1);
                Navigator.pop(context);
              },
              title: Text("Barchasi"),
              trailing: Icon(Icons.radio_button_checked_sharp, color: typeIndex == -1 ? AppColors.green : Colors.grey),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: data.length,
                itemBuilder: (ctx, index) {
                  return ListTile(
                    onTap: () {
                      setState(() => typeIndex = data[index].id);
                      Navigator.pop(context);
                    },
                    title: Text(data[index].name),
                    trailing: Icon(Icons.radio_button_checked_sharp, color: typeIndex == data[index].id ? AppColors.green : Colors.grey),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}