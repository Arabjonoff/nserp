import 'package:nserp/src/database/database.dart';
import 'package:nserp/src/model/product/product_model.dart';

class ProductBase {
  ProductBase? productBase;
  final dbProvider = DataBaseHelper.instance;

  Future<int> saveProduct(ProductResult item) async {
    final dbClient = await dbProvider.db;
    var result = await dbClient.insert(
      'product',
      item.toJson(),
    );
    print(result);
    return result;
  }

  Future<List<ProductResult>> getProduct(obj) async {
    var dbClient = await dbProvider.db;
    List<ProductResult> data = <ProductResult>[];
    List<Map> list = await dbClient
        .rawQuery("SELECT * FROM product WHERE name LIKE '%$obj%'");
    for (int i = 0; i < list.length; i++) {
      ProductResult productResult = ProductResult(
          id: list[i]["ID"]??0,
          name: list[i]["NAME"]??"",
          idTip: list[i]["ID_TIP"]??0,
          idFirma: list[i]["ID_FIRMA"]??0,
          idEdiz: list[i]["ID_EDIZ"]??0,
          photo: list[i]["PHOTO"]??"",
          vz: list[i]["VZ"]??0,
          msoni: list[i]["MSONI"]??0,
          st: list[i]["ST"]??0
      );
      data.add(productResult);
    }
    return data;
  }

  Future<List<ProductResult>> productFilter({String? idTip}) async {
    final dbClient = await dbProvider.db;
    final query = idTip != null && idTip.isNotEmpty
        ? "SELECT * FROM product WHERE ID_TIP LIKE ?"
        : "SELECT * FROM product";
    final whereArgs = idTip != null && idTip.isNotEmpty ? ["%$idTip%"] : [];
    final List<Map<String, dynamic>> list = await dbClient.rawQuery(query, whereArgs);
    return list.map((map) => ProductResult(
      id: map["ID"]??0,
      name: map["NAME"]??"",
      idTip: map["ID_TIP"]??0,
      idFirma: map["ID_FIRMA"]??0,
      idEdiz: map["ID_EDIZ"]??0,
      photo: map["PHOTO"]??"",
      vz: map["VZ"]??0,
      msoni: map["MSONI"]??0,
      st: map["ST"]??0,
    )).toList();
  }
  Future<List<ProductResult>> productFilterFirma({String? idFirma}) async {
    final dbClient = await dbProvider.db;
    final query = idFirma != null && idFirma.isNotEmpty
        ? "SELECT * FROM product WHERE ID_FIRMA LIKE ?"
        : "SELECT * FROM product";
    final whereArgs = idFirma != null && idFirma.isNotEmpty ? ["%$idFirma%"] : [];
    final List<Map<String, dynamic>> list = await dbClient.rawQuery(query, whereArgs);
    return list.map((map) => ProductResult(
      id: map["ID"]??0,
      name: map["NAME"]??"",
      idTip: map["ID_TIP"]??0,
      idFirma: map["ID_FIRMA"]??0,
      idEdiz: map["ID_EDIZ"]??0,
      photo: map["PHOTO"]??"",
      vz: map["VZ"]??0,
      msoni: map["MSONI"]??0,
      st: map["ST"]??0,
    )).toList();
  }
  Future<List<ProductResult>> productFilterEdiz({String? idEdiz}) async {
    final dbClient = await dbProvider.db;
    final query = idEdiz != null && idEdiz.isNotEmpty
        ? "SELECT * FROM product WHERE ID_EDIZ LIKE ?"
        : "SELECT * FROM product";
    final whereArgs = idEdiz != null && idEdiz.isNotEmpty ? ["%$idEdiz%"] : [];
    final List<Map<String, dynamic>> list = await dbClient.rawQuery(query, whereArgs);
    return list.map((map) => ProductResult(
      id: map["ID"]??0,
      name: map["NAME"]??"",
      idTip: map["ID_TIP"]??0,
      idFirma: map["ID_FIRMA"]??0,
      idEdiz: map["ID_EDIZ"]??0,
      photo: map["PHOTO"]??"",
      vz: map["VZ"]??0,
      msoni: map["MSONI"]??0,
      st: map["ST"]??0,
    )).toList();
  }


  Future<int> updateProduct(ProductResult item) async {
    var dbClient = await dbProvider.db;
    var res = dbClient.update('product', item.toJson(), where: 'id=?', whereArgs: [item.id]);
    return res;
  }

  Future<int> deleteProduct(ProductResult item) async {
    var dbClient = await dbProvider.db;
    var res = dbClient.delete('product', where: 'id=?', whereArgs: [item.id]);
    return res;
  }

  Future<void> clearProduct()async{
    var dbClient = await dbProvider.db;
    await dbClient.rawQuery("DELETE FROM product");
  }
}
