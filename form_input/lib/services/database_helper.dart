
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/mahasiswa.dart';
import '../models/mata_kuliah.dart';

class DatabaseHelper {
  // Singleton: hanya ada satu instance database
  DatabaseHelper._privateConstructor();

  static final DatabaseHelper instance =
      DatabaseHelper._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDatabase();
    return _database!;
  }

  // Membuka atau membuat database
  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'akademik.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  // Membuat tabel mahasiswa dan mata_kuliah
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE mahasiswa (
        id TEXT PRIMARY KEY,
        nim TEXT NOT NULL,
        nama TEXT NOT NULL,
        prodi TEXT NOT NULL,
        semester INTEGER NOT NULL,
        email TEXT NOT NULL,
        ipk REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE mata_kuliah (
        id TEXT PRIMARY KEY,
        kode TEXT NOT NULL,
        namaMk TEXT NOT NULL,
        sks INTEGER NOT NULL,
        semester INTEGER NOT NULL,
        dosenPengampu TEXT NOT NULL
      )
    ''');
  }

  // ================= MAHASISWA =================

  // INSERT mahasiswa
  Future<int> insertMahasiswa(Mahasiswa mahasiswa) async {
    final db = await database;

    return await db.insert(
      'mahasiswa',
      mahasiswa.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // GET ALL mahasiswa
  Future<List<Mahasiswa>> getAllMahasiswa() async {
    final db = await database;

    final List<Map<String, dynamic>> maps =
        await db.query('mahasiswa');

    return List.generate(
      maps.length,
      (i) => Mahasiswa.fromMap(maps[i]),
    );
  }

  // UPDATE mahasiswa
  Future<int> updateMahasiswa(Mahasiswa mahasiswa) async {
    final db = await database;

    return await db.update(
      'mahasiswa',
      mahasiswa.toMap(),
      where: 'id = ?',
      whereArgs: [mahasiswa.id],
    );
  }

  // DELETE mahasiswa
  Future<int> deleteMahasiswa(String id) async {
    final db = await database;

    return await db.delete(
      'mahasiswa',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ================= MATA KULIAH =================

  // INSERT mata kuliah
  Future<int> insertMataKuliah(MataKuliah mataKuliah) async {
    final db = await database;

    return await db.insert(
      'mata_kuliah',
      mataKuliah.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // GET ALL mata kuliah
  Future<List<MataKuliah>> getAllMataKuliah() async {
    final db = await database;

    final List<Map<String, dynamic>> maps =
        await db.query('mata_kuliah');

    return List.generate(
      maps.length,
      (i) => MataKuliah.fromMap(maps[i]),
    );
  }

  // UPDATE mata kuliah
  Future<int> updateMataKuliah(MataKuliah mataKuliah) async {
    final db = await database;

    return await db.update(
      'mata_kuliah',
      mataKuliah.toMap(),
      where: 'id = ?',
      whereArgs: [mataKuliah.id],
    );
  }

  // DELETE mata kuliah
  Future<int> deleteMataKuliah(String id) async {
    final db = await database;

    return await db.delete(
      'mata_kuliah',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
