import 'package:nserp/src/database/database.dart';
import 'package:nserp/src/model/income/income_model.dart';
import 'package:nserp/src/model/incomeproductmodel/income_model.dart';

class IncomeBase {
  IncomeBase? incomeBase;
  final dbProvider = DataBaseHelper.instance;
  Future<int> saveIncome(IncomeAddModel item) async {
    final dbClient = await dbProvider.db;
    var result = await dbClient.insert(
      'incomeProduct',
      item.toJsonIns()
    );
    print(result);
    return result;
  }
  Future<List<IncomeAddModel>> getIncome() async {
    final dbClient = await dbProvider.db;
    List<IncomeAddModel> list = <IncomeAddModel>[];
    final List<Map<String, dynamic>> maps = await dbClient.query('incomeProduct');
    return list = maps.map((e) => IncomeAddModel.fromJson(e)).toList();
  }
  Future<int> updateIncome(IncomeAddModel item) async {
    final dbClient = await dbProvider.db;
    return await dbClient.update(
      'incomeProduct',
      where: 'ID = ?',
      whereArgs: [item.id],
      item.toJsonUpdP(),);
  }
  Future<int> deleteIncome(int id) async {
    final dbClient = await dbProvider.db;
    return await dbClient.delete(
      'incomeProduct',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  Future<void>clearIncome()async{
    var dbClient = await dbProvider.db;
    await dbClient.rawQuery("DELETE FROM incomeProduct");
  }
}