import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/models.dart';
import '../utils/constants.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'e_skkm_v4.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTables,
    );
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        nim TEXT UNIQUE NOT NULL,
        nama TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        prodi TEXT NOT NULL,
        fakultas TEXT NOT NULL,
        angkatan TEXT NOT NULL,
        no_hp TEXT NOT NULL,
        foto_url TEXT,
        created_at TEXT NOT NULL,
        total_poin INTEGER DEFAULT 0,
        alamat TEXT,
        latitude REAL,
        longitude REAL
      )
    ''');

    await db.execute('''
      CREATE TABLE kegiatan (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        nama_kegiatan TEXT NOT NULL,
        kategori TEXT NOT NULL,
        deskripsi TEXT NOT NULL,
        tingkat TEXT NOT NULL,
        peran TEXT NOT NULL,
        tanggal_mulai TEXT NOT NULL,
        tanggal_selesai TEXT NOT NULL,
        penyelenggara TEXT NOT NULL,
        lokasi TEXT NOT NULL,
        poin INTEGER NOT NULL,
        status TEXT NOT NULL DEFAULT 'draft',
        sertifikat_path TEXT,
        sertifikat_nama TEXT,
        catatan_verifikator TEXT,
        verifikator_id TEXT,
        tanggal_verifikasi TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        is_template INTEGER DEFAULT 0,
        template_id TEXT,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE template_kegiatan (
        id TEXT PRIMARY KEY,
        nama_kegiatan TEXT NOT NULL,
        kategori TEXT NOT NULL,
        deskripsi TEXT NOT NULL,
        tingkat TEXT NOT NULL,
        peran TEXT NOT NULL,
        tanggal_mulai TEXT NOT NULL,
        tanggal_selesai TEXT NOT NULL,
        penyelenggara TEXT NOT NULL,
        lokasi TEXT NOT NULL,
        poin INTEGER NOT NULL,
        created_by TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE pengumuman (
        id TEXT PRIMARY KEY,
        judul TEXT NOT NULL,
        konten TEXT NOT NULL,
        kategori TEXT NOT NULL,
        penulis TEXT NOT NULL,
        is_penting INTEGER DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE notifikasi (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        judul TEXT NOT NULL,
        pesan TEXT NOT NULL,
        tipe TEXT NOT NULL,
        is_read INTEGER DEFAULT 0,
        created_at TEXT NOT NULL,
        pengumuman_id TEXT
      )
    ''');
  }

  // ==================== USER OPERATIONS ====================
  Future<void> insertUser(UserModel user) async {
    final db = await database;
    await db.insert('users', user.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<UserModel?> getUserByNim(String nim) async {
    final db = await database;
    final maps = await db.query('users', where: 'nim = ?', whereArgs: [nim]);
    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  Future<UserModel?> getUserByEmail(String email) async {
    final db = await database;
    final maps =
        await db.query('users', where: 'email = ?', whereArgs: [email]);
    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  Future<UserModel?> getUserById(String id) async {
    final db = await database;
    final maps = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  Future<void> updateUser(UserModel user) async {
    final db = await database;
    await db.update('users', user.toMap(),
        where: 'id = ?', whereArgs: [user.id]);
  }

  Future<List<UserModel>> getAllMahasiswa() async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'nim != ? AND email != ?',
      whereArgs: [AppConstants.adminNim, AppConstants.adminEmail],
      orderBy: 'created_at DESC',
    );
    return maps.map((m) => UserModel.fromMap(m)).toList();
  }

  Future<void> deleteUser(String userId) async {
    final db = await database;
    await db.delete('kegiatan', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('notifikasi', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('users', where: 'id = ?', whereArgs: [userId]);
  }

  Future<void> updateUserPoin(String userId) async {
    final db = await database;
    final result = await db.rawQuery(
        'SELECT SUM(poin) as total FROM kegiatan WHERE user_id = ? AND status = ?',
        [userId, 'disetujui']);
    final total = (result.first['total'] as int?) ?? 0;
    await db.update('users', {'total_poin': total},
        where: 'id = ?', whereArgs: [userId]);
  }

  // ==================== KEGIATAN OPERATIONS ====================
  Future<void> insertKegiatan(KegiatanModel kegiatan) async {
    final db = await database;
    await db.insert('kegiatan', kegiatan.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // Ambil kegiatan milik user + sinkronkan template yang belum ada
  Future<List<KegiatanModel>> getKegiatanByUser(String userId) async {
    final db = await database;
    // 1) Ambil semua template yang ada
    final templates = await db.query('template_kegiatan',
        orderBy: 'created_at DESC');
    final now = DateTime.now();
    // 2) Pastikan setiap template sudah punya entry di tabel kegiatan untuk user ini
    for (final t in templates) {
      final templateId = t['id'] as String;
      final entryId = '${templateId}_$userId';
      final existing = await db.query('kegiatan',
          where: 'id = ?', whereArgs: [entryId]);
      if (existing.isEmpty) {
        // Buat entry baru dengan status draft
        final k = KegiatanModel(
          id: entryId,
          userId: userId,
          namaKegiatan: t['nama_kegiatan'] as String,
          kategori: t['kategori'] as String,
          deskripsi: t['deskripsi'] as String,
          tingkat: t['tingkat'] as String,
          peran: t['peran'] as String,
          tanggalMulai: DateTime.parse(t['tanggal_mulai'] as String),
          tanggalSelesai: DateTime.parse(t['tanggal_selesai'] as String),
          penyelenggara: t['penyelenggara'] as String,
          lokasi: t['lokasi'] as String,
          poin: t['poin'] as int,
          status: StatusKegiatan.draft,
          createdAt: now,
          updatedAt: now,
          isTemplate: true,
          templateId: templateId,
        );
        await db.insert('kegiatan', k.toMap(),
            conflictAlgorithm: ConflictAlgorithm.ignore);
      }
    }
    // 3) Kembalikan semua kegiatan user
    final maps = await db.query('kegiatan',
        where: 'user_id = ?', whereArgs: [userId], orderBy: 'created_at DESC');
    return maps.map((m) => KegiatanModel.fromMap(m)).toList();
  }

  Future<KegiatanModel?> getKegiatanById(String id) async {
    final db = await database;
    final maps =
        await db.query('kegiatan', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return KegiatanModel.fromMap(maps.first);
  }

  Future<void> updateKegiatan(KegiatanModel kegiatan) async {
    final db = await database;
    await db.update('kegiatan', kegiatan.toMap(),
        where: 'id = ?', whereArgs: [kegiatan.id]);
  }

  Future<void> deleteKegiatan(String id) async {
    final db = await database;
    await db.delete('kegiatan', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<KegiatanModel>> getAllKegiatanPending() async {
    final db = await database;
    final maps = await db.query(
      'kegiatan',
      where: 'status = ? AND sertifikat_path IS NOT NULL',
      whereArgs: ['pending'],
      orderBy: 'updated_at ASC',
    );
    return maps.map((m) => KegiatanModel.fromMap(m)).toList();
  }

  Future<void> verifikasiKegiatan(String kegiatanId, String status,
      String catatan, String verifikatorId) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    await db.update(
      'kegiatan',
      {
        'status': status,
        'catatan_verifikator': catatan,
        'verifikator_id': verifikatorId,
        'tanggal_verifikasi': now,
        'updated_at': now
      },
      where: 'id = ?',
      whereArgs: [kegiatanId],
    );
    final kegiatan = await getKegiatanById(kegiatanId);
    if (kegiatan != null) {
      await updateUserPoin(kegiatan.userId);
    }
  }

  Future<Map<String, dynamic>> getPoinStats(String userId) async {
    final db = await database;
    final totalApproved = await db.rawQuery(
        'SELECT SUM(poin) as total FROM kegiatan WHERE user_id = ? AND status = ?',
        [userId, 'disetujui']);
    final countByKategori = await db.rawQuery(
        'SELECT kategori, SUM(poin) as total, COUNT(*) as count FROM kegiatan WHERE user_id = ? AND status = ? GROUP BY kategori',
        [userId, 'disetujui']);
    final countByStatus = await db.rawQuery(
        'SELECT status, COUNT(*) as count FROM kegiatan WHERE user_id = ? GROUP BY status',
        [userId]);
    return {
      'total_poin': (totalApproved.first['total'] as int?) ?? 0,
      'by_kategori': countByKategori,
      'by_status': countByStatus,
    };
  }

  Future<void> uploadSertifikatDanAjukan({
    required String kegiatanId,
    required String sertifikatPath,
    required String sertifikatNama,
  }) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    await db.update(
      'kegiatan',
      {
        'sertifikat_path': sertifikatPath,
        'sertifikat_nama': sertifikatNama,
        'status': 'pending',
        'updated_at': now
      },
      where: 'id = ?',
      whereArgs: [kegiatanId],
    );
  }

  // ==================== TEMPLATE KEGIATAN (Admin) ====================
  Future<void> insertTemplateKegiatan(TemplateKegiatanModel template) async {
    final db = await database;
    await db.insert('template_kegiatan', template.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<TemplateKegiatanModel>> getAllTemplateKegiatan() async {
    final db = await database;
    final maps =
        await db.query('template_kegiatan', orderBy: 'created_at DESC');
    return maps.map((m) => TemplateKegiatanModel.fromMap(m)).toList();
  }

  Future<void> deleteTemplateKegiatan(String id) async {
    final db = await database;
    // Hapus entry kegiatan template untuk semua mahasiswa
    await db.delete('kegiatan',
        where: 'template_id = ? AND status = ?', whereArgs: [id, 'draft']);
    await db.delete('template_kegiatan', where: 'id = ?', whereArgs: [id]);
  }

  // ==================== PENGUMUMAN OPERATIONS ====================
  Future<void> insertPengumuman(PengumumanModel pengumuman) async {
    final db = await database;
    await db.insert('pengumuman', pengumuman.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // Semua mahasiswa bisa baca langsung dari tabel pengumuman global
  Future<List<PengumumanModel>> getAllPengumuman() async {
    final db = await database;
    final maps =
        await db.query('pengumuman', orderBy: 'created_at DESC');
    return maps.map((m) => PengumumanModel.fromMap(m)).toList();
  }

  Future<PengumumanModel?> getPengumumanById(String id) async {
    final db = await database;
    final maps =
        await db.query('pengumuman', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return PengumumanModel.fromMap(maps.first);
  }

  Future<void> deletePengumuman(String id) async {
    final db = await database;
    await db.delete('notifikasi',
        where: 'pengumuman_id = ?', whereArgs: [id]);
    await db.delete('pengumuman', where: 'id = ?', whereArgs: [id]);
  }

  // Kirim notifikasi ke semua mahasiswa yang sudah terdaftar saat ini
  Future<void> broadcastNotifikasiPengumuman({
    required PengumumanModel pengumuman,
  }) async {
    final db = await database;
    final mahasiswaList = await getAllMahasiswa();
    for (final mahasiswa in mahasiswaList) {
      final notif = NotifikasiModel(
        id: 'notif_${pengumuman.id}_${mahasiswa.id}',
        userId: mahasiswa.id,
        judul: pengumuman.judul,
        pesan: pengumuman.konten.length > 150
            ? '${pengumuman.konten.substring(0, 150)}...'
            : pengumuman.konten,
        tipe: 'pengumuman',
        isRead: false,
        createdAt: pengumuman.createdAt,
        pengumumanId: pengumuman.id,
      );
      await db.insert('notifikasi', notif.toMap(),
          conflictAlgorithm: ConflictAlgorithm.ignore);
    }
  }

  // Saat mahasiswa baru daftar, kirimkan notif semua pengumuman yang sudah ada
  Future<void> syncPengumumanForNewUser(String userId) async {
    final db = await database;
    final pengumumanList =
        await db.query('pengumuman', orderBy: 'created_at DESC');
    for (final p in pengumumanList) {
      final pengumumanId = p['id'] as String;
      final notifId = 'notif_${pengumumanId}_$userId';
      final existing = await db
          .query('notifikasi', where: 'id = ?', whereArgs: [notifId]);
      if (existing.isEmpty) {
        final konten = p['konten'] as String;
        final notif = NotifikasiModel(
          id: notifId,
          userId: userId,
          judul: p['judul'] as String,
          pesan: konten.length > 150 ? '${konten.substring(0, 150)}...' : konten,
          tipe: 'pengumuman',
          isRead: false,
          createdAt: DateTime.parse(p['created_at'] as String),
          pengumumanId: pengumumanId,
        );
        await db.insert('notifikasi', notif.toMap(),
            conflictAlgorithm: ConflictAlgorithm.ignore);
      }
    }
  }

  // ==================== NOTIFIKASI OPERATIONS ====================
  Future<void> insertNotifikasi(NotifikasiModel notif) async {
    final db = await database;
    await db.insert('notifikasi', notif.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<List<NotifikasiModel>> getNotifikasiByUser(String userId) async {
    final db = await database;
    final maps = await db.query(
      'notifikasi',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
      limit: 100,
    );
    return maps.map((m) => NotifikasiModel.fromMap(m)).toList();
  }

  Future<void> markNotifAsRead(String notifId) async {
    final db = await database;
    await db.update('notifikasi', {'is_read': 1},
        where: 'id = ?', whereArgs: [notifId]);
  }

  Future<void> markAllNotifAsRead(String userId) async {
    final db = await database;
    await db.update('notifikasi', {'is_read': 1},
        where: 'user_id = ? AND is_read = 0', whereArgs: [userId]);
  }

  Future<int> countUnreadNotif(String userId) async {
    final db = await database;
    final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM notifikasi WHERE user_id = ? AND is_read = 0',
        [userId]);
    return (result.first['count'] as int?) ?? 0;
  }
}
