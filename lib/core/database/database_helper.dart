import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// DatabaseHelper adalah kelas singleton untuk mengelola database SQLite.
/// 
/// Kelas ini bertanggung jawab untuk:
/// - Menginisialisasi dan membuka koneksi database
/// - Membuat tabel yang diperlukan aplikasi
/// - Menangani migrasi skema database
/// - Menyediakan akses database ke seluruh aplikasi
class DatabaseHelper {
  /// Instance singleton dari DatabaseHelper.
  /// Menggunakan pattern singleton untuk memastikan hanya ada satu
  /// instance DatabaseHelper dalam seluruh aplikasi.
  static final DatabaseHelper instance = DatabaseHelper._init();
  
  /// Instance database SQLite yang di-cache.
  /// Bernilai null jika database belum diinisialisasi.
  static Database? _database;

  /// Constructor private untuk implementasi singleton pattern.
  /// Tidak dapat dipanggil dari luar kelas.
  DatabaseHelper._init();

  /// Getter untuk mendapatkan instance database.
  /// 
  /// Jika database sudah ada, langsung mengembalikan instance yang sudah ada.
  /// Jika belum, akan menginisialisasi database baru dengan nama 'lapor_kejadian.db'.
  /// 
  /// Returns: Future<Database> - instance database yang siap digunakan.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('lapor_kejadian.db');
    return _database!;
  }

  /// Menginisialisasi database dengan nama file yang diberikan.
  /// 
  /// [filePath] - nama file database yang akan dibuat.
  /// 
  /// Fungsi ini akan:
  /// - Mendapatkan path direktori database sistem
  /// - Menggabungkan path dengan nama file database
  /// - Membuka database dengan versi 2 dan memanggil _createDB atau _onUpgrade
  /// 
  /// Returns: Future<Database> - instance database yang sudah dibuka.
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  /// Membuat struktur tabel database saat pertama kali database dibuat.
  /// 
  /// [db] - instance database yang akan dibuat tabelnya.
  /// [version] - versi database.
  /// 
  /// Tabel 'reports' yang dibuat memiliki kolom:
  /// - id: Primary key auto increment (SQLite ID)
  /// - firebase_id: ID dokumen di Firestore (untuk sync)
  /// - title: Judul laporan
  /// - description: Deskripsi laporan
  /// - category: Kategori laporan
  /// - image_path: Path file gambar lokal
  /// - image_url: URL gambar di Firebase Storage
  /// - latitude: Koordinat latitude lokasi
  /// - longitude: Koordinat longitude lokasi
  /// - address: Alamat hasil reverse geocoding
  /// - created_at: Timestamp pembuatan laporan
  /// - is_synced: Flag apakah sudah tersync ke Firebase (0 atau 1)
  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE reports (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        firebase_id TEXT,
        title TEXT,
        description TEXT,
        category TEXT,
        image_path TEXT,
        image_url TEXT,
        latitude REAL,
        longitude REAL,
        address TEXT,
        created_at TEXT,
        is_synced INTEGER DEFAULT 0
      )
    ''');
  }

  /// Menangani upgrade skema database dari versi lama ke versi baru.
  ///
  /// [db] - instance database yang akan di-upgrade.
  /// [oldVersion] - versi database sebelumnya.
  /// [newVersion] - versi database yang baru.
  ///
  /// Migrasi dari versi 1 ke 2:
  /// - Menambahkan kolom firebase_id untuk sync dengan Firestore
  /// - Menambahkan kolom image_url untuk URL gambar di Firebase Storage
  /// - Menambahkan kolom is_synced untuk tracking status sync
  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Tambahkan kolom baru untuk Firebase support
      await db.execute('ALTER TABLE reports ADD COLUMN firebase_id TEXT');
      await db.execute('ALTER TABLE reports ADD COLUMN image_url TEXT');
      await db.execute(
        'ALTER TABLE reports ADD COLUMN is_synced INTEGER DEFAULT 0',
      );
    }
  }

  /// Update firebase_id untuk laporan setelah berhasil sync ke cloud.
  ///
  /// [localId] - ID laporan di SQLite.
  /// [firebaseId] - ID dokumen di Firestore.
  /// [imageUrl] - URL gambar di Firebase Storage.
  ///
  /// Setelah update, is_synced akan diset ke 1.
  Future<void> updateFirebaseId(
    int localId,
    String firebaseId,
    String? imageUrl,
  ) async {
    final db = await database;
    await db.update(
      'reports',
      {'firebase_id': firebaseId, 'image_url': imageUrl ?? '', 'is_synced': 1},
      where: 'id = ?',
      whereArgs: [localId],
    );
  }

  /// Mendapatkan semua laporan yang belum tersync ke Firebase.
  ///
  /// Returns: Future<List<Map<String, dynamic>>> - daftar laporan yang perlu disync.
  Future<List<Map<String, dynamic>>> getUnsyncedReports() async {
    final db = await database;
    return await db.query('reports', where: 'is_synced = ?', whereArgs: [0]);
  }
}
