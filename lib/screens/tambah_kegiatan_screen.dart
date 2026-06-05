import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../providers/kegiatan_provider.dart';
import '../services/ai_service.dart';
import '../services/database_service.dart';
import '../utils/constants.dart';
import '../widgets/shared_widgets.dart';

class TambahKegiatanScreen extends StatefulWidget {
  final KegiatanModel? kegiatan;

  const TambahKegiatanScreen({super.key, this.kegiatan});

  @override
  State<TambahKegiatanScreen> createState() => _TambahKegiatanScreenState();
}

class _TambahKegiatanScreenState extends State<TambahKegiatanScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _deskripsiController = TextEditingController();
  final _penyelenggaraController = TextEditingController();
  final _lokasiController = TextEditingController();

  String _selectedKategori = 'Seminar/Webinar';
  String _selectedTingkat = 'Nasional';
  String _selectedPeran = 'Peserta';
  DateTime _tanggalMulai = DateTime.now();
  DateTime _tanggalSelesai = DateTime.now();
  int _estimasiPoin = 0;
  bool _isAnalyzing = false;
  Map<String, dynamic>? _aiAnalysis;
  bool _isEdit = false;
  bool _isAdmin = false;
  final DatabaseService _db = DatabaseService();
  List<UserModel> _mahasiswaList = [];
  String? _selectedTargetUserId;
  String? _selectedTargetNama;

  final List<String> _kategoriList = [
    'Organisasi Mahasiswa',
    'Kepanitiaan',
    'Seminar/Webinar',
    'Lomba/Kompetisi',
    'Magang/Kerja Praktik',
    'Publikasi Karya Ilmiah',
    'Pengabdian Masyarakat',
    'Prestasi Akademik',
    'Kegiatan Sosial',
    'Sertifikasi Profesi',
    'Pertukaran Pelajar',
    'Wirausaha',
    'Lainnya',
  ];

  final List<String> _tingkatList = [
    'Lokal/Universitas',
    'Regional',
    'Nasional',
    'Internasional',
  ];

  final List<String> _peranList = [
    'Peserta',
    'Panitia/Anggota',
    'Wakil Ketua',
    'Ketua/Pimpinan',
    'Juara 1',
    'Juara 2',
    'Juara 3',
  ];

  @override
  void initState() {
    super.initState();
    _isEdit = widget.kegiatan != null;
    _isAdmin = context.read<AuthProvider>().isAdmin;
    if (_isEdit) {
      final k = widget.kegiatan!;
      _namaController.text = k.namaKegiatan;
      _deskripsiController.text = k.deskripsi;
      _penyelenggaraController.text = k.penyelenggara;
      _lokasiController.text = k.lokasi;
      _selectedKategori = k.kategori;
      _selectedTingkat = k.tingkat;
      _selectedPeran = k.peran;
      _tanggalMulai = k.tanggalMulai;
      _tanggalSelesai = k.tanggalSelesai;
      _estimasiPoin = k.poin;
    }
    _updateEstimasi();
    if (_isAdmin) _loadMahasiswa();
  }

  Future<void> _loadMahasiswa() async {
    final list = await _db.getAllMahasiswa();
    setState(() {
      _mahasiswaList = list;
      if (list.isNotEmpty) {
        _selectedTargetUserId = list.first.id;
        _selectedTargetNama = list.first.nama;
      }
    });
  }

  @override
  void dispose() {
    _namaController.dispose();
    _deskripsiController.dispose();
    _penyelenggaraController.dispose();
    _lokasiController.dispose();
    super.dispose();
  }

  void _updateEstimasi() {
    final poin = context.read<KegiatanProvider>().hitungEstimasiPoin(
      _selectedKategori,
      _selectedTingkat,
      _selectedPeran,
    );
    setState(() => _estimasiPoin = poin);
  }

  Future<void> _analyzeWithAI() async {
    if (_namaController.text.isEmpty) return;
    setState(() => _isAnalyzing = true);
    final result = await AIService.analyzeKegiatan(
      namaKegiatan: _namaController.text,
      kategori: _selectedKategori,
      tingkat: _selectedTingkat,
      peran: _selectedPeran,
      deskripsi: _deskripsiController.text,
    );
    setState(() {
      _aiAnalysis = result;
      _isAnalyzing = false;
    });
  }

  Future<void> _pickDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _tanggalMulai : _tanggalSelesai,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _tanggalMulai = picked;
          if (_tanggalSelesai.isBefore(_tanggalMulai)) {
            _tanggalSelesai = _tanggalMulai;
          }
        } else {
          _tanggalSelesai = picked;
        }
      });
    }
  }

  Future<void> _handleSave({bool submit = false}) async {
    if (!_formKey.currentState!.validate()) return;

    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    final kegiatanProv = context.read<KegiatanProvider>();
    bool success = false;

    if (_isEdit) {
      success = await kegiatanProv.updateKegiatan(
        kegiatan: widget.kegiatan!,
        namaKegiatan: _namaController.text.trim(),
        kategori: _selectedKategori,
        deskripsi: _deskripsiController.text.trim(),
        tingkat: _selectedTingkat,
        peran: _selectedPeran,
        tanggalMulai: _tanggalMulai,
        tanggalSelesai: _tanggalSelesai,
        penyelenggara: _penyelenggaraController.text.trim(),
        lokasi: _lokasiController.text.trim(),
        submitLangsung: submit,
      );
    } else if (_isAdmin) {
      if (_selectedTargetUserId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Pilih mahasiswa terlebih dahulu.'),
            backgroundColor: AppColors.accentRed,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        );
        return;
      }
      success = await kegiatanProv.tambahKegiatan(
        userId: _selectedTargetUserId!,
        namaKegiatan: _namaController.text.trim(),
        kategori: _selectedKategori,
        deskripsi: _deskripsiController.text.trim(),
        tingkat: _selectedTingkat,
        peran: _selectedPeran,
        tanggalMulai: _tanggalMulai,
        tanggalSelesai: _tanggalSelesai,
        penyelenggara: _penyelenggaraController.text.trim(),
        lokasi: _lokasiController.text.trim(),
        submitLangsung: false,
      );
    } else {
      success = await kegiatanProv.tambahKegiatan(
        userId: user.id,
        namaKegiatan: _namaController.text.trim(),
        kategori: _selectedKategori,
        deskripsi: _deskripsiController.text.trim(),
        tingkat: _selectedTingkat,
        peran: _selectedPeran,
        tanggalMulai: _tanggalMulai,
        tanggalSelesai: _tanggalSelesai,
        penyelenggara: _penyelenggaraController.text.trim(),
        lokasi: _lokasiController.text.trim(),
        submitLangsung: submit,
      );
    }

    if (success && mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isAdmin
                ? 'Kegiatan berhasil ditambahkan ke akun ${_selectedTargetNama ?? "mahasiswa"}!'
                : submit
                    ? 'Kegiatan berhasil diajukan untuk verifikasi!'
                    : 'Kegiatan berhasil disimpan sebagai draft',
          ),
          backgroundColor: AppColors.accentGreen,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  Widget _buildTargetSelector() {
    if (!_isAdmin || _mahasiswaList.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Kegiatan untuk Mahasiswa'),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.surfaceAlt,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: _selectedTargetUserId,
              icon: const Icon(Icons.person_search_rounded,
                  color: AppColors.textTertiary),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                color: AppColors.textPrimary,
              ),
              items: _mahasiswaList.map((user) {
                return DropdownMenuItem<String>(
                  value: user.id,
                  child: Row(
                    children: [
                      const Icon(Icons.school_rounded,
                          size: 16, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Text(user.nama),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (id) {
                if (id == null) return;
                final selected = _mahasiswaList.firstWhere((u) => u.id == id);
                setState(() {
                  _selectedTargetUserId = id;
                  _selectedTargetNama = selected.nama;
                });
              },
            ),
          ),
        ),
        const SizedBox(height: 14),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final kegiatanProv = context.watch<KegiatanProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isEdit ? 'Edit Kegiatan' : 'Tambah Kegiatan',
          style: GoogleFonts.sora(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: LoadingOverlay(
        isLoading: kegiatanProv.isLoading,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Target selector untuk admin
                _buildTargetSelector(),
                // Estimasi Poin Card
                _buildPoinEstimator(),
                const SizedBox(height: 20),
                // Form
                _buildSectionTitle('Informasi Kegiatan'),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _namaController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Kegiatan *',
                    hintText: 'Contoh: Webinar Nasional AI 2024',
                    prefixIcon: Icon(Icons.event_rounded,
                        color: AppColors.textTertiary),
                  ),
                  onChanged: (_) => setState(() {}),
                  validator: (v) =>
                      v!.isEmpty ? 'Nama kegiatan wajib diisi' : null,
                ),
                const SizedBox(height: 14),
                _buildDropdown(
                  label: 'Kategori Kegiatan *',
                  value: _selectedKategori,
                  items: _kategoriList,
                  icon: Icons.category_rounded,
                  onChanged: (v) {
                    setState(() => _selectedKategori = v!);
                    _updateEstimasi();
                  },
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _buildDropdown(
                        label: 'Tingkat *',
                        value: _selectedTingkat,
                        items: _tingkatList,
                        icon: Icons.public_rounded,
                        onChanged: (v) {
                          setState(() => _selectedTingkat = v!);
                          _updateEstimasi();
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildDropdown(
                        label: 'Peran *',
                        value: _selectedPeran,
                        items: _peranList,
                        icon: Icons.person_pin_rounded,
                        onChanged: (v) {
                          setState(() => _selectedPeran = v!);
                          _updateEstimasi();
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _penyelenggaraController,
                  decoration: const InputDecoration(
                    labelText: 'Penyelenggara *',
                    hintText: 'Contoh: Kemenkominfo RI',
                    prefixIcon: Icon(Icons.business_rounded,
                        color: AppColors.textTertiary),
                  ),
                  validator: (v) =>
                      v!.isEmpty ? 'Penyelenggara wajib diisi' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _lokasiController,
                  decoration: const InputDecoration(
                    labelText: 'Lokasi *',
                    hintText: 'Contoh: Denpasar, Bali / Online',
                    prefixIcon: Icon(Icons.location_on_rounded,
                        color: AppColors.textTertiary),
                  ),
                  validator: (v) => v!.isEmpty ? 'Lokasi wajib diisi' : null,
                ),
                const SizedBox(height: 14),
                // Date pickers
                Row(
                  children: [
                    Expanded(
                        child: _buildDatePicker('Tanggal Mulai *', _tanggalMulai,
                            () => _pickDate(true))),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _buildDatePicker('Tanggal Selesai *',
                            _tanggalSelesai, () => _pickDate(false))),
                  ],
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _deskripsiController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi Kegiatan *',
                    hintText:
                        'Ceritakan kegiatan yang kamu ikuti secara singkat...',
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(bottom: 60),
                      child: Icon(Icons.description_rounded,
                          color: AppColors.textTertiary),
                    ),
                    alignLabelWithHint: true,
                  ),
                  validator: (v) =>
                      v!.isEmpty ? 'Deskripsi wajib diisi' : null,
                ),
                const SizedBox(height: 16),
                // AI Analyze button
                OutlinedButton.icon(
                  onPressed:
                      _isAnalyzing ? null : _analyzeWithAI,
                  icon: _isAnalyzing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: AppColors.primary),
                        )
                      : const Icon(Icons.auto_awesome_rounded, size: 18),
                  label: Text(_isAnalyzing
                      ? 'Menganalisis...'
                      : '✨ Analisis dengan AI'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF7C3AED),
                    side: const BorderSide(color: Color(0xFF7C3AED)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    minimumSize: const Size(double.infinity, 48),
                  ),
                ),
                // AI Analysis result
                if (_aiAnalysis != null) ...[
                  const SizedBox(height: 14),
                  _buildAIAnalysisCard(),
                ],
                const SizedBox(height: 28),
                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'Simpan Draft',
                        isOutlined: true,
                        icon: Icons.save_rounded,
                        onPressed: () => _handleSave(submit: false),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppButton(
                        label: 'Ajukan Verifikasi',
                        icon: Icons.send_rounded,
                        onPressed: () => _handleSave(submit: true),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPoinEstimator() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.stars_rounded,
                color: Colors.white, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Estimasi Poin SKKM',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
                Text(
                  '$_estimasiPoin Poin',
                  style: GoogleFonts.sora(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Otomatis',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.sora(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required IconData icon,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.textTertiary),
        isDense: true,
      ),
      items: items
          .map((item) => DropdownMenuItem(
                value: item,
                child: Text(item,
                    style: GoogleFonts.plusJakartaSans(fontSize: 13)),
              ))
          .toList(),
      onChanged: onChanged,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildDatePicker(
      String label, DateTime date, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_rounded,
                size: 16, color: AppColors.textTertiary),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      color: AppColors.textTertiary,
                    ),
                  ),
                  Text(
                    DateFormat('dd MMM yyyy').format(date),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAIAnalysisCard() {
    final analysis = _aiAnalysis!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF5F3FF), Color(0xFFEFF6FF)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDD6FE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome_rounded,
                  size: 16, color: Color(0xFF7C3AED)),
              const SizedBox(width: 6),
              Text(
                'Analisis AI',
                style: GoogleFonts.sora(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF7C3AED),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '💡 ${analysis['saran']}',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: AppColors.textPrimary,
              height: 1.5,
            ),
          ),
          if (analysis['catatan'] != null) ...[
            const SizedBox(height: 8),
            Text(
              '📌 ${analysis['catatan']}',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
          if (analysis['dokumen_diperlukan'] != null) ...[
            const SizedBox(height: 10),
            Text(
              'Dokumen yang diperlukan:',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            ...(analysis['dokumen_diperlukan'] as List).map((d) => Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Row(
                    children: [
                      const Icon(Icons.check_rounded,
                          size: 14, color: AppColors.accentGreen),
                      const SizedBox(width: 4),
                      Text(
                        d.toString(),
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                )),
          ],
        ],
      ),
    );
  }
}
