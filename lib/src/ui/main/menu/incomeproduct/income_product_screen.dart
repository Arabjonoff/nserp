import 'package:barcode_scan2/barcode_scan2.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nserp/main.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/all_bloc.dart';
import 'package:nserp/src/bloc/incomeproduct/get_income_bloc.dart';
import 'package:nserp/src/bloc/product_bloc.dart';
import 'package:nserp/src/dialog/bottom_dialog.dart';
import 'package:nserp/src/dialog/center_dialog.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/model/incomeproductmodel/income_model.dart';
import 'package:nserp/src/model/product/product_model.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/theme/app_theme.dart';
import 'package:nserp/src/ui/main/menu/incomeproduct/income_add_screen.dart';
import 'package:nserp/src/ui/main/menu/incomeproduct/income_update_screen.dart';
import 'package:nserp/src/ui/main/menu/product/add_product_screen.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:provider/provider.dart';

import '../../../../bloc/cartincome/income_cart_bloc.dart';

class IncomeProductScreen extends StatefulWidget {
  const IncomeProductScreen({super.key});

  @override
  State<IncomeProductScreen> createState() => _IncomeProductScreenState();
}

class _IncomeProductScreenState extends State<IncomeProductScreen> with TickerProviderStateMixin{
  final Repository _repository = Repository();
  bool isSort = false;
  List<ProductResult> products = [];
  bool isSearch = false;
  void _sortProducts() {
    if (isSort) {
      products.sort((a, b) => a.name.compareTo(b.name));
    } else {
      products.sort((a, b) => a.id.compareTo(b.id));
    }
  }

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }
  @override
  void dispose() {
    cartIncome.clearIncomeCart();
    incomeBloc.getAllIncome(context,DateTime.now().year, DateTime.now().month, CacheService.getidSkl());
    super.dispose();
  }

  void _loadProducts({String query = '', bool isSearch = false}) {
    productBloc.getProductAll(query, isSearch);
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ThemeProvider>(context);
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: isSearch?CupertinoSearchTextField(
          onChanged: (i) {
            _loadProducts(query: i, isSearch: true);
          },
          placeholder: "Qidiruv...",
          style: AppStyle.small(provider.themeMode().textColor),
        ):Text("Mahsulotlar",style: AppStyle.heading3(provider.themeMode().textColor),),
        actions: [
          isSearch?SizedBox():Card(
            child: IconButton(onPressed: (){
              Navigator.push(context, MaterialPageRoute(builder: (context){
                return AddProductScreen();
              }));
            }, icon: Icon(Icons.add_shopping_cart_sharp,color: AppColors.green,)),
          ),
          Card(
            child: IconButton(
              onPressed: () async{
                setState(() {
                  isSearch = !isSearch;
                });
                if(isSearch==false){
                  _loadProducts(query: '', isSearch: false);
                }
              },
              icon:  Icon(isSearch?Icons.clear:Icons.search,color: AppColors.green,),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(40.h),
          child:SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                SizedBox(width: 16.w,),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      isSort = !isSort;
                      _sortProducts();
                    });
                  },
                  child: Container(
                    padding:
                    EdgeInsets.symmetric(horizontal: 16.w, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSort
                          ? AppColors.green
                          : provider.themeMode().cardColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "A-Z",
                      style: AppStyle.caption(provider.themeMode().textColor),
                    ),
                  ),
                ),
                SizedBox(width: 8.w,),
                _buildFilterButton("Mahsulot turi", provider, Icons.keyboard_arrow_down_sharp,(){
                  // allBloc.getProductAll();
                  BottomDialog.showBottomProductFilterDialog(context,"turi");
                }),
                SizedBox(width: 8.w,),
                _buildFilterButton("O'lchov birligi", provider, Icons.keyboard_arrow_down_sharp,(){
                  // allBloc.getzQuantityAll();
                  BottomDialog.showBottomProductFilterDialog(context, "ediz");
                }),
                SizedBox(width: 8.w,),
                _buildFilterButton("Ishlab chiqaruvchi firmasi", provider, Icons.keyboard_arrow_down_sharp,(){
                  allBloc.getFrimaAll();
                  BottomDialog.showBottomProductFilterDialog(context,"firma");
                }),
                SizedBox(width: 8.w,),
                _buildFilterButton("Shtrix raqam ", provider, Icons.keyboard_arrow_down_sharp,()async{
                  var result = await BarcodeScanner.scan(
                      options: ScanOptions(
                        restrictFormat: [BarcodeFormat.code128],
                        useCamera: 0,
                      )
                  );
                }),
                SizedBox(width: 16.w,),
              ],
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          StreamBuilder<List<ProductResult>>(
            stream: productBloc.getProductStream,
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                products = snapshot.data!;
                return ListView.builder(
                  padding: EdgeInsets.only(bottom: 200,top: 12.h),
                  itemCount: products.length,
                  itemBuilder: (context, index) => _buildProductCard(products[index], provider),
                );
              } else {
                return const Center(child: CircularProgressIndicator());
              }
            },
          ),
          DraggableScrollableSheet(
            initialChildSize: 0.3,
            minChildSize: 0.15,
            maxChildSize: 0.9,
            builder: (context, scrollController) {
              return Column(
                children: [
                  Container(
                    margin: EdgeInsets.only(top: 5, bottom: 5),
                    height: 5,
                    width: 100,
                    color: Colors.grey,
                  ),
                  Expanded(
                    child: Card(
                      elevation: 100,
                      child: StreamBuilder<List<IncomeAddModelProduct>>(
                        stream: cartIncome.getIncomeStream,
                        builder: (context, snapshot) {
                          if (snapshot.hasData) {
                            var data = snapshot.data!;
                            double totalAmountUsd = data.fold(0, (sum, item) => sum + item.soni * item.narhiS);
                            double totalAmount = data.fold(0, (sum, item) => sum + item.soni * item.narhi);
                            return ListView.builder(
                              itemCount: data.length + 1,
                              controller: scrollController,
                              itemBuilder: (context, index) {
                                if (index == 0) {
                                  return _buildSummary(data, totalAmount, totalAmountUsd);
                                } else {
                                  return _buildIncomeItem(data[index - 1]);
                                }
                              },
                            );
                          } else {
                            cartIncome.getIncomeCart();
                            return ListView(controller: scrollController);
                          }
                        },
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSummary(List<IncomeAddModelProduct> data, double totalAmount, double totalAmountUsd) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      height: 80.h,
      width: double.infinity,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Tovar turi", style: AppStyle.bodyTexBold(Colors.grey)),
              Text("${data.length} dona", style: AppStyle.bodyTexBold(Colors.black)),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Kirim narxi so'm", style: AppStyle.bodyTexBold(Colors.grey)),
              Text("${priceFormat(totalAmount)} so'm", style: AppStyle.bodyTexBold(Colors.black)),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Kirim narxi \$", style: AppStyle.bodyTexBold(Colors.grey)),
              Text("${totalAmountUsd} \$", style: AppStyle.bodyTexBold(Colors.black)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIncomeItem(IncomeAddModelProduct item) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (ctx) => IncomeUpdateScreen(product: item))),
      child: Card(
        color: AppColors.cardDark,
        child: SizedBox(
          height: 100.h,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
                child: Text(item.name, maxLines: 1, style: AppStyle.bodyTexBold(Colors.black)),
              ),
              if (item.snarhi == 0)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text("${priceFormat(item.snarhiS)} x ${priceFormat(item.soni)} = ${priceFormat(item.soni * item.snarhiS)} \$", style: AppStyle.bodyTex(AppColors.green)),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text("${priceFormat(item.snarhi)} x ${priceFormat(item.soni)} = ${priceFormat(item.soni * item.snarhi)} so'm", style: AppStyle.bodyTex(AppColors.green)),
                ),
              Spacer(),
              Align(
                alignment: Alignment.bottomRight,
                child: Container(
                  width: 170,
                  height: 30,
                  decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.2),
                      borderRadius: BorderRadius.only(topLeft: Radius.circular(10), bottomRight: Radius.circular(10))
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onLongPress: () => cartIncome.deleteIncomeCart(item.id),
                        onTap: () async{
                          if(item.soni==1){
                            cartIncome.deleteIncomeCart(item.id);
                            cartIncome.deleteIncomeSklPr(item.id, item.idSklPr, item.idSkl2);
                          }else{
                          _updateItemQuantity(item, -1);}
                        },
                        child: Container(
                          decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.3),
                              borderRadius: BorderRadius.only(topLeft: Radius.circular(10))
                          ),
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          height: double.infinity,
                          child: Icon(Icons.remove_circle_outline),
                        ),
                      ),
                      Expanded(child: Center(child: Text(priceFormat(item.soni), style: AppStyle.bodyTex(Colors.black)))),
                      GestureDetector(
                        onTap: () async => _updateItemQuantity(item, 1),
                        child: Container(
                          decoration: BoxDecoration(
                              color: AppColors.green.withOpacity(0.3),
                              borderRadius: BorderRadius.only(bottomRight: Radius.circular(10))
                          ),
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          height: double.infinity,
                          child: Icon(Icons.add_circle_outline),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _updateItemQuantity(IncomeAddModelProduct item, int delta) async {
    CenterDialog.showLoadingDialog(context);
    item.soni += delta;
    HttpResult result = await _repository.updateIncomeSklPr(item.toJsonUpd());
    if (result.result['status']) {
      Navigator.pop(context);
      ToastDialog.showSuccessToast(context, "Tovar yangilandi");
      cartIncome.updateIncomeCart(item);
      cartIncome.getIncomeCart();
    } else {
      Navigator.pop(context);
      ToastDialog.showErrorToast(context, result.result['message'], 0);
    }
  }

  Widget _buildProductCard(ProductResult product, ThemeProvider provider) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (ctx) => IncomeAddScreen(product: product))),
      child: Card(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          padding: EdgeInsets.symmetric(vertical: 8.h),
          width: double.infinity,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 80.h,
                width: 80.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.grey.shade900,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: CachedNetworkImage(
                    imageUrl: "${CacheService.getBaseUrl()}images/${CacheService.getDb()}/${product.photo}",
                    placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                    errorWidget: (context, url, error) => const Icon(Icons.error),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name, style: AppStyle.medium(provider.themeMode().textColor)),
                    SizedBox(height: 4.h),
                    _buildProductDetail("O'lchov birligi:", product.edizName),
                    _buildProductDetail("Firmasi:", product.firmaName),
                    _buildProductDetail("Minimal soni:", product.msoni.toString()),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductDetail(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppStyle.small(Colors.grey)),
        Text(value, style: AppStyle.small(Colors.grey)),
      ],
    );
  }

  Widget _buildFilterButton(String text, ThemeProvider provider, IconData icon,Function() onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8),
        decoration: BoxDecoration(
          color: provider.themeMode().cardColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            const SizedBox(width: 4),
            Text(
              text,
              style: AppStyle.caption(provider.themeMode().textColor),
            ),
            const SizedBox(width: 4),
            Icon(icon),
          ],
        ),
      ),
    );
  }

}
