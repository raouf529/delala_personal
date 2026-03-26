import '../models/location_model.dart';
import '/database/dbhelper.dart';

class LocationRepository {
  final DBHelper dbHelper = DBHelper.instance;

  Future<int> insertLocation(Location location) async {
    final db = await dbHelper.database;
    return await db.insert('locations', location.toMap());
  }

  Future<List<Location>> getAllLocations() async {
    final db = await dbHelper.database;
    final result = await db.query('locations');
    return result.map((map) => Location.fromMap(map)).toList();
  }
}
