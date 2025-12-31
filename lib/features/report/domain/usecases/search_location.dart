import '../repositories/report_repository.dart';

class SearchLocation {
  final ReportRepository repository;

  SearchLocation(this.repository);

  Future<List<Map<String, dynamic>>> call(String query) async {
    return await repository.searchLocation(query);
  }
}
