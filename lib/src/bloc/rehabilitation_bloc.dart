import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/warehouse/warehouse_bloc.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/model/revision/revision_model.dart';
import 'package:nserp/src/utils/cache.dart';

class RehabilitationBloc {
  final Repository _repository = Repository();
  Future<void> getRehabilitationBloc(context) async {
    HttpResult result = await _repository.getSkladPer(DateTime.now().year, DateTime.now().month, CacheService.getidSkl());
    if (result.isSuccess) {
      List<int> sklad = List<int>.from(result.result["data"].map((e) => e["ID_SKL2"]));
      if (sklad.isNotEmpty) {
        int batchSize = 50;
        int total = sklad.length;
        int sent = 0;
        for (int i = 0; i < total; i += batchSize) {
          List<Map<String, int>> sendData = sklad.skip(i).take(batchSize).map((id) => {'ID_SKL2': id}).toList();
          HttpResult result = await _repository.resetSkladPer(sendData, DateTime.now().year, DateTime.now().month, CacheService.getidSkl());
          sent += sendData.length;
          if (result.result["status"]) {
            warehouseBloc.clearWarehouse(CacheService.getidSkl());
          }else{
            ToastDialog.showErrorToast(context, result.result["message"], 0);
          }
        }
      }
    }
  }
  sendRehabilitationBloc(List<dynamic> sendData,context) async {
    List<Map<String, int>> sklad = List<Map<String, int>>.from(sendData.map((sklad) => {'ID_SKL2': sklad.idSkl2}));
    HttpResult result = await _repository.resetSkladPer(sklad, DateTime.now().year, DateTime.now().month, CacheService.getidSkl());
  }
}

final RehabilitationBloc rehabilitationBloc = RehabilitationBloc();
