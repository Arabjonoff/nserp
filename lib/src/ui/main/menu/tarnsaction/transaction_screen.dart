import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nserp/main.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/cart/cart_bloc.dart';
import 'package:nserp/src/bloc/transaction/transaction_bloc.dart';
import 'package:nserp/src/dialog/bottom_dialog.dart';
import 'package:nserp/src/dialog/center_dialog.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/cart/cart_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/model/order/order_model.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/ui/main/menu/tarnsaction/transaction_doc_screen.dart';
import 'package:nserp/src/ui/main/menu/tarnsaction/transaction_update.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/widget/button_widget.dart';

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({super.key});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> with TickerProviderStateMixin {
  DateTime _selectedDate = DateTime.now();
  final Repository _repository = Repository();
  @override
  void initState() {
    transactionBloc.getAllTransaction(_selectedDate.year, _selectedDate.month, CacheService.getidSkl());
    _fetchTransactionsForDate(_selectedDate);
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("O'tkazmalar"),
        actions: [
          IconButton(onPressed: (){
            _selectDate(context);
          }, icon: Icon(Icons.calendar_month_outlined,color: AppColors.green,))
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async{
                transactionBloc.getAllTransaction(_selectedDate.year, _selectedDate.month, CacheService.getidSkl());
              },
              child: StreamBuilder<List<OrderResult>>(
                stream: transactionBloc.getTransactionStream,
                builder: (context, snapshot) {
                  if(snapshot.hasData){
                    var data = snapshot.data!;
                    return ListView.builder(
                      itemCount:data.length ,
                        itemBuilder: (context,index){
                        if(data[index].sana == DateTime(_selectedDate.year,_selectedDate.month,_selectedDate.day)){
                          return Card(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(8.spMin),
                              onTap: (){
                                showCupertinoModalPopup(context: context, builder: (ctx){
                                  return CupertinoActionSheet(
                                    title: Text("Hujjat № ${data[index].ndoc}", style: AppStyle.medium(Colors.grey)),
                                    actions: [
                                      CupertinoActionSheetAction(
                                        onPressed: () {
                                          if(data[index].pr ==1){

                                          }else{
                                            CacheService.saveNdoc(data[index].id.toString());
                                            Navigator.push(context, MaterialPageRoute(builder: (ctx){
                                              data[index].sklPerTov.forEach((element) async => await cartBloc.saveCartTransaction(CartModel.fromJson(element.toJson()),element.soni));
                                              return TransactionUpdateScreen();
                                            }));
                                          }
                                        }, child: Text("Tahrirlash", style: AppStyle.medium(Colors.black)),
                                      ),
                                      CupertinoActionSheetAction(onPressed: () async{
                                        HttpResult res = await _repository.lockWarehouse(data[index].id, 1);
                                        if(res.result["status"] == true){
                                          ToastDialog.showSuccessToast(context, res.result["message"]);
                                          transactionBloc.getAllTransaction(_selectedDate.year, _selectedDate.month, CacheService.getidSkl());
                                          Navigator.pop(context);
                                        }else{
                                          ToastDialog.showErrorToast(context, res.result["message"],res.code);
                                        }
                                      }, child: Text("Quluflash", style: AppStyle.medium(Colors.black)),),
                                      CupertinoActionSheetAction(onPressed: () async{
                                        HttpResult res = await _repository.lockWarehouse(data[index].id, 0);
                                        if(res.result["status"] == true){
                                          ToastDialog.showSuccessToast(context, res.result["message"]);
                                          transactionBloc.getAllTransaction(_selectedDate.year, _selectedDate.month, CacheService.getidSkl());
                                          Navigator.pop(context);
                                        }else{
                                          ToastDialog.showErrorToast(context, res.result["message"],res.code);
                                        }
                                      }, child: Text("Qulufdan ochish", style: AppStyle.medium(Colors.black)),),
                                      CupertinoActionSheetAction(onPressed: (){
                                        CenterDialog.showDeleteDialog(context, ()async{
                                          HttpResult res = await _repository.deleteWarehouseTransfer(data[index].id);
                                          if(res.result["status"]){
                                            ToastDialog.showSuccessToast(context, res.result["message"]);
                                            transactionBloc.getAllTransaction(_selectedDate.year, _selectedDate.month, CacheService.getidSkl());
                                            Navigator.pop(context);
                                            Navigator.pop(context);
                                          }else{
                                            ToastDialog.showErrorToast(context, res.result["message"],res.code);
                                          }
                                        }, false);
                                      }, child: Text("O'chirish", style: AppStyle.medium(Colors.red)),),
                                    ],
                                    cancelButton: CupertinoActionSheetAction(onPressed: () {  }, child: Text("Yopish", style: AppStyle.medium(Colors.black)),),
                                  );
                                });
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 16.spMin,vertical: 8.spMin),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8.spMin),
                                ),
                                child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          data[index].pr ==1?Icon(Icons.lock_outline,color: Colors.red,):Text("#${data[index].ndoc}",style: AppStyle.heading3(Colors.black),),
                                          Text(data[index].vaqt.toString().substring(0,16),style: AppStyle.caption(Colors.grey),),
                                        ],
                                      ),
                                      SizedBox(height: 8.spMin,),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(CacheService.getIdSklName(),style: AppStyle.medium(Colors.black),),
                                          Text(data[index].clientTarget,style: AppStyle.medium(Colors.black),),
                                        ],
                                      ),
                                      SizedBox(height: 8.spMin,),
                                      Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text("Jami (UZS)",style: AppStyle.bodyTexBold(Colors.black),),
                                            Text("${priceFormat(data[index].sm)} UZS",style: AppStyle.medium(Colors.black),),
                                          ]
                                      ),
                                      SizedBox(height: 8.spMin,),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text("Jami (USD)",style: AppStyle.bodyTexBold(Colors.black),),
                                          Text("${priceFormat(data[index].smS)} USD",style: AppStyle.medium(Colors.black),),
                                        ],
                                      )
                                    ]
                                ),
                              ),
                            ),
                          );
                        }else{
                          return SizedBox();
                        }
                    });
                  }else{
                    return Center(child: CircularProgressIndicator());
                  }
                }
              ),
            ),
          ),
          ButtonWidget(text: "Yangi qo'shish", onTap: (){
            BottomDialog.showBottomDialog(context, TransactionDocScreen(), this, 600.spMin);
          }),
          SizedBox(height: 34.spMin,)
        ],
      ),
    );
  }

  void _fetchTransactionsForDate(DateTime date) {
    transactionBloc.getAllTransaction(date.year, date.month, CacheService.getidSkl());
  }
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      // Fetch transactions for the newly selected date
      _fetchTransactionsForDate(_selectedDate);
    }
  }
}
