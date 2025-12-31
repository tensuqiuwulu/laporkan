import 'package:flutter/foundation.dart';
import '../../domain/entities/report.dart';
import '../../domain/usecases/get_reports.dart';
import '../../domain/usecases/save_report.dart';
import '../../domain/usecases/get_address.dart';
import '../../domain/usecases/search_location.dart';
import '../../domain/usecases/delete_report.dart';



class ReportProvider with ChangeNotifier {
  final GetReports getReportsUseCase;
  final SaveReport saveReportUseCase;
  final GetAddress getAddressUseCase;
  final SearchLocation searchLocationUseCase;
  final DeleteReport deleteReportUseCase;

  List<Report> _reports = [];
  bool _isLoading = false;
  String? _error;

  List<Report> get reports => _reports;
  bool get isLoading => _isLoading;
  String? get error => _error;

  ReportProvider({
    required this.getReportsUseCase,
    required this.saveReportUseCase,
    required this.getAddressUseCase,
    required this.searchLocationUseCase,
    required this.deleteReportUseCase,
  });



  Future<void> loadReports() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _reports = await getReportsUseCase();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addReport(Report report) async {
    _isLoading = true;
    notifyListeners();

    try {
      await saveReportUseCase(report);
      await loadReports();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String> fetchAddress(double lat, double lng) async {
    try {
      return await getAddressUseCase(lat, lng);
    } catch (e) {
      return 'Error retrieving address';
    }
  }

  Future<List<Map<String, dynamic>>> searchLocation(String query) async {
    return await searchLocationUseCase(query);
  }

  Future<void> deleteReport(int id) async {
    _isLoading = true;
    notifyListeners();
    try {
      await deleteReportUseCase(id);
      await loadReports(); // Refresh list
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}


