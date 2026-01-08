import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:latlong2/latlong.dart';
import '../../domain/entities/report.dart';
import '../providers/report_provider.dart';
import 'pick_location_page.dart';

/// AddReportPage adalah halaman untuk membuat laporan kejadian baru.
///
/// Halaman ini menyediakan form dengan:
/// - Input gambar dari kamera
/// - Lokasi GPS otomatis atau pilih manual di peta
/// - Input judul, kategori, dan deskripsi laporan
/// - Tombol submit untuk menyimpan laporan
class AddReportPage extends StatefulWidget {
  /// Constructor default untuk AddReportPage.
  const AddReportPage({super.key});

  @override
  State<AddReportPage> createState() => _AddReportPageState();
}

/// State class untuk AddReportPage yang mengelola form dan input data.
class _AddReportPageState extends State<AddReportPage> {
  /// GlobalKey untuk validasi form.
  final _formKey = GlobalKey<FormState>();
  
  /// Controller untuk input judul laporan.
  final _titleController = TextEditingController();
  
  /// Controller untuk input deskripsi laporan.
  final _descController = TextEditingController();
  
  /// Controller untuk input kategori laporan.
  final _categoryController = TextEditingController();

  /// File gambar yang diambil dari kamera.
  File? _imageFile;
  
  /// Posisi GPS saat ini yang didapat dari device.
  Position? _currentPosition;
  
  /// Alamat hasil reverse geocoding dari koordinat.
  String _address = 'Belum ada lokasi';
  
  /// Flag untuk menandakan proses pengambilan lokasi sedang berlangsung.
  bool _isLocating = false;

