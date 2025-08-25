
import 'dart:convert';

import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/model/client/client_debt_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:rxdart/rxdart.dart';

class DebtClientBloc{
  final Repository _repository = Repository();
  final _fetchDebtInfo = PublishSubject<List<ClientDebtModel>>();
  Stream<List<ClientDebtModel>> get getDebtStream => _fetchDebtInfo.stream;

  getAllDebt()async{
    List<ClientDebtModel> clientDebtBase = await _repository.getDebtBase();
    if(clientDebtBase.isEmpty){
      HttpResult result = await _repository.getClientDebt();
      if(result.isSuccess){
        var data = clientDebtModelFromJson(json.encode(result.result));
        for(int i =0; i<data.length;i++){
          await _repository.saveDebtBase(data[i]);
        }
      }
    }else{
      _fetchDebtInfo.sink.add(clientDebtBase);
    }
  }
}
final debtClientBloc = DebtClientBloc();
