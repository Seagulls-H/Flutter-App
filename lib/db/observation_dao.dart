import 'package:sqflite/sqflite.dart';
import '../models/observation.dart';
import 'database_helper.dart';

class ObservationDao {
  final _helper = DatabaseHelper.instance;

  Future<int> insertObservation(Observation obs) async {
    final db = await _helper.db;
    return db.insert('observations', obs.toMap());
  }

  Future<List<Observation>> getByHike(int hikeId) async {
    final db = await _helper.db;
    final maps = await db.query(
      'observations',
      where: 'hike_id = ?',
      whereArgs: [hikeId],
      orderBy: 'time DESC',
    );
    return maps.map((e) => Observation.fromMap(e)).toList();
  }

  Future<int> updateObservation(Observation obs) async {
    final db = await _helper.db;
    return db.update('observations', obs.toMap(),
        where: 'id = ?', whereArgs: [obs.id]);
  }

  Future<int> deleteObservation(int id) async {
    final db = await _helper.db;
    return db.delete('observations', where: 'id = ?', whereArgs: [id]);
  }
}
