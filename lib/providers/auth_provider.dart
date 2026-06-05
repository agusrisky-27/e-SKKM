import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';
import '../services/database_service.dart';
import '../utils/constants.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _error;
  final DatabaseService _db = DatabaseService();
  final Uuid _uuid = const Uuid();

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _currentUser != null;

  bool get isAdmin {
    return _currentUser != null &&
        (_currentUser!.nim.toLowerCase() == AppConstants.adminNim.toLowerCase() ||
            _currentUser!.email.toLowerCase() == AppConstants.adminEmail.toLowerCase());
  }

  Future<void> init() async {
    await _ensureAdminAccount();
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');
    if (userId != null) {
      final user = await _db.getUserById(userId);
      if (user != null) {
        _currentUser = user;
        notifyListeners();
      }
    }
  }

  Future<void> _ensureAdminAccount() async {
    final existingAdmin = await _db.getUserByNim(AppConstants.adminNim);
    if (existingAdmin != null) return;

    final adminUser = UserModel(
      id: _uuid.v4(),
      nim: AppConstants.adminNim,
      nama: AppConstants.adminName,
      email: AppConstants.adminEmail,
      password: AppConstants.adminPassword,
      prodi: 'Admin',
      fakultas: 'Admin',
      angkatan: '0000',
      noHp: '081234567890',
      createdAt: DateTime.now(),
      totalPoin: 0,
    );
    await _db.insertUser(adminUser);
  }

  Future<bool> login(String nimOrEmail, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 600));
      UserModel? user;
      if (nimOrEmail.contains('@')) {
        user = await _db.getUserByEmail(nimOrEmail);
      } else {
        user = await _db.getUserByNim(nimOrEmail);
      }

      if (user == null) {
        _error = 'NIM/Email tidak ditemukan';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      if (user.password != password) {
        _error = 'Password salah';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      _currentUser = user;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_id', user.id);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Terjadi kesalahan. Coba lagi.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String nim,
    required String nama,
    required String email,
    required String password,
    required String prodi,
    required String fakultas,
    required String angkatan,
    required String noHp,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 600));

      final existingNim = await _db.getUserByNim(nim);
      if (existingNim != null) {
        _error = 'NIM sudah terdaftar';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final existingEmail = await _db.getUserByEmail(email);
      if (existingEmail != null) {
        _error = 'Email sudah terdaftar';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final user = UserModel(
        id: _uuid.v4(),
        nim: nim,
        nama: nama.toUpperCase(),
        email: email,
        password: password,
        prodi: prodi,
        fakultas: fakultas,
        angkatan: angkatan,
        noHp: noHp,
        createdAt: DateTime.now(),
        totalPoin: 0,
      );

      await _db.insertUser(user);
      // Sync semua pengumuman yang sudah ada ke notifikasi user baru
      await _db.syncPengumumanForNewUser(user.id);
      // Kegiatan template akan otomatis muncul saat loadKegiatan dipanggil
      _currentUser = user;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_id', user.id);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Gagal mendaftar. Coba lagi.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
    _currentUser = null;
    notifyListeners();
  }

  Future<void> refreshUser() async {
    if (_currentUser != null) {
      final user = await _db.getUserById(_currentUser!.id);
      if (user != null) {
        _currentUser = user;
        notifyListeners();
      }
    }
  }

  Future<bool> updateProfile({
    required String nama,
    required String noHp,
    String? prodi,
    String? fakultas,
    String? fotoUrl,
    String? alamat,
    double? latitude,
    double? longitude,
  }) async {
    if (_currentUser == null) return false;
    try {
      final updated = _currentUser!.copyWith(
        nama: nama.toUpperCase(),
        noHp: noHp,
        prodi: prodi ?? _currentUser!.prodi,
        fakultas: fakultas ?? _currentUser!.fakultas,
        fotoUrl: fotoUrl ?? _currentUser!.fotoUrl,
        alamat: alamat ?? _currentUser!.alamat,
        latitude: latitude ?? _currentUser!.latitude,
        longitude: longitude ?? _currentUser!.longitude,
      );
      await _db.updateUser(updated);
      _currentUser = updated;
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteCurrentUser() async {
    if (_currentUser == null || isAdmin) return false;
    try {
      await _db.deleteUser(_currentUser!.id);
      await logout();
      return true;
    } catch (e) {
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
