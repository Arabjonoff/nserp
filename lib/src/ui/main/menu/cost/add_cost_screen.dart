import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/cost/cost_bloc.dart';
import 'package:nserp/src/bloc/expense/expense_bloc.dart';
import 'package:nserp/src/dialog/bottom_dialog.dart';
import 'package:nserp/src/model/all_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/theme/app_theme.dart';
import 'package:nserp/src/ui/main/menu/client/client_search.dart';
import 'package:nserp/src/ui/main/menu/order/create_document.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/utils/rx_bus.dart';
import 'package:nserp/src/widget/button_widget.dart';
import 'package:nserp/src/widget/textfield_widget.dart';
import 'package:provider/provider.dart';

class AddCostScreen extends StatefulWidget {
  const AddCostScreen({super.key});

  @override
  State<AddCostScreen> createState() => _AddCostScreenState();
}

class _AddCostScreenState extends State<AddCostScreen> with TickerProviderStateMixin {
  int paymentType = 0;
  int expenseId = 0;
  String expenseName = "";
  final Repository _repository = Repository();
  TextEditingController controller = TextEditingController();
  TextEditingController controllerComment = TextEditingController();
  TextEditingController controllerExpenseName = TextEditingController();
  TextEditingController controllerPayment = TextEditingController();
  TextEditingController controllerClientId = TextEditingController();
  TextEditingController controllerClient = TextEditingController();
  TextEditingController controllerClientStaff = TextEditingController();
  @override
  void initState() {
    _initBus();
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    ThemeProvider provider = Provider.of<ThemeProvider>(context);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text("Harajat qo'shish"),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  TextFiledWidget(
                    hinText: "Haridor nomi",
                    controller: controllerClient,
                    suffixIcon: Icons.keyboard_arrow_down_sharp,
                    enable: false,
                    onTap: ()async{
                      BottomDialog.showBottomDialog(context, ClientSearch(), this, 540.r);
                    }
                  ),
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
                      Expanded(child:
                      TextFiledWidget(
                        onTap: () {
                          showCupertinoModalPopup(
                            context: context,
                            builder: (BuildContext context) =>
                                CupertinoActionSheet(
                                  cancelButton: CupertinoActionSheetAction(
                                    child: const Text('Orqaga'),
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                  ),
                                  title: Text("To'lov turini tanlang",
                                      style: AppStyle.medium(Colors.grey)),
                                  actions: <Widget>[
                                    CupertinoActionSheetAction(
                                      child: const Text("So'm"),
                                      onPressed: () {
                                        controllerPayment.text = "So'm";
                                        paymentType = 0;
                                        try {
                                        } catch (_) {}
                                        Navigator.pop(context);
                                      },
                                    ),
                                    CupertinoActionSheetAction(
                                      child: const Text("Valyuta"),
                                      onPressed: () {
                                        controllerPayment.text = "Valyuta";
                                        paymentType = 1;
                                        try {
                                        } catch (_) {}
                                        Navigator.pop(context);
                                      },
                                    ),
                                    CupertinoActionSheetAction(
                                      child: const Text("PLastik"),
                                      onPressed: () {
                                        controllerPayment.text = "PLastik";
                                        paymentType = 2;
                                        try {
                                        } catch (_) {}
                                        Navigator.pop(context);
                                      },
                                    ),
                                    CupertinoActionSheetAction(
                                      child: const Text("Bank"),
                                      onPressed: () {
                                        controllerPayment.text = "Bank";
                                        paymentType = 3;
                                        try {
                                        } catch (_) {}
                                        Navigator.pop(context);
                                      },
                                    ),
                                  ],
                                ),
                          );
                        },
                        hinText: "To'lov turi",
                        controller: controllerPayment,
                        enable: false,
                        suffixIcon: Icons.keyboard_arrow_down_rounded,
                      )),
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
              "SANA": DateTime.now().toString(),
              "ID_AGENT": controllerClient.text.isEmpty?CacheService.getIdAgent():controllerClientId.text,
              "ID_NIMA": expenseId,
              "SM": controller.text.replaceAll(RegExp(r'\s+'), ""),
              "ID_VALUTA": paymentType,
              "ID_SANA": CacheService.getDateId(),
              "YIL": DateTime.now().year,
              "OY": DateTime.now().month,
              "ID_HODIMLAR": controllerClientStaff.text.isEmpty?controllerClientStaff.text:CacheService.getIdAgent(),
              "IZOH": controllerComment.text,
              "ID_CHET": 1,
              "ID_SKL_PR": 0,
              "ID_SKL_PER": 0,
            };
            HttpResult res = await _repository.addExpense(data);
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
  void _initBus() {
    RxBus.register(tag: "clientIdT").listen((event) {
      controllerClientId.text = event;
    });
    RxBus.register(tag: "clientName").listen((event) {
      controllerClient.text = event;
    });
    RxBus.register(tag: "ID_HODIMLAR").listen((event) {
      controllerClientStaff.text = event;
    });
  }

}
