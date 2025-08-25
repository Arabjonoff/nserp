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

class ReturnOrderBloc{
  final Repository _repository = Repository();
  final _fetchOrderInfo = PublishSubject<List<OrderResult>>();
  Stream<List<OrderResult>> get getOrderStream => _fetchOrderInfo.stream;

  Future<void> getAllOrder(String startDate, String endDate, int idSkl) async {
    List<ClientDebtModel> clientDebt = await _repository.getDebtBase();
    List<ClientResult> clientBase = await _repository.getClientBase("");
    List<StaffResult> staffBase = await _repository.getStaffBase();

    HttpResult result = await _repository.getReturnOrder(startDate, endDate, idSkl);
    if (result.isSuccess) {
      var data = OrderModel.fromJson(result.result);
      Map<int, String> staffMap = {for (var staff in staffBase) staff.id: staff.name};
      Map<String, ClientResult> clientMap = {for (var client in clientBase) client.idT: client};
      Map<String, ClientDebtModel> clientDebtMap = {for (var debt in clientDebt) debt.idToch: debt};

      for (var order in data.data) {
        order.staff = staffMap[order.idAgent] ?? "";

        if (clientMap.containsKey(order.idT)) {
          var client = clientMap[order.idT]!;
          order.clientPhone = client.tel;
          order.clientTarget = client.manzil;
          order.clientAddress = client.muljal;
          order.osK = client.debtUzs;
          order.osKS = client.debtUsd;
        }

        if (clientDebtMap.containsKey(order.idT)) {
          var debt = clientDebtMap[order.idT]!;
          order.osK = debt.osK;
          order.osKS = debt.osKS;
        }
      }
      _fetchOrderInfo.sink.add(data.data);
    } else if (result.code == 401) {
      HttpResult res = await _repository.login(
        CacheService.getName(),
        CacheService.getPassword(),
        CacheService.getDb(),
        CacheService.getBaseUrl(),
      );
      if (res.isSuccess) {
        // CacheService.clearToken();
        CacheService.saveToken(res.result['jwt']);
        await getAllOrder(startDate, endDate, idSkl);
      }
    }
  }
  deleteOrderItem(context,id)async{
    HttpResult result = await _repository.returnDeleteOrder(id);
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
    HttpResult result = await _repository.lockOrderVoz(id,prov);
    if(result.result['status'] == true){
      await getAllOrder(DateFormat('yyyy-MM-dd').format(DateTime.now()),DateFormat('yyyy-MM-dd').format(DateTime.now()),CacheService.getidSkl());
      ToastDialog.showSuccessToast(context, result.result['message']);
    }else{
      ToastDialog.showErrorToast(context, result.result['message'], result.code);
    }
  }
}
final returnOrderBloc = ReturnOrderBloc();