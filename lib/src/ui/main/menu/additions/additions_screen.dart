import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/all_bloc.dart';
import 'package:nserp/src/dialog/center_dialog.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/all_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/widget/button_widget.dart';
import 'package:nserp/src/widget/textfield_widget.dart';

class AdditionsScreen extends StatefulWidget {
  const AdditionsScreen({super.key});

  @override
  State<AdditionsScreen> createState() => _AdditionsScreenState();
}

class _AdditionsScreenState extends State<AdditionsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final Repository _repository = Repository();
  TextEditingController controller = TextEditingController();
  TextEditingController currency = TextEditingController();

  @override
  void initState() {
    currency = TextEditingController(text: CacheService.getCurrency().toString());
    allBloc.getProductAll();
    super.initState();
    _tabController = TabController(length: 3, vsync: this); // 3 ta tab
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(onPressed: (){
            showDialog(context: context, builder: (builder){
              return AlertDialog(
                  contentPadding: EdgeInsets.zero,
                  title: Text("Valyuta kursni o'zgartirish",style: AppStyle.medium(Colors.black),),
                  content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFiledWidget(hinText: "Valyuta kursi", controller: currency),
                        SizedBox(height: 16.h,),
                        ButtonWidget(text: "Qo'shish", onTap: ()async{
                          Map data = {
                            "SANA":DateFormat("yyyy-MM-dd").format(DateTime.now()),
                            "KURS":currency.text
                          };
                          HttpResult res = await _repository.addCurrency(data);
                          if(res.result['status']){
                            CacheService.saveCurrency(int.parse(currency.text));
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
          }, icon: Icon(Icons.money,color: AppColors.green,))
        ],
        title: const Text("Qo'shimchalar"),
        bottom: TabBar(
          dividerColor: Colors.transparent,
          padding: EdgeInsets.zero,
          isScrollable: true,
          controller: _tabController,
          onTap: (index) {
            if (index == 0) {
              allBloc.getProductAll();
            } else if (index == 1) {
              allBloc.getzQuantityAll();
            }
            else if (index == 2) {
              allBloc.getFrimaAll();
            }
          },
          tabs: const [
            Tab(text: "Tovar turi"),
            Tab(text: "Tovar birligi"),
            Tab(text: "Firmasi"),
          ],
          labelStyle: AppStyle.bodyTexBold(Colors.black),
          indicatorColor: AppColors.green,
        ),
      ),
      floatingActionButton: Card(
          color: AppColors.green,
          child: TextButton(onPressed: () {
            if (_tabController.index == 0) {
              _saveProductType("Tovar turini kiriting", controller);
            }
            else if (_tabController.index == 1) {
              _saveProductType("Tovar birligini kiriting", controller);
            }
            else if (_tabController.index == 2) {
              _saveProductType("Firmasini kiriting", controller);
            }
          },
              child: Text(
                "Yangi kirtish", style: AppStyle.medium(Colors.black),))
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await allBloc.clearAllBloc();
        },
        child: StreamBuilder<List<AllResult>>(
            stream: allBloc.getAllStream,
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                List<AllResult> data = snapshot.data!;
                return ListView.builder(
                    padding: EdgeInsets.only(top: 12, bottom: 100),
                    itemCount: data.length,
                    itemBuilder: (ctx, index) {
                      return Card(
                        child: ListTile(
                          leading: Text("${index + 1}"),
                          title: Text(data[index].name, style: AppStyle
                              .bodyTexBold(Colors.black),),
                          trailing: IconButton(onPressed: () {
                            CenterDialog.showDeleteDialog(context, () async {
                              Future<HttpResult> res;
                              if (_tabController.index == 0) {
                                Navigator.pop(context);
                                res = _repository.deleteProductType(
                                    data[index].name, data[index].id);
                                if (await res.then((value) =>
                                value.result['status'])) {
                                  await allBloc.clearAllBloc();
                                  ToastDialog.showSuccessToast(
                                      context, "Muvaffaqiyatli o'chirildi");
                                }
                                else {
                                  ToastDialog.showErrorToast(
                                      context, "Xatolik yuz berdi", 0);
                                  Navigator.pop(context);
                                }
                                await allBloc.getProductAll();
                              }
                              else if (_tabController.index == 1) {
                                Navigator.pop(context);
                                res = _repository.deleteQuantityType(
                                    data[index].name, data[index].id);
                                if (await res.then((value) =>
                                value.result['status'])) {
                                  await allBloc.clearAllBloc();
                                  ToastDialog.showSuccessToast(
                                      context, "Muvaffaqiyatli o'chirildi");
                                }
                                else {
                                  ToastDialog.showErrorToast(
                                      context, "Xatolik yuz berdi", 0);
                                  Navigator.pop(context);
                                }
                                await allBloc.getzQuantityAll();
                              }
                              else if (_tabController.index == 2) {
                                Navigator.pop(context);
                                res = _repository.deleteFirmaType(
                                    data[index].name, data[index].id);
                                if (await res.then((value) =>
                                value.result['status'])) {
                                  await allBloc.clearAllBloc();
                                  ToastDialog.showSuccessToast(
                                      context, "Muvaffaqiyatli o'chirildi");
                                }
                                else {
                                  ToastDialog.showErrorToast(
                                      context, "Xatolik yuz berdi", 0);
                                  Navigator.pop(context);
                                }
                                await allBloc.getFrimaAll();
                              }
                            }, false);
                          }, icon: const Icon(
                            Icons.delete, color: Colors.red,)),
                        ),
                      );
                    });
              } else {
                return const Center(child: CircularProgressIndicator());
              }
            }
        ),
      ),

    );
  }
  void _saveProductType(String name, TextEditingController controller) {
    showModalBottomSheet(
      isScrollControlled: true,
      useRootNavigator: true,
      context: context,
      builder: (ctx) {
        return SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFiledWidget(hinText: name, controller: controller),
              const SizedBox(height: 12),
              ButtonWidget(
                text: "Saqlash",
                onTap: () => _handleSave(controller, ctx),
              ),
              SizedBox(height: 32.h),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleSave(TextEditingController controller, BuildContext context) async {
    if (controller.text.isEmpty) {
      _showErrorToast(context, _getErrorMessage());
      return;
    }

    HttpResult res;
    switch (_tabController.index) {
      case 0:
        res = await _repository.postProductType(controller.text);
        break;
      case 1:
        res = await _repository.postQuantityType(controller.text);
        break;
      case 2:
        res = await _repository.postFirmaType(controller.text);
        break;
      default:
        return;
    }

    if (res.result['status']) {
      if (_tabController.index == 0) {
        await _repository.clearProductTypeBase();
        await allBloc.getProductAll();
      }
      else if (_tabController.index == 1) {
        await _repository.clearQuantityTypeBase();
        await allBloc.getzQuantityAll();
      }
      else if (_tabController.index == 2) {
        await _repository.clearFirmaTypeBase();
        await allBloc.getFrimaAll();
      }
      ToastDialog.showSuccessToast(context, "Muvaffaqiyatli saqlandi");
      controller.clear();
      Navigator.pop(context);
    }
  }

  String _getErrorMessage() {
    switch (_tabController.index) {
      case 0:
        return "Tovar turi kiriting";
      case 1:
        return "Tovar birligini kiriting";
      case 2:
        return "Firmasini kiriting";
      default:
        return "";
    }
  }

  void _showErrorToast(BuildContext context, String message) {
    ToastDialog.showErrorToast(context, message, 0);
  }
}