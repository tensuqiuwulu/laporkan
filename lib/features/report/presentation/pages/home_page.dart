import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/report_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/pages/login_page.dart';
import 'add_report_page.dart';
import 'detail_report_page.dart';

/// HomePage adalah halaman utama (dashboard) aplikasi setelah login.
///
/// Halaman ini menampilkan:
/// - Header dengan statistik total laporan
/// - Daftar laporan terbaru (maksimal 5)
/// - Empty state jika belum ada laporan
/// - FAB untuk menambah laporan baru
/// - Menu logout di AppBar
class HomePage extends StatelessWidget {
  /// Constructor default untuk HomePage.
  const HomePage({super.key});

  /// Membangun widget tree untuk halaman home/dashboard.
  ///
  /// Layout:
  /// - AppBar dengan judul dan tombol logout
  /// - Header section dengan welcome message dan stats card
  /// - List laporan terbaru atau empty state
  /// - FloatingActionButton untuk tambah laporan
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Dashboard Lapor', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        actions: [
          // Tombol logout dengan konfirmasi dialog
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () {
              _showLogoutDialog(context);
            },
          ),
        ],
      ),
      body: Consumer<ReportProvider>(
        builder: (context, provider, child) {
          // Tampilkan loading indicator saat memuat data
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // Tampilkan pesan error jika ada
          if (provider.error != null) {
            return Center(child: Text('Error: ${provider.error}'));
          }

          final reports = provider.reports;
          final totalReports = reports.length;
          final recentReports = reports
              .take(5)
              .toList(); // Ambil 5 laporan terbaru

          return RefreshIndicator(
            onRefresh: () => provider.loadReports(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // SECTION HEADER dengan statistik
                  _buildHeaderSection(totalReports),

                  const SizedBox(height: 20),

                  // SECTION JUDUL LAPORAN TERBARU
                  _buildRecentReportsTitle(reports.isNotEmpty),

                  const SizedBox(height: 10),

                  // SECTION DAFTAR LAPORAN atau EMPTY STATE
                  if (reports.isEmpty)
                    _buildEmptyState(context)
                  else
                    _buildReportsList(context, recentReports),

                  const SizedBox(height: 80), // Padding untuk FAB
                ],
              ),
            ),
          );
        },
      ),
      // FAB untuk menambah laporan baru
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddReportPage()),
          );
        },
        label: const Text('Lapor'),
        icon: const Icon(Icons.add_a_photo),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
    );
  }

  /// Menampilkan dialog konfirmasi logout.
  ///
  /// Dialog berisi pesan konfirmasi dan dua tombol:
  /// - Batal: Menutup dialog
  /// - Logout: Melakukan logout dan navigate ke LoginPage
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              // Logout dan navigate ke LoginPage
              context.read<AuthProvider>().logout();
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  /// Membangun section header dengan welcome message dan stats card.
  ///
  /// [totalReports] - jumlah total laporan untuk ditampilkan di stats.
  Widget _buildHeaderSection(int totalReports) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.blueAccent,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome message
          const Text(
            'Selamat Datang,',
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 5),
          const Text(
            'Pelapor Sigap',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          // Stats card menampilkan total laporan
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      totalReports.toString(),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueAccent,
                      ),
                    ),
                    const Text(
                      'Total Laporan',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
                const Icon(
                  Icons.assignment,
                  size: 40,
                  color: Colors.blueAccent,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Membangun judul section "Laporan Terbaru".
  ///
  /// [hasReports] - flag untuk menampilkan link "Lihat Semua".
  Widget _buildRecentReportsTitle(bool hasReports) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Laporan Terbaru',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          if (hasReports)
            Text(
              'Lihat Semua',
              style: TextStyle(color: Colors.blueAccent.shade700),
            ),
        ],
      ),
    );
  }

  /// Membangun tampilan empty state saat tidak ada laporan.
  ///
  /// Menampilkan icon, pesan, dan tombol untuk membuat laporan pertama.
  Widget _buildEmptyState(BuildContext context) {
    return Container(
      height: 300,
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.folder_open, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'Belum ada laporan kejadian.',
            style: TextStyle(color: Colors.grey[600], fontSize: 16),
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddReportPage()),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Buat Laporan Pertama'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueAccent,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  /// Membangun daftar laporan terbaru dalam bentuk Card.
  ///
  /// [context] - BuildContext untuk navigasi.
  /// [reports] - daftar laporan yang akan ditampilkan.
  Widget _buildReportsList(BuildContext context, List reports) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: reports.length,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemBuilder: (context, index) {
        final report = reports[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: InkWell(
            onTap: () {
              // Navigate ke halaman detail laporan
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DetailReportPage(report: report),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  // Thumbnail gambar laporan
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: report.imagePath.isNotEmpty
                        ? Image.file(
                            File(report.imagePath),
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                                  width: 60,
                                  height: 60,
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.broken_image),
                                ),
                          )
                        : Container(
                            width: 60,
                            height: 60,
                            color: Colors.grey[300],
                            child: const Icon(Icons.image_not_supported),
                          ),
                  ),
                  const SizedBox(width: 12),
                  // Informasi laporan (judul, kategori, tanggal)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          report.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            // Chip kategori
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.blue[50],
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                report.category,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.blue[800],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Tanggal pembuatan
                            Expanded(
                              child: Text(
                                report.createdAt.split('T')[0],
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.grey),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
