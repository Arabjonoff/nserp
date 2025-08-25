import 'package:nserp/src/database/database.dart';
import 'package:nserp/src/model/cart/cart_model.dart';
import 'package:sqflite/sqflite.dart';

class CardDataBaseHelper {
  CardDataBaseHelper? dbClient;
  DataBaseHelper dbProvider = DataBaseHelper.instance;

  Future<int> saveCart(CartModel item) async {
    var dbClient = await dbProvider.db;
    var res = dbClient.insert('cart', item.toJson(),conflictAlgorithm: ConflictAlgorithm.replace);
    return res;
  }

  Future<List<CartModel>> getCart(obj) async {
    var dbClient = await dbProvider.db;
    List<CartModel> data = <CartModel>[];
    List<Map> list = await dbClient.rawQuery(
        "SELECT * FROM cart WHERE NAME LIKE ? OR SHTR LIKE ?",
        ['%$obj%', '%$obj%']);
    for (int i = 0; i < list.length; i++) {
      CartModel cartModel = CartModel(
          id: list[i]["ID"],
          name: list[i]["NAME"],
          idSkl2: list[i]["ID_SKL2"],
          soni: list[i]["SONI"],
          narhi: list[i]["NARHI"],
          narhiS: list[i]["NARHI_S"],
          sm: list[i]["SM"],
          smS: list[i]["SM_S"],
          idTip: list[i]["ID_TIP"],
          idFirma: list[i]["ID_FIRMA"],
          idEdiz: list[i]["ID_EDIZ"],
          snarhi: list[i]["SNARHI"],
          snarhiS: list[i]["SNARHI_S"],
          ssm: list[i]["SSM"],
          ssmS: list[i]["SSM_S"],
          fr: list[i]["FR"],
          frS: list[i]["FR_S"],
          vz: list[i]["VZ"],
          shtr: list[i]["SHTR"]
      );
      data.add(cartModel);
    }
    return data;
  }

  Future<int> updateCart(CartModel item) async {
    var dbClient = await dbProvider.db;
    return dbClient
        .update("cart", item.toJson(), where: 'id=?', whereArgs: [item.id]);
  }

  Future<int> deleteCart(id) async {
    var dbClient = await dbProvider.db;
    return dbClient.delete("cart", where: 'id=?', whereArgs: [id]);
  }

  Future<void> clearCart() async {
    var dbClient = await dbProvider.db;
    await dbClient.rawQuery("DELETE FROM cart");
  }
}
