
import '../models/gestiontransaccion_models.dart';
import '../settings/database_connection.dart';

class RepositoryTransaccionModels {
  final tableName = 'transacciones';
  final database = DatabaseConnection();

  Future<int> create(GestionTransaccionModels data) async {
    final db = await database.db;
    return await db.insert(tableName, data.toMap());
  }

  Future<int> edit(GestionTransaccionModels data) async {
    final db = await database.db;
    return await db.update(
      tableName,
      data.toMap(),
      where: 'id = ?',
      whereArgs: [data.id],
    );
  }

  Future<int> delet(int id) async {
    final db = await database.db;
    return await db.delete(tableName, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<GestionTransaccionModels>> getAll() async {
    final db = await database.db;
    final response = await db.query(tableName);
    return response.map((e) => GestionTransaccionModels.fromMap(e)).toList();
  }

  // Función extra: obtener transacciones filtradas por fecha
  Future<List<GestionTransaccionModels>> getByDate(String fecha) async {
    final db = await database.db;
    final response =
        await db.query(tableName, where: 'fecha = ?', whereArgs: [fecha]);
    return response.map((e) => GestionTransaccionModels.fromMap(e)).toList();
  }
}
