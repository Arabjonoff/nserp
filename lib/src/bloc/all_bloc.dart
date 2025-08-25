import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/model/all_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:rxdart/subjects.dart';

class AllBloc{
  AllBloc(){
    getzQuantityAll();
    getProductAll();
    getFrimaAll();
  }
  final Repository _repository = Repository();
  /// All Type Stream
  final _fetchAllInfo = PublishSubject<List<AllResult>>();
  Stream<List<AllResult>> get getAllStream => _fetchAllInfo.stream;

  getzQuantityAll()async{
    List<AllResult> quantityBase = await _repository.getQuantityTypBase();
    if(quantityBase.isEmpty){
      HttpResult result = await _repository.getQuantityType();
      if(result.isSuccess){
        var data = AllModel.fromJson(result.result);
        for(int i =0; i<data.data.length;i++){
          _repository.saveQuantityTypeBase(data.data[i]);
        }
        _fetchAllInfo.sink.add(data.data);
      }
    }else{
      _fetchAllInfo.sink.add(quantityBase);
    }
  }
  getProductAll()async{
    List<AllResult> productBase = await _repository.getProductTypeBase();
    if(productBase.isEmpty){
      HttpResult result = await _repository.getProductType();
      if(result.isSuccess){
        var data = AllModel.fromJson(result.result);
        for(int i =0; i<data.data.length;i++){
          _repository.saveProductTypeBase(data.data[i]);
        }
        _fetchAllInfo.sink.add(data.data);}
    }
    else{
      _fetchAllInfo.sink.add(productBase);
    }
  }
  getFrimaAll()async{
    List<AllResult> firmaBase = await _repository.getFirmaTypeBase();
    if(firmaBase.isEmpty){
      HttpResult result = await _repository.getFirmaType();
      if(result.isSuccess){
        var data = AllModel.fromJson(result.result);
        for(int i =0; i<data.data.length;i++){
          _repository.saveFirmaTypeBase(data.data[i]);
        }
        _fetchAllInfo.sink.add(data.data);}
    }
    else{
      _fetchAllInfo.sink.add(firmaBase);
    }
  }
  clearAllBloc()async{
    await _repository.clearProductTypeBase();
    await _repository.clearQuantityTypeBase();
    await _repository.clearFirmaTypeBase();
    AllBloc();
  }
  dispose(){
    _fetchAllInfo.close();
  }
  clearBloc(){
    _repository.clearCartBase();
    _repository.clearCashBase();
    _repository.clearIncomeProductBase();
  }
}
final allBloc = AllBloc();