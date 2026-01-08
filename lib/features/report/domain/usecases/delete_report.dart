import '../repositories/report_repository.dart';

/// DeleteReport adalah use case untuk menghapus laporan kejadian.
///
/// Use case ini bertanggung jawab untuk menghapus laporan dari database
/// berdasarkan ID yang diberikan. Penghapusan bersifat permanen dan
/// tidak dapat dibatalkan.
///
/// Merupakan bagian dari domain layer dalam clean architecture dan
/// menggunakan dependency injection untuk menerima ReportRepository.
class DeleteReport {
  /// Repository yang digunakan untuk mengakses dan menghapus data laporan.
  final ReportRepository repository;

  /// Constructor yang menerima repository melalui dependency injection.
  ///
  /// [repository] - implementasi ReportRepository yang akan digunakan.
  DeleteReport(this.repository);

  /// Mengeksekusi use case untuk menghapus laporan berdasarkan ID.
  ///
  /// Fungsi call() memungkinkan instance kelas ini dipanggil seperti fungsi.
  /// Contoh penggunaan: `await deleteReport(reportId);`
  ///
  /// [id] - ID unik laporan yang akan dihapus dari database.
  ///
  /// Catatan: Penghapusan bersifat permanen dan tidak dapat dikembalikan.
  Future<void> call(int id) async {
    return await repository.deleteReport(id);
  }
}
