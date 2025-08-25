import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/client/client_bloc.dart';
import 'package:nserp/src/bloc/client/client_region_bloc.dart';
import 'package:nserp/src/bloc/client/client_type_bloc.dart';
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

class AddClientScreen extends StatefulWidget {
  const AddClientScreen({super.key});

  @override
  State<AddClientScreen> createState() => _AddClientScreenState();
}

class _AddClientScreenState extends State<AddClientScreen> {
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
  int _idPrice = 1,naqd = 0,deliver = 0;

  @override
  void initState() {
    super.initState();
    clientRegionBloc.getClientRegion();
    clientTypeBloc.getClientType();
    _rxBus();
  }

  @override
  void dispose() {
    super.dispose();
    _rxBusDispose();
    clientRegionBloc.getClientRegion();
    clientTypeBloc.getClientType();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(title: const Text("Xaridor qo'shish")),
        body: SingleChildScrollView(
          child: Column(
            children: [
              _buildTextField("Xaridor kodi*", _controllers['code']!, keyboardType: true),
              _buildTextField("Xaridor ismi*", _controllers['name']!),
              _buildTextField("Telefon raqami*", _controllers['phone']!, keyboardType: true),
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
              SizedBox(height: 32,),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String hint, TextEditingController controller, {bool keyboardType = false}) {
    return TextFiledWidget(
      hinText: hint,
      controller: controller,
      keyboardType: keyboardType,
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
      enable: false,
      suffixIcon: Icons.keyboard_arrow_down_outlined,
      onTap: () async {
        List<AllResult> clientRegionBase = await _repository.getClientRegionBase();
        BottomDialog.showClientTypeDialog(context, clientRegionBase, 2, int.parse(_controllers['regionId']!.text));
      },
    );
  }

  Widget _buildWeekdaySelector() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12.w),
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
          final res = await _repository.addClient(_buildClientData());
          if (res.result['status'] == true) {
            await clientBloc.addClient(_buildClientResult(res.result['id']));
            Navigator.pop(context);
            Navigator.pop(context);
            ToastDialog.showSuccessToast(context, "Haridor qo'shildi");
          } else {
            ToastDialog.showErrorToast(context, res.result['message'], res.result['error_id']);
          }
        } else {
          ToastDialog.showWarringToast(context, "'*' bilan belgilangan maydonlarni to'ldiring");
        }
      },
    );
  }

  bool _validateFields() {
    return _controllers['name']!.text.isNotEmpty &&
        _controllers['phone']!.text.isNotEmpty &&
        _controllers['code']!.text.isNotEmpty &&
        _controllers['region']!.text.isNotEmpty &&
        _controllers['activity']!.text.isNotEmpty;
  }

  Map<String, dynamic> _buildClientData() {
    return {
      "NAME": _controllers['name']!.text,
      "ID_T": _controllers['code']!.text,
      "IZOH": _controllers['comment']!.text,
      "MANZIL": _controllers['address']!.text,
      "TEL": _controllers['phone']!.text,
      "TP": deliver,
      "ID_NARH": _idPrice,
      "ID_FAOL": _controllers['activityId']!.text,
      "ID_KLASS": _controllers['regionId']!.text,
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
      "KOR": 'null',
      "K_MANZIL": 'null',
      "MFO": 'null',
      "BANK": 'null',
      "HISOB": 'null',
      "INN": 'null',
      "NDS": 'null',
      "SHART": 'null',
      "DIR": 'null',
      "BUH": 'null',
      "ST": 1,
      "LAT": _controllers['lat']!.text,
      "LOT": _controllers['long']!.text
    };
  }

  ClientResult _buildClientResult(int id) {
    return ClientResult(
      id: id,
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
      pas: '1',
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