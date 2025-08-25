import 'package:barcode_scan2/barcode_scan2.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/all_bloc.dart';
import 'package:nserp/src/bloc/product_bloc.dart';
import 'package:nserp/src/dialog/bottom_dialog.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/model/product/product_model.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/theme/app_theme.dart';
import 'package:nserp/src/ui/main/menu/product/add_product_screen.dart';
import 'package:nserp/src/ui/main/menu/product/norma_add_screen.dart';
import 'package:nserp/src/ui/main/menu/product/update_product_screen.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/widget/button_widget.dart';
import 'package:nserp/src/widget/empty_widget.dart';
import 'package:nserp/src/widget/textfield_widget.dart';
import 'package:provider/provider.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  bool isSort = false;
  bool isSearch = false;
  List<ProductResult> products = [];

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  void _loadProducts({String query = '', bool isSearch = false}) {
    productBloc.getProductAll(query, isSearch);
  }

  void _sortProducts() {
      if (isSort) {
        products.sort((a, b) => a.name.compareTo(b.name));
      } else {
        products.sort((a, b) => a.id.compareTo(b.id));
      }
  }

  TextEditingController controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    ThemeProvider provider = Provider.of(context);
    return Scaffold(
      floatingActionButton: Padding(
        padding: EdgeInsets.only(left: 24.w),
        child: CacheService.getPermissionProduct1()==0?SizedBox():ButtonWidget(
          text: "Qo'shish",
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (ctx) => const AddProductScreen()),
            );
          },
        ),
      ),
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
              ],
            ),
          ),
        ),
      ),
      body: StreamBuilder<List<ProductResult>>(
        stream: productBloc.getProductStream,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            products = snapshot.data!;
            if (isSort) {
              _sortProducts();
            }
            return _buildVerticalList(products, provider);
          } else {
            return const Center(
              child: Card(
                child: Padding(
                  padding: EdgeInsets.all(34.0),
                  child: CircularProgressIndicator.adaptive(),
                ),
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildFilterButton(
      String text, ThemeProvider provider, IconData icon,Function() onTap) {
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

  Widget _buildVerticalList(List<ProductResult> products, ThemeProvider provider) {
    return Scrollbar(
      child: RefreshIndicator(
        onRefresh: ()async{
          productBloc.clearProduct();
        },
        child: products.isEmpty?
        EmptyWidget()
            :ListView.builder(
          padding: EdgeInsets.only(left: 12.0.w, right: 12.0.w, bottom: 84.h, top: 12),
          itemCount: products.length+1,
          itemBuilder: (ctx, index) {
            if(index == 0){
              return Card(
                child: SizedBox(
                  width: double.infinity,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Jami tovar:",style: AppStyle.medium(Colors.white),),
                      Text("${products.length} dona",style: AppStyle.medium(Colors.white),),
                    ],
                  ),
                ),
              );
            }
            return _buildProductCard(products[index-1], provider);
          },
        ),
      ),
    );
  }

  Widget _buildProductCard(ProductResult product, ThemeProvider provider) {
    return GestureDetector(
      onTap: (){
        showCupertinoModalPopup(
          context: context,
          builder: (BuildContext context) => CupertinoActionSheet(
            title: Text(product.name,style: AppStyle.medium(Colors.grey),),
            actions: <Widget>[
              CupertinoActionSheetAction(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (ctx){
                    return NormaAddScreen(product: product,);
                  }));
                }, child: Text("Norma qo'shish"),
              ),
              CupertinoActionSheetAction(
                onPressed: () {
                  Navigator.pop(context);
                  showBottomModalSheets(product);
                }, child: Text("SHTRIX raqam"),
          ),
              CacheService.getPermissionProduct3()==0?SizedBox():CupertinoActionSheetAction(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (ctx){
                    return UpdateProductScreen(data: product,);
                  }));
                }, child: Text("Tahrirlash"),
          ),
              CacheService.getPermissionProduct4()==0?SizedBox():CupertinoActionSheetAction(
                onPressed: () async{
                  await productBloc.deleteProduct(product.name,product.id,product,context);
                  Navigator.pop(context);
                }, child: Text("O'chirish",style: TextStyle(color: Colors.redAccent),),
          ),
            ],
            cancelButton: CupertinoActionSheetAction(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Yopish'),
          ),
          ),
        );
        CupertinoPicker(
          onSelectedItemChanged: (int selectedItem) {
            setState(() {
            });
          },
          itemExtent: 10,
          children:
          List<Widget>.generate(10, (int index) {
            return Center(
              child: Text(
                product.firmaName,
              ),
            );
          }),
        );
      },
      child: Card(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          padding: EdgeInsets.symmetric(vertical: 8.h),
          width: double.infinity,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: (){
                  showDialog(context: context, builder: (builder){
                    return GestureDetector(
                      onTap: (){
                        Navigator.pop(context);
                      },
                      child: CachedNetworkImage(
                        imageUrl: "${CacheService.getBaseUrl()}images/${CacheService.getDb()}/${product.photo}",
                        placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                        errorWidget: (context, url, error) => const Icon(Icons.error),
                        fit: BoxFit.contain,
                      ),
                    );
                  });
                },
                child: Container(
                  height: 80.h,
                  width: 80.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: AppColors.backgroundLight,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: CachedNetworkImage(
                      imageUrl: "${CacheService.getBaseUrl()}images/${CacheService.getDb()}/${product.photo}",
                      placeholder: (context, url) =>
                      const Center(child: CircularProgressIndicator()),
                      errorWidget: (context, url, error) => const Icon(Icons.error),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name,
                        style: AppStyle.medium(provider.themeMode().textColor)),
                    SizedBox(height: 4.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("O'lchov birligi:",
                            style: AppStyle.small(Colors.grey)),
                        Text(product.edizName,
                            style: AppStyle.small(Colors.grey)),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Firmasi:",
                            style: AppStyle.small(Colors.grey)),
                        Text(product.firmaName,
                            style: AppStyle.small(Colors.grey)),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Minimal soni:",
                            style: AppStyle.small(Colors.grey)),
                        Text(product.msoni.toString(),
                            style: AppStyle.small(Colors.grey)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  showBottomModalSheets(ProductResult product){
    showModalBottomSheet(
        isScrollControlled: true,
        context: context, builder: (context){
      return SingleChildScrollView(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: TextFiledWidget(hinText: "Shtrix raqam", controller:controller )),
                Padding(
                  padding: EdgeInsets.only(top: 22.0.h,right: 8),
                  child: Card(
                    color: AppColors.green,
                      child: IconButton(onPressed: ()async{
                        ScanResult result = await BarcodeScanner.scan();
                        if(result.rawContent.isNotEmpty){
                          controller.text = result.rawContent;
                        }
                      }, icon: Icon(Icons.document_scanner_outlined,color: Colors.white,))),
                )
              ],
            ),
            SizedBox(height: 12.h,),
            ButtonWidget(text: "Qo'shish", onTap: ()async{
              Repository repository = Repository();
              HttpResult result = await repository.postBarcode(product.name, controller.text, product.id);
              if(result.result["status"]){
                ToastDialog.showSuccessToast(context, "Shtrix kod kiritildi");
              }else{
                ToastDialog.showErrorToast(context, result.result["message"],0);
              }
              controller.clear();
              Navigator.pop(context);
            }),
            SizedBox(height: 34.h,)
          ]
        ),
      );
    });
  }
}