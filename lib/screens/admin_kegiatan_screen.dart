import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../providers/kegiatan_provider.dart';
import '../utils/constants.dart';

class AdminKegiatanScreen extends StatefulWidget {
  const AdminKegiatanScreen({super.key});

  @override
  State<AdminKegiatanScreen> createState() => _AdminKegiatanScreenState();
}

class _AdminKegiatanScreenState extends State<AdminKegiatanScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<KegiatanProvider>().loadTemplateKegiatan();
    });
  }

  @override
  Widget build(BuildContext context) {
    final kp = context.watch<KegiatanProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        automaticallyImplyLeading: false,
        title: Text('Kelola Kegiatan', style: GoogleFonts.sora(fontSize: 18, fontWeight: FontWeight.w700)),
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showTambahKegiatanSheet(context),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text('Tambah Kegiatan', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600)),
      ),
      body: RefreshIndicator(
        onRefresh: () => kp.loadTemplateKegiatan(),
        child: kp.templateList.isEmpty
            ? _buildEmpty(context)
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                itemCount: kp.templateList.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (ctx, i) => _buildCard(ctx, kp.templateList[i]),
              ),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(color: AppColors.primarySurface, shape: BoxShape.circle),
            child: const Icon(Icons.event_note_rounded, size: 40, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          Text('Belum ada kegiatan', style: GoogleFonts.sora(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          Text('Tambah kegiatan SKKM untuk semua mahasiswa', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textSecondary)),
          const SizedBox(height: 24),
          TextButton.icon(
            onPressed: () => _showTambahKegiatanSheet(context),
            icon: const Icon(Icons.add_rounded),
            label: Text('Tambah Kegiatan', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(BuildContext context, TemplateKegiatanModel t) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: AppColors.primarySurface, borderRadius: BorderRadius.circular(6)),
                      child: Text(t.kategori, style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary)),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(color: AppColors.accentGold.withOpacity(0.12), borderRadius: BorderRadius.circular(20)),
                      child: Text('+${t.poin} poin', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.accentGold)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(t.namaKegiatan, style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                const SizedBox(height: 4),
                Text(t.deskripsi, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _chip(Icons.leaderboard_rounded, t.tingkat, AppColors.accentPurple),
                    _chip(Icons.person_rounded, t.peran, AppColors.accent),
                    _chip(Icons.business_rounded, t.penyelenggara, AppColors.textSecondary),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded, size: 12, color: AppColors.textTertiary),
                    const SizedBox(width: 4),
                    Text(
                      '${DateFormat('dd MMM yyyy', 'id_ID').format(t.tanggalMulai)} - ${DateFormat('dd MMM yyyy', 'id_ID').format(t.tanggalSelesai)}',
                      style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textTertiary),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Row(
              children: [
                const Icon(Icons.broadcast_on_personal_rounded, size: 14, color: AppColors.accentGreen),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Tersebar ke semua mahasiswa terdaftar',
                    style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.accentGreen),
                  ),
                ),
                GestureDetector(
                  onTap: () => _confirmDelete(context, t),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.accentRed.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.accentRed),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(6)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 4),
          Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: color)),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, TemplateKegiatanModel t) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Hapus Kegiatan', style: GoogleFonts.sora(fontWeight: FontWeight.w700)),
        content: Text('Kegiatan "${t.namaKegiatan}" akan dihapus. Ini tidak akan menghapus pengajuan yang sudah ada.', style: GoogleFonts.plusJakartaSans(fontSize: 14)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentRed, minimumSize: const Size(80, 40)),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      await context.read<KegiatanProvider>().deleteTemplateKegiatan(t.id);
    }
  }

  Future<void> _showTambahKegiatanSheet(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _TambahKegiatanAdminSheet(),
    );
  }
}

// ==================== Sheet untuk tambah kegiatan admin ====================
class _TambahKegiatanAdminSheet extends StatefulWidget {
  const _TambahKegiatanAdminSheet();

  @override
  State<_TambahKegiatanAdminSheet> createState() => __TambahKegiatanAdminSheetState();
}

class __TambahKegiatanAdminSheetState extends State<_TambahKegiatanAdminSheet> {
  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _deskCtrl = TextEditingController();
  final _penyelCtrl = TextEditingController();
  final _lokasiCtrl = TextEditingController();
  String _kategori = 'Seminar/Webinar';
  String _tingkat = 'Nasional';
  String _peran = 'Peserta';
  DateTime _tanggalMulai = DateTime.now();
  DateTime _tanggalSelesai = DateTime.now().add(const Duration(days: 1));
  bool _isLoading = false;

  final _kategoriList = AppConstants.pointCategories.keys.toList();
  final _tingkatList = ['Lokal/Universitas', 'Regional', 'Nasional', 'Internasional'];
  final _peranList = ['Peserta', 'Panitia/Anggota', 'Wakil Ketua', 'Ketua/Pimpinan', 'Juara 1', 'Juara 2', 'Juara 3'];

