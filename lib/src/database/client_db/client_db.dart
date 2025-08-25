
import 'package:nserp/src/database/database.dart';
import 'package:nserp/src/model/all_model.dart';
import 'package:nserp/src/model/client/client_debt_model.dart';
import 'package:nserp/src/model/client/client_modal.dart';
import 'package:nserp/src/model/client/staff_model.dart';
import 'package:sqflite/sqflite.dart';

class ClientDB {
  ClientDB? dbClient;
  DataBaseHelper dbProvider = DataBaseHelper.instance;
  Future<int> saveClient(ClientResult item) async {
    var dbClient = await dbProvider.db;
    var res = dbClient.insert('client', item.toJson(),conflictAlgorithm: ConflictAlgorithm.replace);
    return res;
  }

  Future<List<ClientResult>> getClient(obj) async {
    var dbClient = await dbProvider.db;
    List<ClientResult> data = <ClientResult>[];
    List<Map> list = await dbClient.rawQuery(
        "SELECT * FROM client WHERE name LIKE ? OR id_t LIKE ? OR tel LIKE ? OR muljal LIKE ? OR manzil LIKE ? OR id LIKE ?",
        ['%$obj%', '%$obj%', '%$obj%', '%$obj%', '%$obj%','%$obj%']);
    for (int i = 0; i < list.length; i++) {
      ClientResult clientResult = ClientResult(
        id: list[i]["ID"],
        name: list[i]["NAME"],
        idT: list[i]["ID_T"],
        izoh: list[i]["IZOH"],
        manzil: list[i]["MANZIL"],
        tel: list[i]["TEL"],
        tp: list[i]["TP"],
        idNarh: list[i]["ID_NARH"],
        idFaol: list[i]["ID_FAOL"],
        idKlass: list[i]["ID_KLASS"],
        idAgent: list[i]["ID_AGENT"],
        idHodimlar: list[i]["ID_HODIMLAR"],
        naqd: list[i]["NAQD"],
        pas: list[i]["PAS"],
        h1: list[i]["H1"],
        h2: list[i]["H2"],
        h3: list[i]["H3"],
        h4: list[i]["H4"],
        h5: list[i]["H5"],
        h6: list[i]["H6"],
        h7: list[i]["H7"],
        muljal: list[i]["MULJAL"],
        st: list[i]["ST"],
        lat: list[i]["LAT"] == ''?'40.779335':list[i]["LAT"],
        lot: list[i]["LOT"] == ''?'72.2372453':list[i]["LOT"],
        kManzil: list[i]["K_MANZIL"],
      );
      data.add(clientResult);
    }
    return data;
  }

  Future<int> deleteClient(id) async {
    var dbClient = await dbProvider.db;
    return dbClient.delete("client", where: 'id=?', whereArgs: [id]);
  }

  Future<int> updateClient(ClientResult item) async {
    var dbClient = await dbProvider.db;
    return dbClient.update(
        "client", item.toJson(), where: 'id=?', whereArgs: [item.id]);
  }

  Future<void> clearClient() async {
    var dbClient = await dbProvider.db;
    await dbClient.rawQuery("DELETE FROM client");
  }

  saveClientRegion(AllResult item) async {
    var dbClient = await dbProvider.db;
    var res = dbClient.insert('clientRegion', item.toJson());
    return await res;
  }

  saveClientActivity(AllResult item) async {
    var dbClient = await dbProvider.db;
    var res = dbClient.insert('clientActivity', item.toJson());
    return await res;
  }

  Future<List<AllResult>> getClientRegion() async {
    var dbClient = await dbProvider.db;
    List<AllResult> data = <AllResult>[];
    List<Map> list = await dbClient.rawQuery("SELECT * FROM clientRegion ");
    for (int i = 0; i < list.length; i++) {
      AllResult allResult = AllResult(
          id: list[i]["ID"], name: list[i]["NAME"], st: list[i]["ST"]);
      data.add(allResult);
    }
    return data;
  }

  Future<List<AllResult>> getClientActivity() async {
    var dbClient = await dbProvider.db;
    List<AllResult> data = <AllResult>[];
    List<Map> list = await dbClient.rawQuery("SELECT * FROM clientActivity ");
    for (int i = 0; i < list.length; i++) {
      AllResult allResult = AllResult(
          id: list[i]["ID"], name: list[i]["NAME"], st: list[i]["ST"]);
      data.add(allResult);
    }
    return data;
  }

  Future<int> saveStaff(StaffResult item) async {
    var dbClient = await dbProvider.db;
    var res = dbClient.insert('staff', item.toJson(),conflictAlgorithm: ConflictAlgorithm.replace);
    return res;
  }

  Future<List<StaffResult>> getStaff() async {
    var dbClient = await dbProvider.db;
    List<StaffResult> data = <StaffResult>[];
    List<Map> list = await dbClient.rawQuery("SELECT * FROM staff");
    for (int i = 0; i < list.length; i++) {
      StaffResult staffResult = StaffResult(
        id: list[i]["ID"],
        name: list[i]["NAME"],
        fio: list[i]["FIO"],
        tel: list[i]["TEL"],
        tip: list[i]["TIP"],
        pas: list[i]["PAS"],
        oklad: list[i]["OKLAD"],
        oylik: list[i]["OYLIK"],
        skl: list[i]["SKL"],
        idSkl: list[i]["ID_SKL"],
        st: list[i]["ST"],
        shtr: list[i]["SHTR"],
        sms: list[i]["SMS"],
        vaqt: list[i]["VAQT"],);
      data.add(staffResult);
    }
    return data;
  }

  Future<int> saveDebt(ClientDebtModel item) async {
    var dbClient = await dbProvider.db;
    var res = dbClient.insert('client_debt', item.toJson());
    return res;
  }

  Future<List<ClientDebtModel>> getDebt() async {
    var dbClient = await dbProvider.db;
    List<ClientDebtModel> data = <ClientDebtModel>[];
    List<Map> list = await dbClient.rawQuery("SELECT * FROM client_debt");
    for (int i = 0; i < list.length; i++) {
      ClientDebtModel clientDebtModel = ClientDebtModel(
        id: list[i]["ID"],
        tp: list[i]["TP"],
        idToch: list[i]["ID_TOCH"],
        osK: list[i]["OS_K"],
        osKS: list[i]["OS_K_S"],);
      data.add(clientDebtModel);
    }
    return data;
  }
  Future<void> clearDebtClient() async {
    var dbClient = await dbProvider.db;
    await dbClient.rawQuery("DELETE FROM client_debt");
  }
  Future<void> clearStaff() async {
    var dbClient = await dbProvider.db;
    await dbClient.rawQuery("DELETE FROM staff");
  }
  Future<void> clearActivity() async {
    var dbClient = await dbProvider.db;
    await dbClient.rawQuery("DELETE FROM clientActivity");
  }
  Future<void> clearRegion() async {
    var dbClient = await dbProvider.db;
    await dbClient.rawQuery("DELETE FROM clientRegion");
  }

}
