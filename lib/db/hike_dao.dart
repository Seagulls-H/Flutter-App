import 'package:sqflite/sqflite.dart';
import '../models/hike.dart';
import 'database_helper.dart';

class HikeDao {
  final _helper = DatabaseHelper.instance;

  Future<int> insertHike(Hike hike) async {
    final db = await _helper.db;
    return await db.insert('hikes', hike.toMap());
  }

  Future<List<Hike>> getAllHikes({String? keyword}) async {
    final db = await _helper.db;
    List<Map<String, dynamic>> maps;

    if (keyword != null && keyword.isNotEmpty) {
      maps = await db.query(
        'hikes',
        where: 'name LIKE ? OR location LIKE ?',
        whereArgs: ['%$keyword%', '%$keyword%'],
        orderBy: 'date DESC',
      );
    } else {
      maps = await db.query('hikes', orderBy: 'date DESC');
    }

    return maps.map((e) => Hike.fromMap(e)).toList();
  }

  // ====== THÊM HÀM NÀY ======
  Future<Hike?> getHikeById(int id) async {
    final db = await _helper.db;
    final maps = await db.query(
      'hikes',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return Hike.fromMap(maps.first);
    }
    return null;
  }
  // ===========================

  Future<int> updateHike(Hike hike) async {
    final db = await _helper.db;
    return db.update(
      'hikes',
      hike.toMap(),
      where: 'id = ?',
      whereArgs: [hike.id],
    );
  }

  Future<int> deleteHike(int id) async {
    final db = await _helper.db;
    return db.delete('hikes', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteAllHikes() async {
    final db = await _helper.db;
    return db.delete('hikes');
  }
}
