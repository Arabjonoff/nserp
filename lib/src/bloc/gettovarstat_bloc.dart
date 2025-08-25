import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/model/all_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:rxdart/rxdart.dart';

class Gettovarstat{
  final Repository _repository = Repository();
  final _fetchInfo = PublishSubject<List<AllResult>>();
  Stream<List<AllResult>> get getAll => _fetchInfo.stream;

  getAllStart(year, month, what)async{
    HttpResult result = await _repository.gettovarstat(year, month, what);
    var data = AllModel.fromJson(result.result);
    _fetchInfo.sink.add(data.data);
  }
}
final Gettovarstat gettovarstat = Gettovarstat();