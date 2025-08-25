
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/model/all_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:rxdart/rxdart.dart';

class ClientRegionBloc{
  final Repository _repository = Repository();
  final _fetchClientRegionInfo= PublishSubject<List<AllResult>>();
  Stream<List<AllResult>> get getClientRegionStream => _fetchClientRegionInfo.stream;

  getClientRegion()async{
    List<AllResult> clientRegionBase = await _repository.getClientRegionBase();
    if(clientRegionBase.isEmpty){
      HttpResult result = await _repository.getClientRegion();
      var data = AllModel.fromJson(result.result);
      for(int i =0; i<data.data.length;i++){
        await _repository.saveClientRegionBase(data.data[i]);
      }
      _fetchClientRegionInfo.sink.add(data.data);
    }else{
      _fetchClientRegionInfo.sink.add(clientRegionBase);
    }
  }
}
final clientRegionBloc = ClientRegionBloc();