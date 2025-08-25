import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/client/client_bloc.dart';
import 'package:nserp/src/dialog/bottom_dialog.dart';
import 'package:nserp/src/dialog/center_dialog.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/all_model.dart';
import 'package:nserp/src/model/client/client_modal.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/ui/main/menu/client/add_map.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/utils/rx_bus.dart';
import 'package:nserp/src/widget/button_widget.dart';
import 'package:nserp/src/widget/textfield_widget.dart';

class UpdateClientScreen extends StatefulWidget {
  final ClientResult data;
  const UpdateClientScreen({super.key, required this.data});

  @override
  State<UpdateClientScreen> createState() => _UpdateClientScreenState();
}

class _UpdateClientScreenState extends State<UpdateClientScreen> {
  final Repository _repository = Repository();
  final Map<String, TextEditingController> _controllers = {
    'code': TextEditingController(),
    'name': TextEditingController(),
    'phone': TextEditingController(),
    'address': TextEditingController(text: "Joy nomi"),
    'lat': TextEditingController(text: "40.779335"),
    'long': TextEditingController(text: "72.2372453"),
    'target': TextEditingController(),
    'region': TextEditingController(),
    'regionId': TextEditingController(text: '-1'),
    'comment': TextEditingController(),
    'activity': TextEditingController(),
    'activityId': TextEditingController(text: '-1'),
  };

  final List<String> _weekdays = ["Du", "Se", "Chor", "Pay", "Juma", "Shan", "Yak"];
  final List<int> _selectedDays = [0, 0, 0, 0, 0, 0, 0];
  int _idPrice = 1, naqd = 0, deliver = 0;

  @override
  void initState() {
    naqd = widget.data.naqd;
    deliver = widget.data.tp;
    super.initState();
    _initializeControllers();
    _rxBus();
  }

  void _initializeControllers() {
    _controllers['code']!.text = widget.data.idT;
    _controllers['name']!.text = widget.data.name;
    _controllers['phone']!.text = widget.data.tel;
    _controllers['address']!.text = widget.data.manzil;
    _controllers['lat']!.text = widget.data.lat;
    _controllers['long']!.text = widget.data.lot;
    _controllers['target']!.text = widget.data.muljal;
    _controllers['region']!.text = widget.data.region;
    _controllers['regionId']!.text = widget.data.idKlass.toString();
    _controllers['comment']!.text = widget.data.izoh;
    _controllers['activity']!.text = widget.data.activity;
    _controllers['activityId']!.text = widget.data.idFaol.toString();
    _selectedDays[0] = widget.data.h1;
    _selectedDays[1] = widget.data.h2;
    _selectedDays[2] = widget.data.h3;
    _selectedDays[3] = widget.data.h4;
    _selectedDays[4] = widget.data.h5;
    _selectedDays[5] = widget.data.h6;
    _selectedDays[6] = widget.data.h7;
    _idPrice = widget.data.idNarh;
  }

