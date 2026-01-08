import '../../domain/entities/report.dart';

/// ReportModel adalah model data yang merepresentasikan laporan kejadian.
///
/// Kelas ini extends dari entity Report dan menambahkan fungsionalitas
/// untuk konversi data ke/dari format Map (untuk penyimpanan database).
///
/// ReportModel merupakan bagian dari data layer dalam clean architecture
/// dan bertindak sebagai penghubung antara entity domain dan data source.
class ReportModel extends Report {
  /// Constructor untuk membuat instance ReportModel.
  ///
  /// Menggunakan super parameters untuk meneruskan nilai ke parent class Report.
  /// Semua parameter wajib kecuali [id] yang opsional untuk laporan baru.
  ReportModel({
    super.id,
    required super.title,
    required super.description,
    required super.category,
    required super.imagePath,
    required super.latitude,
    required super.longitude,
    required super.address,
    required super.createdAt,
  });

  /// Factory constructor untuk membuat ReportModel dari Map (data database).
  ///
  /// [map] - Map yang berisi data laporan dari query database.
  ///
  /// Mapping kolom database ke properti model:
  /// - 'id' -> id
  /// - 'title' -> title
  /// - 'description' -> description
  /// - 'category' -> category
  /// - 'image_path' -> imagePath
  /// - 'latitude' -> latitude
  /// - 'longitude' -> longitude
  /// - 'address' -> address (default 'Unknown' jika null)
  /// - 'created_at' -> createdAt
  ///
  /// Returns: ReportModel - instance baru dengan data dari Map.
  factory ReportModel.fromMap(Map<String, dynamic> map) {
    return ReportModel(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      category: map['category'],
      imagePath: map['image_path'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      address: map['address'] ?? 'Unknown',
      createdAt: map['created_at'],
    );
  }

  /// Mengkonversi ReportModel ke Map untuk penyimpanan database.
  ///
  /// Returns: Map<String, dynamic> - representasi Map dari model ini
  /// dengan nama kolom sesuai skema database.
  ///
  /// Mapping properti ke kolom database:
  /// - id -> 'id'
  /// - title -> 'title'
  /// - description -> 'description'
  /// - category -> 'category'
  /// - imagePath -> 'image_path'
  /// - latitude -> 'latitude'
  /// - longitude -> 'longitude'
  /// - address -> 'address'
  /// - createdAt -> 'created_at'
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'image_path': imagePath,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'created_at': createdAt,
    };
  }

  /// Factory constructor untuk membuat ReportModel dari entity Report.
  ///
  /// [report] - entity Report yang akan dikonversi ke ReportModel.
  ///
  /// Digunakan ketika perlu mengkonversi entity domain ke model data,
  /// contohnya saat akan menyimpan laporan baru ke database.
  ///
  /// Returns: ReportModel - instance baru yang merepresentasikan report.
  factory ReportModel.fromEntity(Report report) {
    return ReportModel(
      id: report.id,
      title: report.title,
      description: report.description,
      category: report.category,
      imagePath: report.imagePath,
      latitude: report.latitude,
      longitude: report.longitude,
      address: report.address,
      createdAt: report.createdAt,
    );
  }
}
