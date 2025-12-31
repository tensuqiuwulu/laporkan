import '../repositories/report_repository.dart';

class DeleteReport {
  final ReportRepository repository;

  DeleteReport(this.repository);

  Future<void> call(int id) async {
    return await repository.deleteReport(id);
  }
}
