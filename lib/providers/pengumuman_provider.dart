import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';
import '../services/database_service.dart';

class PengumumanProvider extends ChangeNotifier {
  List<PengumumanModel> _pengumumanList = [];
  List<NotifikasiModel> _notifikasiList = [];
  int _unreadCount = 0;
  bool _isLoading = false;
  final DatabaseService _db = DatabaseService();
  final Uuid _uuid = const Uuid();

  List<PengumumanModel> get pengumumanList => _pengumumanList;
  List<NotifikasiModel> get notifikasiList => _notifikasiList;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;

  Future<void> loadPengumuman() async {
    _isLoading = true;
    notifyListeners();
    try {
      _pengumumanList = await _db.getAllPengumuman();
    } catch (_) {}
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadNotifikasi(String userId) async {
    try {
      _notifikasiList = await _db.getNotifikasiByUser(userId);
      _unreadCount = _notifikasiList.where((n) => !n.isRead).length;
      notifyListeners();
    } catch (_) {}
  }

  Future<bool> buatPengumuman({
    required String judul,
    required String konten,
    required String kategori,
    required String penulis,
    bool isPenting = false,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final pengumuman = PengumumanModel(
        id: _uuid.v4(),
        judul: judul,
        konten: konten,
        kategori: kategori,
        penulis: penulis,
        isPenting: isPenting,
        createdAt: DateTime.now(),
      );
      await _db.insertPengumuman(pengumuman);
      // Broadcast to all mahasiswa
      await _db.broadcastNotifikasiPengumuman(pengumuman: pengumuman);
      await loadPengumuman();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> hapusPengumuman(String id) async {
    try {
      await _db.deletePengumuman(id);
      await loadPengumuman();
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> markAsRead(String notifId) async {
    try {
      await _db.markNotifAsRead(notifId);
      final idx = _notifikasiList.indexWhere((n) => n.id == notifId);
      if (idx != -1) {
        _notifikasiList[idx] = NotifikasiModel(
          id: _notifikasiList[idx].id,
          userId: _notifikasiList[idx].userId,
          judul: _notifikasiList[idx].judul,
          pesan: _notifikasiList[idx].pesan,
          tipe: _notifikasiList[idx].tipe,
          isRead: true,
          createdAt: _notifikasiList[idx].createdAt,
          pengumumanId: _notifikasiList[idx].pengumumanId,
        );
        _unreadCount = _notifikasiList.where((n) => !n.isRead).length;
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> markAllAsRead(String userId) async {
    try {
      await _db.markAllNotifAsRead(userId);
      _notifikasiList = _notifikasiList.map((n) => NotifikasiModel(
        id: n.id,
        userId: n.userId,
        judul: n.judul,
        pesan: n.pesan,
        tipe: n.tipe,
        isRead: true,
        createdAt: n.createdAt,
        pengumumanId: n.pengumumanId,
      )).toList();
      _unreadCount = 0;
      notifyListeners();
    } catch (_) {}
  }

  // Also send notification to user for verifikasi result
  Future<void> sendNotifikasiVerifikasi({
    required String userId,
    required String namaKegiatan,
    required String status,
    required String catatan,
  }) async {
    try {
      final isApproved = status == 'disetujui';
      final notif = NotifikasiModel(
        id: _uuid.v4(),
        userId: userId,
        judul: isApproved ? '✅ Kegiatan Disetujui' : '❌ Kegiatan Ditolak',
        pesan: isApproved
            ? 'Kegiatan "$namaKegiatan" telah disetujui. Poin SKKM Anda bertambah!'
            : 'Kegiatan "$namaKegiatan" ditolak. Catatan: $catatan',
        tipe: isApproved ? 'success' : 'error',
        isRead: false,
        createdAt: DateTime.now(),
      );
      await _db.insertNotifikasi(notif);
    } catch (_) {}
  }
}
