
import 'package:nserp/src/database/database.dart';
import 'package:nserp/src/model/all_model.dart';
import 'package:nserp/src/model/warehouse/warehouse_model.dart';
import 'package:sqflite/sqlite_api.dart';

class WarehouseBaseHelper {
  /// WareHouse
  WarehouseBaseHelper? skladBaseHelper;
  DataBaseHelper dbProvider = DataBaseHelper.instance;
  Future<int> saveWarehouse(WarehouseResult item) async {
    var dbClient = await dbProvider.db;
    var res = dbClient.insert('warehouse', item.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace);
    print(await res);
    return res;
  }
  Future<List<WarehouseResult>> getWarehouse(obj) async {
    var dbClient = await dbProvider.db;
    List<WarehouseResult> data = <WarehouseResult>[];
    List<Map> list = await dbClient.rawQuery("SELECT * FROM warehouse WHERE name LIKE '%$obj%'");
    for (int i = 0; i < list.length; i++) {
      WarehouseResult warehouseResult = WarehouseResult(
          id: list[i]["ID"],
          name: list[i]["NAME"],
          idSkl2: list[i]["ID_SKL2"],
          idTip: list[i]["ID_TIP"],
          idFirma: list[i]["ID_FIRMA"],
          idEdiz: list[i]["ID_EDIZ"],
          narhi: list[i]["NARHI"],
          narhiS: list[i]["NARHI_S"],
          snarhi: list[i]["SNARHI"],
          snarhiS: list[i]["SNARHI_S"],
          snarhi1: list[i]["SNARHI1"],
          snarhi1S: list[i]["SNARHI1_S"],
          snarhi2: list[i]["SNARHI2"],
          snarhi2S: list[i]["SNARHI2_S"],
          ksoni: list[i]["KSONI"],
          ksm: list[i]["KSM"]??0,
          ksmS: list[i]["KSM_S"],
          psoni: list[i]["PSONI"],
          psm: list[i]["PSM"]??0,
          psmS: list[i]["PSM_S"]??0,
          rsoni: list[i]["RSONI"],
          rsm: list[i]["RSM"],
          rsmS: list[i]["RSM_S"],
          hsoni: list[i]["HSONI"],
          hsm: list[i]["HSM"],
          hsmS: list[i]["HSM_S"],
          vsoni: list[i]["VSONI"],
          vsm: list[i]["VSM"],
          vsmS: list[i]["VSM_S"],
          vzsoni: list[i]["VZSONI"],
          vzsm: list[i]["VZSM"],
          vzsmS: list[i]["VZSM_S"],
          psksoni: list[i]["PSKSONI"],
          psksm: list[i]["PSKSM"],
          psksmS: list[i]["PSKSM_S"],
          rsksoni: list[i]["RSKSONI"],
          rsksm: list[i]["RSKSM"],
          rsksmS: list[i]["RSKSM_S"],
          osoni: list[i]["OSONI"],
          osm: list[i]["OSM"],
          osmS: list[i]["OSM_S"],
          osmT: list[i]["OSM_T"],
          osmTS: list[i]["OSM_T_S"],
          ksmT: list[i]["KSM_T"],
          ksmTS: list[i]["KSM_T_S"],
          yil: list[i]["YIL"],
          oy: list[i]["OY"],
          idSkl0: list[i]["ID_SKL0"],
          foyda: list[i]["FOYDA"],
          foydaS: list[i]["FOYDA_S"],
          soni: list[i]["SONI"],
          vz: list[i]["VZ"],
          photo: list[i]["PHOTO"], md: '');
      data.add(warehouseResult);
    }
    return data;
  }
  Future<int> updateWarehouse(WarehouseResult item) async {
    var dbClient = await dbProvider.db;
    var res = dbClient.update('warehouse', item.toJson(), where: 'id=?', whereArgs: [item.id]);
    return res;
  }
  Future<void> clearWarehouse()async{
    var dbClient = await dbProvider.db;
    await dbClient.rawQuery("DELETE FROM warehouse");
  }

  /// WareHouse Type
  Future<int> saveWareHouseType(AllResult item) async {
    var dbClient = await dbProvider.db;
    var res = dbClient.insert('warehouseType', item.toJson());
    return res;
  }
  Future<List<AllResult>> getWareHouseType() async {
    var dbClient = await dbProvider.db;
    List<AllResult> data = <AllResult>[];
    List<Map> list = await dbClient.rawQuery( "SELECT * FROM warehouseType ORDER BY id DESC");
    for (int i = 0; i < list.length; i++) {
      AllResult allResult = AllResult(
          id: list[i]['ID'],
          name: list[i]['NAME'],
          st: list[i]['ST']
      );
      data.add(allResult);
    }
    return data;
  }

  /// WareHouse Firma
  Future<int> saveWareHouseFirma(AllResult item) async {
    var dbClient = await dbProvider.db;
    var res = dbClient.insert('warehouseFirma', item.toJson());
    return res;
  }
  Future<List<AllResult>> getWareHouseFirma() async {
    var dbClient = await dbProvider.db;
    List<AllResult> data = <AllResult>[];
    List<Map> list = await dbClient.rawQuery( "SELECT * FROM warehouseFirma ORDER BY id DESC");
    for (int i = 0; i < list.length; i++) {
      AllResult allResult = AllResult(
          id: list[i]['ID'],
          name: list[i]['NAME'],
          st: list[i]['ST']
      );
      data.add(allResult);
    }
    return data;
  }

}