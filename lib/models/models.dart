// ==================== USER MODEL ====================
class UserModel {
  final String id;
  final String nim;
  final String nama;
  final String email;
  final String password;
  final String prodi;
  final String fakultas;
  final String angkatan;
  final String noHp;
  final String? fotoUrl;
  final DateTime createdAt;
  final int totalPoin;
  final String? alamat;
  final double? latitude;
  final double? longitude;

  UserModel({
    required this.id,
    required this.nim,
    required this.nama,
    required this.email,
    required this.password,
    required this.prodi,
    required this.fakultas,
    required this.angkatan,
    required this.noHp,
    this.fotoUrl,
    required this.createdAt,
    this.totalPoin = 0,
    this.alamat,
    this.latitude,
    this.longitude,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      nim: map['nim'],
      nama: map['nama'],
      email: map['email'],
      password: map['password'],
      prodi: map['prodi'],
      fakultas: map['fakultas'],
      angkatan: map['angkatan'],
      noHp: map['no_hp'],
      fotoUrl: map['foto_url'],
      createdAt: DateTime.parse(map['created_at']),
      totalPoin: map['total_poin'] ?? 0,
      alamat: map['alamat'],
      latitude: map['latitude'] != null ? (map['latitude'] as num).toDouble() : null,
      longitude: map['longitude'] != null ? (map['longitude'] as num).toDouble() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nim': nim,
      'nama': nama,
      'email': email,
      'password': password,
      'prodi': prodi,
      'fakultas': fakultas,
      'angkatan': angkatan,
      'no_hp': noHp,
      'foto_url': fotoUrl,
      'created_at': createdAt.toIso8601String(),
      'total_poin': totalPoin,
      'alamat': alamat,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  UserModel copyWith({
    String? id,
    String? nim,
    String? nama,
    String? email,
    String? password,
    String? prodi,
    String? fakultas,
    String? angkatan,
    String? noHp,
    String? fotoUrl,
    DateTime? createdAt,
    int? totalPoin,
    String? alamat,
    double? latitude,
    double? longitude,
  }) {
    return UserModel(
      id: id ?? this.id,
      nim: nim ?? this.nim,
      nama: nama ?? this.nama,
      email: email ?? this.email,
      password: password ?? this.password,
      prodi: prodi ?? this.prodi,
      fakultas: fakultas ?? this.fakultas,
      angkatan: angkatan ?? this.angkatan,
      noHp: noHp ?? this.noHp,
      fotoUrl: fotoUrl ?? this.fotoUrl,
      createdAt: createdAt ?? this.createdAt,
      totalPoin: totalPoin ?? this.totalPoin,
      alamat: alamat ?? this.alamat,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}

// ==================== KEGIATAN MODEL ====================
enum StatusKegiatan { draft, pending, disetujui, ditolak }

extension StatusKegiatanExt on StatusKegiatan {
  String get label {
    switch (this) {
      case StatusKegiatan.draft: return 'Draft';
      case StatusKegiatan.pending: return 'Menunggu Verifikasi';
      case StatusKegiatan.disetujui: return 'Disetujui';
      case StatusKegiatan.ditolak: return 'Ditolak';
    }
  }

  String get value => name;

  static StatusKegiatan fromString(String value) {
    return StatusKegiatan.values.firstWhere(
      (e) => e.name == value,
      orElse: () => StatusKegiatan.draft,
    );
  }
}

class KegiatanModel {
  final String id;
  final String userId;
  final String namaKegiatan;
  final String kategori;
  final String deskripsi;
  final String tingkat;
  final String peran;
  final DateTime tanggalMulai;
  final DateTime tanggalSelesai;
  final String penyelenggara;
  final String lokasi;
  final int poin;
  final StatusKegiatan status;
  final String? sertifikatPath;
  final String? sertifikatNama;
  final String? catatanVerifikator;
  final String? verifikatorId;
  final DateTime? tanggalVerifikasi;
  final DateTime createdAt;
  final DateTime updatedAt;
  // For admin-created kegiatan (template for students)
  final bool isTemplate;
  final String? templateId;

  KegiatanModel({
    required this.id,
    required this.userId,
    required this.namaKegiatan,
    required this.kategori,
    required this.deskripsi,
    required this.tingkat,
    required this.peran,
    required this.tanggalMulai,
    required this.tanggalSelesai,
    required this.penyelenggara,
    required this.lokasi,
    required this.poin,
    required this.status,
    this.sertifikatPath,
    this.sertifikatNama,
    this.catatanVerifikator,
    this.verifikatorId,
    this.tanggalVerifikasi,
    required this.createdAt,
    required this.updatedAt,
    this.isTemplate = false,
    this.templateId,
  });

  factory KegiatanModel.fromMap(Map<String, dynamic> map) {
    return KegiatanModel(
      id: map['id'],
      userId: map['user_id'],
      namaKegiatan: map['nama_kegiatan'],
      kategori: map['kategori'],
      deskripsi: map['deskripsi'],
      tingkat: map['tingkat'],
      peran: map['peran'],
      tanggalMulai: DateTime.parse(map['tanggal_mulai']),
      tanggalSelesai: DateTime.parse(map['tanggal_selesai']),
      penyelenggara: map['penyelenggara'],
      lokasi: map['lokasi'],
      poin: map['poin'],
      status: StatusKegiatanExt.fromString(map['status']),
      sertifikatPath: map['sertifikat_path'],
      sertifikatNama: map['sertifikat_nama'],
      catatanVerifikator: map['catatan_verifikator'],
      verifikatorId: map['verifikator_id'],
      tanggalVerifikasi: map['tanggal_verifikasi'] != null
          ? DateTime.parse(map['tanggal_verifikasi'])
          : null,
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
      isTemplate: (map['is_template'] ?? 0) == 1,
      templateId: map['template_id'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'nama_kegiatan': namaKegiatan,
      'kategori': kategori,
      'deskripsi': deskripsi,
      'tingkat': tingkat,
      'peran': peran,
      'tanggal_mulai': tanggalMulai.toIso8601String(),
      'tanggal_selesai': tanggalSelesai.toIso8601String(),
      'penyelenggara': penyelenggara,
      'lokasi': lokasi,
      'poin': poin,
      'status': status.name,
      'sertifikat_path': sertifikatPath,
      'sertifikat_nama': sertifikatNama,
      'catatan_verifikator': catatanVerifikator,
      'verifikator_id': verifikatorId,
      'tanggal_verifikasi': tanggalVerifikasi?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_template': isTemplate ? 1 : 0,
      'template_id': templateId,
    };
  }

  KegiatanModel copyWith({
    String? id,
    String? userId,
    String? namaKegiatan,
    String? kategori,
    String? deskripsi,
    String? tingkat,
    String? peran,
    DateTime? tanggalMulai,
    DateTime? tanggalSelesai,
    String? penyelenggara,
    String? lokasi,
    int? poin,
    StatusKegiatan? status,
    String? sertifikatPath,
    String? sertifikatNama,
    String? catatanVerifikator,
    String? verifikatorId,
    DateTime? tanggalVerifikasi,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isTemplate,
    String? templateId,
  }) {
    return KegiatanModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      namaKegiatan: namaKegiatan ?? this.namaKegiatan,
      kategori: kategori ?? this.kategori,
      deskripsi: deskripsi ?? this.deskripsi,
      tingkat: tingkat ?? this.tingkat,
      peran: peran ?? this.peran,
      tanggalMulai: tanggalMulai ?? this.tanggalMulai,
      tanggalSelesai: tanggalSelesai ?? this.tanggalSelesai,
      penyelenggara: penyelenggara ?? this.penyelenggara,
      lokasi: lokasi ?? this.lokasi,
      poin: poin ?? this.poin,
      status: status ?? this.status,
      sertifikatPath: sertifikatPath ?? this.sertifikatPath,
      sertifikatNama: sertifikatNama ?? this.sertifikatNama,
      catatanVerifikator: catatanVerifikator ?? this.catatanVerifikator,
      verifikatorId: verifikatorId ?? this.verifikatorId,
      tanggalVerifikasi: tanggalVerifikasi ?? this.tanggalVerifikasi,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isTemplate: isTemplate ?? this.isTemplate,
      templateId: templateId ?? this.templateId,
    );
  }
}

// ==================== TEMPLATE KEGIATAN MODEL (Admin creates for all students) ====================
class TemplateKegiatanModel {
  final String id;
  final String namaKegiatan;
  final String kategori;
  final String deskripsi;
  final String tingkat;
  final String peran;
  final DateTime tanggalMulai;
  final DateTime tanggalSelesai;
  final String penyelenggara;
  final String lokasi;
  final int poin;
  final String createdBy;
  final DateTime createdAt;

  TemplateKegiatanModel({
    required this.id,
    required this.namaKegiatan,
    required this.kategori,
    required this.deskripsi,
    required this.tingkat,
    required this.peran,
    required this.tanggalMulai,
    required this.tanggalSelesai,
    required this.penyelenggara,
    required this.lokasi,
    required this.poin,
    required this.createdBy,
    required this.createdAt,
  });

  factory TemplateKegiatanModel.fromMap(Map<String, dynamic> map) {
    return TemplateKegiatanModel(
      id: map['id'],
      namaKegiatan: map['nama_kegiatan'],
      kategori: map['kategori'],
      deskripsi: map['deskripsi'],
      tingkat: map['tingkat'],
      peran: map['peran'],
      tanggalMulai: DateTime.parse(map['tanggal_mulai']),
      tanggalSelesai: DateTime.parse(map['tanggal_selesai']),
      penyelenggara: map['penyelenggara'],
      lokasi: map['lokasi'],
      poin: map['poin'],
      createdBy: map['created_by'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama_kegiatan': namaKegiatan,
      'kategori': kategori,
      'deskripsi': deskripsi,
      'tingkat': tingkat,
      'peran': peran,
      'tanggal_mulai': tanggalMulai.toIso8601String(),
      'tanggal_selesai': tanggalSelesai.toIso8601String(),
      'penyelenggara': penyelenggara,
      'lokasi': lokasi,
      'poin': poin,
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

// ==================== PENGUMUMAN MODEL ====================
class PengumumanModel {
  final String id;
  final String judul;
  final String konten;
  final String kategori; // Pengumuman, Kegiatan, Informasi, Penting
  final String penulis;
  final bool isPenting;
  final DateTime createdAt;

  PengumumanModel({
    required this.id,
    required this.judul,
    required this.konten,
    required this.kategori,
    required this.penulis,
    this.isPenting = false,
    required this.createdAt,
  });

  factory PengumumanModel.fromMap(Map<String, dynamic> map) {
    return PengumumanModel(
      id: map['id'],
      judul: map['judul'],
      konten: map['konten'],
      kategori: map['kategori'],
      penulis: map['penulis'],
      isPenting: (map['is_penting'] ?? 0) == 1,
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'judul': judul,
      'konten': konten,
      'kategori': kategori,
      'penulis': penulis,
      'is_penting': isPenting ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

// ==================== NOTIFICATION MODEL ====================
class NotifikasiModel {
  final String id;
  final String userId; // 'all' for broadcast
  final String judul;
  final String pesan;
  final String tipe; // info, success, warning, error, pengumuman
  final bool isRead;
  final DateTime createdAt;
  final String? pengumumanId; // link to pengumuman if any

  NotifikasiModel({
    required this.id,
    required this.userId,
    required this.judul,
    required this.pesan,
    required this.tipe,
    this.isRead = false,
    required this.createdAt,
    this.pengumumanId,
  });

  factory NotifikasiModel.fromMap(Map<String, dynamic> map) {
    return NotifikasiModel(
      id: map['id'],
      userId: map['user_id'],
      judul: map['judul'],
      pesan: map['pesan'],
      tipe: map['tipe'],
      isRead: (map['is_read'] ?? 0) == 1,
      createdAt: DateTime.parse(map['created_at']),
      pengumumanId: map['pengumuman_id'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'judul': judul,
      'pesan': pesan,
      'tipe': tipe,
      'is_read': isRead ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'pengumuman_id': pengumumanId,
    };
  }
}
