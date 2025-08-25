import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nserp/main.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/cash/cash_bloc.dart';
import 'package:nserp/src/dialog/center_dialog.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/cash/cash_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/utils/rx_bus.dart';
import 'package:nserp/src/widget/textfield_widget.dart';

class OutComeUpdateScreen extends StatefulWidget {
  final PaymentResult data;
  const OutComeUpdateScreen({super.key, required this.data});

  @override
  State<OutComeUpdateScreen> createState() => _OutComeUpdateScreenState();
}

class _OutComeUpdateScreenState extends State<OutComeUpdateScreen> with TickerProviderStateMixin {
  late final TabController _tabController = TabController(length: 2, vsync: this);
  TextEditingController controllerAccepted = TextEditingController();
  TextEditingController controllerSumma = TextEditingController();
  TextEditingController controllerPayment = TextEditingController(text: "So'm");
  TextEditingController controllerClient = TextEditingController();
  TextEditingController controllerClientId = TextEditingController();
  TextEditingController controllerComment = TextEditingController();
  TextEditingController controllerCurrency = TextEditingController(text: '12650');
  int paymentType = 0, whichDebt = 0;
  double acceptedSumma = 0;
  final Repository _repository = Repository();

  @override
  void initState() {
     controllerAccepted = TextEditingController(text: widget.data.sm0.toString());
     controllerSumma = TextEditingController(text: widget.data.sm.toString());
     controllerComment = TextEditingController(text: widget.data.izoh);
     if(widget.data.tp ==0){
       controllerPayment = TextEditingController(text: "So'm");
     }else if(widget.data.tp==1){
       controllerPayment = TextEditingController(text: "Valyuta");
     }else if(widget.data.tp==2){
       controllerPayment = TextEditingController(text: "Plastik");
     }else if(widget.data.tp==3){
       controllerPayment = TextEditingController(text: "Bank");
     }
     controllerClient = TextEditingController(text: widget.data.name);
     controllerClientId = TextEditingController(text: widget.data.idToch);
      controllerCurrency = TextEditingController(text: widget.data.kurs.toString());

     paymentType = widget.data.tp.toInt(); whichDebt = widget.data.idValuta.toInt();
     _tabController.index = widget.data.idValuta.toInt();
    _initBus();
    super.initState();
  }

