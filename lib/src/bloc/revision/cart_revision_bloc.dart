import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/revision/revision_bloc.dart';
import 'package:nserp/src/model/revision/revision_model.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:rxdart/rxdart.dart';

class RevisionCartBloc{
  final Repository _repository =  Repository();
  final _fetchRevisionCartInfo = PublishSubject<List<SklRevTov>>();
  Stream<List<SklRevTov>> get fetchRevisionCartInfo => _fetchRevisionCartInfo.stream;

  getRevisionAll(){
    _repository.getRevisionBase().then((value) => _fetchRevisionCartInfo.add(value));
  }
  saveRevision(SklRevTov sklRevTov){
    _repository.saveRevisionBase(sklRevTov).then((value) => getRevisionAll());
  }
  deleteRevision(int id){
    _repository.deleteRevisionBase(id).then((value) => getRevisionAll());
  }
  updateRevision(SklRevTov sklRevTov){
    _repository.updateRevisionBase(sklRevTov).then((value) => getRevisionAll());
  }
  clearRevision(){
    revisionBloc.getAllRevision(DateTime.now(), CacheService.getidSkl());
    _repository.clearRevisionBase().then((value) => getRevisionAll());
  }
  dispose(){
    _fetchRevisionCartInfo.close();
  }
}
final revisionCartBloc = RevisionCartBloc();