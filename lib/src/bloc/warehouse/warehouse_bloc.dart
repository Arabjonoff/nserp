
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/model/warehouse/warehouse_model.dart';
import 'package:rxdart/rxdart.dart';

class WarehouseBloc{
  final Repository _repository = Repository();
  final _fetchWarehouseInfo = PublishSubject<List<WarehouseResult>>();
  Stream<List<WarehouseResult>> get getWareHouseStream => _fetchWarehouseInfo.stream;

  getAllWarehouse(idSkl,obj,bool search)async{
    List<WarehouseResult> warehouseBase = await _repository.getWarehouseBase(obj);
    if(search == false){
      if(warehouseBase.isEmpty){
        HttpResult resultImage = await _repository.getImageWarehouse();
        HttpResult result = await _repository.getWareHouse(idSkl);
        if(result.isSuccess){
          var data = WarehouseModel.fromJson(result.result);
          var dataImage = WarehouseModel.fromJson(resultImage.result);
          for(int i =0; i<data.data.length;i++){
            for(int j =0; j<dataImage.data.length;j++){
              if(data.data[i].idSkl2 == dataImage.data[j].id){
                data.data[i].photo = dataImage.data[j].photo;
                await _repository.saveWarehouseBase(data.data[i]);
              }
            }
          }
          _fetchWarehouseInfo.sink.add(data.data);
        }
      }
      else{
        _fetchWarehouseInfo.sink.add(warehouseBase);
      }
    }else{
      _fetchWarehouseInfo.sink.add(warehouseBase);
    }
  }
  clearWarehouse(idSkl)async{
    await _repository.clearWarehouseBase();
    await getAllWarehouse(idSkl,'',false);
  }

}
final warehouseBloc = WarehouseBloc();