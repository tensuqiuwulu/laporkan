import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/database/database_helper.dart';
import '../../domain/entities/report.dart';
import '../../domain/repositories/report_repository.dart';
import '../models/report_model.dart';


class ReportRepositoryImpl implements ReportRepository {
  final DatabaseHelper dbHelper;

  ReportRepositoryImpl(this.dbHelper);

  @override
  Future<List<Report>> getReports() async {
    final db = await dbHelper.database;
    final result = await db.query('reports', orderBy: 'created_at DESC');
    return result.map((json) => ReportModel.fromMap(json)).toList();
  }

  @override
  Future<void> saveReport(Report report) async {
    final db = await dbHelper.database;
    final reportModel = ReportModel.fromEntity(report);
    await db.insert('reports', reportModel.toMap());
  }

  @override
  Future<String> getAddress(double lat, double lng) async {
    try {
      final url = Uri.parse('https://nominatim.openstreetmap.org/reverse?format=json&lat=$lat&lon=$lng&zoom=18&addressdetails=1');
      final response = await http.get(url, headers: {'User-Agent': 'LaporKejadianApp/1.0'});

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['display_name'] ?? 'Alamat tidak ditemukan';
      } else {
        return 'Gagal mengambil alamat (HTTP ${response.statusCode})';
      }
    } catch (e) {
      return 'Gagal mengambil alamat: $e';
    }
  }

  @override
  Future<List<Map<String, dynamic>>> searchLocation(String query) async {
    try {
      final url = Uri.parse('https://nominatim.openstreetmap.org/search?q=$query&format=json&limit=5');
      final response = await http.get(url, headers: {'User-Agent': 'LaporKejadianApp/1.0'});

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => {
          'display_name': item['display_name'],
          'lat': double.parse(item['lat']),
          'lon': double.parse(item['lon']),
        }).toList();
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  @override
  Future<void> deleteReport(int id) async {
    final db = await dbHelper.database;
    await db.delete('reports', where: 'id = ?', whereArgs: [id]);
  }
}


