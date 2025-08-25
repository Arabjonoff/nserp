

import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/permission_bloc.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GetDateBloc{
  final Repository _repository = Repository();
  getDateId()async{
    HttpResult result = await _repository.getDatePayment();
    if(result.result['status']==true){
      if(result.result['ID'].runtimeType == String){
        CacheService.saveGetId(int.parse(result.result['ID']));
      }
      else{
        CacheService.saveGetId(result.result['ID']);
      }
    }else{
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove("token");
      result = await _repository.login(CacheService.getName(), CacheService.getPassword(), CacheService.getDb(),CacheService.getBaseUrl());
      CacheService.saveToken(result.result['jwt']);
      staffPermission.getAllStaffPermission(result.result["id"]);

    }
  }
}
final getDateBloc = GetDateBloc();