import '../entities/report.dart';
import '../repositories/report_repository.dart';

class SaveReport {
  final ReportRepository repository;

  SaveReport(this.repository);

  Future<void> call(Report report) async {
    return await repository.saveReport(report);
  }
}
