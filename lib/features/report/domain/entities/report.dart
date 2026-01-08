/// Report adalah entity utama yang merepresentasikan data laporan kejadian.
/// 
/// Entity ini merupakan bagian dari domain layer dalam clean architecture.
/// Entity ini bersifat immutable dan tidak bergantung pada framework atau library eksternal.
/// 
/// Setiap laporan memiliki properti:
/// - id: Identifier unik laporan di SQLite (opsional, null untuk laporan baru)
/// - firebaseId: Identifier unik laporan di Firestore (opsional)
/// - title: Judul laporan kejadian
/// - description: Deskripsi detail kejadian
/// - category: Kategori jenis kejadian
/// - imagePath: Path ke file gambar bukti di local storage
/// - imageUrl: URL gambar di Firebase Storage (opsional)
/// - latitude: Koordinat latitude lokasi kejadian
/// - longitude: Koordinat longitude lokasi kejadian  
/// - address: Alamat hasil reverse geocoding dari koordinat
/// - createdAt: Waktu pembuatan laporan dalam format ISO8601
/// - isSynced: Flag apakah laporan sudah tersync ke Firebase
class Report {
  /// ID unik laporan di SQLite, null jika laporan belum disimpan ke database.
  final int? id;
  
  /// ID unik laporan di Firestore, null jika belum tersync ke cloud.
  final String? firebaseId;
  
  /// Judul singkat yang menjelaskan kejadian.
  final String title;
  
  /// Deskripsi lengkap mengenai kejadian yang dilaporkan.
  final String description;
  
  /// Kategori kejadian (contoh: Kecelakaan, Kebakaran, Bencana, dll).
  final String category;
  
  /// Path absolut ke file gambar yang diambil sebagai bukti (local storage).
  final String imagePath;
  
  /// URL gambar di Firebase Storage, null jika belum diupload.
  final String? imageUrl;
  
  /// Koordinat latitude lokasi kejadian.
  final double latitude;
  
  /// Koordinat longitude lokasi kejadian.
  final double longitude;
  
  /// Alamat yang didapat dari proses Reverse Geocoding berdasarkan koordinat.
  final String address;
  
  /// Waktu pembuatan laporan dalam format string ISO8601.
  final String createdAt;
  
  /// Flag apakah laporan sudah tersync ke Firebase.
  /// True jika sudah tersimpan di Firestore.
  final bool isSynced;

  /// Constructor untuk membuat instance Report.
  /// 
  /// Parameter [id] dan [firebaseId] bersifat opsional karena laporan baru belum memiliki ID.
  /// Parameter [imageUrl] opsional karena gambar mungkin belum diupload ke cloud.
  /// Parameter [isSynced] default false untuk laporan baru.
  /// Parameter lainnya wajib diisi untuk membuat laporan yang valid.
  Report({
    this.id,
    this.firebaseId,
    required this.title,
    required this.description,
    required this.category,
    required this.imagePath,
    this.imageUrl,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.createdAt,
    this.isSynced = false,
  });

  /// Membuat copy dari Report dengan beberapa field yang diubah.
  ///
  /// Method ini berguna untuk update state immutable object.
  Report copyWith({
    int? id,
    String? firebaseId,
    String? title,
    String? description,
    String? category,
    String? imagePath,
    String? imageUrl,
    double? latitude,
    double? longitude,
    String? address,
    String? createdAt,
    bool? isSynced,
  }) {
    return Report(
      id: id ?? this.id,
      firebaseId: firebaseId ?? this.firebaseId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      imagePath: imagePath ?? this.imagePath,
      imageUrl: imageUrl ?? this.imageUrl,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      createdAt: createdAt ?? this.createdAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }
}
