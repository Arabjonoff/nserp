import 'package:intl/intl.dart';
import 'package:nserp/src/api/repository.dart';

class RemoveBase{
  final Repository _repository =Repository();
  getRemoveBase()async{
    await _repository.clearIncomeProductBase();
    await _repository.clearRegionBase();
    await _repository.clearBarcodeBase();
    await _repository.clearActivityBase();
    await _repository.clearStaffBase();
    await _repository.clearExpenseBase();
    await _repository.clearProductTypeBase();
    await _repository.clearCashBase();
    await _repository.clearClientBase();
    await _repository.clearDebtClient();
    await _repository.clearWarehouseBase();
    await _repository.clearQuantityTypeBase();
    await _repository.clearFirmaTypeBase();
    await _repository.clearProductBase();
  }
}
final removeBase = RemoveBase();