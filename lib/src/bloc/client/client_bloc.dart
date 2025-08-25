import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/client/debt_client.dart';
import 'package:nserp/src/bloc/client/staff_bloc.dart';
import 'package:nserp/src/model/all_model.dart';
import 'package:nserp/src/model/client/client_debt_model.dart';
import 'package:nserp/src/model/client/client_modal.dart';
import 'package:nserp/src/model/client/staff_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:rxdart/rxdart.dart';

class ClientBloc{
  final Repository _repository = Repository();
  final _fetchClientInfo = PublishSubject<List<ClientResult>>();
  Stream<List<ClientResult>> get getClientStream => _fetchClientInfo.stream;
  getAll(obj,bool search)async{
    staffBloc.getAllStaff();
    List<ClientResult> clientBase = await _repository.getClientBase(obj);
    List<AllResult> clientActivityBase = await _repository.getClientActivityBase();
    List<AllResult> clientRegionBase = await _repository.getClientRegionBase();
    List<StaffResult> staffBase = await _repository.getStaffBase();
    List<ClientDebtModel> clientDebtBase = await _repository.getDebtBase();
    if(search){
      for(int i =0;i<clientBase.length;i++){
        for(int j =0;j<staffBase.length;j++){
          if(clientBase[i].idAgent == staffBase[j].id){
            clientBase[i].staff = staffBase[j].name;
          }
        }
        for(int k =0;k<clientDebtBase.length;k++){
          if(clientBase[i].idT == clientDebtBase[k].idToch){
            clientBase[i].debtUzs = clientDebtBase[k].osK;
            clientBase[i].debtUsd = clientDebtBase[k].osKS;
          }
        }
        for(int n =0;n<clientActivityBase.length;n++){
          if(clientBase[i].idFaol == clientActivityBase[n].id){
            clientBase[i].activity = clientActivityBase[n].name;
          }
        }
        for(int s =0;s<clientRegionBase.length;s++){
          if(clientBase[i].idKlass == clientRegionBase[s].id){
            clientBase[i].region = clientRegionBase[s].name;
          }
        }
      }
      _fetchClientInfo.sink.add(clientBase);
    }else{
      if(clientBase.isEmpty){
        HttpResult result = await _repository.getClient();
        if(result.isSuccess){
          var data = ClientModel.fromJson(result.result);
          for(int i =0;i<data.data.length;i++){
            for(int j =0;j<staffBase.length;j++){
              if(data.data[i].idAgent == staffBase[j].id){
                data.data[i].staff = staffBase[j].name;
              }
            }
            for(int k =0;k<clientDebtBase.length;k++){
              if(data.data[i].idT == clientDebtBase[k].idToch){
                data.data[i].debtUzs = clientDebtBase[k].osK.toInt();
                data.data[i].debtUsd = clientDebtBase[k].osKS;
              }
            }
            await _repository.saveClientBase(data.data[i]);
          }
          _fetchClientInfo.sink.add(data.data);
        }
        else{
          HttpResult(
              code: result.code,
              isSuccess: result.isSuccess,
              result: result.result
          );
        }
      }
      else{
        for(int i =0;i<clientBase.length;i++){
          for(int j =0;j<staffBase.length;j++){
            if(clientBase[i].idAgent == staffBase[j].id){
              clientBase[i].staff = staffBase[j].name;
            }
          }
          for(int k =0;k<clientDebtBase.length;k++){
            if(clientBase[i].idT == clientDebtBase[k].idToch){
              clientBase[i].debtUzs = clientDebtBase[k].osK;
              clientBase[i].debtUsd = clientDebtBase[k].osKS;
            }
          }
          for(int n =0;n<clientActivityBase.length;n++){
            if(clientBase[i].idFaol == clientActivityBase[n].id){
              clientBase[i].activity = clientActivityBase[n].name;
            }
          }
          for(int s =0;s<clientRegionBase.length;s++){
            if(clientBase[i].idKlass == clientRegionBase[s].id){
              clientBase[i].region = clientRegionBase[s].name;
            }
          }
        }
        _fetchClientInfo.sink.add(clientBase);
      }
    }
  }
  filter(bool filter)async{
    if(filter){
      clientBloc.getClientStream.listen((data) {
        data.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      });
      await getAll('',false);
    }else{
      clientBloc.getClientStream.listen((data) {
        data.sort((a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()));
      });
      await getAll('',false);
    }
  }
  addClient(ClientResult data)async{
    await _repository.saveClientBase(data);
    await getAll('',false);
  }
  updateClient(ClientResult data)async{
    await _repository.updateClientBase(data);
    await getAll('',false);
  }

  deleteClient(id)async{
    await _repository.deleteClientBase(id);
    await getAll('',false);

  }
  clearClient()async{
    await _repository.clearDebtClient();
    await _repository.clearClientBase();
    await debtClientBloc.getAllDebt();
    await getAll('',false);
  }
  getClientRegion()async{
  }
}
final clientBloc = ClientBloc();