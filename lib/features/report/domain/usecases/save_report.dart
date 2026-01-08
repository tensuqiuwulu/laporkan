import '../entities/report.dart';
import '../repositories/report_repository.dart';

/// SaveReport adalah use case untuk menyimpan laporan kejadian baru.
///
/// Use case ini merupakan bagian dari domain layer dalam clean architecture.
/// Bertanggung jawab untuk mengeksekusi business logic penyimpanan laporan.
///
/// Menggunakan dependency injection untuk menerima ReportRepository,
/// sehingga tidak terikat dengan implementasi spesifik data source.
class SaveReport {
  /// Repository yang digunakan untuk menyimpan data laporan.
  final ReportRepository repository;

  /// Constructor yang menerima repository melalui dependency injection.
  ///
  /// [repository] - implementasi ReportRepository yang akan digunakan.
  SaveReport(this.repository);

  /// Mengeksekusi use case untuk menyimpan laporan baru.
  ///
  /// Fungsi call() memungkinkan instance kelas ini dipanggil seperti fungsi.
  /// Contoh penggunaan: `await saveReport(newReport);`
  ///
  /// [report] - objek Report yang akan disimpan ke database.
  ///
  /// Laporan yang disimpan akan mendapatkan ID otomatis dari database.
  Future<void> call(Report report) async {
    return await repository.saveReport(report);
  }
}
