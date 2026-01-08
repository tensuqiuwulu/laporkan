import '../repositories/report_repository.dart';

/// SearchLocation adalah use case untuk mencari lokasi berdasarkan kata kunci.
///
/// Use case ini memungkinkan pengguna mencari lokasi dengan memasukkan
/// nama tempat, alamat, atau kata kunci lainnya. Hasil pencarian akan
/// mengembalikan daftar lokasi yang cocok beserta koordinatnya.
///
/// Merupakan bagian dari domain layer dalam clean architecture dan
/// menggunakan dependency injection untuk menerima ReportRepository.
class SearchLocation {
  /// Repository yang digunakan untuk mengakses layanan pencarian lokasi.
  final ReportRepository repository;

  /// Constructor yang menerima repository melalui dependency injection.
  ///
  /// [repository] - implementasi ReportRepository yang akan digunakan.
  SearchLocation(this.repository);

  /// Mengeksekusi use case untuk mencari lokasi berdasarkan query.
  ///
  /// Fungsi call() memungkinkan instance kelas ini dipanggil seperti fungsi.
  /// Contoh penggunaan: `final results = await searchLocation('Monas Jakarta');`
  ///
  /// [query] - kata kunci pencarian lokasi.
  ///
  /// Returns: Future<List<Map<String, dynamic>>> - daftar hasil pencarian
  /// yang berisi:
  /// - display_name: Nama lokasi yang ditampilkan
  /// - lat: Koordinat latitude
  /// - lon: Koordinat longitude
  ///
  /// Mengembalikan list kosong jika tidak ada hasil atau terjadi error.
  Future<List<Map<String, dynamic>>> call(String query) async {
    return await repository.searchLocation(query);
  }
}
