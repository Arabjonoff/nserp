import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/dialog/bottom_dialog.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/ui/main/menu/client/client_search.dart';
import 'package:nserp/src/ui/main/menu/incomeproduct/income_product_screen.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/utils/rx_bus.dart';
import 'package:nserp/src/widget/button_widget.dart';
import 'package:nserp/src/widget/textfield_widget.dart';

class IncomeDocumentScreen extends StatefulWidget {
  const IncomeDocumentScreen({super.key});

  @override
  State<IncomeDocumentScreen> createState() => _IncomeDocumentScreenState();
}

class _IncomeDocumentScreenState extends State<IncomeDocumentScreen> with TickerProviderStateMixin{
  TextEditingController controllerClientId = TextEditingController();
  TextEditingController controllerClientIdHaridor = TextEditingController();
  TextEditingController controllerClient = TextEditingController();
  TextEditingController controllerClientStaff = TextEditingController();
  TextEditingController controllerClientAgent = TextEditingController();
  TextEditingController controllerComment = TextEditingController();
  TextEditingController controllerClientIdFaol = TextEditingController();
  TextEditingController controllerClientIdKlass = TextEditingController();
  TextEditingController controllerDate = TextEditingController(text: DateFormat("yyyy-MM-dd").format(DateTime.now()));
  final Repository _repository = Repository();
  bool isLoad = false;
  @override
  void initState() {
    _initBus();
    super.initState();
  }
  @override
  void dispose() {
    _dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text("Xaridorni tanlang"),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            TextFiledWidget(
              hinText: "Sana tanlang",
              controller: controllerDate,
              enable: false,
              suffixIcon: Icons.calendar_month,
              onTap: ()async {
                final DateTime? picker = await showDatePicker(
                  cancelText: "Orqaga",
                  confirmText: "Saqlash",
                  initialEntryMode: DatePickerEntryMode.calendarOnly,
                  context: context,
                  keyboardType: TextInputType.datetime,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                  initialDate: DateTime.now(),
                );
                if (picker != null) {
                  controllerDate.text = DateFormat("yyyy-MM-dd").format(picker);
                }
              },
            ),
            TextFiledWidget(
              hinText: "Haridor tanlang",
              controller: controllerClient,
              enable: false,
              suffixIcon: Icons.keyboard_arrow_down_outlined,
              onTap: (){
                BottomDialog.showBottomDialog(
                  context,
                   ClientSearch(tp: 1,), this, 500.h,
                );
              },
            ),
            TextFiledWidget(hinText: "Izohi", controller: controllerComment,),
            SizedBox(height: 74.h,),
            ButtonWidget(
                isLoad: isLoad,
                text: "Saqlash", onTap: ()async{
              setState(() => isLoad = true);
              if(controllerClient.text.isNotEmpty){
                HttpResult setDoc = await _repository.setDoc(1);
                if (setDoc.result['status'] == true) {
                  CacheService.saveNdocId(setDoc.result['ndoc'].toString());
                  var body = {
                    "NAME": controllerClient.text,
                    "ID_T": controllerClientId.text,
                    "NDOC": setDoc.result['ndoc'],
                    "SANA": DateTime.now().toIso8601String(),
                    "IZOH": controllerComment.text.replaceAll("'", "`"),
                    "ID_HODIM": controllerClientStaff.text,
                    "ID_SKL": CacheService.getidSkl(),
                    "YIL": DateTime.now().year,
                    "KURS": CacheService.getCurrency(),
                    "OY": DateTime.now().month
                  };
                  HttpResult res = await _repository.addIncome(body);
                  if (res.result['status'] == true) {
                    CacheService.saveNdoc(res.result["id"]);
                    setState(() => isLoad = false);
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (context){
                      return IncomeProductScreen();
                    }));
                  } else {
                    setState(() => isLoad = false);
                    ToastDialog.showErrorToast(context, res.result['message'], res.code);
                  }
                } else {
                  setState(() => isLoad = false);
                }
              }else{
                setState(() => isLoad = false);
                ToastDialog.showErrorToast(context, "Haridorni tanlang", "");
              }
              // if(controllerClient.text.isNotEmpty){
              //   CacheService.saveClientIdT(controllerClientId.text);
              //   CacheService.saveClientName(controllerClient.text);
              //   CacheService.saveIdHodim(int.parse(controllerClientStaff.text));
              //   setState(() => isLoad = true);
              //   var bodyUpd = {
              //     "NAME": controllerClient.text,
              //     "ID_T": controllerClientId.text,
              //     "NDOC": CacheService.getNdocId(),
              //     "SANA": controllerDate.text,
              //     "IZOH": controllerComment.text,
              //     "ID_HODIM": controllerClientStaff.text,
              //     "ID_SKL": CacheService.getidSkl(),
              //     "YIL": DateTime.now().year,
              //     "KURS": CacheService.getCurrency(),
              //     "PR": 0,
              //     "OY": DateTime.now().month
              //   };
              //   try{
              //     HttpResult update = await _repository.updateIncome(bodyUpd);
              //     if(update.result['status'] == true){
              //       setState(() => isLoad = false);
              //       ToastDialog.showSuccessToast(context, "Yangilnadi");
              //       Navigator.pop(context);
              //     }else{
              //       setState(() => isLoad = false);
              //       ToastDialog.showErrorToast(context, update.result['message'], update.code);
              //     }
              //   }catch(e){
              //     setState(() => isLoad = false);
              //     ToastDialog.showErrorToast(context, e.toString(), Exception(e));
              //   }
              // }
              // else{
              //   ToastDialog.showErrorToast(context, "Haridorni tanlang", "");
              // }
            }
            ),
          ],
        ),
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
    RxBus.register(tag: "ID_AGENT").listen((event) {
      controllerClientAgent.text = event;
    });
    RxBus.register(tag: "idKlass").listen((event) {
      controllerClientIdKlass.text = event;
    });
    RxBus.register(tag: "idFaol").listen((event) {
      controllerClientIdFaol.text = event;
    }); RxBus.register(tag: "idHaridor").listen((event) {
      controllerClientIdHaridor.text = event;
    });
  }
  void _dispose(){
    RxBus.destroy(tag: "ID_AGENT");
    RxBus.destroy(tag: "idKlass");
    RxBus.destroy(tag: "idFaol");
    RxBus.destroy(tag: "idHaridor");
  }
}
