
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/client/client_debt_model.dart';
import 'package:nserp/src/model/client/client_modal.dart';
import 'package:nserp/src/model/client/staff_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/model/order/order_model.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:rxdart/rxdart.dart';

class OrderBloc{
  final Repository _repository = Repository();
  final _fetchOrderInfo = PublishSubject<List<OrderResult>>();
  Stream<List<OrderResult>> get getOrderStream => _fetchOrderInfo.stream;

  getAllOrder(startDate, endDate, idSkl) async{
    List<ClientDebtModel> clientDebt  = await _repository.getDebtBase();
    List<ClientResult> clientBase  = await _repository.getClientBase("");
    List<StaffResult> staffBase = await _repository.getStaffBase();
    HttpResult result = await _repository.getOrder(startDate, endDate, idSkl);
    if(result.isSuccess){
      var data = OrderModel.fromJson(result.result);
      for(int i = 0;i<data.data.length;i++){
        for(int j =0;j<staffBase.length;j++){
          if(data.data[i].idAgent == staffBase[j].id){
            data.data[i].staff = staffBase[j].name;
            print(data.data[i].staff);
          }
        }
        for(int k =0; k<clientBase.length;k++){
          if(data.data[i].idT == clientBase[k].idT){
            data.data[i].clientPhone = clientBase[k].tel;
            data.data[i].clientTarget = clientBase[k].manzil;
            data.data[i].clientAddress = clientBase[k].muljal;
            data.data[i].osK = clientBase[k].debtUzs;
            data.data[i].osKS = clientBase[k].debtUsd;
          }
        }
        for(int k =0; k<clientDebt.length;k++){
          if(data.data[i].idT == clientDebt[k].idToch){
            data.data[i].osK = clientDebt[k].osK;
            data.data[i].osKS = clientDebt[k].osKS;
          }
        }
      }
      _fetchOrderInfo.sink.add(data.data);
    } if(result.result["message"] == "Expired token"){
      HttpResult res = await _repository.login(CacheService.getName(), CacheService.getPassword(), CacheService.getDb(),CacheService.getBaseUrl());
      CacheService.clear();
      CacheService.saveToken(res.result['jwt']);
      await getAllOrder(startDate, endDate, idSkl);
    }
  }
  deleteOrderItem(context,id)async{
    HttpResult result = await _repository.deleteOrder(id);
    if(result.result["status"] == true){
      await getAllOrder(DateFormat('yyyy-MM-dd').format(DateTime.now()),DateFormat('yyyy-MM-dd').format(DateTime.now()),CacheService.getidSkl());
      ToastDialog.showSuccessToast(context, result.result['message']);
      Navigator.pop(context);
      Navigator.pop(context);
    }else{
      ToastDialog.showErrorToast(context, result.result['message'], result.code);
    }
  }
  lockOrder(context,id,prov)async{
    HttpResult result = await _repository.lockOrder(id,prov);
    if(result.result['status'] == true){
      await getAllOrder(DateFormat('yyyy-MM-dd').format(DateTime.now()),DateFormat('yyyy-MM-dd').format(DateTime.now()),CacheService.getidSkl());
      ToastDialog.showSuccessToast(context, result.result['message']);
    }else{
      ToastDialog.showErrorToast(context, result.result['message'], result.code);
    }
  }
}
final orderBloc = OrderBloc();