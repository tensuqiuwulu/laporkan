import '../entities/report.dart';

/// ReportRepository adalah abstract class yang mendefinisikan kontrak
/// untuk semua operasi data yang berhubungan dengan laporan.
///
/// Kelas ini merupakan bagian dari domain layer dalam clean architecture.
/// Implementasi konkret dari repository ini berada di data layer.
///
/// Dengan menggunakan abstraction ini, domain layer tidak bergantung
/// pada implementasi spesifik seperti database SQLite atau API.
abstract class ReportRepository {
  /// Mengambil semua laporan dari data source.
  ///
  /// Returns: Future<List<Report>> - daftar semua laporan yang tersimpan,
  /// diurutkan berdasarkan waktu pembuatan terbaru.
  Future<List<Report>> getReports();
  
  /// Menyimpan laporan baru ke data source.
  ///
  /// [report] - objek Report yang akan disimpan.
  ///
  /// Laporan yang disimpan akan mendapatkan ID otomatis dari database.
  Future<void> saveReport(Report report);
  
  /// Melakukan reverse geocoding untuk mendapatkan alamat dari koordinat.
  ///
  /// [lat] - koordinat latitude.
  /// [lng] - koordinat longitude.
  ///
  /// Returns: Future<String> - alamat yang readable dari koordinat yang diberikan.
  /// Jika gagal, mengembalikan pesan error.
  Future<String> getAddress(double lat, double lng);
  
  /// Mencari lokasi berdasarkan query pencarian.
  ///
  /// [query] - kata kunci pencarian lokasi (contoh: nama jalan, kota, dll).
  ///
  /// Returns: Future<List<Map<String, dynamic>>> - daftar hasil pencarian
  /// yang berisi display_name, lat, dan lon untuk setiap lokasi.
  Future<List<Map<String, dynamic>>> searchLocation(String query);
  
  /// Menghapus laporan berdasarkan ID.
  ///
  /// [id] - ID unik laporan yang akan dihapus.
  ///
  /// Setelah penghapusan, laporan tidak dapat dikembalikan.
  Future<void> deleteReport(int id);
}
