

import 'package:nserp/src/database/database.dart';
import 'package:nserp/src/model/all_model.dart';
import 'package:nserp/src/model/barcode/barcode_model.dart';

class ProductTypeBase {
  ProductTypeBase? dbProductType;
  final dbProvider = DataBaseHelper.instance;

  /// ProductType Base
  Future<int> saveProductType(AllResult item) async {
    final dbClient = await dbProvider.db;
    var result = await dbClient.insert(
      'warehouseType',
      item.toJson(),
    );
    return result;
  }
  Future<List<AllResult>> getProductType() async {
    final dbClient = await dbProvider.db;
    List<Map> list = await dbClient.rawQuery('SELECT * FROM warehouseType ORDER BY id DESC');
    List<AllResult> productType = <AllResult>[];
    for (int i = 0; i < list.length; i++) {
      AllResult data = AllResult(
          id: list[i]["ID"], name: list[i]["NAME"], st: list[i]["ST"]);
      productType.add(data);
    }
    return productType;
  }
  Future<void> clearProductType() async {
    final dbClient = await dbProvider.db;
    await dbClient.rawQuery("DELETE FROM warehouseType");
  }

  /// QuantityType Base
  Future<int> saveQuantityType(AllResult item) async {
    final dbClient = await dbProvider.db;
    var result = await dbClient.insert(
      'quantity_type',
      item.toJson(),
    );
    return result;
  }
  Future<List<AllResult>> getQuantityType() async {
    final dbClient = await dbProvider.db;
    List<Map> list =
    await dbClient.rawQuery('SELECT * FROM quantity_type ORDER BY id DESC');
    List<AllResult> productType = <AllResult>[];
    for (int i = 0; i < list.length; i++) {
      AllResult data = AllResult(
          id: list[i]["ID"], name: list[i]["NAME"], st: list[i]["ST"]);
      productType.add(data);
    }
    return productType;
  }
  Future<void> clearQuantityType() async {
    final dbClient = await dbProvider.db;
    await dbClient.rawQuery("DELETE FROM quantity_type");
  }

  /// FirmaType Base
  Future<int> saveFirmaType(AllResult item) async {
    final dbClient = await dbProvider.db;
    var result = await dbClient.insert(
      'warehouseFirma',
      item.toJson(),
    );
    return result;
  }
  Future<List<AllResult>> getFirmaType() async {
    final dbClient = await dbProvider.db;
    List<Map> list =
    await dbClient.rawQuery('SELECT * FROM warehouseFirma ORDER BY id DESC');
    List<AllResult> productType = <AllResult>[];
    for (int i = 0; i < list.length; i++) {
      AllResult data = AllResult(
          id: list[i]["ID"], name: list[i]["NAME"], st: list[i]["ST"]);
      productType.add(data);
    }
    return productType;
  }
  Future<void> clearFirmaType() async {
    final dbClient = await dbProvider.db;
    await dbClient.rawQuery("DELETE FROM warehouseFirma");
  }

  /// Barcode Base
  Future<int> saveBarcode(BarcodeResult item) async {
    final dbClient = await dbProvider.db;
    var result = await dbClient.insert(
      'barcode',
      item.toJson(),
    );
    return result;
  }
  Future<List<BarcodeResult>> getBarcode() async {
    final dbClient = await dbProvider.db;
    List<BarcodeResult> data = <BarcodeResult>[];
    List<Map> list = await dbClient.rawQuery("SELECT * FROM barcode");
    for (int i = 0; i < list.length; i++) {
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
  Future<int> updateBarcode(BarcodeResult item) async {
    final dbClient = await dbProvider.db;
    var result = await dbClient.update(
        'barcode',
        item.toJson(),
        where: 'id=?',
        whereArgs: [item.id]
    );
    return result;
  }

  Future<void> clearBarcode()async{
    final dbClient = await dbProvider.db;
    await dbClient.rawQuery("DELETE FROM barcode");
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
