import 'package:flutter/material.dart';
import 'package:nserp/src/bloc/client/staff_bloc.dart';
import 'package:nserp/src/bloc/permission_bloc.dart';
import 'package:nserp/src/dialog/center_dialog.dart';
import 'package:nserp/src/model/client/staff_model.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/ui/main/menu/staff/agent_permission.dart';
import 'package:nserp/src/ui/main/menu/staff/staff_permission_screen.dart';
import 'package:nserp/src/utils/cache.dart';

class StaffScreen extends StatefulWidget {
  const StaffScreen({super.key});

  @override
  State<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends State<StaffScreen> {
  @override
  void initState() {
    staffBloc.getAllStaff();
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Hodimlar",style: AppStyle.medium(Colors.black),),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: ()async{
          await staffBloc.clearStaffBase();
        },
        child: StreamBuilder<List<StaffResult>>(
          stream: staffBloc.getStaffStream,
          builder: (context, snapshot) {
            if(snapshot.hasData){
              var data = snapshot.data!;
              return ListView.builder(
                itemCount: data.length,
                  itemBuilder: (ctx,index){
                  if(CacheService.getIdAgent() == data[index].id){
                    return SizedBox();
                  }else{
                    return GestureDetector(
                      onTap: (){
                        if(data[index].tip == 1){
                          Navigator.push(context, MaterialPageRoute(builder: (builder){
                            return AgentPermissionScreen(data: data[index]);
                          }));
                        }
                        else{
                          Navigator.push(context, MaterialPageRoute(builder: (builder){
                            return StaffPermissionScreen(data: data[index]);
                          }));
                        }
                      },
                      child: Card(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8,vertical: 1),
                            decoration: BoxDecoration(
                                color: AppColors.green,
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(5),
                                  bottomRight: Radius.circular(5),
                                )
                            ),
                            child: getTip(data[index].tip),
                          ),
                          SizedBox(height: 8,),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8.0),
                            child: Text(data[index].name,style: AppStyle.medium(Colors.black),),
                          ),
                          SizedBox(height: 8,),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8.0),
                            child: Text(data[index].tel,style: AppStyle.bodyTexBold(Colors.white),),
                          ),
                        ],
                      )),
                    );
                  }
              });
            }else{
              return CenterDialog.showLoadingScreen(context);
            }
          }
        ),
      ),
    );
  }
  Widget getTip(int tip){
    switch(tip){
      case 0:
        return Text("Admin",style: AppStyle.caption(Colors.white),);
        case 1:
        return Text("Agent",style: AppStyle.caption(Colors.white),);
      case 2:
        return Text("Omborchi",style: AppStyle.caption(Colors.white),);
      case 3:
        return Text("Kassir",style: AppStyle.caption(Colors.white),);
        default:
        return Text("Noma'lum",style: AppStyle.caption(Colors.white),);
    }
  }
}
