import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:nserp/main.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/cost/cost_bloc.dart';
import 'package:nserp/src/bloc/expense/expense_bloc.dart';
import 'package:nserp/src/dialog/bottom_dialog.dart';
import 'package:nserp/src/dialog/center_dialog.dart';
import 'package:nserp/src/model/cash/cash_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/theme/app_theme.dart';
import 'package:nserp/src/ui/main/menu/cost/add_cost_screen.dart';
import 'package:nserp/src/ui/main/menu/cost/update_cost_screen.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:provider/provider.dart';


class CostScreenScreen extends StatefulWidget {
  const CostScreenScreen({super.key});

  @override
  State<CostScreenScreen> createState() => _CostScreenScreenState();
}

class _CostScreenScreenState extends State<CostScreenScreen> with TickerProviderStateMixin{
  @override
  void initState() {
    costBloc.getAllCost(DateTime.now());
    expenseTypeBloc.getAllExpense();
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    ThemeProvider provider = Provider.of<ThemeProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text("Harajatlar"),
      ),
        body: Scrollbar(
        child: StreamBuilder<List<CostResult>>(
          stream: costBloc.getStreamCost,
          builder: (context, snapshot) {
            if(snapshot.hasData){
              var data = snapshot.data!;
              return ListView.builder(
                itemCount: data.length,
                padding: EdgeInsets.only(bottom: 120.h),
                itemBuilder: (ctx, index) {
                    return Card(
                      child: InkWell(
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
                                    BottomDialog.showBottomDialog(context, UpdateCostScreen(data: data[index]), this, 600);
                                  },
                                ),
                                CupertinoActionSheetAction(
                                  child: const Text("O'chirish",style: TextStyle(color: Colors.red),),
                                  onPressed: (){
                                    final Repository repo = Repository();
                                    CenterDialog.showDeleteDialog(context, ()async{
                                      HttpResult res = await repo.deleteExpense(data[index].id, data[index].idSana);
                                      if(res.result["status"] == true){
                                        await costBloc.getAllCost(DateTime.now());
                                        Navigator.pop(context);
                                        Navigator.pop(context);
                                      }
                                    }, false);
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 8.w),
                                decoration: BoxDecoration(
                                  color: AppColors.green,
                                  borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(5),
                                      bottomRight: Radius.circular(5)),
                                ),
                                child: Text(
                                  data[index].agent,
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                child: Text(
                                  data[index].name,
                                  style: AppStyle.medium(
                                      provider.themeMode().textColor),
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text("To'lov", style: AppStyle.caption(Colors.grey),),
                                    textSum(data[index],data[index].idValuta),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text("Izohi", style: AppStyle.caption(Colors.grey),),
                                    Text(data[index].izoh, style: AppStyle.caption(Colors.grey),),
                                  ],
                                ),
                              ),
                              SizedBox(height: 4.h),
                            ],
                          ),
                        ),
                      ),
                    );
                },
              );
            }return CenterDialog.showLoadingScreen(context);
          }
        ),
    ),
      floatingActionButton: GestureDetector(
        onTap: (){
          BottomDialog.showBottomDialog(context, AddCostScreen(), this, 600);
        },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: AppColors.green
          ),
          padding: EdgeInsets.symmetric(horizontal: 12.w,vertical: 14.h),
          child: Text("Harajat qo'shish",style: AppStyle.medium(provider.themeMode().textColor),),
        ),
      ),
    );
  }
  Widget textSum(CostResult data,tp){
    switch(tp){
      case 0:
        return Text("${priceFormat(data.sm.toInt())} so'm", style: AppStyle.medium(AppColors.green),);
      case 1:
        return Text("${priceFormat(data.sm.toInt())} \$", style: AppStyle.medium(AppColors.green),);
      case 2:
        return Text("${priceFormat(data.sm.toInt())} plastik", style: AppStyle.medium(AppColors.green),);
      case 3:
        return Text("${priceFormat(data.sm.toInt())} so'm", style: AppStyle.medium(AppColors.green),);
    }
    return Text("");
  }

}
