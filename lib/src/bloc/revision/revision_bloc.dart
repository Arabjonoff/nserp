import 'package:flutter/material.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/model/revision/revision_model.dart';
import 'package:rxdart/rxdart.dart';

import '../../utils/cache.dart';

class RevisionBloc{
  final Repository _repository = Repository();
  final _fetchRevisionInfo = PublishSubject<RevisionModel>();
  Stream<RevisionModel> get getRevisionStream => _fetchRevisionInfo.stream;

  getAllRevision(date,idSkl)async{
    HttpResult res = await _repository.getRevision(date, idSkl);
    if(res.isSuccess){
      var data = RevisionModel.fromJson(res.result);
      _fetchRevisionInfo.sink.add(data);
    }
  }
  deleteRevision(id,context)async{
    HttpResult res = await _repository.deleteRevision(id);
    if(res.result["status"]){
      Navigator.pop(context);
      Navigator.pop(context);
      ToastDialog.showSuccessToast(context, "O'chirldi");
      getAllRevision(DateTime.now(), CacheService.getidSkl());
    }else{
      ToastDialog.showErrorToast(context, res.result["message"],0);
    }
  }
  lockRevision(id,prov,context)async{
    HttpResult res = await _repository.lockRevision(id,prov);
    if(res.result['status']){
      Navigator.pop(context);
      ToastDialog.showSuccessToast(context, res.result['message']);
      getAllRevision(DateTime.now(), CacheService.getidSkl());
    }else{
      ToastDialog.showErrorToast(context, res.result["message"],0);
    }
  }
  dispose(){
    _fetchRevisionInfo.close();
  }
}
final revisionBloc = RevisionBloc();