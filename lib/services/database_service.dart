import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

class DatabaseService {
  DatabaseService._();

  static final DatabaseService instance = DatabaseService._();

  static const int _databaseVersion = 1;

  static const Set<String> _allowedTables = {
    'anggota',
    'tagihan',
    'tagihan_anggota',
    'transaksi',
    'pembayaran',
    'kategori',
    'pengaturan',
  };

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await createDatabase();
    return _database!;
  }

  Future<Database> createDatabase() async {
    final databasePath = path.join(
      await getDatabasesPath(),
      'db_kas_kelas.db',
    );

    return openDatabase(
      databasePath,
      version: _databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _createSchema(db);
        await _insertInitialData(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 1 && newVersion >= 1) {
          await _createSchema(db);
          await _insertInitialData(db);
        }
      },
    );
  }

  Future<void> _createSchema(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE anggota (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        nim TEXT NOT NULL UNIQUE,
        no_hp TEXT,
        jenis_kelamin TEXT,
        status TEXT NOT NULL DEFAULT 'aktif'
          CHECK (status IN ('aktif', 'nonaktif')),
        is_deleted INTEGER NOT NULL DEFAULT 0
          CHECK (is_deleted IN (0, 1))
      )
    ''');

    await db.execute('''
      CREATE TABLE tagihan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        nominal_default INTEGER NOT NULL CHECK (nominal_default > 0),
        tanggal_dibuat TEXT NOT NULL,
        batas_pembayaran TEXT,
        keterangan TEXT,
        is_deleted INTEGER NOT NULL DEFAULT 0
          CHECK (is_deleted IN (0, 1))
      )
    ''');

    await db.execute('''
      CREATE TABLE kategori (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        jenis TEXT NOT NULL CHECK (jenis IN ('masuk', 'keluar')),
        is_default INTEGER NOT NULL DEFAULT 0
          CHECK (is_default IN (0, 1)),
        UNIQUE (nama, jenis)
      )
    ''');

    await db.execute('''
      CREATE TABLE transaksi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kategori_id INTEGER NOT NULL,
        jenis TEXT NOT NULL CHECK (jenis IN ('masuk', 'keluar')),
        nominal INTEGER NOT NULL CHECK (nominal > 0),
        tanggal TEXT NOT NULL,
        keterangan TEXT,
        is_deleted INTEGER NOT NULL DEFAULT 0
          CHECK (is_deleted IN (0, 1)),
        FOREIGN KEY (kategori_id) REFERENCES kategori(id)
          ON DELETE RESTRICT
      )
    ''');

    await db.execute('''
      CREATE TABLE tagihan_anggota (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tagihan_id INTEGER NOT NULL,
        anggota_id INTEGER NOT NULL,
        nominal_tagihan INTEGER NOT NULL CHECK (nominal_tagihan > 0),
        UNIQUE (tagihan_id, anggota_id),
        FOREIGN KEY (tagihan_id) REFERENCES tagihan(id)
          ON DELETE RESTRICT,
        FOREIGN KEY (anggota_id) REFERENCES anggota(id)
          ON DELETE RESTRICT
      )
    ''');

    await db.execute('''
      CREATE TABLE pembayaran (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tagihan_anggota_id INTEGER NOT NULL,
        transaksi_id INTEGER NOT NULL UNIQUE,
        nominal INTEGER NOT NULL CHECK (nominal > 0),
        tanggal TEXT NOT NULL,
        FOREIGN KEY (tagihan_anggota_id) REFERENCES tagihan_anggota(id)
          ON DELETE RESTRICT,
        FOREIGN KEY (transaksi_id) REFERENCES transaksi(id)
          ON DELETE RESTRICT
      )
    ''');

    await db.execute('''
      CREATE TABLE pengaturan (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        nama_bendahara TEXT,
        nama_kelas TEXT,
        nama_sekolah TEXT,
        tahun_ajaran TEXT,
        saldo_awal INTEGER NOT NULL DEFAULT 0 CHECK (saldo_awal >= 0)
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_transaksi_tanggal ON transaksi(tanggal)',
    );
    await db.execute(
      'CREATE INDEX idx_pembayaran_tagihan_anggota '
      'ON pembayaran(tagihan_anggota_id)',
    );
  }

  Future<void> _insertInitialData(DatabaseExecutor db) async {
    final batch = db.batch();

    const categories = [
      ('Pembayaran Kas', 'masuk'),
      ('Sumbangan', 'masuk'),
      ('Pemasukan Lainnya', 'masuk'),
      ('Perlengkapan Kelas', 'keluar'),
      ('Konsumsi', 'keluar'),
      ('Kegiatan Kelas', 'keluar'),
      ('Pengeluaran Lainnya', 'keluar'),
    ];

    for (final (name, type) in categories) {
      batch.insert(
        'kategori',
        {'nama': name, 'jenis': type, 'is_default': 1},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

    batch.insert(
      'pengaturan',
      {'id': 1, 'saldo_awal': 0},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );

    await batch.commit(noResult: true);
  }

  Future<int> insertData({
    required String table,
    required Map<String, Object?> data,
  }) async {
    _validateTable(table);
    final db = await database;
    return db.insert(table, data);
  }

  Future<List<Map<String, Object?>>> getData({
    required String table,
    String? where,
    List<Object?>? whereArgs,
    String? orderBy,
  }) async {
    _validateTable(table);
    final db = await database;

    return db.query(
      table,
      where: where,
      whereArgs: whereArgs,
      orderBy: orderBy,
    );
  }

  Future<int> updateData({
    required String table,
    required Map<String, Object?> data,
    required String where,
    List<Object?>? whereArgs,
  }) async {
    _validateTable(table);
    _validateWhere(where);
    final db = await database;

    return db.update(
      table,
      data,
      where: where,
      whereArgs: whereArgs,
    );
  }

  Future<int> deleteData({
    required String table,
    required String where,
    List<Object?>? whereArgs,
  }) async {
    _validateTable(table);
    _validateWhere(where);
    final db = await database;

    return db.delete(
      table,
      where: where,
      whereArgs: whereArgs,
    );
  }

  Future<void> closeDatabase() async {
    final db = _database;
    if (db == null) return;

    await db.close();
    _database = null;
  }

  void _validateTable(String table) {
    if (!_allowedTables.contains(table)) {
      throw ArgumentError.value(table, 'table', 'Nama tabel tidak diizinkan');
    }
  }

  void _validateWhere(String where) {
    if (where.trim().isEmpty) {
      throw ArgumentError.value(where, 'where', 'Kondisi tidak boleh kosong');
    }
  }
}