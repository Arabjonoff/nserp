
import 'package:nserp/src/model/all_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:rxdart/rxdart.dart';

import '../../api/repository.dart';

class ClientTypeBloc{
  final Repository _repository = Repository();
  final _fetchClientTypeInfo= PublishSubject<List<AllResult>>();
  Stream<List<AllResult>> get getClientTypeStream => _fetchClientTypeInfo.stream;

  getClientType()async{
    List<AllResult> clientTypeBase = await _repository.getClientActivityBase();
    if(clientTypeBase.isEmpty){
      HttpResult result = await _repository.getClientActivity();
      var data = AllModel.fromJson(result.result);
      for(int i =0; i<data.data.length;i++){
        await _repository.saveClientActivityBase(data.data[i]);
      }
      _fetchClientTypeInfo.sink.add(data.data);
    }else{
      _fetchClientTypeInfo.sink.add(clientTypeBase);
    }
  }
}
final clientTypeBloc = ClientTypeBloc();