import '../entities/report.dart';

abstract class ReportRepository {
  Future<List<Report>> getReports();
  Future<void> saveReport(Report report);
  Future<String> getAddress(double lat, double lng);
  Future<List<Map<String, dynamic>>> searchLocation(String query);
  Future<void> deleteReport(int id);
}


