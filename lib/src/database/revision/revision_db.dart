import 'package:nserp/src/database/database.dart';
import 'package:nserp/src/model/revision/revision_model.dart';
import 'package:sqflite/sqlite_api.dart';

class RevisionDataBase{
  DataBaseHelper dbProvider = DataBaseHelper.instance;

  Future<int> saveRevision(SklRevTov item) async {
    var dbClient = await dbProvider.db;
    var res = dbClient.insert('revision', item.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace);
    print(await res);
    return res;
  }

  Future<List<SklRevTov>> getRevision() async {
    var dbClient = await dbProvider.db;
    var res = await dbClient.rawQuery("SELECT * FROM revision");
    List<SklRevTov> list = res.isNotEmpty ? res.map((c) => SklRevTov.fromJson(c)).toList() : [];
    return list;
  }
  Future<int> updateRevision(SklRevTov item) async {
    var dbClient = await dbProvider.db;
    var res = dbClient.update('revision', item.toJson(), where: 'id=?', whereArgs: [item.id]);
    return res;
  }
  Future<int> deleteRevision(int id) async {
    var dbClient = await dbProvider.db;
    var res = dbClient.delete('revision', where: 'id=?', whereArgs: [id]);
    return res;
  }
  Future<void> clearRevision()async{
    var dbClient = await dbProvider.db;
    await dbClient.rawQuery("DELETE FROM revision");
  }
}