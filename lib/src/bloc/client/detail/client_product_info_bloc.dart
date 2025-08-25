import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:rxdart/rxdart.dart';

import '../../../model/order/order_model.dart';

class ClientProductInfoBloc{
  final Repository _repository = Repository();
  final _fetchClientProductInfo = PublishSubject<List<OrderResult>>();
  Stream<List<OrderResult>> get getClientProductInfo => _fetchClientProductInfo.stream;

  getAllProductInfo(idT, startDate, endDate, idSkl)async{
    HttpResult result = await _repository.getSkl2(idT, startDate, endDate, idSkl);
    var data = OrderModel.fromJson(result.result);
        _fetchClientProductInfo.sink.add(data.data);
    }
}
final clientProductInfoBloc = ClientProductInfoBloc();