  @override
  void dispose() {
    super.dispose();
    _rxBusDispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(title: const Text("Haridorni Yangilash")),
        body: SingleChildScrollView(
          child: Column(
            children: [
              _buildTextField("Xaridor kodi*", _controllers['code']!, enable: false),
              _buildTextField("Xaridor ismi*", _controllers['name']!),
              _buildTextField("Telefon raqami*", _controllers['phone']!),
              _buildLocationField(),
              _buildTextField("Mo'ljal", _controllers['target']!),
              _buildTextField("Izohi", _controllers['comment']!),
              ExpansionTile(
                title: Text("Qo'shimchalar",style: AppStyle.medium(Colors.white),),
                children: [
                  _buildActivityField(),
                  _buildRegionField(),
                  SizedBox(height: 12,),
                  _buildWeekdaySelector(),
                  SizedBox(height: 12,),
                  _buildPriceSelector(),
                  SizedBox(height: 32,),
                  ListTile(
                    onTap: () => setState(() => naqd = 0),
                    title: Text("Qarzdorlik xisoblash",style: AppStyle.bodyTex(Colors.white),),
                    trailing: CupertinoSwitch(
                        value: naqd == 1 ? true : false,
                        onChanged: (value){
                          setState(() {
                            naqd = value ? 1 : 0;
                          });
                        }),
                  ),
                  ListTile(
                    onTap: () => setState(() => naqd = 0),
                    title: Text("Mol yetkazuvchi",style: AppStyle.bodyTex(Colors.white),),
                    trailing: CupertinoSwitch(
                        value: deliver == 1 ? true : false,
                        onChanged: (value){
                          setState(() {
                            deliver = value ? 1 : 0;
                          });
                        }),
                  ),
                ],
              ),
              SizedBox(height: 32,),
              _buildSaveButton(),
              SizedBox(height: 32.h,)
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String hint, TextEditingController controller, {bool enable = true}) {
    return TextFiledWidget(
      hinText: hint,
      controller: controller,
      enable: enable,
    );
  }

  Widget _buildLocationField() {
    return TextFiledWidget(
      hinText: "Joylashuvi",
      controller: _controllers['address']!,
      enable: false,
      suffixIcon: Icons.location_on_outlined,
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (ctx) {
          return AddMapScreen(
            lat: double.parse(_controllers['lat']!.text),
            lot: double.parse(_controllers['long']!.text),
            address: _controllers['address']!.text,
          );
        }));
      },
    );
  }

  Widget _buildActivityField() {
    return TextFiledWidget(
      hinText: "Faoliyat turi*",
      controller: _controllers['activity']!,
      suffixIcon: Icons.keyboard_arrow_down_outlined,
      enable: false,
      onTap: () async {
        List<AllResult> clientActivityBase = await _repository.getClientActivityBase();
        BottomDialog.showClientTypeDialog(context, clientActivityBase, 1, int.parse(_controllers['activityId']!.text));
      },
    );
  }

  Widget _buildRegionField() {
    return TextFiledWidget(
      hinText: "Hududi*",
      controller: _controllers['region']!,
      suffixIcon: Icons.keyboard_arrow_down_outlined,
      enable: false,
      onTap: () async {
        List<AllResult> clientRegionBase = await _repository.getClientRegionBase();
        BottomDialog.showClientTypeDialog(context, clientRegionBase, 2, int.parse(_controllers['regionId']!.text));
      },
    );
  }

