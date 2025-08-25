
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/model/all_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:rxdart/rxdart.dart';

class WarehouseTypeBloc{
  final Repository _repository = Repository();
  final _fetchWarehouseTypeInfo = PublishSubject<List<AllResult>>();
  Stream<List<AllResult>> get getWareHouseTypeStream => _fetchWarehouseTypeInfo.stream;
  getAllWarehouseType()async{
    List<AllResult> warehouseType = await _repository.getWareHouseTypeBase();
    if(warehouseType.isEmpty){
      HttpResult result = await _repository.getWareHouseType();
      if(result.isSuccess){
        var data = AllModel.fromJson(result.result);
        for(int i = 0; i<data.data.length;i++){
          await _repository.saveWareHouseTypeBase(data.data[i]);
        }
        _fetchWarehouseTypeInfo.sink.add(data.data);
      }
    }else{
      _fetchWarehouseTypeInfo.sink.add(warehouseType);
    }
  }
}
final warehouseTypeBloc = WarehouseTypeBloc();