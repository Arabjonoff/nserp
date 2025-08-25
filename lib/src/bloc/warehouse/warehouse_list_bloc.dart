
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/dialog/bottom_dialog.dart';
import 'package:nserp/src/model/all_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:rxdart/rxdart.dart';

class WareHouseListBloc{
  final Repository _repository = Repository();
  final _fetchWarehouseListInfo = PublishSubject<AllModel>();
  Stream<AllModel> get getWarehousLIstStream => _fetchWarehouseListInfo.stream;

  getAllWarehouseList(context)async{
    HttpResult result = await _repository.getWareHouseList();
    if(result.result["message"] == "Expired token"){
      BottomDialog.shoRefreshToken(context);
    }
    else{
        var data = AllModel.fromJson(result.result);
        for(int i=0;i<data.data.length;i++){
          if(data.data[i].id.toString() == CacheService.getidSkl().toString()){
            CacheService.saveidSklName(data.data[i].name);
          }
        _fetchWarehouseListInfo.sink.add(data);
      }
    }
  }
}
final wareHouseListBloc = WareHouseListBloc();