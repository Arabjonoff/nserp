import 'package:nserp/src/database/database.dart';
import 'package:nserp/src/model/income/income_model.dart';
import 'package:nserp/src/model/incomeproductmodel/income_model.dart';

class IncomeBasePoduct {
  IncomeBasePoduct? incomeBase;
  final dbProvider = DataBaseHelper.instance;
  Future<int> saveIncome(IncomeAddModelProduct item) async {
    final dbClient = await dbProvider.db;
    var result = await dbClient.insert(
      'incomeBase',
      item.toJsonIns()
    );
    print(result);
    return result;
  }
  Future<List<IncomeAddModelProduct>> getIncome() async {
    final dbClient = await dbProvider.db;
    List<IncomeAddModelProduct> list = <IncomeAddModelProduct>[];
    final List<Map<String, dynamic>> maps = await dbClient.query('incomeBase');
    return list = maps.map((e) => IncomeAddModelProduct.fromJson(e)).toList();
  }
  Future<int> updateIncome(IncomeAddModelProduct item) async {
    final dbClient = await dbProvider.db;
    return await dbClient.update(
      'incomeBase',
      where: 'ID = ?',
      whereArgs: [item.id],
      item.toJsonUpd(),);
  }
  Future<int> deleteIncome(int id) async {
    final dbClient = await dbProvider.db;
    return await dbClient.delete(
      'incomeBase',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  Future<void>clearIncome()async{
    var dbClient = await dbProvider.db;
    await dbClient.rawQuery("DELETE FROM incomeBase");
  }
}