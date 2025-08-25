
import 'package:nserp/src/database/database.dart';
import 'package:nserp/src/model/all_model.dart';
import 'package:nserp/src/model/cash/cash_model.dart';

class CashDataBaseHelper {
  CashDataBaseHelper? dbClient;

  DataBaseHelper dbProvider = DataBaseHelper.instance;

  Future<int> saveCash(PaymentResult item) async {
    var dbClient = await dbProvider.db;
    var res = dbClient.insert('cash', item.toJson());
    return res;
  }

  Future<List<PaymentResult>> getCash(obj) async {
    var dbClient = await dbProvider.db;
    List<PaymentResult> data = <PaymentResult>[];
    List<Map> list = await dbClient.rawQuery(
        "SELECT * FROM cash WHERE name LIKE ? OR ID_TOCH LIKE ?", ['%$obj%','%$obj%']);
    for (int i = 0; i < list.length; i++) {
      PaymentResult tl1 = PaymentResult(
        id: list[i]["ID"],
        sana: list[i]["SANA"],
        idToch: list[i]["ID_TOCH"],
        name: list[i]["NAME"],
        sm: list[i]["SM"],
        tp: list[i]["TP"],
        foiz: list[i]["FOIZ"],
        sm0: list[i]["SM0"],
        idHodimlar: list[i]["ID_HODIMLAR"],
        tip: list[i]["TIP"],
        pr: list[i]["PR"],
        kurs: list[i]["KURS"],
        idAgent: list[i]["ID_AGENT"],
        idSklRs: list[i]["ID_SKL_RS"],
        idSklPr: list[i]["ID_SKL_PR"],
        idValuta: list[i]["ID_VALUTA"]??0,
        izoh: list[i]["IZOH"],
        idSana: list[i]["ID_SANA"],
      );
      data.add(tl1);
    }
    return data;
  }

  Future<int> updateCash(PaymentResult item) async {
    var dbClient = await dbProvider.db;
    return dbClient.update(
        "cash", item.toJson(), where: 'id=?', whereArgs: [item.id]);
  }

  Future<int> deleteCash(id) async {
    var dbClient = await dbProvider.db;
    return dbClient.delete("cash", where: 'id=?', whereArgs: [id]);
  }
  Future<void> clearCash() async {
    var dbClient = await dbProvider.db;
    await dbClient.rawQuery("DELETE FROM cash");
  }

  Future<int> saveExpense(AllResult item) async {
    final dbClient = await dbProvider.db;
    var result = await dbClient.insert(
      'expense',
      item.toJson(),
    );
    return result;
  }
  Future<List<AllResult>> getExpenseType() async {
    final dbClient = await dbProvider.db;
    List<Map> list = await dbClient.rawQuery('SELECT * FROM expense ORDER BY id DESC');
    List<AllResult> productType = <AllResult>[];
    for (int i = 0; i < list.length; i++) {
      AllResult data = AllResult(
          id: list[i]["ID"],
          name: list[i]["NAME"],
          st: list[i]["ST"]);
      productType.add(data);
    }
    return productType;
  }
  Future<void> clearExpense()async{
    final dbClient = await dbProvider.db;
    await dbClient.rawQuery("DELETE FROM expense");
  }
}
