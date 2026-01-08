import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/database/database_helper.dart';
import '../../domain/entities/report.dart';
import '../../domain/repositories/report_repository.dart';
import '../models/report_model.dart';

/// ReportRepositoryImpl adalah implementasi konkret dari ReportRepository.
///
/// Kelas ini merupakan bagian dari data layer dalam clean architecture.
/// Bertanggung jawab untuk:
/// - Mengakses database SQLite lokal untuk operasi CRUD laporan
/// - Memanggil API OpenStreetMap Nominatim untuk layanan geocoding
///
/// Menggunakan DatabaseHelper untuk manajemen koneksi database.
class ReportRepositoryImpl implements ReportRepository {
  /// Helper untuk mengakses database SQLite.
  final DatabaseHelper dbHelper;

  /// Constructor yang menerima DatabaseHelper melalui dependency injection.
  ///
  /// [dbHelper] - instance DatabaseHelper untuk akses database.
  ReportRepositoryImpl(this.dbHelper);

  /// Mengambil semua laporan dari database lokal.
  ///
  /// Melakukan query ke tabel 'reports' dan mengurutkan hasil
  /// berdasarkan kolom 'created_at' secara descending (terbaru di atas).
  ///
  /// Returns: Future<List<Report>> - daftar semua laporan dari database.
  ///
  /// Proses:
  /// 1. Mendapatkan instance database
  /// 2. Query semua data dari tabel 'reports'
  /// 3. Mengkonversi setiap row menjadi ReportModel
  @override
  Future<List<Report>> getReports() async {
    final db = await dbHelper.database;
    final result = await db.query('reports', orderBy: 'created_at DESC');
    return result.map((json) => ReportModel.fromMap(json)).toList();
  }

  /// Menyimpan laporan baru ke database lokal.
  ///
  /// [report] - objek Report yang akan disimpan.
  ///
  /// Proses:
  /// 1. Mendapatkan instance database
  /// 2. Mengkonversi Report entity ke ReportModel
  /// 3. Mengkonversi model ke Map dan insert ke tabel 'reports'
  ///
  /// ID akan di-generate otomatis oleh database (autoincrement).
  @override
  Future<void> saveReport(Report report) async {
    final db = await dbHelper.database;
    final reportModel = ReportModel.fromEntity(report);
    await db.insert('reports', reportModel.toMap());
  }

  /// Melakukan reverse geocoding menggunakan OpenStreetMap Nominatim API.
  ///
  /// [lat] - koordinat latitude lokasi.
  /// [lng] - koordinat longitude lokasi.
  ///
  /// Returns: Future<String> - alamat lengkap hasil reverse geocoding.
  ///
  /// Proses:
  /// 1. Membuat URL request ke Nominatim API dengan koordinat
  /// 2. Mengirim HTTP GET request dengan User-Agent header
  /// 3. Parse response JSON dan ambil 'display_name'
  ///
  /// Jika request gagal atau terjadi error, mengembalikan pesan error.
  ///
  /// Catatan: Nominatim API memerlukan User-Agent yang valid.
  @override
  Future<String> getAddress(double lat, double lng) async {
    try {
      final url = Uri.parse('https://nominatim.openstreetmap.org/reverse?format=json&lat=$lat&lon=$lng&zoom=18&addressdetails=1');
      final response = await http.get(url, headers: {'User-Agent': 'LaporKejadianApp/1.0'});

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['display_name'] ?? 'Alamat tidak ditemukan';
      } else {
        return 'Gagal mengambil alamat (HTTP ${response.statusCode})';
      }
    } catch (e) {
      return 'Gagal mengambil alamat: $e';
    }
  }

  /// Mencari lokasi berdasarkan query menggunakan OpenStreetMap Nominatim API.
  ///
  /// [query] - kata kunci pencarian lokasi (nama tempat, alamat, dll).
  ///
  /// Returns: Future<List<Map<String, dynamic>>> - daftar hasil pencarian.
  /// Setiap item berisi:
  /// - 'display_name': Nama lokasi yang ditampilkan
  /// - 'lat': Koordinat latitude (double)
  /// - 'lon': Koordinat longitude (double)
  ///
  /// Proses:
  /// 1. Membuat URL request ke Nominatim search API dengan query
  /// 2. Limit hasil maksimal 5 lokasi
  /// 3. Parse response JSON dan mapping ke format yang dibutuhkan
  ///
  /// Mengembalikan list kosong jika tidak ada hasil atau terjadi error.
  @override
  Future<List<Map<String, dynamic>>> searchLocation(String query) async {
    try {
      final url = Uri.parse('https://nominatim.openstreetmap.org/search?q=$query&format=json&limit=5');
      final response = await http.get(url, headers: {'User-Agent': 'LaporKejadianApp/1.0'});

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => {
          'display_name': item['display_name'],
          'lat': double.parse(item['lat']),
          'lon': double.parse(item['lon']),
        }).toList();
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  /// Menghapus laporan dari database berdasarkan ID.
  ///
  /// [id] - ID unik laporan yang akan dihapus.
  ///
  /// Proses:
  /// 1. Mendapatkan instance database
  /// 2. Menghapus row dari tabel 'reports' dengan kondisi id = [id]
  ///
  /// Catatan: Penghapusan bersifat permanen dan tidak dapat dibatalkan.
  @override
  Future<void> deleteReport(int id) async {
    final db = await dbHelper.database;
    await db.delete('reports', where: 'id = ?', whereArgs: [id]);
  }
}
