import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/warehouse/warehouse_list_bloc.dart';
import 'package:nserp/src/dialog/bottom_dialog.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/all_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/ui/main/menu/client/client_search.dart';
import 'package:nserp/src/ui/main/menu/income/income_product_screen.dart';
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
  String ndoc = '';
  int warehuseId = 2;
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
        title: const Text("Ishlabchiqarish hujjati"),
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
              hinText: "Hom-ashiyo omborini tanlang",
              controller: controllerClient,
              enable: false,
              suffixIcon: Icons.keyboard_arrow_down_outlined,
              onTap: (){
                showBottomSheetWarehouse(context);
              },
            ),
            TextFiledWidget(hinText: "Izohi", controller: controllerComment,),
            SizedBox(height: 74.h,),
            ButtonWidget(
                isLoad: isLoad,
                text: "Saqlash", onTap: ()async{
              setState(() => isLoad = true);
              if(controllerClient.text.isNotEmpty){
                HttpResult setDoc = await _repository.setDoc(11);
                if (setDoc.result['status'] == true) {
                  CacheService.saveNdocId(setDoc.result['ndoc'].toString());
                  var body = {
                    "NDOC": ndoc,
                    "SANA": controllerDate.text,
                    "IZOH": controllerComment.text,
                    "ID_HODIM": CacheService.getIdAgent(),
                    "ID_SKL": CacheService.getidSkl(),
                    "YIL": DateTime.now().year,
                    "OY": DateTime.now().month,
                    "ID_SKL_HOM": warehuseId
                  };
                  HttpResult res = await _repository.prz0_ins(body);
                  if (res.result['status'] == true) {
                    CacheService.saveNdoc(res.result["id"]);
                    setState(() => isLoad = false);
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (context){
                      return IncomeProductScreen(warehuseId: warehuseId,);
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
  showBottomSheetWarehouse(context){
    showModalBottomSheet(context: context, builder: (builder){
      return SizedBox(
        height: 200,
        child: StreamBuilder<AllModel>(
            stream: wareHouseListBloc.getWarehousLIstStream,
            builder: (context, snapshot) {
              if(snapshot.hasData){
                var data = snapshot.data!.data;
                return ListView.builder(
                    itemCount: data.length,
                    itemBuilder: (ctx,index){
                      if(CacheService.getIdSklName()==data[index].name){
                        return SizedBox();
                      }
                      return ListTile(
                        onTap: (){
                          // warehouseBloc.clearWarehouse(data[index].id);
                          // CacheService.saveidSklName(data[index].name);
                          // CacheService.saveidSkl(data[index].id);
                          controllerClient.text = data[index].name;
                          warehuseId = data[index].id;
                          setState(() {

                          });
                          Navigator.pop(context);
                        },
                        leading:Text("${data[index].id}"),
                        title: Text(data[index].name),
                      );
                    });
              }else{
                wareHouseListBloc.getAllWarehouseList(context);
                return const Center(child: CircularProgressIndicator());
              }
            }
        ),
      );
    });
  }

  void _initBus()async{
    HttpResult getDoc = await _repository.getDoc(11);
      setState(() {
        ndoc = getDoc.result['NDOC'].toString();
      });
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
