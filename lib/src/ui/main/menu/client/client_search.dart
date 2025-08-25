
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nserp/main.dart';
import 'package:nserp/src/bloc/client/client_bloc.dart';
import 'package:nserp/src/model/client/client_modal.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/theme/app_theme.dart';
import 'package:nserp/src/utils/rx_bus.dart';
import 'package:provider/provider.dart';

class ClientSearch extends StatefulWidget {
  int tp;
   ClientSearch({super.key, this.tp=0});

  @override
  State<ClientSearch> createState() => _ClientSearchState();
}

class _ClientSearchState extends State<ClientSearch> {
  @override
  void initState() {
    clientBloc.getAll('',false);
    super.initState();
  }
  @override
  void dispose() {
    clientBloc.getAll('',false);
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    ThemeProvider provider = Provider.of(context);
    final themeTextColor = provider.themeMode().textColor;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: CupertinoSearchTextField(
          onChanged: (i) async {
            await clientBloc.getAll(i,true);
          },
          placeholder: "Qidiruv...",
          style: AppStyle.bodyTex(themeTextColor),
        ),
      ),
      body: StreamBuilder<List<ClientResult>>(
          stream: clientBloc.getClientStream,
          builder: (context, snapshot) {
            if(snapshot.hasData){
              var data = snapshot.data!;
              return Scrollbar(
                child: ListView.builder(
                    itemCount: data.length+1,
                    itemBuilder: (ctx,index){
                      if(index==0){
                        return  ListTile(
                            title: Text("Mol yetkazuchini ko'rsatish",style: AppStyle.caption(Colors.white),),
                            trailing: CupertinoSwitch(value: widget.tp == data[index].tp, onChanged: (bool value) {
                              setState(() {
                                if(value){
                                  widget.tp = 1;
                                }else{
                                  widget.tp = 0;
                                }
                              });
                            },)
                        );
                      }else{
                        if(widget.tp == data[index-1].tp){
                          return GestureDetector(
                            onTap: (){
                              RxBus.post(data[index-1].idT.toString(),tag: "clientIdT");
                              RxBus.post(data[index-1].name.toString(),tag: "clientName");
                              RxBus.post(data[index-1].idHodimlar.toString(),tag: "ID_HODIMLAR");
                              RxBus.post(data[index-1].idAgent.toString(),tag: "ID_AGENT");
                              RxBus.post(data[index-1].idKlass.toString(),tag: "idKlass");
                              RxBus.post(data[index-1].idFaol.toString(),tag: "idFaol");
                              RxBus.post(data[index-1].id.toString(),tag: "idHaridor");
                              Navigator.pop(context);
                            },
                            child: Container(
                              margin: EdgeInsets.symmetric(horizontal: 12.w),
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(15)
                              ),
                              width:MediaQuery.of(context).size.width,
                              child: Card(
                                child: Padding(
                                  padding:  EdgeInsets.only(left: 12.h,bottom: 8.h),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.max,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      data[index-1].tp == 1?Text("Mol yetkazuvchi",style: AppStyle.caption(Colors.grey),):Text("Xaridor",style: AppStyle.caption(Colors.grey),),
                                      Text("${data[index-1].idT} - ${data[index-1].name}",style: AppStyle.medium(themeTextColor),),
                                      SizedBox(height: 4.h,),
                                      data[index-1].naqd==1?Text("Qarzi: Ushbu xaridorga qarz hisoblanmaydi",):Text("Qarzi: ${priceFormat(data[index-1].debtUzs.toInt())} so'm ${priceFormat(data[index-1].debtUsd)} \$",style: AppStyle.caption(themeTextColor),)
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }
                        else{
                          return SizedBox();
                        }
                      }
                    }),
              );
            }
            else{
              return SizedBox();
            }
          }
      ),
    );
  }
}
