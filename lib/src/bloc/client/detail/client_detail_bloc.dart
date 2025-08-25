
import 'dart:convert';

import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/model/client/client_detail_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:rxdart/rxdart.dart';

class ClientDetailBloc{
  final Repository _repository =  Repository();
  final _fetchClientDetailInfo = PublishSubject<List<ClientDetailModel>>();
  Stream<List<ClientDetailModel>> get getClientDetailStream => _fetchClientDetailInfo.stream;

  getAllClient(year, month, idT)async{
    HttpResult result = await _repository.clientDetail(year, month, idT);
    var data = clientDetailModelFromJson(json.encode(result.result));
    _fetchClientDetailInfo.sink.add(data);
  }
}
final clientDetailBloc = ClientDetailBloc();