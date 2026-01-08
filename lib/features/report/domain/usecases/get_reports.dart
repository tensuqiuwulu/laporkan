import '../entities/report.dart';
import '../repositories/report_repository.dart';

/// GetReports adalah use case untuk mengambil semua laporan kejadian.
///
/// Use case ini merupakan bagian dari domain layer dalam clean architecture.
/// Bertanggung jawab untuk mengeksekusi business logic pengambilan data laporan.
///
/// Menggunakan dependency injection untuk menerima ReportRepository,
/// sehingga tidak terikat dengan implementasi spesifik data source.
class GetReports {
  /// Repository yang digunakan untuk mengakses data laporan.
  final ReportRepository repository;

  /// Constructor yang menerima repository melalui dependency injection.
  ///
  /// [repository] - implementasi ReportRepository yang akan digunakan.
  GetReports(this.repository);

  /// Mengeksekusi use case untuk mengambil semua laporan.
  ///
  /// Fungsi call() memungkinkan instance kelas ini dipanggil seperti fungsi.
  /// Contoh penggunaan: `final reports = await getReports();`
  ///
  /// Returns: Future<List<Report>> - daftar semua laporan dari data source,
  /// diurutkan berdasarkan waktu pembuatan terbaru.
  Future<List<Report>> call() async {
    return await repository.getReports();
  }
}
