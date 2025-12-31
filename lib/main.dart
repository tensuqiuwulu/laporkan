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

import 'features/report/presentation/pages/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final dbHelper = DatabaseHelper.instance;
  final reportRepository = ReportRepositoryImpl(dbHelper);
  final getReports = GetReports(reportRepository);
  final saveReport = SaveReport(reportRepository);
  final getAddress = GetAddress(reportRepository);
  final searchLocation = SearchLocation(reportRepository);
  final deleteReport = DeleteReport(reportRepository);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ReportProvider(
            getReportsUseCase: getReports,
            saveReportUseCase: saveReport,
            getAddressUseCase: getAddress,
            searchLocationUseCase: searchLocation,
            deleteReportUseCase: deleteReport,
          )..loadReports(),
        ),

      ],

      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LaporKejadian',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueGrey),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}
