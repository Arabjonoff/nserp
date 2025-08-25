import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/model/income/prz_hom_model.dart';
import 'package:rxdart/rxdart.dart';

class PrzHomBloc{
  final Repository _repository = Repository();
  final _fetchPzrHomInfo = PublishSubject<List<PrzHomeResult>>();
  Stream<List<PrzHomeResult>> get getPrzHomeStream => _fetchPzrHomInfo.stream;

  getAllPrzHom(id)async{
    HttpResult res = await _repository.prz_hom(id);
    if(res.isSuccess){
      var data = PrzHomModel.fromJson(res.result);
      _fetchPzrHomInfo.sink.add(data.data);
    }
  }
}

final PrzHomBloc przHomBloc = PrzHomBloc();