/// Report adalah entity utama yang merepresentasikan data laporan kejadian.
///
/// Entity ini merupakan bagian dari domain layer dalam clean architecture.
/// Entity ini bersifat immutable dan tidak bergantung pada framework atau library eksternal.
///
/// Setiap laporan memiliki properti:
/// - id: Identifier unik laporan (opsional, null untuk laporan baru)
/// - title: Judul laporan kejadian
/// - description: Deskripsi detail kejadian
/// - category: Kategori jenis kejadian
/// - imagePath: Path ke file gambar bukti
/// - latitude: Koordinat latitude lokasi kejadian
/// - longitude: Koordinat longitude lokasi kejadian
/// - address: Alamat hasil reverse geocoding dari koordinat
/// - createdAt: Waktu pembuatan laporan dalam format ISO8601
class Report {
  /// ID unik laporan, null jika laporan belum disimpan ke database.
  final int? id;
  
  /// Judul singkat yang menjelaskan kejadian.
  final String title;
  
  /// Deskripsi lengkap mengenai kejadian yang dilaporkan.
  final String description;
  
  /// Kategori kejadian (contoh: Kecelakaan, Kebakaran, Bencana, dll).
  final String category;
  
  /// Path absolut ke file gambar yang diambil sebagai bukti.
  final String imagePath;
  
  /// Koordinat latitude lokasi kejadian.
  final double latitude;
  
  /// Koordinat longitude lokasi kejadian.
  final double longitude;
  
  /// Alamat yang didapat dari proses Reverse Geocoding berdasarkan koordinat.
  final String address;

  /// Waktu pembuatan laporan dalam format string ISO8601.
  final String createdAt;

  /// Constructor untuk membuat instance Report.
  ///
  /// Parameter [id] bersifat opsional karena laporan baru belum memiliki ID.
  /// Parameter lainnya wajib diisi untuk membuat laporan yang valid.
  Report({
    this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.imagePath,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.createdAt,
  });
}