  Widget _buildWeekdaySelector() {
    return SizedBox(
      height: 60.r,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(_weekdays.length, (index) {
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedDays[index] = _selectedDays[index] == 1 ? 0 : 1;
                });
              },
              child: Card(
                color: _selectedDays[index] == 1 ? AppColors.green : Colors.grey,
                child: Container(
                  alignment: Alignment.center,
                  margin: EdgeInsets.symmetric(horizontal: 16.w),
                  height: double.infinity,
                  child: Text(_weekdays[index], style: AppStyle.medium(Colors.white)),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildPriceSelector() {
    return SizedBox(
      height: 60.r,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(3, (index) {
          return GestureDetector(
            onTap: () => setState(() => _idPrice = index + 1),
            child: Card(
              color: _idPrice == index + 1 ? AppColors.green : Colors.grey,
              child: Container(
                alignment: Alignment.center,
                margin: EdgeInsets.symmetric(horizontal: 16.w),
                height: double.infinity,
                child: Text("${index + 1} - Narx", style: AppStyle.medium(Colors.white)),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSaveButton() {
    return ButtonWidget(
      text: "Saqlash",
      onTap: () async {
        if (_validateFields()) {
          CenterDialog.showLoadingDialog(context);
          final res = await _repository.updateClient(_buildClientData());
          if (res.result['status'] == true) {
            await clientBloc.updateClient(_buildClientResult());
            Navigator.pop(context);
            Navigator.pop(context);
            ToastDialog.showSuccessToast(context, "Haridor yangilandi");
          } else {
            Navigator.pop(context);
            ToastDialog.showErrorToast(context, res.result["message"], res.code.toString());
          }
        } else {
          ToastDialog.showWarringToast(context, "'*' bilan belgilangan maydonlarni to'ldiring");
        }
      },
    );
  }

  bool _validateFields() {
    return _controllers['name']!.text.isNotEmpty;
  }

  Map<String, dynamic> _buildClientData() {
    return {
      "ID": widget.data.id,
      "NAME": _controllers['name']!.text,
      "ID_T": _controllers['code']!.text,
      "IZOH": _controllers['comment']!.text,
      "MANZIL": _controllers['address']!.text,
      "TEL": _controllers['phone']!.text,
      "TP": deliver,
      "ID_NARH": _idPrice,
      "ID_FAOL": int.parse(_controllers['activityId']!.text),
      "ID_KLASS": int.parse(_controllers['regionId']!.text),
      "ID_AGENT": CacheService.getIdAgent(),
      "ID_HODIMLAR": CacheService.getIdAgent(),
      "SMS": 0,
      "NAQD": naqd,
      "PAS": "0",
      "D1": 0,
      "D2": 0,
      "D3": 0,
      "D4": 0,
      "H1": _selectedDays[0],
      "H2": _selectedDays[1],
      "H3": _selectedDays[2],
      "H4": _selectedDays[3],
      "H5": _selectedDays[4],
      "H6": _selectedDays[5],
      "H7": _selectedDays[6],
      "MULJAL": _controllers['activity']!.text,
      "KOR": '',
      "K_MANZIL": '',
      "MFO": '',
      "BANK": '',
      "HISOB": '',
      "INN": '',
      "NDS": '',
      "SHART": '',
      "DIR": '',
      "BUH": '',
      "ST": 1,
      "LAT": _controllers['lat']!.text,
      "LOT": _controllers['long']!.text
    };
  }

  ClientResult _buildClientResult() {
    return ClientResult(
      id: widget.data.id,
      name: _controllers['name']!.text,
      idT: _controllers['code']!.text,
      izoh: _controllers['comment']!.text,
      manzil: _controllers['address']!.text,
      tel: _controllers['phone']!.text,
      tp: deliver,
      idNarh: _idPrice,
      idFaol: int.parse(_controllers['activityId']!.text),
      idKlass: int.parse(_controllers['regionId']!.text),
      idAgent: CacheService.getIdAgent(),
      idHodimlar: CacheService.getIdAgent(),
      naqd: naqd,
      pas: '0',
      h1: _selectedDays[0],
      h2: _selectedDays[1],
      h3: _selectedDays[2],
      h4: _selectedDays[3],
      h5: _selectedDays[4],
      h6: _selectedDays[5],
      h7: _selectedDays[6],
      lat: _controllers['lat']!.text,
      lot: _controllers['long']!.text,
      muljal: _controllers['target']!.text,
      kManzil: '',
      st: 1,
    );
  }

  void _rxBus() {
    RxBus.register(tag: "lat").listen((event) => _controllers['lat']!.text = event);
    RxBus.register(tag: "lot").listen((event) => _controllers['long']!.text = event);
    RxBus.register(tag: "address").listen((event) => _controllers['address']!.text = event);
    RxBus.register(tag: "activeName").listen((event) => _controllers['activity']!.text = event);
    RxBus.register(tag: "activeId").listen((event) => _controllers['activityId']!.text = event);
    RxBus.register(tag: "regionName").listen((event) => _controllers['region']!.text = event);
    RxBus.register(tag: "regionId").listen((event) => _controllers['regionId']!.text = event);
  }

  void _rxBusDispose() {
    RxBus.destroy(tag: "lat");
    RxBus.destroy(tag: "lot");
    RxBus.destroy(tag: "address");
    RxBus.destroy(tag: "activeName");
    RxBus.destroy(tag: "activeId");
    RxBus.destroy(tag: "regionName");
    RxBus.destroy(tag: "regionId");
  }
}