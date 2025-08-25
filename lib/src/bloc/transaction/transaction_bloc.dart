import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/model/all_model.dart';
import 'package:nserp/src/model/order/order_model.dart';
import 'package:rxdart/rxdart.dart';

class TransactionBloc{
  final Repository _repository = Repository();
  final _fetchTransactionInfo = PublishSubject<List<OrderResult>>();
  Stream<List<OrderResult>> get getTransactionStream => _fetchTransactionInfo.stream;

  getAllTransaction(year, month, idSkl)async{
    var result = await _repository.getWarehouseTransfer(year, month, idSkl);
    var warehouse = await _repository.getWareHouseList();
    if(result.isSuccess){
      var warehouseData = AllModel.fromJson(warehouse.result);
      var data = OrderModel.fromJson(result.result);
      for(var i = 0; i < data.data.length; i++){
        for(var j = 0; j < warehouseData.data.length; j++){
          if(data.data[i].id_skl_to == warehouseData.data[j].id){
            data.data[i].clientTarget = warehouseData.data[j].name;
          }
          }
      }
      _fetchTransactionInfo.sink.add(data.data);
    }
  }
}
TransactionBloc transactionBloc = TransactionBloc();