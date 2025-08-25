
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:nserp/main.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/cost/cost_bloc.dart';
import 'package:nserp/src/bloc/expense/expense_bloc.dart';
import 'package:nserp/src/model/all_model.dart';
import 'package:nserp/src/model/cash/cash_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_theme.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/widget/button_widget.dart';
import 'package:nserp/src/widget/textfield_widget.dart';
import 'package:provider/provider.dart';

class UpdateCostScreen extends StatefulWidget {
  final CostResult data;
  const UpdateCostScreen({super.key, required this.data});

  @override
  State<UpdateCostScreen> createState() => _UpdateCostScreenState();
}

class _UpdateCostScreenState extends State<UpdateCostScreen> {
  int paymentType = 0;
  int expenseId = 0;
  String expenseName = "";
  final Repository _repository = Repository();
  TextEditingController controller = TextEditingController();
  TextEditingController controllerComment = TextEditingController();
  TextEditingController controllerExpenseName = TextEditingController();
  TextEditingController controllerPayment = TextEditingController();
  @override
  void initState() {
     controller = TextEditingController(text: priceFormat(widget.data.sm.toInt()));
     controllerComment = TextEditingController(text: widget.data.izoh);
     controllerExpenseName = TextEditingController(text: widget.data.name);
     expenseId = widget.data.idNima.toInt();
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    ThemeProvider provider = Provider.of<ThemeProvider>(context);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text("Harajat tahrirlash"),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: TextFiledWidget(
                        hinText: "Harajat turi",
                        controller: controllerExpenseName,
                        suffixIcon: Icons.keyboard_arrow_down_sharp,
                        enable: false,
                        onTap: ()async{
                          await expenseTypeBloc.getAllExpense();
                          showModalBottomSheet(
                              backgroundColor: Colors.transparent,
                              context: context, builder: (context){
                            return SizedBox(
                              height: 300.w,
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
                                      color: provider.themeData().scaffoldBackgroundColor,
                                      child: StreamBuilder<List<AllResult>>(
                                          stream: expenseTypeBloc.getStream,
                                          builder: (context, snapshot) {
                                            if(snapshot.hasData){
                                              var data = snapshot.data!;
                                              return ListView.builder(
                                                  itemCount: data.length,
                                                  itemBuilder: (ctx,index){
                                                    return ListTile(
                                                      onTap: (){
                                                        expenseId = data[index].id;
                                                        controllerExpenseName.text = data[index].name;
                                                        Navigator.pop(context);
                                                      },
                                                      title: Text(data[index].name),
                                                      trailing: Icon(Icons.radio_button_checked,color: data[index].id == expenseId?AppColors.green:Colors.grey,),
                                                    );
                                                  });
                                            }
                                            else{
                                              expenseTypeBloc.getAllExpense();
                                              return Container(color: provider.themeData().scaffoldBackgroundColor,);
                                            }
                                          }
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          });
                        },)
                      ),
                    ],
                  ),
                  TextFiledWidget(
                    inputFormatters: true,
                    keyboardType: true,
                    hinText: "Summa", controller: controller,),
                  TextFiledWidget(hinText: "Izohi", controller: controllerComment,),
                ],
              ),
            ),
          ),
          ButtonWidget(text: "Saqlash", onTap: ()async{
            Map data = {
              "ID":widget.data.id,
              "SANA": DateTime.now().toString(),
              "ID_AGENT": CacheService.getIdAgent(),
              "ID_NIMA": expenseId,
              "SM": controller.text.replaceAll(RegExp(r'\s+'), ""),
              "ID_VALUTA": widget.data.idValuta,
              "ID_SANA": CacheService.getDateId(),
              "YIL": DateTime.now().year,
              "OY": DateTime.now().month,
              "ID_HODIMLAR": CacheService.getIdAgent(),
              "IZOH": controllerComment.text,
              "ID_CHET": 1,
              "ID_SKL_PR": 0,
              "ID_SKL_PER": 0,
            };
            HttpResult res = await _repository.updateExpense(data);
            if(res.result["status"] == true){
              Navigator.pop(context);
              costBloc.getAllCost(DateTime.now());
            }
          }),
          SizedBox(height: 32.h,)
        ],
      ),
    );
  }
}
