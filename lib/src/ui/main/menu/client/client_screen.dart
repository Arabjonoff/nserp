import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nserp/main.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/client/client_bloc.dart';
import 'package:nserp/src/bloc/client/staff_bloc.dart';
import 'package:nserp/src/dialog/center_dialog.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/client/client_modal.dart';
import 'package:nserp/src/model/client/staff_model.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/theme/app_theme.dart';
import 'package:nserp/src/ui/main/menu/client/add_client.dart';
import 'package:nserp/src/ui/main/menu/client/client_map.dart';
import 'package:nserp/src/ui/main/menu/client/detail/client_detail_screen.dart';
import 'package:nserp/src/ui/main/menu/client/detail/map_detail.dart';
import 'package:nserp/src/ui/main/menu/client/update_client.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:provider/provider.dart';

class ClientScreen extends StatefulWidget {
  const ClientScreen({super.key});

  @override
  State<ClientScreen> createState() => _ClientScreenState();
}

class _ClientScreenState extends State<ClientScreen> {
  final Repository _repository = Repository();
  bool filter = true,isDriver = false;
  int clientCount = 0,driverCount = 0,staffId = -1,clientType = -1;
  String staffName = "";
  double clientDebtUzs = 0, clientDebtUsd = 0,driverDebtUzs = 0,driverDebtUsd = 0;

  @override
  void initState() {
    super.initState();
    clientBloc.getAll('', false);
  }

