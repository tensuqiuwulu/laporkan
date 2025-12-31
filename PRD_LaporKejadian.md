# PRODUCT REQUIREMENTS DOCUMENT (PRD)
## Aplikasi LaporKejadian

### 1. Overview Produk
**Nama Aplikasi:** LaporKejadian  

**Deskripsi Singkat:**  
LaporKejadian adalah aplikasi mobile berbasis Flutter yang memungkinkan pengguna melaporkan kejadian atau insiden di sekitar mereka dengan menyertakan foto dan lokasi geografis. Aplikasi ini bersifat offline-first dan menyimpan data secara lokal di perangkat pengguna.

**Tujuan:**
- Memudahkan pencatatan kejadian di lapangan
- Implementasi fitur camera, geolocation, dan local database
- Studi kasus aplikasi pelaporan berbasis lokasi

---

### 2. Target Pengguna
- Mahasiswa
- Petugas lapangan
- Pengguna umum

---

### 3. Platform & Teknologi
- **Platform:** Android (utama), iOS (opsional)
- **Framework:** Flutter
- **Bahasa:** Dart
- **Database Lokal:** SQLite (sqflite)
- **Location:** GPS (geolocator)
- **Camera:** Native Camera (camera / image_picker)

---

### 4. Ruang Lingkup Aplikasi
**In Scope:**
- Ambil foto kejadian
- Ambil lokasi GPS
- Input data kejadian
- Simpan dan baca data lokal
- Daftar & detail laporan

**Out of Scope:**
- Login / autentikasi
- Sinkronisasi server
- Multi-user
- Push notification

---

### 5. Fitur Utama
#### 5.1 Buat Laporan Kejadian
- Ambil foto dari kamera
- Lokasi otomatis (latitude & longitude)
- Input judul, kategori, dan deskripsi
- Simpan ke database lokal

#### 5.2 Daftar Laporan
- Tampilan list berbasis card
- Thumbnail foto
- Judul & waktu kejadian
- Sorting terbaru

#### 5.3 Detail Laporan
- Foto ukuran penuh
- Detail informasi laporan
- Tombol lihat lokasi di peta

#### 5.4 Peta Lokasi
- Marker berdasarkan koordinat laporan
- Auto zoom ke lokasi kejadian

#### 5.5 Hapus Laporan
- Konfirmasi sebelum hapus data

---

### 6. Data Model
**Tabel: reports**

| Field | Type | Keterangan |
|-----|-----|-----------|
| id | INTEGER (PK) | Auto increment |
| title | TEXT | Judul kejadian |
| description | TEXT | Deskripsi |
| category | TEXT | Kategori |
| image_path | TEXT | Path foto lokal |
| latitude | REAL | Latitude |
| longitude | REAL | Longitude |
| created_at | TEXT | Timestamp |

---

### 7. User Flow
1. Buka aplikasi
2. Lihat daftar laporan
3. Tambah laporan
4. Ambil foto
5. Ambil lokasi
6. Isi form
7. Simpan
8. Lihat detail laporan

---

### 8. UI / UX Guidelines
- Desain minimalis & modern
- Warna utama: Biru gelap / Slate
- Background terang
- Font sans-serif
- Floating Action Button untuk tambah laporan

---

### 9. Permissions
- Camera
- Location (while in use)
- Storage internal

---

### 10. Error Handling
- GPS tidak aktif → pesan informatif
- Kamera gagal → retry
- Validasi input kosong
- Snackbar untuk error database

---

### 11. Non-Functional Requirements
- Ringan & responsif
- Offline-first
- Data persisten

---

### 12. Future Enhancement
- Sinkronisasi server
- Login user
- Export PDF
- Dark mode
- Statistik laporan

---

### 13. Catatan untuk AI Coding
Gunakan clean architecture, pemisahan UI, service, dan database.  
Fokus pada usability dan struktur kode yang rapi.
