import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/warehouse/warehouse_list_bloc.dart';
import 'package:nserp/src/model/all_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/ui/main/menu/tarnsaction/transaction_add_screen.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/widget/button_widget.dart';
import 'package:nserp/src/widget/textfield_widget.dart';

class TransactionDocScreen extends StatefulWidget {
  const TransactionDocScreen({super.key});

  @override
  State<TransactionDocScreen> createState() => _TransactionDocScreenState();
}

class _TransactionDocScreenState extends State<TransactionDocScreen> {
  final Repository _repository = Repository();
  bool isLoading = false;
  TextEditingController controllerFrom = TextEditingController(text: CacheService.getIdSklName());
  TextEditingController controllerTo = TextEditingController();
  TextEditingController controllerToName = TextEditingController();
  TextEditingController controllerComment = TextEditingController();
  TextEditingController controllerDate = TextEditingController(text: DateTime.now().toString().substring(0,10));
  @override
  void initState() {
    controllerFrom.text = CacheService.getIdSklName();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text("O'tkazma hujjati"),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          TextFiledWidget(hinText: "Sana", controller: controllerDate,enable:false,),
          TextFiledWidget(hinText: "Ombardan", controller: controllerFrom,enable: false,suffixIcon: Icons.arrow_drop_down_outlined,onTap: (){
          },),
          TextFiledWidget(hinText: "Omborga", controller: controllerToName,enable:false,suffixIcon: Icons.arrow_drop_down_outlined,onTap: (){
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
                                        if(data[index].name == CacheService.getIdSklName()){
                                          return Container();
                                        }else{
                                          return ListTile(
                                            onTap: (){
                                              setState(() {
                                                controllerTo.text = data[index].id.toString();
                                                controllerToName.text = data[index].name;
                                              });
                                              Navigator.pop(context);
                                            },
                                            leading: Text("$index"),
                                            title: Text(data[index].name),
                                          );
                                        }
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
          }),
          TextFiledWidget(hinText: "Izoh", controller: controllerComment),
          SizedBox(height: 34.spMin,),
          ButtonWidget(isLoad: isLoading,text: "Saqalsh", onTap: ()async {
            HttpResult getDoc = await _repository.getDoc(5);
            setState(() => isLoading = true);
            Map data = {
              "NDOC": getDoc.result["NDOC"],
              "SANA":DateFormat('yyyy-MM-dd').format(DateTime.now()),
              "IZOH": controllerComment.text,
              "ID_HODIM":CacheService.getIdAgent(),
              "ID_SKL": CacheService.getidSkl(),
              "ID_SKL_TO":controllerTo.text,
              "YIL": DateTime.now().year,
              "OY":DateTime.now().month
            };
            HttpResult res = await _repository.warehouseTransfer(data);
            if(res.result["status"] == true){
              setState(() => isLoading = false);
              CacheService.saveNdoc(res.result["id"]);
            }else{
              setState(() => isLoading = false);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.result["message"])));
            }
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (ctx){
              return  TransactionAddScreen();
            }));
          })
        ]
      ),
    );
  }
}
