import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/model/balance/balance_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:rxdart/rxdart.dart';

class BalanceBloc{
  final Repository _repository = Repository();
  final _fetchBalanceInfo = PublishSubject<BalanceModel>();
  Stream<BalanceModel> get  getBalanceStream => _fetchBalanceInfo.stream;

  getAllBalance(date)async{
    HttpResult result = await _repository.getBalance(date);
    if(result.isSuccess){
      var data = BalanceModel.fromJson(result.result);
      data.balance = (data.sklSm+data.kzSm+data.tlSm)-(data.psSm-data.oySm);
      data.balanceUsd = (data.sklSmS+data.kzSmS+data.tlSmS)-(data.psSmS-data.oySmS);
      _fetchBalanceInfo.sink.add(data);
    }
  }
}
final balanceBloc = BalanceBloc();