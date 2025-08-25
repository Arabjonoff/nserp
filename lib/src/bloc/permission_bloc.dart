import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/model/permission/permission_model.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:rxdart/rxdart.dart';

class StaffPermission {
  final Repository _repository = Repository();
  final _fetchStaffPermissionInfo =
  PublishSubject<List<StaffPermissionResult>>();

  Stream<List<StaffPermissionResult>> get getStaffPermissionStream =>
      _fetchStaffPermissionInfo.stream;

  getAllStaffPermission(id) async {
    HttpResult result = await _repository.getStaffPermission(id);
    var data = StaffPermissionModel.fromJson(result.result);

    for (var item in data.data) {
      switch (item.tp) {
        case 1:
          CacheService.permissionProduct1(item.p1);
          CacheService.permissionProduct2(item.p2);
          CacheService.permissionProduct3(item.p3);
          CacheService.permissionProduct4(item.p4);
          break;

        case 2:
          CacheService.permissionWarehouseIncome1(item.p1);
          CacheService.permissionWarehouseIncome2(item.p2);
          CacheService.permissionWarehouseIncome3(item.p3);
          CacheService.permissionWarehouseIncome4(item.p4);
          CacheService.permissionWarehouseIncome5(item.p5);
          break;

        case 3:
          CacheService.permissionWarehouseOutcome1(item.p1);
          CacheService.permissionWarehouseOutcome2(item.p2);
          CacheService.permissionWarehouseOutcome3(item.p3);
          CacheService.permissionWarehouseOutcome4(item.p4);
          CacheService.permissionWarehouseOutcome5(item.p5);
          break;

        case 4:
          CacheService.permissionWarehouseExpense1(item.p1);
          CacheService.permissionWarehouseExpense2(item.p2);
          CacheService.permissionWarehouseExpense3(item.p3);
          CacheService.permissionWarehouseExpense4(item.p4);
          CacheService.permissionWarehouseExpense5(item.p5);
          break;

        case 5:
          CacheService.permissionMainWarehouse1(item.p1);
          CacheService.permissionMainWarehouse2(item.p2);
          CacheService.permissionMainWarehouse3(item.p3);
          CacheService.permissionMainWarehouse4(item.p4);
          CacheService.permissionMainWarehouse5(item.p5);
          break;

        case 6:
          CacheService.permissionClientList1(item.p1);
          CacheService.permissionClientList2(item.p2);
          CacheService.permissionClientList3(item.p3);
          CacheService.permissionClientList4(item.p4);
          break;

        case 7:
          CacheService.permissionCourierList1(item.p1);
          CacheService.permissionCourierList2(item.p2);
          CacheService.permissionCourierList3(item.p3);
          CacheService.permissionCourierList4(item.p4);
          break;

        case 8:
          CacheService.permissionClientDebt1(item.p1);
          CacheService.permissionClientDebt2(item.p2);
          CacheService.permissionClientDebt3(item.p3);
          CacheService.permissionClientDebt4(item.p4);
          break;

        case 9:
          CacheService.permissionCourierDebt1(item.p1);
          CacheService.permissionCourierDebt2(item.p2);
          CacheService.permissionCourierDebt3(item.p3);
          CacheService.permissionCourierDebt4(item.p4);
          break;

        case 10:
          CacheService.permissionPaymentIncome1(item.p1);
          CacheService.permissionPaymentIncome2(item.p2);
          CacheService.permissionPaymentIncome3(item.p3);
          CacheService.permissionPaymentIncome4(item.p4);
          break;

        case 11:
          CacheService.permissionPaymentOutcome1(item.p1);
          CacheService.permissionPaymentOutcome2(item.p2);
          CacheService.permissionPaymentOutcome3(item.p3);
          CacheService.permissionPaymentOutcome4(item.p4);
          break;

        case 12:
          CacheService.permissionPaymentExpense1(item.p1);
          CacheService.permissionPaymentExpense2(item.p2);
          CacheService.permissionPaymentExpense3(item.p3);
          CacheService.permissionPaymentExpense4(item.p4);
          break;

        case 13:
          CacheService.permissionMonth1(item.p1);
          CacheService.permissionMonth2(item.p2);
          CacheService.permissionMonth3(item.p3);
          CacheService.permissionMonth4(item.p4);
          break;

        case 14:
          CacheService.permissionUserWindow1(item.p1);
          CacheService.permissionUserWindow2(item.p2);
          CacheService.permissionUserWindow3(item.p3);
          CacheService.permissionUserWindow4(item.p4);
          break;

        case 15:
          CacheService.permissionBalanceWindow1(item.p1);
          CacheService.permissionBalanceWindow2(item.p2);
          CacheService.permissionBalanceWindow3(item.p3);
          CacheService.permissionBalanceWindow4(item.p4);
          CacheService.permissionBalanceWindow5(item.p5);
          break;

        case 16:
          CacheService.permissionProductInfo1(item.p1);
          CacheService.permissionProductInfo2(item.p2);
          CacheService.permissionProductInfo3(item.p3);
          CacheService.permissionProductInfo4(item.p4);
          break;

        case 17:
          CacheService.permissionAmountNumber1(item.p1);
          CacheService.permissionAmountNumber2(item.p2);
          CacheService.permissionAmountNumber3(item.p3);
          CacheService.permissionAmountNumber4(item.p4);
          break;

        case 18:
          CacheService.permissionHistoryAction1(item.p1);
          CacheService.permissionHistoryAction2(item.p2);
          CacheService.permissionHistoryAction3(item.p3);
          CacheService.permissionHistoryAction4(item.p4);
          break;

        case 19:
          CacheService.permissionRemoteCashier1(item.p1);
          CacheService.permissionRemoteCashier2(item.p2);
          CacheService.permissionRemoteCashier3(item.p3);
          CacheService.permissionRemoteCashier4(item.p4);
          break;

        case 20:
          CacheService.permissionWarehouseReturn1(item.p1);
          CacheService.permissionWarehouseReturn2(item.p2);
          CacheService.permissionWarehouseReturn3(item.p3);
          CacheService.permissionWarehouseReturn4(item.p4);
          CacheService.permissionWarehouseReturn5(item.p5);
          break;

        case 21:
          CacheService.permissionWarehouseAction1(item.p1);
          CacheService.permissionWarehouseAction2(item.p2);
          CacheService.permissionWarehouseAction3(item.p3);
          CacheService.permissionWarehouseAction4(item.p4);
          break;

        case 22:
        // hozircha bo‘sh
          break;

        case 23:
          CacheService.permissionBooking1(item.p1);
          CacheService.permissionBooking2(item.p2);
          CacheService.permissionBooking3(item.p3);
          CacheService.permissionBooking4(item.p4);
          break;
      }
    }
    _fetchStaffPermissionInfo.sink.add(data.data);
  }
}

final staffPermission = StaffPermission();

class AgentPermission {
  final Repository _repository = Repository();
  final _fetchAgentPermissionInfo = PublishSubject<AgentPermissionModel>();
  Stream<AgentPermissionModel> get getAgentPermissionStream =>
      _fetchAgentPermissionInfo.stream;

  getAllAgentPermission(id) async {
    HttpResult result = await _repository.getAgentPermission(id);
    var data = AgentPermissionModel.fromJson(result.result);
    _fetchAgentPermissionInfo.sink.add(data);
  }
}

final agentPermission = AgentPermission();
