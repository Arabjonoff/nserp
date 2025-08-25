
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/model/barcode/barcode_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:rxdart/rxdart.dart';

class BarcodeProductBloc{
  final Repository _repository = Repository();
  final _fetchBarcodeDetailInfo = PublishSubject<List<BarcodeResult>>();
  final _fetchBarcodeInfo = PublishSubject<List<BarcodeResult>>();
  Stream<List<BarcodeResult>> get getBarcodeDetailStream => _fetchBarcodeDetailInfo.stream;
  Stream<List<BarcodeResult>> get getBarcodeStream => _fetchBarcodeInfo.stream;

  getBarcodeAll()async{
    List<BarcodeResult> barcodeBase = await _repository.getBarcodeBase();
    _fetchBarcodeInfo.sink.add(barcodeBase);
    if(barcodeBase.isEmpty){
      HttpResult response = await _repository.getWarehouseBarcode();
      if(response.isSuccess){
        var data = BarcodeModel.fromJson(response.result);
        for(int i =0; i<data.data.length;i++){
          await _repository.saveBarcodeBase(data.data[i]);
        }
        _fetchBarcodeInfo.sink.add(data.data);
      }
    }
  }
  clearBarcode()async{
    _repository.clearBarcodeBase();
    await getBarcodeAll();
  }
}
final barcodeProductBloc = BarcodeProductBloc();