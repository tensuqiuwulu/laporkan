import '../../domain/entities/report.dart';

class ReportModel extends Report {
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
