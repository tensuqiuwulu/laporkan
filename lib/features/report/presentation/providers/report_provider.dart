import 'package:flutter/foundation.dart';
import '../../domain/entities/report.dart';
import '../../domain/usecases/get_reports.dart';
import '../../domain/usecases/save_report.dart';
import '../../domain/usecases/get_address.dart';
import '../../domain/usecases/search_location.dart';
import '../../domain/usecases/delete_report.dart';

/// ReportProvider adalah state management untuk fitur laporan kejadian.
///
/// Menggunakan ChangeNotifier pattern untuk memberitahu listener
/// ketika state berubah (daftar laporan, loading, error).
///
/// Provider ini bertindak sebagai penghubung antara UI dan use cases,
/// mengikuti prinsip clean architecture dengan dependency injection.
///
/// Fitur yang disediakan:
/// - Memuat daftar laporan dari database
/// - Menambah laporan baru
/// - Menghapus laporan
/// - Mendapatkan alamat dari koordinat (reverse geocoding)
/// - Mencari lokasi berdasarkan kata kunci
class ReportProvider with ChangeNotifier {
  /// Use case untuk mengambil semua laporan.
  final GetReports getReportsUseCase;
  
  /// Use case untuk menyimpan laporan baru.
  final SaveReport saveReportUseCase;
  
  /// Use case untuk mendapatkan alamat dari koordinat.
  final GetAddress getAddressUseCase;
  
  /// Use case untuk mencari lokasi.
  final SearchLocation searchLocationUseCase;
  
  /// Use case untuk menghapus laporan.
  final DeleteReport deleteReportUseCase;

  /// Daftar laporan yang sudah dimuat dari database.
  List<Report> _reports = [];
  
  /// Status loading saat operasi async berlangsung.
  bool _isLoading = false;
  
  /// Pesan error jika terjadi kegagalan operasi.
  String? _error;

  /// Getter untuk mendapatkan daftar laporan.
  List<Report> get reports => _reports;
  
  /// Getter untuk mendapatkan status loading.
  bool get isLoading => _isLoading;
  
  /// Getter untuk mendapatkan pesan error.
  String? get error => _error;

  /// Constructor yang menerima semua use case melalui dependency injection.
  ///
  /// Semua use case wajib disediakan untuk memastikan provider berfungsi penuh.
  ReportProvider({
    required this.getReportsUseCase,
    required this.saveReportUseCase,
    required this.getAddressUseCase,
    required this.searchLocationUseCase,
    required this.deleteReportUseCase,
  });

  /// Memuat semua laporan dari database.
  ///
  /// Proses:
  /// 1. Set loading state ke true dan clear error
  /// 2. Panggil getReportsUseCase untuk mengambil data
  /// 3. Update daftar _reports dengan hasil
  /// 4. Handle error jika terjadi exception
  /// 5. Set loading state ke false dan notify listeners
  ///
  /// Dipanggil saat:
  /// - Inisialisasi provider
  /// - Pull-to-refresh di halaman home
  /// - Setelah menambah atau menghapus laporan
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

  /// Menambahkan laporan baru ke database.
  ///
  /// [report] - objek Report yang akan disimpan.
  ///
  /// Proses:
  /// 1. Set loading state ke true
  /// 2. Panggil saveReportUseCase untuk menyimpan
  /// 3. Reload daftar laporan untuk mendapatkan data terbaru
  /// 4. Handle error jika terjadi exception
  /// 5. Set loading state ke false dan notify listeners
  Future<void> addReport(Report report) async {
    _isLoading = true;
    notifyListeners();

    try {
      await saveReportUseCase(report);
      await loadReports(); // Refresh daftar setelah menambah
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Mendapatkan alamat dari koordinat menggunakan reverse geocoding.
  ///
  /// [lat] - koordinat latitude.
  /// [lng] - koordinat longitude.
  ///
  /// Returns: Future<String> - alamat hasil reverse geocoding.
  /// Mengembalikan 'Error retrieving address' jika terjadi exception.
  ///
  /// Catatan: Tidak mengubah loading state karena biasanya
  /// dipanggil bersamaan dengan operasi lain.
  Future<String> fetchAddress(double lat, double lng) async {
    try {
      return await getAddressUseCase(lat, lng);
    } catch (e) {
      return 'Error retrieving address';
    }
  }

  /// Mencari lokasi berdasarkan query kata kunci.
  ///
  /// [query] - kata kunci pencarian lokasi.
  ///
  /// Returns: Future<List<Map<String, dynamic>>> - daftar hasil pencarian.
  /// Setiap item berisi display_name, lat, dan lon.
  ///
  /// Catatan: Tidak mengubah loading state untuk pengalaman
  /// pencarian yang lebih responsif.
  Future<List<Map<String, dynamic>>> searchLocation(String query) async {
    return await searchLocationUseCase(query);
  }

  /// Menghapus laporan berdasarkan ID.
  ///
  /// [id] - ID unik laporan yang akan dihapus.
  ///
  /// Proses:
  /// 1. Set loading state ke true
  /// 2. Panggil deleteReportUseCase untuk menghapus
  /// 3. Reload daftar laporan untuk update UI
  /// 4. Handle error jika terjadi exception
  /// 5. Set loading state ke false dan notify listeners
  Future<void> deleteReport(int id) async {
    _isLoading = true;
    notifyListeners();
    try {
      await deleteReportUseCase(id);
      await loadReports(); // Refresh daftar setelah menghapus
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
