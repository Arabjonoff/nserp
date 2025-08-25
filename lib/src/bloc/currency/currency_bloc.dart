import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/model/all_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:rxdart/rxdart.dart';

class CurrencyBloc{
  final _repository = Repository();
  final _fetchCurrency = PublishSubject<List<AllResult>>();
  Stream<List<AllResult>> get getCurrencyStream => _fetchCurrency.stream;

  getCurrency()async{
    HttpResult getCurrency = await _repository.getCurrencyTypeApi();
    if(getCurrency.isSuccess){
      CacheService.saveCurrency(getCurrency.result['KURS']??0);
    }
  }
  getCurrencyList()async{
    HttpResult getCurrency = await _repository.getCurrencyList();
    if(getCurrency.isSuccess){
      var data = AllModel.fromJson(getCurrency.result);
      _fetchCurrency.sink.add(data.data);
    }
  }
}
final CurrencyBloc currencyBloc =CurrencyBloc();
