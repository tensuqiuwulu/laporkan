import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/report.dart';

/// ReportModel adalah model data yang merepresentasikan laporan kejadian.
/// 
/// Kelas ini extends dari entity Report dan menambahkan fungsionalitas
/// untuk konversi data ke/dari format Map (SQLite) dan Firestore.
/// 
/// ReportModel merupakan bagian dari data layer dalam clean architecture
/// dan bertindak sebagai penghubung antara entity domain dan data source.
class ReportModel extends Report {
  /// Constructor untuk membuat instance ReportModel.
  /// 
  /// Menggunakan super parameters untuk meneruskan nilai ke parent class Report.
  /// Semua parameter wajib kecuali [id], [firebaseId], [imageUrl], dan [isSynced] yang opsional.
  ReportModel({
    super.id,
    super.firebaseId,
    required super.title,
    required super.description,
    required super.category,
    required super.imagePath,
    super.imageUrl,
    required super.latitude,
    required super.longitude,
    required super.address,
    required super.createdAt,
    super.isSynced,
  });

  /// Factory constructor untuk membuat ReportModel dari Map (data SQLite).
  /// 
  /// [map] - Map yang berisi data laporan dari query database SQLite.
  /// 
  /// Mapping kolom database ke properti model:
  /// - 'id' -> id
  /// - 'firebase_id' -> firebaseId
  /// - 'title' -> title
  /// - 'description' -> description
  /// - 'category' -> category
  /// - 'image_path' -> imagePath
  /// - 'image_url' -> imageUrl
  /// - 'latitude' -> latitude
  /// - 'longitude' -> longitude
  /// - 'address' -> address (default 'Unknown' jika null)
  /// - 'created_at' -> createdAt
  /// - 'is_synced' -> isSynced (1 = true, 0 = false)
  /// 
  /// Returns: ReportModel - instance baru dengan data dari Map.
  factory ReportModel.fromMap(Map<String, dynamic> map) {
    return ReportModel(
      id: map['id'],
      firebaseId: map['firebase_id'],
      title: map['title'],
      description: map['description'],
      category: map['category'],
      imagePath: map['image_path'],
      imageUrl: map['image_url'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      address: map['address'] ?? 'Unknown',
      createdAt: map['created_at'],
      isSynced: map['is_synced'] == 1,
    );
  }

  /// Mengkonversi ReportModel ke Map untuk penyimpanan SQLite.
  /// 
  /// Returns: Map<String, dynamic> - representasi Map dari model ini
  /// dengan nama kolom sesuai skema database SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'firebase_id': firebaseId,
      'title': title,
      'description': description,
      'category': category,
      'image_path': imagePath,
      'image_url': imageUrl,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'created_at': createdAt,
      'is_synced': isSynced ? 1 : 0,
    };
  }

  /// Factory constructor untuk membuat ReportModel dari Firestore DocumentSnapshot.
  ///
  /// [doc] - DocumentSnapshot dari Firestore query.
  ///
  /// Returns: ReportModel - instance baru dengan data dari Firestore.
  /// firebaseId diset dari document ID.
  /// isSynced selalu true karena data berasal dari cloud.
  factory ReportModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data()!;
    return ReportModel(
      id: null, // ID SQLite tidak tersedia dari Firestore
      firebaseId: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? 'Umum',
      imagePath: data['image_path'] ?? '',
      imageUrl: data['image_url'],
      latitude: (data['latitude'] ?? 0).toDouble(),
      longitude: (data['longitude'] ?? 0).toDouble(),
      address: data['address'] ?? 'Unknown',
      createdAt: data['created_at'] ?? '',
      isSynced: true, // Data dari Firestore sudah tersync
    );
  }

  /// Mengkonversi ReportModel ke Map untuk penyimpanan Firestore.
  ///
  /// Returns: Map<String, dynamic> - representasi Map untuk Firestore.
  /// Tidak menyertakan 'id' dan 'firebase_id' karena dikelola oleh Firestore.
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'image_path': imagePath,
      'image_url': imageUrl ?? '',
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
      firebaseId: report.firebaseId,
      title: report.title,
      description: report.description,
      category: report.category,
      imagePath: report.imagePath,
      imageUrl: report.imageUrl,
      latitude: report.latitude,
      longitude: report.longitude,
      address: report.address,
      createdAt: report.createdAt,
      isSynced: report.isSynced,
    );
  }
}
