import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('level_up.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE istatistikler (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tarih TEXT NOT NULL,
        xp INTEGER NOT NULL
      )
    ''');
  }

  // Günlük XP kaydetme veya güncelleme
  Future<void> xpKaydet(int kazanilanXP) async {
    final db = await instance.database;
    String bugun = DateTime.now().toString().split(' ')[0]; // YYYY-MM-DD

    // Bugün için kayıt var mı bak
    List<Map> sonuc = await db.query('istatistikler', where: 'tarih = ?', whereArgs: [bugun]);

    if (sonuc.isNotEmpty) {
      int eskiXP = sonuc.first['xp'];
      await db.update('istatistikler', {'xp': eskiXP + kazanilanXP}, where: 'tarih = ?', whereArgs: [bugun]);
    } else {
      await db.insert('istatistikler', {'tarih': bugun, 'xp': kazanilanXP});
    }
  }

  // Son 7 günün verisini çekme
  Future<List<Map<String, dynamic>>> haftalikVeriGetir() async {
    final db = await instance.database;
    return await db.query('istatistikler', orderBy: 'tarih ASC', limit: 7);
  }
}