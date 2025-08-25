import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/model/chart/chart_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:rxdart/rxdart.dart';

class ChartBloc{
  final Repository _repository = Repository();
  final _fetchChartController = PublishSubject<ChartModel>();
  Stream<ChartModel> get getChartStream => _fetchChartController.stream;

  getAllChart(db, startDate, endDate)async{
    HttpResult result = await _repository.chartDayData(db, startDate, endDate);
    if(result.isSuccess){
      var data = ChartModel.fromJson(result.result);
      _fetchChartController.sink.add(data);
    }else{
    }
  }
}
final chartBloc = ChartBloc();