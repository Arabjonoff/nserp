import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nserp/src/bloc/revision/cart_revision_bloc.dart';
import 'package:nserp/src/bloc/warehouse/warehouse_bloc.dart';
import 'package:nserp/src/model/warehouse/warehouse_model.dart';
import 'package:nserp/src/ui/main/menu/revision/revision_cart_screen.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/widget/revision_card.dart';

class RevisionProductsScreen extends StatefulWidget {
  final String ndoc;
  final int id;
  const RevisionProductsScreen({super.key, this.ndoc='999',  this.id =0});

  @override
  State<RevisionProductsScreen> createState() => _RevisionProductsScreenState();
}

class _RevisionProductsScreenState extends State<RevisionProductsScreen> {
  final DraggableScrollableController _sheetController = DraggableScrollableController();
  @override
  void initState() {
    warehouseBloc.getAllWarehouse(CacheService.getidSkl(),'',false);
    super.initState();
  }
  @override
  void dispose() {
    _sheetController.dispose();
    revisionCartBloc.clearRevision();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Revizya"),
      ),
      body: Stack(
        children: [
          StreamBuilder<List<WarehouseResult>>(
              stream: warehouseBloc.getWareHouseStream,
              builder: (context, snapshot) {
                if(snapshot.hasData){
                  var data = snapshot.data!;
                  return ListView.builder(
                      padding: EdgeInsets.only(bottom: 120.h),
                      itemCount: data.length,
                      itemBuilder: (context, index){
                        return RevisionCard(
                          data: data[index],
                          idPrice: 0,
                          typeIndex: 0,
                          priceType: 0,);
                      }
                  );
                }else{
                  return Center(child: CircularProgressIndicator());
                }
              }
          ),
          DraggableScrollableSheet(
            controller: _sheetController,
            initialChildSize: 0.2,
            minChildSize: 0.15,
            maxChildSize: 1,
            builder: (context, scrollController) {
              return ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                child: RevisionCartScreen(scrollController: scrollController,ndoc: widget.ndoc,id: widget.id,),
              );
            },
          )
        ],
      ),
    );
  }
}
