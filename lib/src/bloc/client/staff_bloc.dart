
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/model/client/staff_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:rxdart/rxdart.dart';

class StaffBloc{
  final Repository _repository = Repository();
  final _fetchStaffInfo = PublishSubject<List<StaffResult>>();
  Stream<List<StaffResult>> get getStaffStream => _fetchStaffInfo.stream;
  getAllStaff()async{
    List<StaffResult> staffBase = await _repository.getStaffBase();
    if(staffBase.isEmpty){
      HttpResult result = await _repository.getStaff();
      var data = StaffModel.fromJson(result.result);
      for(int i =0; i<data.data.length;i++){
        await _repository.saveStaffBase(data.data[i]);
      }
      _fetchStaffInfo.sink.add(data.data);
    }else{
      _fetchStaffInfo.sink.add(staffBase);
    }
  }
  clearStaffBase()async{
    await _repository.clearStaffBase();
    await getAllStaff();
  }
}
final staffBloc = StaffBloc();