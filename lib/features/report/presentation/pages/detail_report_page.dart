import 'dart:io';
import 'package:flutter/material.dart';
import '../../domain/entities/report.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../providers/report_provider.dart';


class DetailReportPage extends StatelessWidget {
  final Report report;

  const DetailReportPage({super.key, required this.report});

  void _deleteReport(BuildContext context) {
    final provider = Provider.of<ReportProvider>(context, listen: false);
    if (report.id != null) {
      provider.deleteReport(report.id!).then((_) {
        // Pop DetailPage
        if (context.mounted) {
           Navigator.pop(context);
           ScaffoldMessenger.of(context).showSnackBar(
             const SnackBar(content: Text('Laporan berhasil dihapus')),
           );
        }
      });

    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Laporan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () {
              // Delete Functionality
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Hapus Laporan?'),
                  content: const Text('Apakah Anda yakin ingin menghapus laporan ini? Tindakan ini tidak dapat dibatalkan.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Batal'),
                    ),
                    TextButton(
                      child: const Text('Hapus', style: TextStyle(color: Colors.red)),
                      onPressed: () {
                        // Using context inside dialog could be tricky if not careful, keeping it simple
                        // We need access to Provider from the parent context or ensure provider is up the tree.
                        // Since dialog is new route, we generally use the context passed to builder if provider is above MaterialApp,
                        // but here we are in same tree.
                        
                        // Close dialog first
                        Navigator.pop(context);
                        
                        // Call delete
                        // We need the context from DetailPage build method
                        // But we are inside builder, so we need to capture outer context or use Provider.of with listen:false
                        // Actually showDialog context usually has access if above MaterialApp. 
                        // But let's use the outer context for provider which is 'context' from build.
                        
                        // Wait, showDialog's context might not find the provider if the provider is not a parent of the dialog.
                        // But MultiProvider is at root. So it should work.
                        
                        // However, let's trigger it safely.
                        _deleteReport(context);
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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
            
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(report.title, style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Chip(label: Text(report.category)),
                  const SizedBox(height: 8),
                  Text('Waktu: ${report.createdAt}'),
                  const SizedBox(height: 16),
                  const Text('Deskripsi:', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(report.description),
                  const SizedBox(height: 16),
                  const Text('Lokasi:', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(report.address),
                  const SizedBox(height: 8),
                  
                  // Map
                  SizedBox(
                    height: 200,
                    child: FlutterMap(
                      options: MapOptions(
                        initialCenter: LatLng(report.latitude, report.longitude),
                        initialZoom: 15,
                        interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.example.lapor_kejadian_app',
                        ),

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
}
