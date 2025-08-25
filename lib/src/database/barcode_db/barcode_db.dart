import 'package:nserp/src/database/database.dart';
import 'package:nserp/src/model/barcode/barcode_model.dart';
import 'package:sqflite/sqflite.dart';

class BarcodeDataBase {
  BarcodeDataBase? dbClient;
  DataBaseHelper dbProvider = DataBaseHelper.instance;

  Future<int> saveBarcode(BarcodeResult item) async {
    var dbClient = await dbProvider.db;
    var res = dbClient.insert('barcode', item.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace);
    return res;
  }

  Future<List<BarcodeResult>> getBarcode() async {
    var dbClient = await dbProvider.db;
    List<BarcodeResult> data = <BarcodeResult>[];
    List<Map> list = await dbClient.rawQuery("SELECT * FROM barcode");
    for(int i =0; i<list.length;i++){
      BarcodeResult barcodeResult = BarcodeResult(
        id: list[i]["ID"],
        name: list[i]["NAME"],
        shtr: list[i]["SHTR"],
        idSkl2: list[i]["ID_SKL2"],
        vaqt: list[i]["VAQT"],
      );
      data.add(barcodeResult);
    }
    return data;
  }
  Future<void> clearBarcode() async {
    var dbClient = await dbProvider.db;
    await dbClient.rawQuery("DELETE FROM barcode");
  }

}
