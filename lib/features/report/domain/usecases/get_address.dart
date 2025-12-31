import '../repositories/report_repository.dart';

class GetAddress {
  final ReportRepository repository;

  GetAddress(this.repository);

  Future<String> call(double lat, double lng) async {
    return await repository.getAddress(lat, lng);
  }
}
