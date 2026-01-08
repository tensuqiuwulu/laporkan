import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// DatabaseHelper adalah kelas singleton untuk mengelola database SQLite.
///
/// Kelas ini bertanggung jawab untuk:
/// - Menginisialisasi dan membuka koneksi database
/// - Membuat tabel yang diperlukan aplikasi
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
  /// - Membuka database dengan versi 1 dan memanggil _createDB jika pertama kali
  ///
  /// Returns: Future<Database> - instance database yang sudah dibuka.
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  /// Membuat struktur tabel database saat pertama kali database dibuat.
  ///
  /// [db] - instance database yang akan dibuat tabelnya.
  /// [version] - versi database.
  ///
  /// Tabel 'reports' yang dibuat memiliki kolom:
  /// - id: Primary key auto increment
  /// - title: Judul laporan
  /// - description: Deskripsi laporan
  /// - category: Kategori laporan
  /// - image_path: Path file gambar laporan
  /// - latitude: Koordinat latitude lokasi
  /// - longitude: Koordinat longitude lokasi
  /// - address: Alamat hasil reverse geocoding
  /// - created_at: Timestamp pembuatan laporan
  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE reports (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        description TEXT,
        category TEXT,
        image_path TEXT,
        latitude REAL,
        longitude REAL,
        address TEXT,
        created_at TEXT
      )
    ''');
  }
}
