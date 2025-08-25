import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:nserp/main.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/cash/cash_bloc.dart';
import 'package:nserp/src/bloc/client/client_bloc.dart';
import 'package:nserp/src/dialog/bottom_dialog.dart';
import 'package:nserp/src/dialog/center_dialog.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/cash/cash_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/ui/main/menu/client/client_search.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/utils/rx_bus.dart';
import 'package:nserp/src/widget/textfield_widget.dart';

class OutcomeAddScreen extends StatefulWidget {
  final String name;
  final String idT;
  const OutcomeAddScreen({super.key, required this.name, required this.idT});

  @override
  State<OutcomeAddScreen> createState() => _OutcomeAddScreenState();
}

class _OutcomeAddScreenState extends State<OutcomeAddScreen>
    with TickerProviderStateMixin {
  late final TabController _tabController = TabController(
      length: 2, vsync: this);
  TextEditingController controllerAccepted = TextEditingController();
  TextEditingController controllerSumma = TextEditingController();
  TextEditingController controllerPayment = TextEditingController(text: "So'm");
  TextEditingController controllerClient = TextEditingController();
  TextEditingController controllerClientId = TextEditingController();
  TextEditingController controllerClientStaff = TextEditingController(
      text: '0');
  TextEditingController controllerClientAgent = TextEditingController(
      text: '0');
  TextEditingController controllerComment = TextEditingController();
  TextEditingController controllerCurrency = TextEditingController(text: CacheService.getCurrency().toString());
  int paymentType = 0,
      whichDebt = 0;
  double acceptedSumma = 0;
  final Repository _repository = Repository();

  @override
  void initState() {
    if(CacheService.getCurrencyType() == 0){
      controllerPayment.text = "So'm";
      paymentType = 0;
      _tabController.index = 0;
      whichDebt = 0;
    }else{
      controllerPayment.text = "Valyuta";
      paymentType = 1;
      _tabController.index = 1;
      whichDebt = 1;
    }
    controllerClient.text = widget.name;
    controllerClientId.text = widget.idT;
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
    controllerClientStaff.dispose();
    controllerClientAgent.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: (){
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Chiqim qo'shish"),
          bottom: TabBar(
            indicatorSize: TabBarIndicatorSize.tab,
            overlayColor: WidgetStateProperty.resolveWith<Color?>(
                  (states) {
                return Colors.transparent;
              },
            ),
            onTap: (i) {
              whichDebt = i;
              setState(() {});
              try {
                updateAcceptedSumma(whichDebt, paymentType, controllerSumma.text.replaceAll(RegExp(r'\s+'), ""));
              } catch (_) {}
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
              borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(15), topRight: Radius.circular(15)),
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
                onTap: () {
                  BottomDialog.showBottomDialog(
                    context,
                     ClientSearch(),
                    this,
                    MediaQuery
                        .of(context)
                        .size
                        .height / 1.4,
                  );
                },
                child: AbsorbPointer(
                  child: TextFiledWidget(
                    hinText: "Xaridorni tanlang",
                    controller: controllerClient,
                    enable: false,
                    suffixIcon: Icons.keyboard_arrow_down,
                  ),
                ),
              ),
              TextFiledWidget(
                inputFormatters: true,
                keyboardType: true,
                hinText: "Summa",
                controller: controllerSumma,
                onChanged: (i) {
                  try {
                    updateAcceptedSumma(
                        whichDebt, paymentType, controllerSumma.text.replaceAll(RegExp(r'\s+'), ""));
                  } catch (_) {
                    setState(() {
                      controllerAccepted = TextEditingController(text: '0');
                    });
                  }
                },
              ),
              Row(
                children: [
                  Expanded(
                    child: TextFiledWidget(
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
                                        updateAcceptedSumma(
                                            whichDebt, paymentType,
                                            controllerSumma.text.replaceAll(RegExp(r'\s+'), ""));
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
                                        updateAcceptedSumma(
                                            whichDebt, paymentType,
                                            controllerSumma.text.replaceAll(RegExp(r'\s+'), ""));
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
                                        updateAcceptedSumma(
                                            whichDebt, paymentType,
                                            controllerSumma.text.replaceAll(RegExp(r'\s+'), ""));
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
                                        updateAcceptedSumma(
                                            whichDebt, paymentType,
                                            controllerSumma.text.replaceAll(RegExp(r'\s+'), ""));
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
                    ),
                  ),
                  Expanded(
                    child: TextFiledWidget(
                      keyboardType: true,
                      onChanged: (i) {
                        setState(() {
                          try {
                            if (whichDebt == 0 && paymentType == 1) {
                              acceptedSumma = double.parse(controllerSumma.text.replaceAll(RegExp(r'\s+'), "")) *
                                  num.parse(i);
                              controllerAccepted.text =
                                  priceFormat(acceptedSumma);
                            } else if (whichDebt == 1 && paymentType == 1) {
                              controllerAccepted.text =
                                  priceFormat(double.parse(controllerSumma.text.replaceAll(RegExp(r'\s+'), "")));
                            } else if (whichDebt == 1 && paymentType != 1) {
                              acceptedSumma = double.parse(controllerSumma.text.replaceAll(RegExp(r'\s+'), "")) /
                                  num.parse(i);
                              controllerAccepted.text =
                                  priceFormat(acceptedSumma);
                            } else if (whichDebt == 0 && paymentType != 1) {
                              controllerAccepted.text =
                                  priceFormat(double.parse(controllerSumma.text.replaceAll(RegExp(r'\s+'), "")));
                            }
                          } catch (_) {
                            controllerCurrency = TextEditingController(text: CacheService.getCurrency().toString());
                            ToastDialog.showWarringToast(
                                context, "Summani kiriting");
                          }
                        });
                      },
                      hinText: "Valutya kursi",
                      controller: controllerCurrency,
                    ),
                  ),
                ],
              ),
              TextFiledWidget(
                enable: false,
                  hinText: "To'lov qabul qilindi",
                  controller: controllerAccepted),
              TextFiledWidget(hinText: "Izoh", controller: controllerComment),
              SizedBox(height: 100.r,)
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: AppColors.green,
          onPressed: () async {
            CenterDialog.showLoadingDialog(context);
            try {
              Map payment = {
                "SANA": DateFormat('yyyy-MM-dd').format(DateTime.now()),
                "ID_TOCH": controllerClientId.text,
                "NAME": controllerClient.text,
                "SM": controllerSumma.text.replaceAll(RegExp(r'\s+'), ""),
                "TP": paymentType,
                "FOIZ": 100,
                "SM0": controllerAccepted.text.replaceAll(RegExp(r'\s+'), ""),
                "ID_HODIMLAR": int.parse(controllerClientStaff.text),
                "TIP": 0,
                "KURS": int.parse(controllerCurrency.text.replaceAll(RegExp('[^0-9]'), '')),
                "ID_AGENT": int.parse(controllerClientAgent.text),
                "ID_VALUTA": whichDebt,
                "ID_SANA": CacheService.getDateId(),
                "IZOH": controllerComment.text.replaceAll("'", "`"),
                "OY": DateTime.now().month,
                "YIL": DateTime.now().year,
                "ID_SKL_RS": 0,
                "TULOVNAME": ""};
              HttpResult result = await _repository.addPayment(payment);
              if (result.result["status"] == true) {
                await clientBloc.clearClient();
                PaymentResult paymentBase = PaymentResult(
                  id:int.parse(result.result["ID"]),
                  sana: DateFormat('yyyy-MM-dd').format(DateTime.now()),
                  idToch: controllerClientId.text,
                  name: controllerClient.text,
                  sm: num.parse(controllerSumma.text.replaceAll(RegExp(r'\s+'), "")),
                  tp: paymentType,
                  foiz: 100,
                  sm0: num.parse(controllerAccepted.text.replaceAll(" ", '')),
                  idHodimlar:int.parse(controllerClientStaff.text),
                  tip: 0,
                  pr: 0,
                  kurs: int.parse(controllerCurrency.text.replaceAll(RegExp('[^0-9]'), '')),
                  idAgent: int.parse(controllerClientAgent.text),
                  idSklRs: 0,
                  idSklPr: 0,
                  idValuta: whichDebt,
                  izoh: controllerComment.text,
                  idSana: CacheService.getDateId(),);
                cashBloc.addCash(paymentBase);
                Navigator.pop(context);
                Navigator.pop(context);
                ToastDialog.showSuccessToast(context, result.result["message"]);
              } else {
                ToastDialog.showErrorToast(
                    context, result.result["message"], result.code);
              }
            } catch (e) {
              Navigator.pop(context);
              ToastDialog.showWarringToast(context,
                "Xatolik yuz berdi ko'rsatilgan maydonlarni to'ldiring",);
            }
          },
          label: Text(
            "Saqlash",
            style: AppStyle.medium(Colors.white),
          ),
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
  }
  void _dispose(){
    RxBus.destroy(tag: "ID_AGENT");
    RxBus.destroy(tag: "idKlass");
    RxBus.destroy(tag: "idHaridor");
  }

  void updateAcceptedSumma(int i, int paymentType, String summa) {
    setState(() {
      if (i == 0 && paymentType == 1) {
        acceptedSumma =
            double.parse(summa) * int.parse(controllerCurrency.text);
        controllerAccepted.text = priceFormat(acceptedSumma);
      } else if (i == 1 && paymentType == 1) {
        controllerAccepted.text = priceFormat(double.parse(summa));
      } else if (i == 1 && paymentType != 1) {
        acceptedSumma =
            double.parse(summa) / int.parse(controllerCurrency.text);
        controllerAccepted.text = priceFormat(acceptedSumma);
      } else if (i == 0 && paymentType != 1) {
        controllerAccepted.text = priceFormat(double.parse(summa));
      }
    });
  }

}
