import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:nserp/main.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/cash/cash_bloc.dart';
import 'package:nserp/src/bloc/client/staff_bloc.dart';
import 'package:nserp/src/dialog/center_dialog.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/cash/cash_model.dart';
import 'package:nserp/src/model/client/staff_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/theme/app_theme.dart';
import 'package:nserp/src/ui/main/menu/cash/cash_add_screen.dart';
import 'package:nserp/src/ui/main/menu/cash/cash_update.dart';
import 'package:provider/provider.dart';

class CashScreen extends StatefulWidget {
  const CashScreen({super.key});

  @override
  State<CashScreen> createState() => _CashScreenState();
}

class _CashScreenState extends State<CashScreen> {
  DateTime date = DateTime.now();
  int staffId = -1,paymentCount = 0;
  double totalPriceValyuta = 0,totalPaymentUzs = 0,totalPaymentUsd = 0,totalPaymentBank = 0,totalPaymentKarta = 0;
  String staffName = "";
  final Repository _repository = Repository();
  @override
  void initState() {
    cashBloc.getCashAll(date,'',false);
    staffBloc.getAllStaff();
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    ThemeProvider provider = Provider.of<ThemeProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: CupertinoSearchTextField(
          style: AppStyle.bodyTex(provider.themeMode().textColor),
          placeholder: "Qidiruv...",
          onChanged: (i)async{
            await cashBloc.getCashAll(date, i,false);
          },
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 8.0.w),
            child: Card(
              child: IconButton(onPressed:  ()async{
                DateTime? selectedDate = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                );
                if (selectedDate != null && mounted) {
                  await cashBloc.cashClear(selectedDate, '',);
                  await cashBloc.getCashAll(date, '',true);
                }
              }, icon: Icon(Icons.calendar_month,color: AppColors.green,)),
            ),
          )
        ],
        bottom: PreferredSize(preferredSize: Size.fromHeight(50.h), child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: SizedBox(
              height: 50,
              child: StreamBuilder<List<StaffResult>>(
                  stream: staffBloc.getStaffStream,
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      var data = snapshot.data!;
                      return ListView.builder(
                          itemCount: data.length + 1,
                          scrollDirection: Axis.horizontal,
                          itemBuilder: (ctx, index) {
                            if (index == 0) {
                              return Card(
                                color: staffId == -1 ? AppColors.green : null,
                                child: TextButton(onPressed: () {
                                  setState(() {
                                    staffId = -1;
                                    staffName = '';
                                  });
                                }, child: Text("Barchasi", style: AppStyle.caption(Colors.white))),
                              );
                            }
                            return Card(
                              color: staffId == data[index - 1].id ? AppColors.green : null,
                              child: TextButton(onPressed: () {
                                staffId = data[index - 1].id;
                                staffName = data[index - 1].name;
                                setState(() {
                                });
                              }, child: Text(data[index - 1].name, style: AppStyle.caption(Colors.black))),
                            );
                          });
                    }
                    return CenterDialog.showLoadingScreen(context);
                  }
              ),
            )
        )),
      ),
      body: Scrollbar(
        child: StreamBuilder<List<PaymentResult>>(
          stream: cashBloc.getCashStream,
          builder: (context, snapshot) {
            if(snapshot.hasData){
              var data = snapshot.data!;
              paymentCount = 0;
              totalPriceValyuta = 0;
              totalPaymentUzs = 0;
              totalPaymentUsd = 0;
              totalPaymentBank = 0;
              totalPaymentKarta = 0;
              for(int i = 0;i<data.length;i++){
                if(data[i].tip == 1){
                  if(data[i].idAgent == staffId || staffId == -1){
                    paymentCount++;
                    if(data[i].tp == 0){
                      totalPaymentUzs += data[i].sm;
                    }
                    else if(data[i].tp == 1){
                      totalPriceValyuta += data[i].sm;
                    }
                    else if(data[i].tp == 2){
                      totalPaymentKarta += data[i].sm;
                    }
                    else if(data[i].tp == 3){
                      totalPaymentBank += data[i].sm;
                    }
                  }
                }
              }
              return RefreshIndicator(
                onRefresh: ()async{
                  await cashBloc.cashClear(date,'');
                },
                child: Column(
                  children: [
                    DottedBorder(
                      color: Colors.grey,
                      strokeWidth: 1,
                      dashPattern: const [8, 8],
                      borderType: BorderType.RRect,
                      radius: const Radius.circular(8),
                      child: ExpansionTile(
                        backgroundColor: AppColors.cardDark,
                        title: Text("Kassa ma'lumotlari",style: AppStyle.medium(Colors.white),),
                        children: [
                          _buildPaymentRow("Agent:", staffName),
                          _buildPaymentRow("Tolovlar soni:", "${paymentCount} dona"),
                          _buildPaymentRow("So'mda:", "${priceFormat(totalPaymentUzs)} so'm"),
                          _buildPaymentRow("Valyuta:", "${priceFormat(totalPriceValyuta)} \$"),
                          _buildPaymentRow("Plastik:", "${priceFormat(totalPaymentKarta)} plastik"),
                          _buildPaymentRow("Bank:", "${priceFormat(totalPaymentBank)} bank"),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: data.length,
                        padding: EdgeInsets.only(bottom: 120.h),
                        itemBuilder: (ctx, index) {
                          if(data[index].tip ==1 && data[index].idAgent == staffId){
                            return Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8.0.w),
                              child: GestureDetector(
                                onTap: (){
                                  showCupertinoModalPopup(
                                    context: context,
                                    builder: (BuildContext context) => CupertinoActionSheet(
                                      cancelButton: CupertinoActionSheetAction(
                                        child: const Text('Orqaga'),
                                        onPressed: () {
                                          Navigator.pop(context,);
                                        },
                                      ),
                                      title: Text(data[index].name,style: AppStyle.medium(Colors.grey),),
                                      actions: <Widget>[
                                        CupertinoActionSheetAction(
                                          child: const Text('Tahrilash'),
                                          onPressed: () {
                                            Navigator.pop(context);
                                            Navigator.push(context, MaterialPageRoute(builder: (ctx){
                                              return CashUpdateScreen(data: data[index],);
                                            }));
                                          },
                                        ),
                                        CupertinoActionSheetAction(
                                          child: const Text("O'chirish",style: TextStyle(color: Colors.red),),
                                          onPressed: () async{
                                            CenterDialog.showDeleteDialog(context, ()async{
                                              Navigator.pop(context,);
                                              HttpResult res = await _repository.deletePayment(data[index].id, data[index].idSana);
                                              Navigator.pop(context,);
                                              if(res.result["status"] == true){
                                                ToastDialog.showSuccessToast(context, res.result["message"],);
                                                cashBloc.cashDelete(date, '', data[index].id);
                                              }else{
                                                ToastDialog.showErrorToast(context, res.result["message"], res.code);
                                              }
                                            }, false);
                                          },
                                        ),
                                      ],
                                    ),
                                  );
                                },
                                child: Card(
                                  child: Container(
                                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                                    width: MediaQuery.of(context).size.width,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          padding: EdgeInsets.symmetric(horizontal: 8.w),
                                          decoration: BoxDecoration(
                                            color: AppColors.green,
                                            borderRadius: const BorderRadius.only(
                                                bottomRight: Radius.circular(5),
                                                bottomLeft: Radius.circular(5)),
                                          ),
                                          child: Text(
                                            data[index].agent,
                                            style: TextStyle(color: Colors.white),
                                          ),
                                        ),
                                        SizedBox(height: 8.h),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                             "${data[index].idToch}-${data[index].name}",
                                              style: AppStyle.medium(
                                                  provider.themeMode().textColor),
                                            ),
                                            Icon(
                                              data[index].idSklRs>0?Icons.file_copy_outlined:Icons.person,
                                              size: 18,
                                              color: Colors.grey,
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 8.h),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text("To'lov", style: AppStyle.caption(Colors.grey),),
                                            payment(data[index])
                                          ],
                                        ),
                                        SizedBox(height: 4.h),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text("Qabul qilindi", style: AppStyle.caption(Colors.grey),),
                                            paymentSm0(data[index])
                                          ],
                                        ),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text("Sana",style: AppStyle.caption(Colors.grey),),
                                            Text(data[index].sana.toString().substring(0,10), style: AppStyle.bodyTex(Colors.grey),),
                                          ],
                                        ),
                                        SizedBox(height: 8.h),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }
                          else if(data[index].tip == 1 && staffId == -1){
                            return Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8.0.w),
                              child: GestureDetector(
                                onTap: (){
                                  showCupertinoModalPopup(
                                    context: context,
                                    builder: (BuildContext context) => CupertinoActionSheet(
                                      cancelButton: CupertinoActionSheetAction(
                                        child: const Text('Orqaga'),
                                        onPressed: () {
                                          Navigator.pop(context,);
                                        },
                                      ),
                                      title: Text(data[index].name,style: AppStyle.medium(Colors.grey),),
                                      actions: <Widget>[
                                        CupertinoActionSheetAction(
                                          child: const Text('Tahrilash'),
                                          onPressed: () {
                                            Navigator.pop(context);
                                            Navigator.push(context, MaterialPageRoute(builder: (ctx){
                                              return CashUpdateScreen(data: data[index],);
                                            }));
                                          },
                                        ),
                                        CupertinoActionSheetAction(
                                          child: const Text("O'chirish",style: TextStyle(color: Colors.red),),
                                          onPressed: () async{
                                            CenterDialog.showDeleteDialog(context, ()async{
                                              Navigator.pop(context,);
                                              HttpResult res = await _repository.deletePayment(data[index].id, data[index].idSana);
                                              Navigator.pop(context,);
                                              if(res.result["status"] == true){
                                                ToastDialog.showSuccessToast(context, res.result["message"],);
                                                cashBloc.cashDelete(date, '', data[index].id);
                                              }else{
                                                ToastDialog.showErrorToast(context, res.result["message"], res.code);
                                              }
                                            }, false);
                                          },
                                        ),
                                      ],
                                    ),
                                  );
                                },
                                child: Card(
                                  child: Container(
                                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                                    width: MediaQuery.of(context).size.width,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          padding: EdgeInsets.symmetric(horizontal: 8.w),
                                          decoration: BoxDecoration(
                                            color: AppColors.green,
                                            borderRadius: const BorderRadius.only(
                                                bottomRight: Radius.circular(5),
                                                bottomLeft: Radius.circular(5)),
                                          ),
                                          child: Text(
                                            data[index].agent,
                                            style: TextStyle(color: Colors.white),
                                          ),
                                        ),
                                        SizedBox(height: 8.h),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              "${data[index].idToch}-${data[index].name}",
                                              style: AppStyle.medium(
                                                  provider.themeMode().textColor),
                                            ),
                                            Icon(
                                              data[index].idSklRs>0?Icons.file_copy_outlined:Icons.person,
                                              size: 18,
                                              color: Colors.grey,
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 8.h),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text("To'lov", style: AppStyle.caption(Colors.grey),),
                                            payment(data[index])
                                          ],
                                        ),
                                        SizedBox(height: 4.h),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text("Qabul qilindi", style: AppStyle.caption(Colors.grey),),
                                            paymentSm0(data[index])
                                          ],
                                        ),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text("Sana", style: AppStyle.caption(Colors.grey),),
                                            Text(data[index].sana.toString().substring(0,10), style: AppStyle.bodyTex(Colors.grey),),
                                          ],
                                        ),
                                        SizedBox(height: 8.h),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }
                          else{
                            return const SizedBox();
                          }
                        },
                      ),
                    ),
                  ],
                ),
              );
            }
             else if (!snapshot.hasData) {
              return const Center(child: Text('Ma\'lumot mavjud emas'));
            }
              return CenterDialog.showLoadingScreen(context);
          }
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.green,
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (ctx){
            return CashAddScreen(name: '', idT: '');
          }));
          // Navigator.pushNamed(context, RouterName.addPayment);
        },
        label: Text(
          "To'lov qo'shish",
          style: AppStyle.medium(Colors.white),
        ),
      ),
    );
  }
  Widget payment(PaymentResult data){
    if(data.tp == 0){
      return Text("${priceFormat(data.sm.toInt())} so'm",style: AppStyle.caption(AppColors.green),);
    }
    else if(data.tp == 1){
      return Text("${priceFormat(data.sm)} \$",style: AppStyle.caption(AppColors.green),);
    }
    else if(data.tp == 2){
      return Text("${priceFormat(data.sm.toInt())} plastik",style: AppStyle.caption(AppColors.green),);
    }
    else if(data.tp == 3){
      return Text("${priceFormat(data.sm.toInt())} bank",style: AppStyle.caption(AppColors.green),);
    }
    return Text("${priceFormat(data.sm.toInt())} so'm",style: AppStyle.caption(AppColors.green),);
  }
  Widget paymentSm0(PaymentResult data){
    if(data.idValuta == 0){
      return Text("${priceFormat(data.sm0.toInt())} so'm",style: AppStyle.caption(AppColors.green),);
    }
    else if(data.idValuta == 1){
      return Text("${priceFormat(num.parse(data.sm0.toStringAsFixed(3)))} \$",style: AppStyle.caption(AppColors.green),);
    }
    return Text("${priceFormat(data.sm0.toInt())} so'm",style: AppStyle.caption(AppColors.green),);
  }
  Widget _buildPaymentRow(String label, String value) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppStyle.caption(Colors.black)),
            Text(value, style: AppStyle.bodyTexBold(Colors.black)),
          ],
        ),
        Divider(),
      ],
    );
  }

}
