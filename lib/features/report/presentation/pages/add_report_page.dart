import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:latlong2/latlong.dart';
import '../../domain/entities/report.dart';
import '../providers/report_provider.dart';
import 'pick_location_page.dart';


class AddReportPage extends StatefulWidget {
  const AddReportPage({super.key});

  @override
  State<AddReportPage> createState() => _AddReportPageState();
}

class _AddReportPageState extends State<AddReportPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _categoryController = TextEditingController(); // Or Dropdown

  File? _imageFile;
  Position? _currentPosition;
  String _address = 'Belum ada lokasi';
  bool _isLocating = false;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);

    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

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
        final address = await context.read<ReportProvider>().fetchAddress(result.latitude, result.longitude);
        if (mounted) {
          setState(() {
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

  Future<void> _getLocation() async {
    setState(() {
      _isLocating = true;
      _address = 'Mencari lokasi...';
    });

    try {
      bool serviceEnabled;
      LocationPermission permission;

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
        return; // Stop here, don't throw exception to avoid double error handling
      }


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

      final position = await Geolocator.getCurrentPosition();
      // Use context.read usually, but inside async using context might be unsafe if widget disposed.
      // But for simplicity here it's fine or check mounted.
      if (!mounted) return;
      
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

  void _submit() {
    if (_formKey.currentState!.validate()) {
      if (_imageFile == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Foto wajib diambil')),
        );
        return;
      }
      if (_currentPosition == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lokasi wajib diambil')),
        );
        return;
      }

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

      context.read<ReportProvider>().addReport(report).then((_) {
        if (mounted) Navigator.pop(context);
      });
    }
  }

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
                    TextButton.icon(
                      onPressed: _pickLocationFromMap,
                      icon: const Icon(Icons.map),
                      label: const Text('PILIH LOKASI DI PETA'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Judul Laporan', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Judul tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _categoryController,
                decoration: const InputDecoration(labelText: 'Kategori (Opsional)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: 'Deskripsi', border: OutlineInputBorder()),
                maxLines: 3,
                validator: (v) => v!.isEmpty ? 'Deskripsi tidak boleh kosong' : null,
              ),
              const SizedBox(height: 24),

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
