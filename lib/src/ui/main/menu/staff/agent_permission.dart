import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nserp/src/bloc/permission_bloc.dart';
import 'package:nserp/src/bloc/warehouse/warehouse_bloc.dart';
import 'package:nserp/src/bloc/warehouse/warehouse_list_bloc.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/all_model.dart';
import 'package:nserp/src/model/client/staff_model.dart';
import 'package:nserp/src/model/permission/permission_model.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/dialog/center_dialog.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/widget/button_widget.dart';
import 'package:nserp/src/widget/textfield_widget.dart';

class AgentPermissionScreen extends StatefulWidget {
  final StaffResult data;
  const AgentPermissionScreen({super.key, required this.data});

  @override
  State<AgentPermissionScreen> createState() => _AgentPermissionScreenState();
}

class _AgentPermissionScreenState extends State<AgentPermissionScreen> {
  @override
  void initState() {
    agentPermission.getAllAgentPermission(widget.data.id);
    super.initState();
  }
  TextEditingController pas = TextEditingController();

  @override
  Widget build(BuildContext context) {
    Repository repository = Repository();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.data.name),
        actions: [
          IconButton(onPressed: (){
            showDialog(context: context, builder: (builder){
              return AlertDialog(
                contentPadding: EdgeInsets.zero,
                title: Text("Parolni o'zgartirish",style: AppStyle.medium(Colors.black),),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFiledWidget(hinText: "Yangi parol", controller: pas),
                    SizedBox(height: 16.h,),
                    ButtonWidget(text: "Yangilash", onTap: ()async{
                      var data = {
                        "ID": widget.data.id,
                        "NAME": widget.data.name,
                        "FIO": widget.data.fio,
                        "TEL": widget.data.tel,
                        "TIP": widget.data.tip,
                        "PAS": pas.text,
                        "OKLAD": widget.data.oklad,
                        "OYLIK": widget.data.oylik,
                        "SKL": widget.data.skl,
                        "ID_SKL": widget.data.idSkl,
                        "ST": widget.data.st,
                        "SHTR": widget.data.shtr,
                        "SMS": widget.data.sms,
                        "VAQT": widget.data.vaqt.toString(),
                      };
                      HttpResult res = await repository.updateStaff(data);
                      if(res.result['status']){
                        if(context.mounted) Navigator.pop(context);
                        ToastDialog.showSuccessToast(context, res.result['message']);
                      }
                      else{
                        if(context.mounted) Navigator.pop(context);
                        ToastDialog.showErrorToast(context, res.result['message'],res.code);
                      }
                    }),
                    SizedBox(height: 16.h,),
                  ]
                )
              );
            });
          }, icon: Icon(Icons.lock_open,color: AppColors.green,))
        ],
      ),
      body: StreamBuilder<AgentPermissionModel>(
        stream: agentPermission.getAgentPermissionStream,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            var data = snapshot.data!;
            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // _buildPermissionTile(
                        //   title: "Xaridorga bog'lanmasin",
                        //   value: data.harid,
                        //   onChanged: (value) {
                        //     setState(() {
                        //       data.harid = value;
                        //     });
                        //   },
                        // ),
                        // _buildPermissionTile(
                        //   title: "Valyuta kursini ko'rish",
                        //   value: data.kurs,
                        //   onChanged: (value) {
                        //     setState(() {
                        //       data.kurs = value;
                        //     });
                        //   },
                        // ),
                        _buildWarehouseTile(data, repository),
                        _buildPriceSelectionTile(data),
                        _buildExpansionTile(
                          title: "Xaridorlar",
                          children: [
                            _buildPermissionTile(
                              title: "Ko'rish",
                              value: data.hrdD1,
                              onChanged: (value) {
                                setState(() {
                                  data.hrdD1 = value;
                                });
                              },
                            ),
                            _buildPermissionTile(
                              title: "Yangi kiritish",
                              value: data.hrdD2,
                              onChanged: (value) {
                                setState(() {
                                  data.hrdD2 = value;
                                });
                              },
                            ),
                            _buildPermissionTile(
                              title: "Tahrirlash",
                              value: data.hrdD3,
                              onChanged: (value) {
                                setState(() {
                                  data.hrdD3 = value;
                                });
                              },
                            ),
                            _buildPermissionTile(
                              title: "O'chirish",
                              value: data.hrdD4,
                              onChanged: (value) {
                                setState(() {
                                  data.hrdD4 = value;
                                });
                              },
                            ),
                            _buildPermissionTile(
                              title: "Qarzodlik ma'lumotlari",
                              value: data.hrdD5,
                              onChanged: (value) {
                                setState(() {
                                  data.hrdD5 = value;
                                });
                              },
                            ),
                          ],
                        ),
                        _buildExpansionTile(
                          title: "Chiqimlar (hisob-faktura)",
                          children: [
                            _buildPermissionTile(
                              title: "Ko'rish",
                              value: data.chkD1,
                              onChanged: (value) {
                                setState(() {
                                  data.chkD1 = value;
                                });
                              },
                            ),
                            _buildPermissionTile(
                              title: "Yangi kiritish",
                              value: data.chkD2,
                              onChanged: (value) {
                                setState(() {
                                  data.chkD2 = value;
                                });
                              },
                            ),
                            _buildPermissionTile(
                              title: "Tahrirlash",
                              value: data.chkD3,
                              onChanged: (value) {
                                setState(() {
                                  data.chkD3 = value;
                                });
                              },
                            ),
                            _buildPermissionTile(
                              title: "O'chirish",
                              value: data.chkD4,
                              onChanged: (value) {
                                setState(() {
                                  data.chkD4 = value;
                                });
                              },
                            ),
                            _buildPermissionTile(
                              title: "Qulflash",
                              value: data.chkD5,
                              onChanged: (value) {
                                setState(() {
                                  data.chkD5 = value;
                                });
                              },
                            ),
                            _buildPermissionTile(
                              title: "Sotish narxini o'zgartirish",
                              value: data.chkD6,
                              onChanged: (value) {
                                setState(() {
                                  data.chkD6 = value;
                                });
                              },
                            ),
                          ],
                        ),
                        _buildExpansionTile(
                          title: "Qaytarildi",
                          children: [
                            _buildPermissionTile(
                              title: "Ko'rish",
                              value: data.vozD1,
                              onChanged: (value) {
                                setState(() {
                                  data.vozD1 = value;
                                });
                              },
                            ),
                            _buildPermissionTile(
                              title: "Yangi kiritish",
                              value: data.vozD2,
                              onChanged: (value) {
                                setState(() {
                                  data.vozD2 = value;
                                });
                              },
                            ),
                            _buildPermissionTile(
                              title: "Tahrirlash",
                              value: data.vozD3,
                              onChanged: (value) {
                                setState(() {
                                  data.vozD3 = value;
                                });
                              },
                            ),
                            _buildPermissionTile(
                              title: "O'chirish",
                              value: data.vozD4,
                              onChanged: (value) {
                                setState(() {
                                  data.vozD4 = value;
                                });
                              },
                            ),
                            _buildPermissionTile(
                              title: "Qulflash",
                              value: data.vozD5,
                              onChanged: (value) {
                                setState(() {
                                  data.vozD5 = value;
                                });
                              },
                            ),
                            _buildPermissionTile(
                              title: "Sotish narxini o'zgartirish",
                              value: data.vozD6,
                              onChanged: (value) {
                                setState(() {
                                  data.vozD6 = value;
                                });
                              },
                            ),
                          ],
                        ),
                        _buildExpansionTile(
                          title: "To'lovlar",
                          children: [
                            _buildPermissionTile(
                              title: "Ko'rish",
                              value: data.tlD1,
                              onChanged: (value) {
                                setState(() {
                                  data.tlD1 = value;
                                });
                              },
                            ),
                            _buildPermissionTile(
                              title: "Yangi kiritish",
                              value: data.tlD2,
                              onChanged: (value) {
                                setState(() {
                                  data.tlD2 = value;
                                });
                              },
                            ),
                            _buildPermissionTile(
                              title: "Tahrirlash",
                              value: data.tlD3,
                              onChanged: (value) {
                                setState(() {
                                  data.tlD3 = value;
                                });
                              },
                            ),
                            _buildPermissionTile(
                              title: "O'chirish",
                              value: data.tlD4,
                              onChanged: (value) {
                                setState(() {
                                  data.tlD4 = value;
                                });
                              },
                            ),
                            _buildPermissionTile(
                              title: "Qulflash",
                              value: data.tlD5,
                              onChanged: (value) {
                                setState(() {
                                  data.tlD5 = value;
                                });
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                ButtonWidget(
                  onTap: () async {
                    CenterDialog.showLoadingDialog(context);
                    Map map = {
                      "SNARHI": data.snarhi,
                      "ID_NARH": data.idNarh,
                      "SKL": data.skl,
                      "ID_SKL": data.idSkl,
                      "KURS": data.kurs,
                      "SMS": data.sms,
                      "HRD_D1": data.hrdD1,
                      "HRD_D2": data.hrdD2,
                      "HRD_D3": data.hrdD3,
                      "HRD_D4": data.hrdD4,
                      "HRD_D5": data.hrdD5,
                      "CHK_D1": data.chkD1,
                      "CHK_D2": data.chkD2,
                      "CHK_D3": data.chkD3,
                      "CHK_D4": data.chkD4,
                      "CHK_D5": data.chkD5,
                      "CHK_D6": data.chkD6,
                      "CHK_D7": data.chkD7,
                      "CHK_D8": data.chkD8,
                      "VOZ_D1": data.vozD1,
                      "VOZ_D2": data.vozD2,
                      "VOZ_D3": data.vozD3,
                      "VOZ_D4": data.vozD4,
                      "VOZ_D5": data.vozD5,
                      "VOZ_D6": data.vozD6,
                      "VOZ_D7": data.vozD7,
                      "TL_D1": data.tlD1,
                      "TL_D2": data.tlD2,
                      "TL_D3": data.tlD3,
                      "TL_D4": data.tlD4,
                      "TL_D5": data.tlD5,
                      "TL_D6": data.tlD6,
                      "HARID": data.harid,
                    };
                    HttpResult res = await repository.postAgentPermission(map, widget.data.id);
                    if (res.result['status']) {
                      if (context.mounted) Navigator.pop(context);
                      if (context.mounted) Navigator.pop(context);
                      ToastDialog.showSuccessToast(context, res.result['message']);
                    } else {
                      if (context.mounted) Navigator.pop(context);
                      ToastDialog.showErrorToast(context, res.result['message'],res.code);
                    }
                  },
                  text: "Ruxsatlarni saqlash",
                ),
                SizedBox(height: 34.h),
              ],
            );
          } else {
            return const Center(child: CircularProgressIndicator());
          }
        },
      ),
    );
  }

  Widget _buildPermissionTile({
    required String title,
    required int value,
    required Function(int) onChanged,
  }) {
    return Card(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
        ),
        child: ListTile(
          title: Text(title, style: AppStyle.caption(Colors.black)),
          onTap: () {
            onChanged(value == 0 ? 1 : 0);
          },
          trailing: Icon(Icons.radio_button_checked, color: value == 1 ? Colors.green : Colors.grey),
        ),
      ),
    );
  }

  Widget _buildWarehouseTile(AgentPermissionModel dataStaff, Repository repository) {
    return GestureDetector(
      onTap: () async {
        showDialog(
          context: context,
          builder: (ctx) {
            return Dialog(
              insetPadding: EdgeInsets.symmetric(horizontal: 16.w),
              child: StreamBuilder<AllModel>(
                  stream: wareHouseListBloc.getWarehousLIstStream,
                  builder: (context, snapshot) {
                    if(snapshot.hasData){
                      var data = snapshot.data!.data;
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            height: 250.sm,
                            child: ListView.builder(
                                itemCount: data.length,
                                itemBuilder: (ctx,index){
                                  return ListTile(
                                    trailing: Icon(Icons.radio_button_checked, color: dataStaff.skl == data[index].id ? Colors.green : Colors.grey),
                                    onTap: (){
                                      setState(() {
                                      });
                                      dataStaff.skl = data[index].id;
                                      Navigator.pop(context);
                                    },
                                    leading: Text("${data[index].id}"),
                                    title: Text(data[index].name),
                                  );
                                }),
                          ),
                        ],
                      );
                    }else{
                      wareHouseListBloc.getAllWarehouseList(context);
                      return SizedBox(
                        height: 250.sm,
                          child: const Center(child: CircularProgressIndicator()));
                    }
                  }
              )
            );
          },
        );
      },
      child: Card(
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
          ),
          child: ListTile(
            trailing: const Icon(Icons.keyboard_arrow_down_rounded),
            title: Text("Omborga bog'lash", style: AppStyle.medium(Colors.black)),
          ),
        ),
      ),
    );
  }

  Widget _buildPriceSelectionTile(AgentPermissionModel data) {
    return Card(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
        ),
        child: ExpansionTile(
          shape: const Border(),
          title: Text("Sotish narxiga bog'lash", style: AppStyle.medium(Colors.black)),
          children: [
            _buildPriceSelectionItem("1 - Sotish narxi", 1, data.snarhi, (value) {
              setState(() {
                data.snarhi = value;
              });
            }),
            _buildPriceSelectionItem("2 - Sotish narxi", 2, data.snarhi, (value) {
              setState(() {
                data.snarhi = value;
              });
            }),
            _buildPriceSelectionItem("3 - Sotish narxi", 3, data.snarhi, (value) {
              setState(() {
                data.snarhi = value;
              });
            }),
            _buildPriceSelectionItem("Hech qaysi", 0, data.snarhi, (value) {
              setState(() {
                data.snarhi = value;
              });
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceSelectionItem(String title, int value, int selectedValue, Function(int) onChanged) {
    return ListTile(
      title: Text(title, style: AppStyle.caption(Colors.black)),
      onTap: () {
        onChanged(value);
      },
      trailing: Icon(Icons.radio_button_checked, color: selectedValue == value ? Colors.green : Colors.grey),
    );
  }

  Widget _buildExpansionTile({required String title, required List<Widget> children}) {
    return Card(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
        ),
        child: ExpansionTile(
          shape: const Border(),
          title: Text(title, style: AppStyle.medium(Colors.black)),
          children: children,
        ),
      ),
    );
  }
}