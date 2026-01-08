import 'dart:io';
import 'package:flutter/material.dart';
import '../../domain/entities/report.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../providers/report_provider.dart';

/// DetailReportPage adalah halaman untuk menampilkan detail laporan kejadian.
///
/// Halaman ini menampilkan:
/// - Gambar bukti kejadian
/// - Informasi laporan (judul, kategori, waktu, deskripsi)
/// - Alamat dan peta lokasi kejadian
/// - Tombol hapus laporan di AppBar
class DetailReportPage extends StatelessWidget {
  /// Report yang akan ditampilkan detailnya.
  final Report report;

  /// Constructor yang menerima report sebagai parameter wajib.
  const DetailReportPage({super.key, required this.report});

  /// Menghapus laporan dari database.
  ///
  /// [context] - BuildContext untuk akses provider dan navigasi.
  ///
  /// Proses:
  /// 1. Mendapatkan ReportProvider dari context
  /// 2. Memanggil deleteReport dengan ID laporan
  /// 3. Jika berhasil, kembali ke halaman sebelumnya dan menampilkan SnackBar
  void _deleteReport(BuildContext context) {
    final provider = Provider.of<ReportProvider>(context, listen: false);
    if (report.id != null) {
      provider.deleteReport(report.id!).then((_) {
        // Kembali ke halaman sebelumnya setelah berhasil menghapus
        if (context.mounted) {
           Navigator.pop(context);
           ScaffoldMessenger.of(context).showSnackBar(
             const SnackBar(content: Text('Laporan berhasil dihapus')),
           );
        }
      });
    }
  }

  /// Membangun widget tree untuk halaman detail laporan.
  ///
  /// Layout:
  /// - AppBar dengan judul dan tombol hapus
  /// - Gambar laporan (jika ada)
  /// - Section informasi: judul, kategori, waktu, deskripsi
  /// - Section lokasi: alamat dan peta dengan marker
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Laporan'),
        actions: [
          // Tombol hapus dengan konfirmasi dialog
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () {
              _showDeleteConfirmationDialog(context);
            },
          ),
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Menampilkan gambar laporan jika tersedia
            if (report.imagePath.isNotEmpty)
              Image.file(
                File(report.imagePath),
                height: 250,
                fit: BoxFit.cover,
                errorBuilder: (ctx, err, stack) => Container(
                  height: 250,
                  color: Colors.grey,
                  child: const Center(child: Icon(Icons.broken_image, size: 50)),
                ),
              ),
            
            // Section informasi laporan
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Judul laporan
                  Text(report.title, style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  
                  // Chip kategori
                  Chip(label: Text(report.category)),
                  const SizedBox(height: 8),
                  
                  // Waktu pembuatan
                  Text('Waktu: ${report.createdAt}'),
                  const SizedBox(height: 16),
                  
                  // Label dan isi deskripsi
                  const Text('Deskripsi:', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(report.description),
                  const SizedBox(height: 16),
                  
                  // Label dan isi alamat lokasi
                  const Text('Lokasi:', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(report.address),
                  const SizedBox(height: 8),
                  
                  // Peta lokasi kejadian dengan marker
                  SizedBox(
                    height: 200,
                    child: FlutterMap(
                      options: MapOptions(
                        initialCenter: LatLng(report.latitude, report.longitude),
                        initialZoom: 15,
                        // Nonaktifkan interaksi untuk tampilan statis
                        interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
                      ),
                      children: [
                        // Layer tile OpenStreetMap
                        TileLayer(
                          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.example.lapor_kejadian_app',
                        ),
                        // Layer marker lokasi kejadian
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: LatLng(report.latitude, report.longitude),
                              width: 80,
                              height: 80,
                              child: const Icon(Icons.location_on, color: Colors.red, size: 40),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Menampilkan dialog konfirmasi sebelum menghapus laporan.
  ///
  /// [context] - BuildContext untuk menampilkan dialog dan akses provider.
  ///
  /// Dialog berisi:
  /// - Judul konfirmasi
  /// - Pesan peringatan bahwa tindakan tidak dapat dibatalkan
  /// - Tombol Batal dan Hapus
  void _showDeleteConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Laporan?'),
        content: const Text(
          'Apakah Anda yakin ingin menghapus laporan ini? Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          TextButton(
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
            onPressed: () {
              // Tutup dialog terlebih dahulu
              Navigator.pop(dialogContext);
              // Panggil fungsi hapus
              _deleteReport(context);
            },
          ),
        ],
      ),
    );
  }
}