  @override
  void dispose() {
    _namaCtrl.dispose();
    _deskCtrl.dispose();
    _penyelCtrl.dispose();
    _lokasiCtrl.dispose();
    super.dispose();
  }

  int get _estimasiPoin => context.read<KegiatanProvider>().hitungPoin(_kategori, _tingkat, _peran);

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final auth = context.read<AuthProvider>();
    final success = await context.read<KegiatanProvider>().tambahTemplateKegiatan(
      namaKegiatan: _namaCtrl.text.trim(),
      kategori: _kategori,
      deskripsi: _deskCtrl.text.trim(),
      tingkat: _tingkat,
      peran: _peran,
      tanggalMulai: _tanggalMulai,
      tanggalSelesai: _tanggalSelesai,
      penyelenggara: _penyelCtrl.text.trim(),
      lokasi: _lokasiCtrl.text.trim(),
      createdBy: auth.currentUser?.id ?? '',
    );
    setState(() => _isLoading = false);
    if (mounted) Navigator.pop(context);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(success ? '✅ Kegiatan berhasil ditambahkan dan tersebar ke semua mahasiswa!' : '❌ Gagal menambahkan kegiatan'),
        backgroundColor: success ? AppColors.accentGreen : AppColors.accentRed,
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  Future<void> _pickDate(bool isMulai) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isMulai ? _tanggalMulai : _tanggalSelesai,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(colorScheme: const ColorScheme.light(primary: AppColors.primary)),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        if (isMulai) {
          _tanggalMulai = picked;
          if (_tanggalSelesai.isBefore(_tanggalMulai)) _tanggalSelesai = _tanggalMulai;
        } else {
          _tanggalSelesai = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text('Tambah Kegiatan SKKM', style: GoogleFonts.sora(fontSize: 18, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.accentGold.withOpacity(0.12), borderRadius: BorderRadius.circular(20)),
                    child: Text('+$_estimasiPoin poin', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.accentGold)),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text('Kegiatan akan tersebar ke semua mahasiswa', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary)),
              const SizedBox(height: 20),
              _label('Nama Kegiatan'),
              TextFormField(
                controller: _namaCtrl,
                decoration: const InputDecoration(hintText: 'Contoh: Seminar Teknologi AI 2025'),
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('Kategori'),
                        DropdownButtonFormField<String>(
                          value: _kategori,
                          isExpanded: true,
                          decoration: const InputDecoration(),
                          items: _kategoriList.map((k) => DropdownMenuItem(value: k, child: Text(k, style: GoogleFonts.plusJakartaSans(fontSize: 13)))).toList(),
                          onChanged: (v) => setState(() => _kategori = v!),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('Tingkat'),
                        DropdownButtonFormField<String>(
                          value: _tingkat,
                          isExpanded: true,
                          decoration: const InputDecoration(),
                          items: _tingkatList.map((t) => DropdownMenuItem(value: t, child: Text(t, style: GoogleFonts.plusJakartaSans(fontSize: 13)))).toList(),
                          onChanged: (v) => setState(() => _tingkat = v!),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _label('Peran Mahasiswa'),
              DropdownButtonFormField<String>(
                value: _peran,
                isExpanded: true,
                decoration: const InputDecoration(),
                items: _peranList.map((p) => DropdownMenuItem(value: p, child: Text(p, style: GoogleFonts.plusJakartaSans(fontSize: 13)))).toList(),
                onChanged: (v) => setState(() => _peran = v!),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('Tanggal Mulai'),
                        GestureDetector(
                          onTap: () => _pickDate(true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceAlt,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_today_rounded, size: 16, color: AppColors.textTertiary),
                                const SizedBox(width: 8),
                                Text(DateFormat('dd/MM/yyyy').format(_tanggalMulai), style: GoogleFonts.plusJakartaSans(fontSize: 13)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('Tanggal Selesai'),
                        GestureDetector(
                          onTap: () => _pickDate(false),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceAlt,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_today_rounded, size: 16, color: AppColors.textTertiary),
                                const SizedBox(width: 8),
                                Text(DateFormat('dd/MM/yyyy').format(_tanggalSelesai), style: GoogleFonts.plusJakartaSans(fontSize: 13)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _label('Penyelenggara'),
              TextFormField(
                controller: _penyelCtrl,
                decoration: const InputDecoration(hintText: 'Contoh: ITB STIKOM BALI'),
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 14),
              _label('Lokasi'),
              TextFormField(
                controller: _lokasiCtrl,
                decoration: const InputDecoration(hintText: 'Contoh: Gedung A Kampus ITB STIKOM BALI'),
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 14),
              _label('Deskripsi'),
              TextFormField(
                controller: _deskCtrl,
                maxLines: 3,
                decoration: const InputDecoration(hintText: 'Deskripsi singkat kegiatan...'),
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  child: _isLoading
                      ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                      : Text('Simpan & Sebar ke Mahasiswa', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
    );
  }
}
