import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nserp/main.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/cart/cart_bloc.dart';
import 'package:nserp/src/bloc/transaction/transaction_bloc.dart';
import 'package:nserp/src/bloc/warehouse/warehouse_bloc.dart';
import 'package:nserp/src/model/warehouse/warehouse_model.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/theme/app_theme.dart';
import 'package:nserp/src/ui/main/menu/tarnsaction/cart/tarnsaction_cart.dart';
import 'package:nserp/src/ui/main/menu/tarnsaction/cart/transaction_detail_screen.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:provider/provider.dart';


class TransactionUpdateScreen extends StatefulWidget {
  const TransactionUpdateScreen({super.key});

  @override
  State<TransactionUpdateScreen> createState() => _TransactionUpdateScreenState();
}

class _TransactionUpdateScreenState extends State<TransactionUpdateScreen> {
  final _sheet = GlobalKey();
  final _controller = DraggableScrollableController();
  final Repository _repository = Repository();
  final DateTime _selectedDate = DateTime.now();
  @override
  void initState() {
    warehouseBloc.getAllWarehouse(CacheService.getidSkl(), '', false);
    super.initState();
  }
  @override
  void dispose() {
    cartBloc.clearCart();
    transactionBloc.getAllTransaction(_selectedDate.year, _selectedDate.month, CacheService.getidSkl());
    warehouseBloc.clearWarehouse(CacheService.getidSkl());
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    ThemeProvider provider = Provider.of(context);
    return Scaffold(
        appBar: AppBar(
          title:  Text(CacheService.getIdSklName()),
          centerTitle: true,
        ),
        body: Stack(
          children: [
            StreamBuilder<List<WarehouseResult>>(
                stream: warehouseBloc.getWareHouseStream,
                builder: (context, snapshot) {
                  if(snapshot.hasData){
                    var data = snapshot.data!;
                    return ListView.builder(
                        padding: EdgeInsets.only(bottom: 160.spMin),
                        itemCount: data.length,
                        itemBuilder: (ctx,index){
                          return buildCard(provider, data[index]);
                        });
                  }else{
                    return const Center(child: CircularProgressIndicator());
                  }
                }
            ),
            _buildCartSheet()
          ],
        )
    );
  }
  Widget buildCard(ThemeProvider provider,WarehouseResult data) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: GestureDetector(
        onTap: (){
          num price =0,priceType = 0;
          if(data.snarhi != 0){
            price = data.snarhi;
            priceType = 0;
          }else{
            price = data.snarhiS;
            priceType = 1;
          }
          Navigator.push(context, MaterialPageRoute(builder: (builder){
            return TransactionDetailScreen(data: data, price: price, priceType: priceType.toInt(), idPrice: 0,);
          }));
        },
        child: Card(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.spMin, vertical: 4.spMin),
            width: MediaQuery.of(context).size.width,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(15)),
            child: Row(
              children: [
                Container(
                  margin: EdgeInsets.only(right: 8.r),
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CachedNetworkImage(
                      fit: BoxFit.cover,
                      imageUrl: "${CacheService.getBaseUrl()}images/${CacheService.getDb()}/${data.photo}",
                      placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                      errorWidget: (context, url, error) => const Icon(Icons.image),
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data.name,
                        style: AppStyle.medium(provider.themeMode().textColor),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Miqdori:", style: AppStyle.caption(Colors.grey)),
                          Text(
                            priceFormat(data.osoni),
                            style: AppStyle.caption(provider.themeMode().textColor),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Narxi:", style: AppStyle.caption(Colors.grey)),
                          priceCheck(0, data),
                        ],
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
  Widget priceCheck(idPrice, data,) {
    switch (idPrice) {
      case 0:
        return Text(
          data.snarhi != 0
              ? "${priceFormat(data.snarhi)} so'm"
              : "${priceFormat(data.snarhiS)} \$",
          style: AppStyle.medium(AppColors.green),
        );
      case 1:
        return Text(
          data.snarhi1 != 0
              ? "${priceFormat(data.snarhi1)} so'm"
              : "${priceFormat(data.snarhi1S)} \$",
          style: AppStyle.medium(AppColors.green),
        );
      case 2:
        return Text(
          data.snarhi2 != 0
              ? "${priceFormat(data.snarhi2)} so'm"
              : "${priceFormat(data.snarhi2S)} \$",
          style: AppStyle.medium(AppColors.green),
        );
      default:
        return const Text("");
    }
  }
  Widget _buildCartSheet() {
    return DraggableScrollableSheet(
      controller: _controller,
      initialChildSize: 0.2,
      minChildSize: 0.15,
      maxChildSize: 1,
      builder: (context, scrollController) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: TransactionCartScreen(scrollController: scrollController),
        );
      },
    );
  }


}
