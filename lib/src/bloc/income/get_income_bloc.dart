import 'package:flutter/material.dart';
import 'package:nserp/main.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/dialog/bottom_dialog.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/client/staff_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/model/income/get_income_model.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:rxdart/rxdart.dart';
class GetIncomeBloc{
  final Repository _repository = Repository();
  final _fetchIncomeInfo = PublishSubject<IncomeModel>();
  Stream<IncomeModel> get getIncomeStream => _fetchIncomeInfo.stream;
  getAllIncome(BuildContext context,year,month,idSkl)async{
    List<StaffResult> staff = await _repository.getStaffBase();
    try{
      HttpResult res = await _repository.prz(year,month);
      if(res.isSuccess){
        var data = IncomeModel.fromJson(res.result);
        for(int i =0; i<data.data.length; i++){
          for(int j=0;j<staff.length;j++){
            if(data.data[i].idHodim == staff[j].id){
              data.data[i].staff = staff[j].name;
            }
          }
        }
        _fetchIncomeInfo.sink.add(data);
      }else if(res.result['message'] =="Expired token"){
        ToastDialog.showErrorToast(context, res.result['message'], res.code);
        BottomDialog.shoRefreshToken(context);
      }
      else{
        ToastDialog.showErrorToast(context, res.result['message'], res.code);
      }
    }catch(e){
      print(e);
    }
  }
  lockOrder(context,data,selectedDate)async{
    HttpResult result = await _repository.prz0_prov(data);
    if(result.result['status'] == true){
      await getAllIncome(context,selectedDate.year,selectedDate.month,CacheService.getidSkl());
      ToastDialog.showSuccessToast(context, result.result['message']);
      Navigator.pop(context);
    }else{
      ToastDialog.showErrorToast(context, result.result['message'], result.code);
    }
  }
  deleteIncome(id,date, month,context)async{
    HttpResult result = await _repository.prz0_del(id,date,month);
    if(result.result['status'] == true){
      await getAllIncome(context,DateTime.now().year,DateTime.now().month,CacheService.getidSkl());
      ToastDialog.showSuccessToast(context, result.result['message']);
      Navigator.pop(context);
    }else{
      ToastDialog.showErrorToast(context, result.result['message'], result.code);
    }
  }
}
final incomeBloc = GetIncomeBloc();