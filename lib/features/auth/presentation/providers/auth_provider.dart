import 'package:flutter/foundation.dart';

/// AuthProvider adalah state management untuk fitur autentikasi.
///
/// Menggunakan ChangeNotifier pattern untuk memberitahu listener
/// ketika state berubah (contoh: status login, loading, error).
///
/// Provider ini menangani:
/// - Proses login dengan kredensial hardcoded
/// - Tracking status login pengguna
/// - Penanganan error autentikasi
/// - Proses logout
class AuthProvider with ChangeNotifier {
  /// Status apakah user sudah login atau belum.
  bool _isLoggedIn = false;
  
  /// Status loading saat proses autentikasi berlangsung.
  bool _isLoading = false;
  
  /// Pesan error jika terjadi kegagalan autentikasi.
  String? _error;
  
  /// Username pengguna yang sedang login.
  String? _username;

  /// Kredensial hardcoded untuk demo/testing.
  /// Username valid untuk login.
  static const String _validUsername = 'user';
  
  /// Password valid untuk login.
  static const String _validPassword = 'password';

  /// Getter untuk mendapatkan status login.
  /// Returns: true jika user sudah login, false jika belum.
  bool get isLoggedIn => _isLoggedIn;
  
  /// Getter untuk mendapatkan status loading.
  /// Returns: true jika sedang proses autentikasi, false jika tidak.
  bool get isLoading => _isLoading;
  
  /// Getter untuk mendapatkan pesan error.
  /// Returns: String pesan error atau null jika tidak ada error.
  String? get error => _error;
  
  /// Getter untuk mendapatkan username pengguna yang login.
  /// Returns: String username atau null jika belum login.
  String? get username => _username;

  /// Melakukan proses login dengan username dan password.
  ///
  /// [username] - username yang dimasukkan pengguna.
  /// [password] - password yang dimasukkan pengguna.
  ///
  /// Returns: Future<bool> - true jika login berhasil, false jika gagal.
  ///
  /// Proses:
  /// 1. Set loading state ke true
  /// 2. Simulasi delay network 500ms
  /// 3. Validasi kredensial dengan hardcoded values
  /// 4. Update state sesuai hasil validasi
  /// 5. Notify semua listener tentang perubahan state
  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    // Simulasi delay network untuk demo
    await Future.delayed(const Duration(milliseconds: 500));

    if (username == _validUsername && password == _validPassword) {
      // Login berhasil
      _isLoggedIn = true;
      _username = username;
      _isLoading = false;
      _error = null;
      notifyListeners();
      return true;
    } else {
      // Login gagal - kredensial salah
      _isLoading = false;
      _error = 'Username atau password salah';
      notifyListeners();
      return false;
    }
  }

  /// Melakukan proses logout pengguna.
  ///
  /// Proses:
  /// 1. Reset status login ke false
  /// 2. Clear username
  /// 3. Clear error message
  /// 4. Notify semua listener tentang perubahan state
  void logout() {
    _isLoggedIn = false;
    _username = null;
    _error = null;
    notifyListeners();
  }

  /// Menghapus pesan error yang tersimpan.
  ///
  /// Digunakan untuk membersihkan error setelah user melihatnya
  /// atau saat user mulai input ulang kredensial.
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