  /// Membuka kamera untuk mengambil foto bukti kejadian.
  ///
  /// Menggunakan ImagePicker dengan source kamera.
  /// Jika berhasil mengambil gambar, menyimpannya ke _imageFile.
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);

    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  /// Membuka halaman PickLocationPage untuk memilih lokasi manual di peta.
  ///
  /// Proses:
  /// 1. Navigate ke PickLocationPage dengan initial position jika ada
  /// 2. Menunggu hasil berupa LatLng dari halaman peta
  /// 3. Jika ada hasil, melakukan reverse geocoding untuk mendapatkan alamat
  /// 4. Update state dengan koordinat dan alamat baru
  Future<void> _pickLocationFromMap() async {
    final result = await Navigator.push<LatLng>(
      context,
      MaterialPageRoute(
        builder: (context) => PickLocationPage(
          initialLat: _currentPosition?.latitude,
          initialLng: _currentPosition?.longitude,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        _isLocating = true;
        _address = 'Mengambil alamat...';
      });

      try {
        if (!mounted) return;
        // Reverse geocoding untuk mendapatkan alamat dari koordinat
        final address = await context.read<ReportProvider>().fetchAddress(result.latitude, result.longitude);
        if (mounted) {
          setState(() {
            // Buat Position object dari LatLng hasil pemilihan
            _currentPosition = Position(
              longitude: result.longitude,
              latitude: result.latitude,
              timestamp: DateTime.now(),
              accuracy: 0,
              altitude: 0,
              heading: 0,
              speed: 0,
              speedAccuracy: 0, 
              altitudeAccuracy: 0, 
              headingAccuracy: 0,
            );
            _address = address;
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _address = 'Gagal mengambil alamat';
          });
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLocating = false;
          });
        }
      }
    }
  }

  /// Mengambil lokasi GPS saat ini dari device.
  ///
  /// Proses:
  /// 1. Cek apakah layanan lokasi aktif
  /// 2. Cek dan minta permission lokasi jika diperlukan
  /// 3. Ambil posisi GPS saat ini
  /// 4. Lakukan reverse geocoding untuk mendapatkan alamat
  /// 5. Update state dengan posisi dan alamat
  ///
  /// Menampilkan SnackBar jika layanan lokasi tidak aktif.
  Future<void> _getLocation() async {
    setState(() {
      _isLocating = true;
      _address = 'Mencari lokasi...';
    });

    try {
      bool serviceEnabled;
      LocationPermission permission;

      // Cek apakah layanan lokasi sudah diaktifkan
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Layanan lokasi tidak aktif'),
              action: SnackBarAction(
                label: 'PENGATURAN',
                onPressed: () {
                  Geolocator.openLocationSettings();
                },
              ),
            ),
          );
        }
        return; // Berhenti jika layanan tidak aktif
      }

      // Cek dan minta permission lokasi
      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permissions are denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permissions are permanently denied.');
      }

      // Ambil posisi GPS saat ini
      final position = await Geolocator.getCurrentPosition();
      if (!mounted) return;
      
      // Reverse geocoding untuk mendapatkan alamat
      final address = await context.read<ReportProvider>().fetchAddress(position.latitude, position.longitude);

      if (mounted) {
        setState(() {
          _currentPosition = position;
          _address = address;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _address = 'Gagal: $e';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLocating = false;
        });
      }
    }
  }

  /// Memvalidasi dan menyimpan laporan ke database.
  ///
  /// Validasi:
  /// - Form harus valid (judul dan deskripsi tidak kosong)
  /// - Gambar harus sudah diambil
  /// - Lokasi harus sudah dipilih
  ///
  /// Jika validasi berhasil, membuat objek Report dan menyimpannya
  /// melalui ReportProvider, kemudian kembali ke halaman sebelumnya.
  void _submit() {
    if (_formKey.currentState!.validate()) {
      // Validasi gambar
      if (_imageFile == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Foto wajib diambil')),
        );
        return;
      }
      // Validasi lokasi
      if (_currentPosition == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lokasi wajib diambil')),
        );
        return;
      }

      // Buat objek Report baru
      final report = Report(
        title: _titleController.text,
        description: _descController.text,
        category: _categoryController.text.isEmpty ? 'Umum' : _categoryController.text,
        imagePath: _imageFile!.path,
        latitude: _currentPosition!.latitude,
        longitude: _currentPosition!.longitude,
        address: _address,
        createdAt: DateTime.now().toIso8601String(),
      );

      // Simpan laporan dan kembali ke halaman sebelumnya
      context.read<ReportProvider>().addReport(report).then((_) {
        if (mounted) Navigator.pop(context);
      });
    }
  }

  /// Membangun widget tree untuk halaman tambah laporan.
  ///
  /// Layout:
  /// - Area gambar dengan tap untuk ambil foto
  /// - Card lokasi dengan tombol GPS dan pilih dari peta
  /// - Form input judul, kategori, dan deskripsi
  /// - Tombol submit untuk kirim laporan
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Laporan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Area untuk mengambil gambar dari kamera
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 200,
                  color: Colors.grey[200],
                  child: _imageFile != null
                      ? Image.file(_imageFile!, fit: BoxFit.cover)
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.camera_alt, size: 50, color: Colors.grey),
                            Text('Ketuk untuk ambil foto'),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 16),
              
              // Card untuk menampilkan dan mengambil lokasi
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.location_on),
                      title: Text(_address),
                      subtitle: _currentPosition != null 
                        ? Text('${_currentPosition!.latitude}, ${_currentPosition!.longitude}')
                        : null,
                      trailing: _isLocating 
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : IconButton(
                            icon: const Icon(Icons.my_location), 
                            onPressed: _getLocation,
                            tooltip: 'Ambil Lokasi Saat Ini',
                          ),
                    ),
                    const Divider(height: 1),
                    // Tombol untuk pilih lokasi dari peta
                    TextButton.icon(
                      onPressed: _pickLocationFromMap,
                      icon: const Icon(Icons.map),
                      label: const Text('PILIH LOKASI DI PETA'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Input field judul laporan
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Judul Laporan', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Judul tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              
              // Input field kategori (opsional)
              TextFormField(
                controller: _categoryController,
                decoration: const InputDecoration(labelText: 'Kategori (Opsional)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),

              // Input field deskripsi laporan
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: 'Deskripsi', border: OutlineInputBorder()),
                maxLines: 3,
                validator: (v) => v!.isEmpty ? 'Deskripsi tidak boleh kosong' : null,
              ),
              const SizedBox(height: 24),

              // Tombol submit untuk kirim laporan
              ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                ),
                child: const Text('KIRIM LAPORAN'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
