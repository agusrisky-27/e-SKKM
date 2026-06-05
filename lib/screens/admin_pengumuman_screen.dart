import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../providers/pengumuman_provider.dart';
import '../utils/constants.dart';

class AdminPengumumanScreen extends StatefulWidget {
  const AdminPengumumanScreen({super.key});

  @override
  State<AdminPengumumanScreen> createState() => _AdminPengumumanScreenState();
}

class _AdminPengumumanScreenState extends State<AdminPengumumanScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PengumumanProvider>().loadPengumuman();
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<PengumumanProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        automaticallyImplyLeading: false,
        title: Text('Pengumuman', style: GoogleFonts.sora(fontSize: 18, fontWeight: FontWeight.w700)),
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showBuatPengumumanSheet(context),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text('Buat Pengumuman', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600)),
      ),
      body: RefreshIndicator(
        onRefresh: () => prov.loadPengumuman(),
        child: prov.isLoading
            ? const Center(child: CircularProgressIndicator())
            : prov.pengumumanList.isEmpty
                ? _buildEmpty(context)
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                    itemCount: prov.pengumumanList.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (ctx, i) => _buildCard(ctx, prov.pengumumanList[i]),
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
            child: const Icon(Icons.campaign_outlined, size: 40, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          Text('Belum ada pengumuman', style: GoogleFonts.sora(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          Text('Buat pengumuman untuk semua mahasiswa', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildCard(BuildContext context, PengumumanModel p) {
    Color catColor;
    IconData catIcon;
    switch (p.kategori) {
      case 'Penting':
        catColor = AppColors.accentRed;
        catIcon = Icons.priority_high_rounded;
        break;
      case 'Kegiatan':
        catColor = AppColors.primary;
        catIcon = Icons.event_rounded;
        break;
      case 'Informasi':
        catColor = AppColors.accentGreen;
        catIcon = Icons.info_rounded;
        break;
      default:
        catColor = AppColors.accentGold;
        catIcon = Icons.campaign_rounded;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.isPenting ? AppColors.accentRed.withOpacity(0.3) : AppColors.border),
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
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(color: catColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                      child: Icon(catIcon, color: catColor, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(color: catColor.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                                child: Text(p.kategori, style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w600, color: catColor)),
                              ),
                              if (p.isPenting) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(color: AppColors.accentRed, borderRadius: BorderRadius.circular(6)),
                                  child: Text('PENTING', style: GoogleFonts.plusJakartaSans(fontSize: 9, fontWeight: FontWeight.w700, color: Colors.white)),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(p.createdAt), style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textTertiary)),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _confirmDelete(context, p),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: AppColors.accentRed.withOpacity(0.08), borderRadius: BorderRadius.circular(8)),
                        child: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.accentRed),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(p.judul, style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                const SizedBox(height: 6),
                Text(p.konten, style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textSecondary, height: 1.5), maxLines: 3, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                const Icon(Icons.broadcast_on_personal_rounded, size: 13, color: AppColors.accentGreen),
                const SizedBox(width: 5),
                Text('Terkirim ke semua mahasiswa', style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.accentGreen)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, PengumumanModel p) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Hapus Pengumuman', style: GoogleFonts.sora(fontWeight: FontWeight.w700)),
        content: Text('Pengumuman "${p.judul}" akan dihapus permanen.', style: GoogleFonts.plusJakartaSans(fontSize: 14)),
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
      await context.read<PengumumanProvider>().hapusPengumuman(p.id);
    }
  }

  Future<void> _showBuatPengumumanSheet(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _BuatPengumumanSheet(),
    );
  }
}

class _BuatPengumumanSheet extends StatefulWidget {
  const _BuatPengumumanSheet();

  @override
  State<_BuatPengumumanSheet> createState() => __BuatPengumumanSheetState();
}

class __BuatPengumumanSheetState extends State<_BuatPengumumanSheet> {
  final _formKey = GlobalKey<FormState>();
  final _judulCtrl = TextEditingController();
  final _kontenCtrl = TextEditingController();
  String _kategori = 'Pengumuman';
  bool _isPenting = false;
  bool _isLoading = false;

  final _kategoriList = ['Pengumuman', 'Kegiatan', 'Informasi', 'Penting'];

  @override
  void dispose() {
    _judulCtrl.dispose();
    _kontenCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final auth = context.read<AuthProvider>();
    final success = await context.read<PengumumanProvider>().buatPengumuman(
      judul: _judulCtrl.text.trim(),
      konten: _kontenCtrl.text.trim(),
      kategori: _kategori,
      penulis: auth.currentUser?.nama ?? 'Admin',
      isPenting: _isPenting,
    );
    setState(() => _isLoading = false);
    if (mounted) Navigator.pop(context);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(success ? '✅ Pengumuman berhasil dikirim ke semua mahasiswa!' : '❌ Gagal membuat pengumuman'),
        backgroundColor: success ? AppColors.accentGreen : AppColors.accentRed,
        behavior: SnackBarBehavior.floating,
      ));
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
              Text('Buat Pengumuman', style: GoogleFonts.sora(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text('Akan terkirim notifikasi ke semua mahasiswa', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary)),
              const SizedBox(height: 20),
              _label('Kategori'),
              DropdownButtonFormField<String>(
                value: _kategori,
                isExpanded: true,
                decoration: const InputDecoration(),
                items: _kategoriList.map((k) => DropdownMenuItem(value: k, child: Text(k, style: GoogleFonts.plusJakartaSans(fontSize: 14)))).toList(),
                onChanged: (v) => setState(() => _kategori = v!),
              ),
              const SizedBox(height: 14),
              _label('Judul Pengumuman'),
              TextFormField(
                controller: _judulCtrl,
                decoration: const InputDecoration(hintText: 'Contoh: Jadwal Pengumpulan SKKM Semester Ganjil'),
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 14),
              _label('Isi Pengumuman'),
              TextFormField(
                controller: _kontenCtrl,
                maxLines: 6,
                decoration: const InputDecoration(
                  hintText: 'Tulis isi pengumuman di sini...',
                  alignLabelWithHint: true,
                ),
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Switch(
                    value: _isPenting,
                    onChanged: (v) => setState(() => _isPenting = v),
                    activeColor: AppColors.accentRed,
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Tandai sebagai Penting', style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                      Text('Akan ditampilkan dengan highlight merah', style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textTertiary)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _submit,
                  icon: _isLoading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.send_rounded, size: 18),
                  label: Text('Kirim Pengumuman', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600)),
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
