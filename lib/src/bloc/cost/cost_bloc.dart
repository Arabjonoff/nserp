
import 'dart:convert';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/model/all_model.dart';
import 'package:nserp/src/model/cash/cash_model.dart';
import 'package:nserp/src/model/client/staff_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:rxdart/rxdart.dart';

class CostBloc{
  final Repository _repository = Repository();
  final _fetchCostInfo = PublishSubject<List<CostResult>>();
  Stream<List<CostResult>> get  getStreamCost => _fetchCostInfo.stream;

  getAllCost(DateTime date)async{
    List<StaffResult> staffBase = await _repository.getStaffBase();
    List<AllResult> expenseBase = await _repository.getExpenseTypeBase();
    HttpResult result = await _repository.getExpense(date);
    if(result.isSuccess){
      var data = cashModelFromJson(json.encode(result.result));
      for(int i =0;i<data.data.length;i++){
        for(int j =0;j<data.data[i].tHar.length; j++){
          for(int p=0;p<staffBase.length;p++){
            if(data.data[i].tHar[j].idAgent == staffBase[p].id){
                data.data[i].tHar[j].agent = staffBase[p].name;
            }
          }
          for(int p=0;p<expenseBase.length;p++){
            if(data.data[i].tHar[j].idNima == expenseBase[p].id){
              data.data[i].tHar[j].name = expenseBase[p].name;
            }
          }
        }
        _fetchCostInfo.sink.add(data.data[i].tHar);
      }
    }
  }
}
final costBloc = CostBloc();