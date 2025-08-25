import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/order/order_bloc.dart';
import 'package:nserp/src/bloc/return_order/return_order_bloc.dart';
import 'package:nserp/src/dialog/bottom_dialog.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/ui/main/menu/client/client_search.dart';
import 'package:nserp/src/ui/main/menu/return_order/return_order_warehouse.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/utils/rx_bus.dart';
import 'package:nserp/src/widget/button_widget.dart';
import 'package:nserp/src/widget/textfield_widget.dart';

class ReturnCreateDocumentScreen extends StatefulWidget {
  const ReturnCreateDocumentScreen({super.key});

  @override
  State<ReturnCreateDocumentScreen> createState() => _ReturnCreateDocumentScreenState();
}

class _ReturnCreateDocumentScreenState extends State<ReturnCreateDocumentScreen> with TickerProviderStateMixin{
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
        title: const Text("Kimdan tovar qaytib kelganini tanlang"),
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
                   ClientSearch(), this, 540.h,
                );
              },
            ),
            TextFiledWidget(hinText: "Izohi", controller: controllerComment,
            ),
            SizedBox(height: 74.h,),
            ButtonWidget(
              isLoad: isLoad,
                text: "Saqlash", onTap: ()async{
                if(controllerClient.text.isNotEmpty){
                  CacheService.saveClientIdT(controllerClientId.text);
                  CacheService.saveClientName(controllerClient.text);
                  CacheService.saveIdHodim(int.parse(controllerClientStaff.text));
                  setState(() => isLoad = true);
                  HttpResult res = await _repository.getDoc(5);
                  var body = {
                    "NAME": controllerClient.text,
                    "ID_T": controllerClientId.text,
                    "NDOC": res.result["NDOC"],
                    "SANA": DateTime.now().toString(),
                    "IZOH": controllerComment.text.replaceAll("'", "`"),
                    "ID_HODIM": controllerClientStaff.text == '0'?CacheService.getIdAgent():controllerClientStaff.text,
                    "ID_AGENT": CacheService.getIdAgent(),
                    "ID_HARIDOR": controllerClientIdHaridor.text,
                    "KURS": CacheService.getCurrency(),
                    "ID_FAOL": controllerClientIdFaol.text,
                    "ID_KLASS": controllerClientIdKlass.text,
                    "ID_SKL": CacheService.getidSkl(),
                    "YIL": DateTime.now().year,
                    "OY":  DateTime.now().month
                  };
                  try{
                    HttpResult addDocResult = await _repository.returnAddDocOrder(body);
                    if(addDocResult.result['status'] == true){
                      CacheService.saveNdoc(addDocResult.result["id"].toString());
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (ctx){
                        return ReturnOrderWarehouseScreen();
                      }));
                      isLoad = false;
                      HttpResult res = await _repository.setDoc(5);
                      await returnOrderBloc.getAllOrder(DateFormat("yyyy-MM-dd").format(DateTime.now()), DateFormat("yyyy-MM-dd").format(DateTime.now()), CacheService.getidSkl());
                    }else{
                      setState(() => isLoad = false);
                      ToastDialog.showErrorToast(context, addDocResult.result, addDocResult.code);
                    }
                  }catch(e){
                    setState(() => isLoad = false);
                    ToastDialog.showErrorToast(context, e.toString(), Exception(e));
                  }
                }
                else{
                  ToastDialog.showErrorToast(context, "Haridorni tanlang", "");
                }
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
