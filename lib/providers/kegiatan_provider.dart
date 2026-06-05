import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';
import '../services/database_service.dart';

class KegiatanProvider extends ChangeNotifier {
  List<KegiatanModel> _kegiatanList = [];
  List<KegiatanModel> _pendingList = [];
  List<TemplateKegiatanModel> _templateList = [];
  Map<String, dynamic> _stats = {};
  bool _isLoading = false;
  String? _error;
  final DatabaseService _db = DatabaseService();
  final Uuid _uuid = const Uuid();

  List<KegiatanModel> get kegiatanList => _kegiatanList;
  List<KegiatanModel> get pendingList => _pendingList;
  List<TemplateKegiatanModel> get templateList => _templateList;
  Map<String, dynamic> get stats => _stats;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<KegiatanModel> get disetujuiList =>
      _kegiatanList.where((k) => k.status == StatusKegiatan.disetujui).toList();
  List<KegiatanModel> get pendingUserList =>
      _kegiatanList.where((k) => k.status == StatusKegiatan.pending).toList();
  List<KegiatanModel> get ditolakList =>
      _kegiatanList.where((k) => k.status == StatusKegiatan.ditolak).toList();
  List<KegiatanModel> get draftList =>
      _kegiatanList.where((k) => k.status == StatusKegiatan.draft).toList();

  int get totalPoinDisetujui =>
      disetujuiList.fold(0, (sum, k) => sum + k.poin);

