

import '../models/gestioncategoria_models.dart';
import '../settings/database_connection.dart';
class RepositoryCategoriaModels {
  final tableName = 'categorias';
  final database = DatabaseConnection();

  Future<int> create(GestionCategoriaModels data) async {
    final db = await database.db;
    return await db.insert(tableName, data.toMap());
  }

  Future<int> edit(GestionCategoriaModels data) async {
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

  Future<List<GestionCategoriaModels>> getAll() async {
    final db = await database.db;
    final response = await db.query(tableName);
    return response.map((e) => GestionCategoriaModels.fromMap(e)).toList();
  }
}
