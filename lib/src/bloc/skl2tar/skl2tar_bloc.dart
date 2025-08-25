import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/model/skl2tar_model/skl2tar_model.dart';
import 'package:rxdart/rxdart.dart';

class Skl2TarBloc{
  final Repository repository = Repository();
  final _skl2TarInfo = PublishSubject<List<Skl2Result>>();
  Stream<List<Skl2Result>> get getSkl2TarInfo => _skl2TarInfo.stream;

  getSkl2Tar(int id)async{
    HttpResult res = await repository.skl2_tar();
    if(res.result['status'] == true){
      var data = Skl2TarModel2.fromJson(res.result);
      for(int i = 0;i<data.data.length;i++){
        if(data.data[i].idSkl20 == id){
          print(data.data[i].name);
        }
      }
      // _skl2TarInfo.sink.add(data.data);
    }

  }
}
final skl2TarBloc = Skl2TarBloc();