  Future<void> loadKegiatan(String userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _kegiatanList = await _db.getKegiatanByUser(userId);
      _stats = await _db.getPoinStats(userId);
    } catch (e) {
      _error = 'Gagal memuat data kegiatan';
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadPendingKegiatan() async {
    try {
      _pendingList = await _db.getAllKegiatanPending();
      notifyListeners();
    } catch (e) {
      _error = 'Gagal memuat kegiatan pending';
    }
  }

  Future<void> loadAllKegiatan() async {
    // method ini tidak digunakan lagi, loadKegiatan(userId) sudah cukup
  }

  Future<void> loadTemplateKegiatan() async {
    try {
      _templateList = await _db.getAllTemplateKegiatan();
      notifyListeners();
    } catch (e) {
      _error = 'Gagal memuat template';
    }
  }

  Future<bool> tambahKegiatan({
    required String userId,
    required String namaKegiatan,
    required String kategori,
    required String deskripsi,
    required String tingkat,
    required String peran,
    required DateTime tanggalMulai,
    required DateTime tanggalSelesai,
    required String penyelenggara,
    required String lokasi,
    String? sertifikatPath,
    String? sertifikatNama,
    bool submitLangsung = false,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final poin = _hitungPoin(kategori, tingkat, peran);
      final status = submitLangsung ? StatusKegiatan.pending : StatusKegiatan.draft;

      final kegiatan = KegiatanModel(
        id: _uuid.v4(),
        userId: userId,
        namaKegiatan: namaKegiatan,
        kategori: kategori,
        deskripsi: deskripsi,
        tingkat: tingkat,
        peran: peran,
        tanggalMulai: tanggalMulai,
        tanggalSelesai: tanggalSelesai,
        penyelenggara: penyelenggara,
        lokasi: lokasi,
        poin: poin,
        status: status,
        sertifikatPath: sertifikatPath,
        sertifikatNama: sertifikatNama,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _db.insertKegiatan(kegiatan);
      await loadKegiatan(userId);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Gagal menambah kegiatan';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Admin: Tambah template kegiatan untuk semua mahasiswa
  Future<bool> tambahTemplateKegiatan({
    required String namaKegiatan,
    required String kategori,
    required String deskripsi,
    required String tingkat,
    required String peran,
    required DateTime tanggalMulai,
    required DateTime tanggalSelesai,
    required String penyelenggara,
    required String lokasi,
    required String createdBy,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final poin = _hitungPoin(kategori, tingkat, peran);
      final template = TemplateKegiatanModel(
        id: _uuid.v4(),
        namaKegiatan: namaKegiatan,
        kategori: kategori,
        deskripsi: deskripsi,
        tingkat: tingkat,
        peran: peran,
        tanggalMulai: tanggalMulai,
        tanggalSelesai: tanggalSelesai,
        penyelenggara: penyelenggara,
        lokasi: lokasi,
        poin: poin,
        createdBy: createdBy,
        createdAt: DateTime.now(),
      );

      await _db.insertTemplateKegiatan(template);
      // distribusi ke mahasiswa terjadi otomatis saat loadKegiatan dipanggil
      await loadTemplateKegiatan();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Gagal tambah kegiatan';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTemplateKegiatan(String id) async {
    try {
      await _db.deleteTemplateKegiatan(id);
      await loadTemplateKegiatan();
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> uploadSertifikatDanAjukan({
    required String kegiatanId,
    required String sertifikatPath,
    required String sertifikatNama,
    required String userId,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _db.uploadSertifikatDanAjukan(
        kegiatanId: kegiatanId,
        sertifikatPath: sertifikatPath,
        sertifikatNama: sertifikatNama,
      );
      await loadKegiatan(userId);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Gagal upload sertifikat';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> verifikasiKegiatan({
    required String kegiatanId,
    required String status,
    required String catatan,
    required String verifikatorId,
  }) async {
    try {
      await _db.verifikasiKegiatan(kegiatanId, status, catatan, verifikatorId);
      await loadPendingKegiatan();
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteKegiatan(KegiatanModel kegiatan) async {
    try {
      await _db.deleteKegiatan(kegiatan.id);
      await loadKegiatan(kegiatan.userId);
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateKegiatan({
    required KegiatanModel kegiatan,
    required String namaKegiatan,
    required String kategori,
    required String deskripsi,
    required String tingkat,
    required String peran,
    required DateTime tanggalMulai,
    required DateTime tanggalSelesai,
    required String penyelenggara,
    required String lokasi,
    String? sertifikatPath,
    String? sertifikatNama,
    bool submitLangsung = false,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final poin = _hitungPoin(kategori, tingkat, peran);
      final status = submitLangsung ? StatusKegiatan.pending : kegiatan.status;
      final updated = kegiatan.copyWith(
        namaKegiatan: namaKegiatan,
        kategori: kategori,
        deskripsi: deskripsi,
        tingkat: tingkat,
        peran: peran,
        tanggalMulai: tanggalMulai,
        tanggalSelesai: tanggalSelesai,
        penyelenggara: penyelenggara,
        lokasi: lokasi,
        poin: poin,
        status: status,
        sertifikatPath: sertifikatPath ?? kegiatan.sertifikatPath,
        sertifikatNama: sertifikatNama ?? kegiatan.sertifikatNama,
        updatedAt: DateTime.now(),
      );
      await _db.updateKegiatan(updated);
      await loadKegiatan(kegiatan.userId);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Gagal update kegiatan';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }


  // Submit draft kegiatan untuk verifikasi (ubah status draft -> pending)
  Future<bool> submitKegiatan(KegiatanModel kegiatan) async {
    _isLoading = true;
    notifyListeners();
    try {
      final updated = kegiatan.copyWith(
        status: StatusKegiatan.pending,
        updatedAt: DateTime.now(),
      );
      await _db.updateKegiatan(updated);
      await loadKegiatan(kegiatan.userId);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Gagal mengajukan kegiatan';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }


  // Alias untuk tambah_kegiatan_screen yang pakai hitungEstimasiPoin
  int hitungEstimasiPoin(String kategori, String tingkat, String peran) {
    return _hitungPoin(kategori, tingkat, peran);
  }

  // Mengembalikan map kategori -> total poin (untuk chart di riwayat_screen)
  Map<String, int> getPoinByKategoriMap() {
    final Map<String, int> result = {};
    for (final k in _kegiatanList.where((k) => k.status == StatusKegiatan.disetujui)) {
      result[k.kategori] = (result[k.kategori] ?? 0) + k.poin;
    }
    return result;
  }

  int _hitungPoin(String kategori, String tingkat, String peran) {
    const baseByKategori = {
      'Organisasi Mahasiswa': 5,
      'Kepanitiaan': 3,
      'Seminar/Webinar': 3,
      'Lomba/Kompetisi': 5,
      'Magang/Kerja Praktik': 10,
      'Publikasi Karya Ilmiah': 10,
      'Pengabdian Masyarakat': 4,
      'Prestasi Akademik': 5,
      'Kegiatan Sosial': 2,
      'Sertifikasi Profesi': 8,
      'Pertukaran Pelajar': 15,
      'Wirausaha': 6,
      'Lainnya': 2,
    };

    int basePoin = baseByKategori[kategori] ?? 3;

    double multiplier = 1.0;
    switch (tingkat.toLowerCase()) {
      case 'lokal/universitas': multiplier = 0.8; break;
      case 'regional': multiplier = 1.0; break;
      case 'nasional': multiplier = 1.3; break;
      case 'internasional': multiplier = 1.8; break;
    }

    int bonus = 0;
    switch (peran.toLowerCase()) {
      case 'ketua/pimpinan': bonus = 3; break;
      case 'wakil ketua': bonus = 2; break;
      case 'panitia/anggota': bonus = 1; break;
      case 'juara 1': bonus = 5; break;
      case 'juara 2': bonus = 4; break;
      case 'juara 3': bonus = 3; break;
      case 'peserta': bonus = 0; break;
    }

    return ((basePoin * multiplier).round() + bonus).clamp(1, 20);
  }

  int hitungPoin(String kategori, String tingkat, String peran) {
    return _hitungPoin(kategori, tingkat, peran);
  }
}