  @override
  void dispose() {
    clientBloc.getAll('', false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ThemeProvider>(context);
    final themeTextColor = provider.themeMode().textColor;

    return Scaffold(
      appBar: AppBar(
        title: CupertinoSearchTextField(
          onChanged: (query) async => await clientBloc.getAll(query, true),
          placeholder: "Qidiruv...",
          style: AppStyle.bodyTex(themeTextColor),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 8.0.w),
            child: Row(
              children: [
                _buildIconButton(Icons.map_sharp, () {
                  Navigator.push(context, MaterialPageRoute(builder: (ctx) => const ClientMapScreen()));
                }),
                _buildIconButton(Icons.sort_by_alpha_outlined, () async {
                  await clientBloc.filter(filter = !filter);
                }),
              ],
            ),
          ),
        ],
        bottom: PreferredSize(preferredSize: Size.fromHeight(50.h), child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: SizedBox(
              height: 50,
              child: StreamBuilder<List<StaffResult>>(
                  stream: staffBloc.getStaffStream,
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      var data = snapshot.data!;
                      return ListView.builder(
                          itemCount: data.length + 1,
                          scrollDirection: Axis.horizontal,
                          itemBuilder: (ctx, index) {
                            if (index == 0) {
                              return Card(
                                color: staffId == -1 ? AppColors.green : null,
                                child: TextButton(onPressed: () {
                                  setState(() {
                                    staffId = -1;
                                    staffName = "Barchasi";
                                  });
                                }, child: Text("Barchasi", style: AppStyle.caption(staffId == -1 ? Colors.white : Colors.grey))),
                              );
                            }
                            return Card(
                              color: staffId == data[index - 1].id ? AppColors.green : null,
                              child: TextButton(onPressed: () {
                                staffId = data[index - 1].id;
                                staffName = data[index - 1].name;
                                setState(() {
                                });
                              }, child: Text(data[index - 1].name, style: AppStyle.caption(staffId == data[index - 1].id ? Colors.white : Colors.grey))),
                            );
                          });
                    }
                    return CenterDialog.showLoadingScreen(context);
                  }
              ),
            )
        )),
      ),
      body: _buildClientList(themeTextColor),
      floatingActionButton: CacheService.getPermissionClientList2() ==1 ?_buildFloatingActionButton(context):SizedBox(),
    );
  }

  Widget _buildClientList(Color themeTextColor) {
    return StreamBuilder<List<ClientResult>>(
      stream: clientBloc.getClientStream,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          final data = snapshot.data!;
          clientCount =0;
          driverCount = 0;
          clientDebtUzs = 0;
          clientDebtUsd = 0;
          driverDebtUzs = 0;
          driverDebtUsd = 0;
          for(int i =0; i<data.length;i++){
            if(data[i].tp == 1){
              if(staffId == -1 || staffId == data[i].idAgent){
                driverCount++;
                driverDebtUzs += data[i].debtUzs;
                driverDebtUsd += data[i].debtUsd;
              }
            }
            else{
              if(staffId == -1 || staffId == data[i].idAgent){
                clientCount++;
                clientDebtUzs += data[i].debtUzs;
                clientDebtUsd += data[i].debtUsd;
              }
            }
          }
          return RefreshIndicator(
            onRefresh: () async => await clientBloc.clearClient(),
            child: Scrollbar(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: DottedBorder(
                      color: Colors.grey,
                      strokeWidth: 1,
                      dashPattern: const [8, 8],
                      borderType: BorderType.RRect,
                      radius: const Radius.circular(8),
                      child: ExpansionTile(
                        tilePadding: EdgeInsets.symmetric(horizontal: 12.w),
                        backgroundColor: AppColors.cardDark,
                        shape: Border.all(color: Colors.transparent),
                          title: Text("Haridorlar ma'lumotlari",style: AppStyle.medium(Colors.black),),
                        children: [
                          Text("Molyetkazuchilar",style: AppStyle.medium(Colors.black),),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("Molyetkazuchilarni ko'rsatish:",style: AppStyle.caption(Colors.black),),
                              CupertinoSwitch(value: isDriver, onChanged: (bool value) {
                                setState(() {
                                  isDriver = value;
                                  if(isDriver){
                                    clientType = 1;
                                  }
                                  else{
                                    clientType = -1;
                                  }
                                });
                              },)
                            ],
                          ),
                          Divider(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("Molyetkazuchilar soni:",style: AppStyle.caption(Colors.black),),
                              Text(priceFormat(driverCount),style: AppStyle.caption(Colors.black),),
                            ],
                          ),
                          Divider(),
                          CacheService.getPermissionClientDebt1() == 0 ?SizedBox():Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("Qarzi so'm:",style: AppStyle.caption(Colors.black),),
                              Text("${priceFormat(driverDebtUzs)} so'm",style: AppStyle.medium(AppColors.green),),
                            ],
                          ),
                          CacheService.getPermissionClientDebt1() == 0 ?SizedBox(): Divider(),
                          CacheService.getPermissionClientDebt1() == 0 ?SizedBox(): Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("Qarzi valyuta:",style: AppStyle.caption(Colors.black),),
                              Text("${priceFormat(driverDebtUsd)} \$",style: AppStyle.medium(AppColors.green),),
                            ],
                          ),
                          CacheService.getPermissionClientDebt1() == 0 ?SizedBox(): Divider(),
                          Text("Haridorlar",style: AppStyle.medium(Colors.black),),
                          Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text("Agent:",style: AppStyle.caption(Colors.black),),
                                Text(staffName,style: AppStyle.medium(Colors.black),),]
                          ),
                          Divider(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("Haridorlar soni:",style: AppStyle.caption(Colors.black),),
                              Text(priceFormat(clientCount),style: AppStyle.caption(Colors.black),),]
                          ),
                          Divider(),
                          Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text("Qarzi so'm:",style: AppStyle.caption(Colors.black),),
                                Text("${priceFormat(clientDebtUzs)} so'm",style: AppStyle.medium(AppColors.green),),]
                          ),
                          Divider(),
                          Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text("Qarzi valyuta:",style: AppStyle.caption(Colors.black),),
                                Text("${priceFormat(clientDebtUsd)} \$",style: AppStyle.medium(AppColors.green),),]
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: EdgeInsets.only(bottom: 124.r),
                      itemCount: data.length,
                      itemBuilder: (ctx, index) => _buildClientCard(data[index], themeTextColor),
                    ),
                  ),
                ],
              ),
            ),
          );
        } else if (snapshot.hasError) {
          return Center(child: Text('Xato: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('Ma\'lumot mavjud emas'));
        } else {
          return const SizedBox();
        }
      },
    );
  }

  Widget _buildClientCard(ClientResult client, Color themeTextColor) {
    if(staffId == -1 || staffId == client.idAgent){
      if(clientType != -1 && client.tp != clientType){
        return const SizedBox();
      }
      return GestureDetector(
        onTap: () => _showClientOptions(context, client),
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 12.w),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(15)),
          width: MediaQuery.of(context).size.width,
          child: Card(
            child: Padding(
              padding: EdgeInsets.only(left: 12.h, bottom: 8.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildClientHeader(client.staff),
                  SizedBox(height: 8.h),
                  Text("${client.idT} - ${client.name}", style: AppStyle.medium(themeTextColor)),
                  SizedBox(height: 4.h),
                  _buildClientDebt(client),
                ],
              ),
            ),
          ),
        ),
      );
    }
    else{
      return const SizedBox();
    }
  }

  Widget _buildClientHeader(String staff) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      decoration: BoxDecoration(
        color: AppColors.green,
        borderRadius: const BorderRadius.only(
          bottomRight: Radius.circular(5),
          bottomLeft: Radius.circular(5),
        ),
      ),
      child: Text(staff, style: AppStyle.caption(Colors.white)),
    );
  }

  Widget _buildClientDebt(ClientResult client) {
    return client.naqd == 1
        ? Text("Qarzi: Ushbu xaridorga qarz hisoblanmaydi")
        : Text(
      "Qarzi: ${priceFormat(client.debtUzs.toInt())} so'm ${priceFormat(client.debtUsd)} \$",
      style: AppStyle.caption(Colors.white),
    );
  }

  void _showClientOptions(BuildContext context, ClientResult client) {
    showCupertinoModalPopup(
      context: context,
      builder: (BuildContext context) => CupertinoActionSheet(
        title: Text(client.name, style: AppStyle.medium(Colors.grey)),
        actions: [
          _buildActionSheetAction("Ma'lumotlari", () {
            Navigator.pop(context);
            bottomClientAboutDialog(client);
          }),
          _buildActionSheetAction('Tovarlar tarixi', () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (ctx) => ClientDetailScreen(data: client)));
          }),
          _buildActionSheetAction("To'lov qilish", () {
            Navigator.pop(context);
            // Navigator.push(context, MaterialPageRoute(builder: (ctx) => CashAddScreen(name: client.name, idT: client.idT)));
          }),
          _buildActionSheetAction('Joylashuvi', () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (ctx) => ClientMapDetailScreen(lat: client.id)));
          }),
          CacheService.getPermissionClientList3() ==0?SizedBox(): _buildActionSheetAction('Tahrilash', () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (ctx) => UpdateClientScreen(data: client)));
          }),
          CacheService.getPermissionClientList4() ==0?SizedBox():_buildActionSheetAction("O'chirish", () {
            Navigator.pop(context);
            _deleteClient(context, client);
          }, isDestructive: true),
        ],
        cancelButton: _buildActionSheetAction('Orqaga', () => Navigator.pop(context)),
      ),
    );
  }

  Widget _buildActionSheetAction(String text, VoidCallback onPressed, {bool isDestructive = false}) {
    return CupertinoActionSheetAction(
      onPressed: onPressed,
      child: Text(text, style: TextStyle(color: isDestructive ? Colors.red : null)),
    );
  }

  void _deleteClient(BuildContext context, ClientResult client) {
    CenterDialog.showLoadingDialog(context);
    CenterDialog.showDeleteDialog(context, () async {
      final res = await _repository.deleteClient(client.id, client.idT, client.name);
      if (res.result["status"] == true) {
        await clientBloc.deleteClient(client.id);
        Navigator.pop(context);
        Navigator.pop(context);
        ToastDialog.showSuccessToast(context, "O'chirildi");
      } else {
        Navigator.pop(context);
        Navigator.pop(context);
        ToastDialog.showErrorToast(context, res.result["message"], res.code);
      }
    }, false);
  }

  Widget _buildIconButton(IconData icon, VoidCallback onPressed) {
    return Card(
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: AppColors.green),
      ),
    );
  }

  Widget _buildFloatingActionButton(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Card(
          color: AppColors.green,
          child: TextButton(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (ctx) => AddClientScreen()));
            },
            child: Text("Yangi xaridor qo'shish", style: AppStyle.medium(Colors.white)),
          ),
        ),
      ],
    );
  }

  bottomClientAboutDialog(ClientResult data)async{
    showModalBottomSheet(context: context, builder: (builder){
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: AppColors.cardDark,
          borderRadius: BorderRadius.circular(25)
        ),
        child: Column(
          children: [
            Container(
              height: 5,
              width: 50,
              decoration: BoxDecoration(
                color: Colors.grey,
                borderRadius: BorderRadius.circular(25)
              ),
            ),
            _buildInfoRow("Ismi:", data.name),
            _buildDivider(),
            _buildInfoRow("Telefon raqami:", data.tel),
            _buildDivider(),
            _buildInfoRow("Agent:", data.staff),
            _buildDivider(),
            _buildInfoRow("Mijoz turi:", data.tp == 1 ? "Molyetkazuchi" : "Xaridor"),
            _buildDivider(),
            _buildInfoRow("Manzili:", data.manzil),
            _buildDivider(),
            _buildInfoRow("Mo'ljal:", data.muljal),
            _buildDivider(),
            _buildInfoRow("Qarzi so'm:", "${priceFormat(data.debtUzs)} So'm"),
            _buildDivider(),
            _buildInfoRow("Qarzi valyuta:", "${priceFormat(data.debtUsd)} \$"),
            Text("Tashrif kunlari:", style: AppStyle.medium(Colors.white)),
            _buildWeekCalendar(data),
          ],
        ),
      );
    });
  }
  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppStyle.caption(Colors.white)),
        Text(value, style: AppStyle.bodyTexBold(Colors.white)),
      ],
    );
  }
  Widget _buildDivider() => Divider(color: Colors.grey);
  Widget _buildWeekCalendar(ClientResult data) {
    final DateTime now = DateTime.now();
    final DateTime startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    return Table(
      children: [
        TableRow(
          children: List.generate(7, (index) {
            final DateTime day = startOfWeek.add(Duration(days: index));
            final int dayIndex = index + 1;
            final bool isHighlighted = _isDayHighlighted(data, dayIndex);
            return Container(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              margin: EdgeInsets.symmetric(horizontal: 1.w),
              decoration: BoxDecoration(
                color: isHighlighted ? AppColors.green : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: isHighlighted ? AppColors.green : Colors.grey,),
              ),
              child: Column(
                children: [
              Text(
                          ["Du", "Se", "Ch", "Pa", "Ju", "Sh", "Ya"][day.weekday - 1],
                          style: AppStyle.caption(Colors.white),
                        ),
                  Text(
                    "${day.day}",
                    style: TextStyle(
                      color: isHighlighted ? Colors.white : Colors.white,
                      fontWeight: isHighlighted ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ],
    );
  }

  bool _isDayHighlighted(ClientResult data, int dayIndex) {
    switch (dayIndex) {
      case 1:
        return data.h1 == 1;
      case 2:
        return data.h2 == 1;
      case 3:
        return data.h3 == 1;
      case 4:
        return data.h4 == 1;
      case 5:
        return data.h5 == 1;
      case 6:
        return data.h6 == 1;
      case 7:
        return data.h7 == 1;
      default:
        return false;
    }
  }
}