  @override
  void dispose() {
    controllerAccepted.dispose();
    controllerSumma.dispose();
    controllerPayment.dispose();
    controllerClient.dispose();
    controllerClientId.dispose();
    _dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("To'lovni yangilash"),
        bottom: TabBar(
          indicatorSize: TabBarIndicatorSize.tab,
          overlayColor: WidgetStateProperty.resolveWith<Color?>(
                (states) {
              return Colors.transparent; // Bosilganda overlayColor
            },
          ),
          onTap: (i) {
            whichDebt = i;
            setState(() {});
            try{
              updateAcceptedSumma(whichDebt, paymentType, controllerSumma.text);
            }catch(_){}
          },
          controller: _tabController,
          tabs: const [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.0),
              child: Tab(text: "So'm uchun"),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.0),
              child: Tab(text: "Valyuta uchun"),
            ),
          ],
          indicator: BoxDecoration(
            color: AppColors.green,
            borderRadius: BorderRadius.only(topLeft: Radius.circular(15), topRight: Radius.circular(15)),
          ),
          labelColor: Colors.white,
          indicatorColor: Colors.transparent,
          labelStyle: AppStyle.medium(Colors.green),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            GestureDetector(
              child: AbsorbPointer(
                child: TextFiledWidget(
                  hinText: "Xaridorni tanlang",
                  controller: controllerClient,
                  enable: false,
                  suffixIcon: Icons.keyboard_arrow_down,
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: TextFiledWidget(
                    onTap: () {
                      showCupertinoModalPopup(
                        context: context,
                        builder: (BuildContext context) => CupertinoActionSheet(
                          cancelButton: CupertinoActionSheetAction(
                            child: const Text('Orqaga'),
                            onPressed: () {
                              Navigator.pop(context);
                            },
                          ),
                          title: Text("To'lov turini tanlang", style: AppStyle.medium(Colors.grey)),
                          actions: <Widget>[
                            CupertinoActionSheetAction(
                              child: const Text("So'm"),
                              onPressed: () {
                                controllerPayment.text = "So'm";
                                paymentType = 0;
                                try{
                                  updateAcceptedSumma(whichDebt, paymentType, controllerSumma.text);
                                }catch(_){}
                                Navigator.pop(context);
                              },
                            ),
                            CupertinoActionSheetAction(
                              child: const Text("Valyuta"),
                              onPressed: () {
                                controllerPayment.text = "Valyuta";
                                paymentType = 1;
                                try{
                                  updateAcceptedSumma(whichDebt, paymentType, controllerSumma.text);
                                }catch(_){}
                                Navigator.pop(context);
                              },
                            ),
                            CupertinoActionSheetAction(
                              child: const Text("PLastik"),
                              onPressed: () {
                                controllerPayment.text = "PLastik";
                                paymentType = 2;
                                try{
                                  updateAcceptedSumma(whichDebt, paymentType, controllerSumma.text);
                                }catch(_){}
                                Navigator.pop(context);
                              },
                            ),
                            CupertinoActionSheetAction(
                              child: const Text("Bank"),
                              onPressed: () {
                                controllerPayment.text = "Bank";
                                paymentType = 3;
                                try{
                                  updateAcceptedSumma(whichDebt, paymentType, controllerSumma.text);
                                }catch(_){}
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
                  ),
                ),
                Expanded(
                  child: TextFiledWidget(
                    hinText: "Valutya kursi",
                    controller: controllerCurrency,
                  ),
                ),
              ],
            ),
            TextFiledWidget(
              hinText: "Summa",
              controller: controllerSumma,
              onChanged: (i) {
                try {
                  updateAcceptedSumma(whichDebt, paymentType, controllerSumma.text);
                } catch (_) {
                  setState(() {
                    controllerAccepted = TextEditingController(text: '0');
                  });
                }
              },
            ),
            TextFiledWidget(hinText: "To'lov qabul qilindi", controller: controllerAccepted),
            TextFiledWidget(hinText: "Izoh", controller: controllerComment),
            SizedBox(height: 100,),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.green,
        onPressed: () async{
          CenterDialog.showLoadingDialog(context);
          Map payment = {
            "ID": widget.data.id,
            "SANA": DateFormat('yyyy-MM-dd').format(DateTime.now()),
            "ID_TOCH": controllerClientId.text,
            "NAME": controllerClient.text,
            "SM":controllerSumma.text,
            "TP": paymentType,
            "FOIZ": 100,
            "SM0":controllerAccepted.text.replaceAll(" ", ''),
            "ID_HODIMLAR":widget.data.idHodimlar,
            "TIP":0,
            "KURS":int.parse(controllerCurrency.text.replaceAll(RegExp('[^0-9]'), '')),
            "ID_AGENT":widget.data.idAgent,
            "ID_VALUTA":whichDebt,
            "ID_SANA": CacheService.getDateId(),
            "IZOH":controllerComment.text.replaceAll("'", "`"),
            "OY":DateTime.now().month,
            "YIL":DateTime.now().year,
            "ID_SKL_RS":widget.data.idSklRs,
            "TULOVNAME":""};
          HttpResult result = await _repository.updatePayment(payment);
          if(result.result["status"] == true){
            PaymentResult paymentBase = PaymentResult(
              id:widget.data.id,
              sana: DateFormat('yyyy-MM-dd').format(DateTime.now()),
              idToch: controllerClientId.text,
              name: controllerClient.text,
              sm: num.parse(controllerSumma.text),
              tp: paymentType,
              foiz: 100,
              sm0: num.parse(controllerAccepted.text.replaceAll(" ", '')),
              idHodimlar: widget.data.idHodimlar,
              tip: 0,
              pr: 0,
              kurs: int.parse(controllerCurrency.text.replaceAll(RegExp('[^0-9]'), '')),
              idAgent: widget.data.idAgent,
              idSklRs: widget.data.idSklRs,
              idSklPr: 0,
              idValuta: whichDebt,
              izoh: controllerComment.text,
              idSana: CacheService.getDateId(),);
            cashBloc.cashUpdate(paymentBase);
            Navigator.pop(context);
            Navigator.pop(context);
            ToastDialog.showSuccessToast(context, result.result["message"],);
          }else{
            Navigator.pop(context);
            ToastDialog.showErrorToast(context, result.result["message"], result.code);
          }
        },
        label: Text(
          "Yangilash",
          style: AppStyle.medium(Colors.white),
        ),
      ),
    );
  }

  void _initBus() {
    RxBus.register(tag: "clientId").listen((event) {
      controllerClientId.text = event;
    });
    RxBus.register(tag: "clientName").listen((event) {
      controllerClient.text = event;
    });
  }
  void _dispose() {
    RxBus.destroy(tag: "clientId");
    RxBus.destroy(tag: "clientName");
    RxBus.destroy(tag: "clientDebtUsd");
    RxBus.destroy(tag: "clientDebtUzs");
  }
  void updateAcceptedSumma(int i, int paymentType, String summa) {
    setState(() {
      if (i == 0 && paymentType == 1) {
        acceptedSumma = double.parse(summa) * int.parse(controllerCurrency.text);
        controllerAccepted.text = priceFormat(acceptedSumma);
      } else if (i == 1 && paymentType == 1) {
        controllerAccepted.text = priceFormat(double.parse(summa));
      } else if (i == 1 && paymentType != 1) {
        acceptedSumma = double.parse(summa) / int.parse(controllerCurrency.text);
        controllerAccepted.text = priceFormat(acceptedSumma);
      } else if (i == 0 && paymentType != 1) {
        controllerAccepted.text = priceFormat(double.parse(summa));
      }
    });
  }
}
