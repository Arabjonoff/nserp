import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/model/all_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:rxdart/rxdart.dart';
class ExpenseTypeBloc{
  final Repository _repository = Repository();
  final _fetchExpenseInfo = PublishSubject<List<AllResult>>();
  Stream<List<AllResult>> get getStream => _fetchExpenseInfo.stream;
  getAllExpense()async{
    List<AllResult> expenseBase = await _repository.getExpenseTypeBase();
    _fetchExpenseInfo.sink.add(expenseBase);
    if(expenseBase.isEmpty){
      HttpResult result = await _repository.getExpenseType();
      if(result.isSuccess){
        var data = AllModel.fromJson(result.result);
        for(int i =0;i<data.data.length;i++){
          _repository.saveExpenseBase(data.data[i]);
        }
        _fetchExpenseInfo.sink.add(data.data);
      }
    }else{
      _fetchExpenseInfo.sink.add(expenseBase);
    }
  }
}
final expenseTypeBloc = ExpenseTypeBloc();