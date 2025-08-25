import 'dart:convert';

import 'package:intl/intl.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/model/cash/cash_model.dart';
import 'package:nserp/src/model/client/staff_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:rxdart/rxdart.dart';

class CashBloc{
  final Repository _repository = Repository();
  final _fetchCashInfo = PublishSubject<List<PaymentResult>>();
  Stream<List<PaymentResult>> get getCashStream => _fetchCashInfo.stream;

  getCashAll(DateTime date,String obj,bool search)async{
    List<StaffResult> staffBase = await _repository.getStaffBase();
    List<PaymentResult> paymentBase = await _repository.getCashBase(obj);
    if(search == false){
      if(paymentBase.isEmpty){
        HttpResult result = await _repository.getPaymentsDaily(date);
        var data = cashModelFromJson(json.encode(result.result));
        for(int i =0;i<data.data.length;i++){
          for(int j=0; j<data.data[i].tl1.length;j++){
            for(int n =0;n<staffBase.length;n++){
              if(data.data[i].tl1[j].idAgent == CacheService.getIdAgent()){
                if(data.data[i].tl1[j].idAgent == staffBase[n].id){
                  data.data[i].tl1[j].agent = staffBase[n].name;
                }
              }
            }
            await _repository.saveCashBase(data.data[i].tl1[j]);
          }
          _fetchCashInfo.sink.add(data.data[i].tl1);
        }
      }else{
        for(int i =0; i<paymentBase.length;i++){
          for(int j =0;j<staffBase.length;j++){
            if(paymentBase[i].idAgent == staffBase[j].id){
              paymentBase[i].agent = staffBase[j].name;
            }
          }
        }
        _fetchCashInfo.sink.add(paymentBase);
      }
    }else{
      for(int i =0; i<paymentBase.length;i++){
        for(int j =0;j<staffBase.length;j++){
          if(paymentBase[i].idAgent == staffBase[j].id){
            paymentBase[i].agent = staffBase[j].name;
          }
        }
      }
      _fetchCashInfo.sink.add(paymentBase);
    }
  }
  addCash(data)async{
    await _repository.saveCashBase(data);
    await getCashAll(DateTime.now(),'',false);
  }
  cashDelete(date,obj,id)async{
    await _repository.deleteCashBase(id);
    await getCashAll(date,obj,false);
  }
  cashUpdate(id)async{
    await _repository.updateCashBase(id);
    await getCashAll(DateTime.now(),'',false);
  }
  getCashDateID()async{
    HttpResult result = await _repository.getDatePayment();
    if(result.result["status"] == true){
      if(result.result["ID"].runtimeType == String){
        CacheService.saveGetId(int.parse(result.result["ID"]));
      }else{
        CacheService.saveGetId(result.result["ID"]);
      }
    }
  }
  cashClear(DateTime date,String obj)async{
    await _repository.clearCashBase();
    await getCashAll(date,obj,false);
  }
}
final cashBloc = CashBloc();