import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import '../providers/report_provider.dart';
import 'dart:async';

/// PickLocationPage adalah halaman untuk memilih lokasi di peta.
///
/// Halaman ini menyediakan:
/// - Peta interaktif dengan OpenStreetMap
/// - Marker di tengah peta yang mengikuti pergerakan
/// - Search bar untuk mencari lokasi
/// - Tombol My Location untuk ke lokasi GPS saat ini
/// - Tombol konfirmasi untuk mengembalikan koordinat yang dipilih
class PickLocationPage extends StatefulWidget {
  /// Koordinat latitude awal (opsional).
  final double? initialLat;
  
  /// Koordinat longitude awal (opsional).
  final double? initialLng;

  /// Constructor dengan parameter koordinat awal opsional.
  const PickLocationPage({super.key, this.initialLat, this.initialLng});

  @override
  State<PickLocationPage> createState() => _PickLocationPageState();
}

/// State class untuk PickLocationPage yang mengelola peta dan pencarian.
class _PickLocationPageState extends State<PickLocationPage> {
  /// Controller untuk mengontrol peta (zoom, center, dll).
  late final MapController _mapController;
  
  /// Koordinat tengah peta saat ini.
  late LatLng _currentCenter;
  
  /// Controller untuk input pencarian lokasi.
  final TextEditingController _searchController = TextEditingController();
  
  /// Daftar hasil pencarian lokasi.
  List<Map<String, dynamic>> _searchResults = [];
  
  /// Timer untuk debounce pencarian (mencegah request berlebihan).
  Timer? _debounce;
  
  /// Flag untuk menandakan proses pencarian sedang berlangsung.
  bool _isSearching = false;

  /// Inisialisasi state dengan MapController dan koordinat awal.
  ///
  /// Jika tidak ada koordinat awal, menggunakan default Jakarta (-6.2088, 106.8456).
  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _currentCenter = LatLng(
      widget.initialLat ?? -6.2088, // Default latitude Jakarta
      widget.initialLng ?? 106.8456, // Default longitude Jakarta
    );
  }

  /// Handler untuk perubahan teks pencarian dengan debounce.
  ///
  /// [query] - kata kunci pencarian yang dimasukkan user.
  ///
  /// Menggunakan debounce 1 detik untuk mencegah API call
  /// setiap kali user mengetik karakter. Pencarian hanya dilakukan
  /// setelah user berhenti mengetik selama 1 detik.
  void _onSearchChanged(String query) {
    // Cancel debounce timer sebelumnya jika masih aktif
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    
    // Set timer baru untuk debounce
    _debounce = Timer(const Duration(seconds: 1), () {
      if (query.isNotEmpty) {
        _performSearch(query);
      } else {
        setState(() {
          _searchResults = [];
        });
      }
    });
  }

  /// Melakukan pencarian lokasi melalui ReportProvider.
  ///
  /// [query] - kata kunci pencarian lokasi.
  ///
  /// Proses:
  /// 1. Set isSearching ke true untuk menampilkan loading
  /// 2. Panggil searchLocation dari provider
  /// 3. Update state dengan hasil pencarian
  Future<void> _performSearch(String query) async {
    setState(() => _isSearching = true);
    final results = await context.read<ReportProvider>().searchLocation(query);
    if (mounted) {
      setState(() {
        _searchResults = results;
        _isSearching = false;
      });
    }
  }

  /// Memindahkan peta ke lokasi GPS saat ini.
  ///
  /// Proses:
  /// 1. Cek apakah layanan lokasi aktif
  /// 2. Cek dan minta permission lokasi
  /// 3. Ambil posisi GPS saat ini
  /// 4. Pindahkan peta ke koordinat tersebut
  ///
  /// Menampilkan SnackBar jika layanan lokasi tidak aktif.
  Future<void> _moveToCurrentLocation() async {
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
              label: 'Aktifkan',
              onPressed: () => Geolocator.openLocationSettings(),
            ),
          ),
        );
      }
      return;
    }

    // Cek dan minta permission lokasi
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    if (permission == LocationPermission.deniedForever) return;

    // Ambil posisi GPS dan pindahkan peta
    final position = await Geolocator.getCurrentPosition();
    _mapController.move(LatLng(position.latitude, position.longitude), 15);
    setState(() {
      _currentCenter = LatLng(position.latitude, position.longitude);
    });
  }

  /// Membangun widget tree untuk halaman pemilihan lokasi.
  ///
  /// Layout:
  /// - Peta OpenStreetMap dengan interaksi
  /// - Marker icon di tengah peta (selalu mengikuti center)
  /// - Search bar dengan hasil pencarian dropdown
  /// - FAB untuk ke lokasi saat ini
  /// - Tombol konfirmasi untuk memilih lokasi
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pilih Titik Lokasi')),
      body: Stack(
        children: [
          // Peta Flutter Map dengan OpenStreetMap
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentCenter,
              initialZoom: 15,
              // Update _currentCenter saat peta digeser
              onPositionChanged: (camera, hasGesture) {
                if (camera.center != null) {
                  setState(() {
                    _currentCenter = camera.center!;
                  });
                }
              },
            ),
            children: [
              // Layer tile OpenStreetMap
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.lapor_kejadian_app',
              ),
            ],
          ),
          
          // Marker icon di tengah peta (statis, tidak bergerak dengan peta)
          const Center(
            child: Padding(
              padding: EdgeInsets.only(bottom: 40),
              child: Icon(Icons.location_on, color: Colors.red, size: 50),
            ),
          ),
          
          // Search Bar dengan dropdown hasil pencarian
          Positioned(
            top: 10,
            left: 10,
            right: 10,
            child: Column(
              children: [
                // Input field pencarian
                Container(
                  color: Colors.white,
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Cari lokasi...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _isSearching 
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) 
                          : IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchResults = []);
                              },
                            ),
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: _onSearchChanged,
                  ),
                ),
                // Dropdown hasil pencarian
                if (_searchResults.isNotEmpty)
                  Container(
                    color: Colors.white,
                    constraints: const BoxConstraints(maxHeight: 200),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: _searchResults.length,
                      itemBuilder: (context, index) {
                        final item = _searchResults[index];
                        return ListTile(
                          title: Text(item['display_name']),
                          onTap: () {
                            // Pindahkan peta ke lokasi yang dipilih
                            final lat = item['lat'];
                            final lon = item['lon'];
                            _mapController.move(LatLng(lat, lon), 15);
                            setState(() {
                              _currentCenter = LatLng(lat, lon);
                              _searchResults = [];
                              _searchController.clear();
                              FocusScope.of(context).unfocus();
                            });
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),

          // FAB untuk pindah ke lokasi saat ini
          Positioned(
            bottom: 100,
            right: 20,
            child: FloatingActionButton(
              heroTag: 'my_location_btn',
              onPressed: _moveToCurrentLocation,
              child: const Icon(Icons.my_location),
            ),
          ),

          // Tombol konfirmasi pilihan lokasi
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                // Kembalikan koordinat yang dipilih ke halaman sebelumnya
                Navigator.pop(context, _currentCenter);
              },
              child: Text(
                'PILIH LOKASI (${_currentCenter.latitude.toStringAsFixed(4)}, ${_currentCenter.longitude.toStringAsFixed(4)})',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
