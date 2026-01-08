import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../../../core/services/firebase_service.dart';
import '../../domain/entities/report.dart';
import '../models/report_model.dart';

/// FirebaseReportDataSource adalah data source untuk operasi Firebase.
/// 
/// Kelas ini menangani semua interaksi dengan Firebase:
/// - Firestore untuk penyimpanan data laporan
/// - Firebase Storage untuk upload gambar bukti
/// 
/// Digunakan oleh ReportRepositoryImpl untuk cloud sync.
class FirebaseReportDataSource {
  /// Instance FirebaseService untuk akses Firestore dan Storage.
  final FirebaseService _firebaseService;

  /// Constructor yang menerima FirebaseService.
  FirebaseReportDataSource(this._firebaseService);

  /// Mendapatkan reference ke collection reports.
  CollectionReference<Map<String, dynamic>> get _reportsCollection =>
      _firebaseService.reportsCollection;

  /// Mendapatkan reference ke folder images di Storage.
  Reference get _imagesRef => _firebaseService.imagesRef;

  /// Mengambil semua laporan dari Firestore.
  /// 
  /// Returns: Future<List<Report>> - daftar semua laporan yang tersimpan
  /// di cloud, diurutkan berdasarkan waktu pembuatan terbaru.
  Future<List<Report>> getReports() async {
    try {
      final querySnapshot = await _reportsCollection
          .orderBy('created_at', descending: true)
          .get();

      return querySnapshot.docs.map((doc) {
        return ReportModel.fromFirestore(doc);
      }).toList();
    } catch (e) {
      print('Error getting reports from Firebase: $e');
      return [];
    }
  }

  /// Menyimpan laporan ke Firestore dan upload gambar ke Storage.
  /// 
  /// [report] - objek Report yang akan disimpan.
  /// 
  /// Proses:
  /// 1. Upload gambar ke Firebase Storage
  /// 2. Dapatkan download URL dari gambar
  /// 3. Simpan data laporan ke Firestore dengan imageUrl
  /// 
  /// Returns: Future<String?> - document ID jika berhasil, null jika gagal.
  Future<String?> saveReport(Report report) async {
    try {
      // Upload gambar ke Firebase Storage
      String? imageUrl;
      if (report.imagePath.isNotEmpty) {
        imageUrl = await uploadImage(File(report.imagePath));
      }

      // Buat data untuk Firestore
      final data = ReportModel.fromEntity(report).toFirestore();
      data['image_url'] = imageUrl ?? '';

      // Simpan ke Firestore
      final docRef = await _reportsCollection.add(data);
      return docRef.id;
    } catch (e) {
      print('Error saving report to Firebase: $e');
      return null;
    }
  }

  /// Menghapus laporan dari Firestore dan gambar dari Storage.
  /// 
  /// [firebaseId] - document ID laporan di Firestore.
  /// 
  /// Proses:
  /// 1. Ambil data dokumen untuk mendapatkan imageUrl
  /// 2. Hapus gambar dari Storage jika ada
  /// 3. Hapus dokumen dari Firestore
  /// 
  /// Returns: Future<bool> - true jika berhasil, false jika gagal.
  Future<bool> deleteReport(String firebaseId) async {
    try {
      // Ambil dokumen untuk mendapatkan imageUrl
      final doc = await _reportsCollection.doc(firebaseId).get();
      if (doc.exists) {
        final data = doc.data();
        final imageUrl = data?['image_url'] as String?;

        // Hapus gambar dari Storage jika ada
        if (imageUrl != null && imageUrl.isNotEmpty) {
          try {
            await _firebaseService.storage.refFromURL(imageUrl).delete();
          } catch (e) {
            print('Error deleting image from Storage: $e');
            // Lanjutkan meski gagal hapus gambar
          }
        }
      }

      // Hapus dokumen dari Firestore
      await _reportsCollection.doc(firebaseId).delete();
      return true;
    } catch (e) {
      print('Error deleting report from Firebase: $e');
      return false;
    }
  }

  /// Upload gambar ke Firebase Storage.
  /// 
  /// [imageFile] - file gambar yang akan diupload.
  /// 
  /// Returns: Future<String?> - download URL jika berhasil, null jika gagal.
  /// 
  /// Nama file di Storage menggunakan timestamp untuk memastikan keunikan.
  Future<String?> uploadImage(File imageFile) async {
    try {
      // Generate nama file unik berdasarkan timestamp
      final fileName = 'report_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _imagesRef.child(fileName);

      // Upload file
      await ref.putFile(imageFile);

      // Dapatkan download URL
      final downloadUrl = await ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('Error uploading image to Firebase Storage: $e');
      return null;
    }
  }

  /// Stream untuk realtime updates dari Firestore.
  /// 
  /// Returns: Stream<List<Report>> - stream yang emit setiap ada perubahan
  /// di collection reports.
  Stream<List<Report>> watchReports() {
    return _reportsCollection
        .orderBy('created_at', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return ReportModel.fromFirestore(doc);
      }).toList();
    });
  }
}
