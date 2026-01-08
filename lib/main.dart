import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/database/database_helper.dart';
import 'features/report/data/repositories/report_repository_impl.dart';
import 'features/report/domain/usecases/get_reports.dart';
import 'features/report/domain/usecases/save_report.dart';
import 'features/report/domain/usecases/get_address.dart';
import 'features/report/domain/usecases/search_location.dart';
import 'features/report/domain/usecases/delete_report.dart';
import 'features/report/presentation/providers/report_provider.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/auth/presentation/pages/login_page.dart';

/// Fungsi utama (entry point) aplikasi Flutter.
///
/// Fungsi ini bertanggung jawab untuk:
/// - Menginisialisasi Flutter binding untuk memastikan widget siap digunakan
/// - Membuat instance DatabaseHelper untuk manajemen database lokal
/// - Membuat ReportRepository sebagai lapisan data access
/// - Menginisialisasi semua use case yang dibutuhkan aplikasi
/// - Menjalankan aplikasi dengan MultiProvider untuk state management
void main() async {
  // Memastikan Flutter binding telah diinisialisasi sebelum menggunakan plugin
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inisialisasi database helper sebagai singleton
  final dbHelper = DatabaseHelper.instance;
  
  // Membuat instance repository yang mengimplementasikan ReportRepository
  final reportRepository = ReportRepositoryImpl(dbHelper);
  
  // Inisialisasi use cases untuk clean architecture
  final getReports = GetReports(reportRepository);
  final saveReport = SaveReport(reportRepository);
  final getAddress = GetAddress(reportRepository);
  final searchLocation = SearchLocation(reportRepository);
  final deleteReport = DeleteReport(reportRepository);

  // Menjalankan aplikasi dengan providers untuk state management
  runApp(
    MultiProvider(
      providers: [
        // Provider untuk autentikasi user
        ChangeNotifierProvider(
          create: (_) => AuthProvider()),
        // Provider untuk manajemen laporan dengan semua use case
        ChangeNotifierProvider(
          create: (_) => ReportProvider(
            getReportsUseCase: getReports,
            saveReportUseCase: saveReport,
            getAddressUseCase: getAddress,
            searchLocationUseCase: searchLocation,
            deleteReportUseCase: deleteReport,
          )..loadReports(), // Langsung memuat data laporan saat inisialisasi
        ),
      ],
      child: const MyApp(),
    ),
  );
}

/// Widget root aplikasi LaporKejadian.
///
/// Widget ini merupakan StatelessWidget yang menampung konfigurasi
/// aplikasi secara keseluruhan termasuk tema dan halaman awal.
class MyApp extends StatelessWidget {
  /// Constructor default untuk MyApp widget.
  const MyApp({super.key});

  /// Membangun widget tree untuk aplikasi.
  ///
  /// Mengembalikan MaterialApp dengan konfigurasi:
  /// - Title aplikasi: 'LaporKejadian'
  /// - Tema dengan color scheme berbasis blueGrey
  /// - Menggunakan Material Design 3
  /// - Halaman awal adalah LoginPage
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LaporKejadian',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueGrey),
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}
