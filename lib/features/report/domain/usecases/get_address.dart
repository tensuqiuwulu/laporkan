import '../repositories/report_repository.dart';

/// GetAddress adalah use case untuk melakukan reverse geocoding.
///
/// Use case ini mengkonversi koordinat geografis (latitude, longitude)
/// menjadi alamat yang dapat dibaca manusia menggunakan layanan geocoding.
///
/// Merupakan bagian dari domain layer dalam clean architecture dan
/// menggunakan dependency injection untuk menerima ReportRepository.
class GetAddress {
  /// Repository yang digunakan untuk mengakses layanan geocoding.
  final ReportRepository repository;

  /// Constructor yang menerima repository melalui dependency injection.
  ///
  /// [repository] - implementasi ReportRepository yang akan digunakan.
  GetAddress(this.repository);

  /// Mengeksekusi use case untuk mendapatkan alamat dari koordinat.
  ///
  /// Fungsi call() memungkinkan instance kelas ini dipanggil seperti fungsi.
  /// Contoh penggunaan: `final address = await getAddress(-6.2088, 106.8456);`
  ///
  /// [lat] - koordinat latitude lokasi.
  /// [lng] - koordinat longitude lokasi.
  ///
  /// Returns: Future<String> - alamat lengkap hasil reverse geocoding.
  /// Jika gagal mengambil alamat, mengembalikan pesan error.
  Future<String> call(double lat, double lng) async {
    return await repository.getAddress(lat, lng);
  }
}
