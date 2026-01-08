import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/database/database_helper.dart';
import '../../domain/entities/report.dart';
import '../../domain/repositories/report_repository.dart';
import '../models/report_model.dart';
import '../datasources/firebase_report_data_source.dart';

/// ReportRepositoryImpl adalah implementasi konkret dari ReportRepository.
/// 
/// Kelas ini merupakan bagian dari data layer dalam clean architecture.
/// Bertanggung jawab untuk:
/// - Mengakses database SQLite lokal untuk operasi CRUD laporan (offline-first)
/// - Mengakses Firebase Firestore untuk cloud sync
/// - Memanggil API OpenStreetMap Nominatim untuk layanan geocoding
/// - Mengelola sinkronisasi antara local dan cloud storage
/// 
/// Strategi: Offline-first - data disimpan ke SQLite dulu, lalu disync ke Firebase.
class ReportRepositoryImpl implements ReportRepository {
  /// Helper untuk mengakses database SQLite.
  final DatabaseHelper dbHelper;
  
  /// Data source untuk operasi Firebase (opsional).
  /// Null jika Firebase tidak tersedia/diinisialisasi.
  final FirebaseReportDataSource? firebaseDataSource;

  /// Constructor yang menerima DatabaseHelper dan opsional FirebaseDataSource.
  /// 
  /// [dbHelper] - instance DatabaseHelper untuk akses database lokal.
  /// [firebaseDataSource] - instance FirebaseReportDataSource untuk cloud sync (opsional).
  ReportRepositoryImpl(this.dbHelper, {this.firebaseDataSource});

  /// Mengambil semua laporan dari database lokal.
  /// 
  /// Melakukan query ke tabel 'reports' dan mengurutkan hasil
  /// berdasarkan kolom 'created_at' secara descending (terbaru di atas).
  /// 
  /// Returns: Future<List<Report>> - daftar semua laporan dari database lokal.
  @override
  Future<List<Report>> getReports() async {
    final db = await dbHelper.database;
    final result = await db.query('reports', orderBy: 'created_at DESC');
    return result.map((json) => ReportModel.fromMap(json)).toList();
  }

  /// Menyimpan laporan baru ke database lokal dan sync ke Firebase.
  /// 
  /// [report] - objek Report yang akan disimpan.
  /// 
  /// Proses (Offline-first):
  /// 1. Simpan ke SQLite lokal terlebih dahulu (instant)
  /// 2. Jika Firebase tersedia, sync ke cloud di background
  /// 3. Update record lokal dengan firebase_id setelah sync berhasil
  @override
  Future<void> saveReport(Report report) async {
    final db = await dbHelper.database;
    final reportModel = ReportModel.fromEntity(report);
    
    // Simpan ke SQLite lokal dulu
    final localId = await db.insert('reports', reportModel.toMap());

    // Sync ke Firebase jika tersedia
    if (firebaseDataSource != null) {
      _syncToFirebase(localId, report);
    }
  }

  /// Sync laporan ke Firebase di background.
  ///
  /// [localId] - ID laporan di SQLite.
  /// [report] - objek Report yang akan di-sync.
  ///
  /// Catatan: Berjalan async tanpa blocking UI.
  Future<void> _syncToFirebase(int localId, Report report) async {
    try {
      final firebaseId = await firebaseDataSource!.saveReport(report);
      if (firebaseId != null) {
        // Update record lokal dengan firebase_id
        await dbHelper.updateFirebaseId(localId, firebaseId, null);
        print('Report synced to Firebase: $firebaseId');
      }
    } catch (e) {
      print('Failed to sync report to Firebase: $e');
      // Laporan tetap tersimpan lokal, akan di-retry nanti
    }
  }

  /// Sync semua laporan yang belum tersync ke Firebase.
  ///
  /// Digunakan saat koneksi internet kembali aktif atau saat startup aplikasi.
  ///
  /// Returns: Future<int> - jumlah laporan yang berhasil di-sync.
  Future<int> syncPendingReports() async {
    if (firebaseDataSource == null) return 0;

    final unsyncedReports = await dbHelper.getUnsyncedReports();
    int syncedCount = 0;

    for (final reportMap in unsyncedReports) {
      try {
        final report = ReportModel.fromMap(reportMap);
        final firebaseId = await firebaseDataSource!.saveReport(report);

        if (firebaseId != null && report.id != null) {
          await dbHelper.updateFirebaseId(report.id!, firebaseId, null);
          syncedCount++;
        }
      } catch (e) {
        print('Failed to sync report ${reportMap['id']}: $e');
      }
    }

    return syncedCount;
  }

  /// Melakukan reverse geocoding menggunakan OpenStreetMap Nominatim API.
  /// 
  /// [lat] - koordinat latitude lokasi.
  /// [lng] - koordinat longitude lokasi.
  /// 
  /// Returns: Future<String> - alamat lengkap hasil reverse geocoding.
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
  /// [query] - kata kunci pencarian lokasi.
  /// 
  /// Returns: Future<List<Map<String, dynamic>>> - daftar hasil pencarian.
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

  /// Menghapus laporan dari database lokal dan Firebase.
  /// 
  /// [id] - ID unik laporan di SQLite.
  /// 
  /// Proses:
  /// 1. Ambil firebase_id dari record lokal
  /// 2. Hapus dari Firebase jika ada firebase_id
  /// 3. Hapus dari SQLite lokal
  @override
  Future<void> deleteReport(int id) async {
    final db = await dbHelper.database;
    
    // Ambil firebase_id dulu sebelum hapus
    final results = await db.query('reports', where: 'id = ?', whereArgs: [id]);
    if (results.isNotEmpty) {
      final firebaseId = results.first['firebase_id'] as String?;

      // Hapus dari Firebase jika ada firebase_id
      if (firebaseId != null &&
          firebaseId.isNotEmpty &&
          firebaseDataSource != null) {
        await firebaseDataSource!.deleteReport(firebaseId);
      }
    }

    // Hapus dari SQLite lokal
    await db.delete('reports', where: 'id = ?', whereArgs: [id]);
  }
}
