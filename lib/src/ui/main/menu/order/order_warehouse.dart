import 'package:barcode_scan2/barcode_scan2.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/barcode/barcode_bloc.dart';
import 'package:nserp/src/bloc/cart/cart_bloc.dart';
import 'package:nserp/src/bloc/order/order_bloc.dart';
import 'package:nserp/src/bloc/warehouse/warehouse_bloc.dart';
import 'package:nserp/src/bloc/warehouse/warehouse_type_bloc.dart';
import 'package:nserp/src/dialog/bottom_dialog.dart';
import 'package:nserp/src/model/all_model.dart';
import 'package:nserp/src/model/barcode/barcode_model.dart';
import 'package:nserp/src/model/warehouse/warehouse_model.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_theme.dart';
import 'package:nserp/src/ui/main/menu/order/cart_screen.dart';
import 'package:nserp/src/ui/main/menu/warehouse/warehouse_detail.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/widget/textfield_widget.dart';
import 'package:nserp/src/widget/warehouse_card.dart';
import 'package:provider/provider.dart';

class OrderWarehouseScreen extends StatefulWidget {
  const OrderWarehouseScreen({super.key});

  @override
  State<OrderWarehouseScreen> createState() => _OrderWarehouseScreenState();
}

class _OrderWarehouseScreenState extends State<OrderWarehouseScreen>
    with TickerProviderStateMixin {
  late final TabController _tabController;
  final Repository _repository = Repository();
  final DraggableScrollableController _sheetController = DraggableScrollableController();

  int _selectedPriceTypeIndex = 0;
  int _selectedProductTypeIndex = -1;
  num _productPrice = 0;
  int _priceCurrencyType = 0;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  @override
  void dispose() {
    orderBloc.getAllOrder(DateFormat("yyyy-MM-dd").format(DateTime.now()), DateFormat("yyyy-MM-dd").format(DateTime.now()), CacheService.getidSkl());
    _tabController.dispose();
    _sheetController.dispose();
    super.dispose();
  }

  void _initializeData() {
    _selectedPriceTypeIndex = CacheService.getidNarh() == -1 ? 0 : CacheService.getidNarh();
    _tabController = TabController(length: 3, vsync: this, initialIndex: _selectedPriceTypeIndex);

    barcodeProductBloc.getBarcodeAll();
    warehouseBloc.getAllWarehouse(CacheService.getidSkl(), '', false);
    warehouseTypeBloc.getAllWarehouseType();
    cartBloc.getAllCart('');
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final textColor = themeProvider.themeMode().textColor;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: _buildAppBar(textColor),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.green,
        onPressed: (){},
      child:  _buildIconButton(
        icon: Icons.qr_code_scanner_outlined,
        onPressed: _handleBarcodeScan,
      ),),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  AppBar _buildAppBar(Color textColor) {
    return AppBar(
      title: CupertinoSearchTextField(
        onChanged: _onSearchTextChanged,
        style: TextStyle(color: textColor),
        placeholder: "Qidiruv...",
      ),
      actions: [
        _buildIconButton(
          icon: Icons.filter_list_alt,
          onPressed: _showFilterBottomSheet,
        ),
      ],
    );
  }

  Widget _buildIconButton({required IconData icon, required VoidCallback onPressed}) {
    return Card(
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: AppColors.green),
      ),
    );
  }

  Widget _buildBody() {
    return Stack(
      children: [
        _buildWarehouseList(),
        _buildCartSheet(),
      ],
    );
  }

  Widget _buildWarehouseList() {
    return Scrollbar(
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

          return RefreshIndicator(
            onRefresh: _refreshData,
            child: ListView.builder(
              padding: EdgeInsets.only(bottom: 100.h, top: 16.h),
              itemCount: snapshot.data!.length,
              itemBuilder: (ctx, index) {
                final item = snapshot.data![index];
                if (item.osoni < 0) return const SizedBox();
                return WarehouseCard(
                  data: item,
                  isButton: true,
                  isLoad: true,
                  idPrice: _selectedPriceTypeIndex,
                  typeIndex: _selectedProductTypeIndex,
                  priceType: _priceCurrencyType,
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildCartSheet() {
    return DraggableScrollableSheet(
      controller: _sheetController,
      initialChildSize: 0.2,
      minChildSize: 0.15,
      maxChildSize: 1,
      builder: (context, scrollController) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: CartScreen(scrollController: scrollController),
        );
      },
    );
  }

  Future<void> _refreshData() async {
    warehouseBloc.clearWarehouse(CacheService.getidSkl());
    barcodeProductBloc.clearBarcode();
  }

  void _onSearchTextChanged(String query) {
    warehouseBloc.getAllWarehouse(CacheService.getidSkl(), query, true);
  }

  Future<void> _handleBarcodeScan() async {
    try {
      final barcodeBase = await _repository.getBarcodeBase();
      final warehouseBase = await _repository.getWarehouseBase('');
      final scanResult = await BarcodeScanner.scan();

      for (final barcode in barcodeBase) {
        if (barcode.shtr == scanResult.rawContent) {
          for (final warehouse in warehouseBase) {
            if (barcode.idSkl2 == warehouse.idSkl2) {
              _calculateProductPrice(warehouse);
              _showProductDetails(warehouse);
              break;
            }
          }
        }
      }
    } catch (e) {
      print("Barcode skanerlashda xato: $e");
    }
  }

  void _calculateProductPrice(WarehouseResult warehouse) {
    _productPrice = 0;
    _priceCurrencyType = 0;

    switch (_selectedPriceTypeIndex) {
      case 0:
        _productPrice = warehouse.snarhiS != 0 ? warehouse.snarhiS : warehouse.snarhi;
        _priceCurrencyType = warehouse.snarhiS != 0 ? 1 : 0;
        break;
      case 1:
        _productPrice = warehouse.snarhi1S != 0 ? warehouse.snarhi1S : warehouse.snarhi1;
        _priceCurrencyType = warehouse.snarhi1S != 0 ? 1 : 0;
        break;
      case 2:
        _productPrice = warehouse.snarhi2S != 0 ? warehouse.snarhi2S : warehouse.snarhi2;
        _priceCurrencyType = warehouse.snarhi2S != 0 ? 1 : 0;
        break;
    }
  }

  void _showProductDetails(WarehouseResult warehouse) {
    BottomDialog.showBottomDialog(
      context,
      WarehouseDetailScreen(
        data: warehouse,
        price: _productPrice,
        priceType: _priceCurrencyType,
        idPrice: _selectedPriceTypeIndex,
      ),
      this,
      MediaQuery.of(context).size.height,
    );
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        warehouseTypeBloc.getAllWarehouseType();
        return _buildFilterSheetContent();
      },
    );
  }

  Widget _buildFilterSheetContent() {
    return SizedBox(
      height: 570.h,
      width: MediaQuery.of(context).size.width,
      child: Column(
        children: [
          _buildSheetHandle(),
          Expanded(
            child: Card(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPriceFilterSection(),
                    SizedBox(height: 16.h),
                    _buildProductTypeFilterSection(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSheetHandle() {
    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      width: 133.w,
      height: 5.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Colors.grey,
      ),
    );
  }

  Widget _buildPriceFilterSection() {
    return Column(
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
            onTap: (index) {
              setState(() => _selectedPriceTypeIndex = index);
            },
            indicatorSize: TabBarIndicatorSize.tab,
            indicatorColor: AppColors.green,
            controller: _tabController,
            unselectedLabelColor: Colors.grey,
            labelColor: Colors.white,
            tabs: const [
              Tab(text: "1 - Narx"),
              Tab(text: "2 - Narx"),
              Tab(text: "3 - Narx"),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProductTypeFilterSection() {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Mahsulot turi bo'yicha filter",
            style: TextStyle(fontSize: 18.w, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16.h),
          Expanded(
            child: StreamBuilder<List<AllResult>>(
              stream: warehouseTypeBloc.getWareHouseTypeStream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final data = snapshot.data!;
                return ListView(
                  children: [
                    _buildProductTypeTile("Barchasi", -1),
                    ...data.map((item) => _buildProductTypeTile(item.name, item.id)).toList(),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductTypeTile(String title, int index) {
    return ListTile(
      onTap: () {
        setState(() => _selectedProductTypeIndex = index);
        Navigator.pop(context);
      },
      title: Text(title),
      trailing: Icon(
        Icons.radio_button_checked_sharp,
        color: _selectedProductTypeIndex == index ? AppColors.green : Colors.grey,
      ),
    );
  }
}