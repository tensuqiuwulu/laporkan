import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// FirebaseService adalah singleton untuk mengelola akses Firebase.
/// 
/// Kelas ini bertanggung jawab untuk:
/// - Inisialisasi Firebase saat aplikasi startup
/// - Menyediakan akses ke Firestore database
/// - Menyediakan akses ke Firebase Storage untuk upload gambar
class FirebaseService {
  /// Instance singleton dari FirebaseService.
  static final FirebaseService instance = FirebaseService._init();
  
  /// Flag untuk menandakan Firebase sudah diinisialisasi.
  bool _isInitialized = false;

  /// Constructor private untuk implementasi singleton pattern.
  FirebaseService._init();

  /// Getter untuk status inisialisasi Firebase.
  bool get isInitialized => _isInitialized;

  /// Getter untuk instance Firestore database.
  /// 
  /// Returns: FirebaseFirestore instance untuk operasi database.
  FirebaseFirestore get firestore => FirebaseFirestore.instance;

  /// Getter untuk instance Firebase Storage.
  /// 
  /// Returns: FirebaseStorage instance untuk operasi upload/download file.
  FirebaseStorage get storage => FirebaseStorage.instance;

  /// Menginisialisasi Firebase.
  /// 
  /// Harus dipanggil sekali saat aplikasi startup, sebelum menggunakan
  /// layanan Firebase lainnya.
  /// 
  /// Returns: Future<void> - selesai ketika inisialisasi berhasil.
  /// 
  /// Catatan: Safe untuk dipanggil berulang kali, akan skip jika sudah
  /// diinisialisasi.
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    await Firebase.initializeApp();
    _isInitialized = true;
  }

  /// Reference ke collection reports di Firestore.
  /// 
  /// Returns: CollectionReference untuk operasi CRUD pada collection reports.
  CollectionReference<Map<String, dynamic>> get reportsCollection =>
      firestore.collection('reports');

  /// Reference ke folder images di Firebase Storage.
  /// 
  /// Returns: Reference untuk upload gambar ke folder 'images/'.
  Reference get imagesRef => storage.ref().child('images');
}
