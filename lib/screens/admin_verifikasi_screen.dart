import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../providers/kegiatan_provider.dart';
import '../providers/pengumuman_provider.dart';
import '../services/database_service.dart';
import '../utils/constants.dart';

class AdminVerifikasiScreen extends StatefulWidget {
  const AdminVerifikasiScreen({super.key});

  @override
  State<AdminVerifikasiScreen> createState() => _AdminVerifikasiScreenState();
}

class _AdminVerifikasiScreenState extends State<AdminVerifikasiScreen> {
  final DatabaseService _db = DatabaseService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<KegiatanProvider>().loadPendingKegiatan();
    });
  }

  Future<Map<String, String>> _getMahasiswaNames(List<KegiatanModel> list) async {
    final Map<String, String> names = {};
    for (final k in list) {
      if (!names.containsKey(k.userId)) {
        final user = await _db.getUserById(k.userId);
        names[k.userId] = user?.nama ?? 'Mahasiswa';
      }
    }
    return names;
  }

  @override
  Widget build(BuildContext context) {
    final kp = context.watch<KegiatanProvider>();
    final pendingList = kp.pendingList;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        automaticallyImplyLeading: false,
        title: Text('Verifikasi SKKM', style: GoogleFonts.sora(fontSize: 18, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => context.read<KegiatanProvider>().loadPendingKegiatan(),
          ),
        ],
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<KegiatanProvider>().loadPendingKegiatan(),
        child: Column(
          children: [
            // Stats header
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  _buildStatBox('${pendingList.length}', 'Menunggu', AppColors.accentGold, Icons.access_time_rounded),
                  const SizedBox(width: 12),
                  _buildStatBox('Aktif', 'Status Admin', AppColors.primary, Icons.verified_rounded),
                ],
              ),
            ),
            Expanded(
              child: kp.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : pendingList.isEmpty
                      ? _buildEmptyState()
                      : FutureBuilder<Map<String, String>>(
                          future: _getMahasiswaNames(pendingList),
                          builder: (context, snapshot) {
                            final names = snapshot.data ?? {};
                            return ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: pendingList.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 12),
                              itemBuilder: (context, i) => _buildVerifikasiCard(context, pendingList[i], names[pendingList[i].userId] ?? 'Mahasiswa'),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatBox(String value, String label, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: GoogleFonts.sora(fontSize: 18, fontWeight: FontWeight.w700, color: color)),
                Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(color: AppColors.accentGreen.withOpacity(0.1), shape: BoxShape.circle),
            child: const Icon(Icons.check_circle_rounded, size: 40, color: AppColors.accentGreen),
          ),
          const SizedBox(height: 16),
          Text('Semua sudah diverifikasi!', style: GoogleFonts.sora(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          Text('Tidak ada pengajuan yang perlu diverifikasi saat ini', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textSecondary), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildVerifikasiCard(BuildContext context, KegiatanModel kegiatan, String namaMahasiswa) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.accentGold.withOpacity(0.3)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(color: AppColors.primarySurface, borderRadius: BorderRadius.circular(10)),
                      child: Center(
                        child: Text(
                          namaMahasiswa.isNotEmpty ? namaMahasiswa[0] : 'M',
                          style: GoogleFonts.sora(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(namaMahasiswa, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                          Text(
                            'Diajukan ${DateFormat('dd MMM yyyy', 'id_ID').format(kegiatan.updatedAt)}',
                            style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textTertiary),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.accentGold.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                      child: Text('+${kegiatan.poin} poin', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.accentGold)),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(height: 1, color: AppColors.divider),
                const SizedBox(height: 14),
                // Kegiatan info
                Text(kegiatan.namaKegiatan, style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _chip(kegiatan.kategori, AppColors.primary),
                    _chip(kegiatan.tingkat, AppColors.accentPurple),
                    _chip(kegiatan.peran, AppColors.accent),
                  ],
                ),
                const SizedBox(height: 10),
                _infoRow(Icons.business_rounded, kegiatan.penyelenggara),
                const SizedBox(height: 4),
                _infoRow(Icons.location_on_rounded, kegiatan.lokasi),
                const SizedBox(height: 4),
                _infoRow(
                  Icons.calendar_today_rounded,
                  '${DateFormat('dd MMM yyyy', 'id_ID').format(kegiatan.tanggalMulai)} - ${DateFormat('dd MMM yyyy', 'id_ID').format(kegiatan.tanggalSelesai)}',
                ),
                if (kegiatan.deskripsi.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(kegiatan.deskripsi, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary), maxLines: 3, overflow: TextOverflow.ellipsis),
                ],
                if (kegiatan.sertifikatNama != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.accentGreen.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.accentGreen.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.picture_as_pdf_rounded, color: AppColors.accentGreen, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(kegiatan.sertifikatNama!, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.accentGreen), overflow: TextOverflow.ellipsis),
                        ),
                        Text('Sertifikat', style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.accentGreen, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Action buttons
          Container(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showVerifikasiDialog(context, kegiatan, false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.accentRed,
                      side: const BorderSide(color: AppColors.accentRed),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      minimumSize: const Size(0, 42),
                    ),
                    icon: const Icon(Icons.close_rounded, size: 16),
                    label: Text('Tolak', style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: () => _showVerifikasiDialog(context, kegiatan, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      minimumSize: const Size(0, 42),
                    ),
                    icon: const Icon(Icons.check_rounded, size: 16),
                    label: Text('Setujui', style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
      child: Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w500, color: color)),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 13, color: AppColors.textTertiary),
        const SizedBox(width: 6),
        Expanded(child: Text(text, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary), overflow: TextOverflow.ellipsis)),
      ],
    );
  }

  Future<void> _showVerifikasiDialog(BuildContext context, KegiatanModel kegiatan, bool approve) async {
    final catatanCtrl = TextEditingController(text: approve ? 'Kegiatan disetujui.' : '');
    bool isLoading = false;

    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 20),
              Row(
                children: [
                  Icon(approve ? Icons.check_circle_rounded : Icons.cancel_rounded, color: approve ? AppColors.accentGreen : AppColors.accentRed, size: 24),
                  const SizedBox(width: 10),
                  Text(approve ? 'Setujui Kegiatan' : 'Tolak Kegiatan', style: GoogleFonts.sora(fontSize: 18, fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 6),
              Text(kegiatan.namaKegiatan, style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textSecondary)),
              if (approve) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: AppColors.accentGreen.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    children: [
                      const Icon(Icons.stars_rounded, color: AppColors.accentGreen),
                      const SizedBox(width: 8),
                      Text('+${kegiatan.poin} poin akan ditambahkan ke akun mahasiswa', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.accentGreen, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              TextField(
                controller: catatanCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: approve ? 'Catatan (opsional)' : 'Alasan penolakan *',
                  hintText: approve ? 'Tambahkan catatan jika diperlukan...' : 'Tuliskan alasan penolakan...',
                  filled: true,
                  fillColor: AppColors.surfaceAlt,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      child: Text('Batal', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: isLoading
                          ? null
                          : () async {
                              if (!approve && catatanCtrl.text.trim().isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Alasan penolakan harus diisi'), backgroundColor: AppColors.accentRed, behavior: SnackBarBehavior.floating));
                                return;
                              }
                              setModalState(() => isLoading = true);
                              final auth = context.read<AuthProvider>();
                              final success = await context.read<KegiatanProvider>().verifikasiKegiatan(
                                kegiatanId: kegiatan.id,
                                status: approve ? 'disetujui' : 'ditolak',
                                catatan: catatanCtrl.text.trim(),
                                verifikatorId: auth.currentUser?.id ?? '',
                              );
                              if (success) {
                                await context.read<PengumumanProvider>().sendNotifikasiVerifikasi(
                                  userId: kegiatan.userId,
                                  namaKegiatan: kegiatan.namaKegiatan,
                                  status: approve ? 'disetujui' : 'ditolak',
                                  catatan: catatanCtrl.text.trim(),
                                );
                              }
                              setModalState(() => isLoading = false);
                              if (ctx.mounted) Navigator.pop(ctx);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                  content: Text(success ? (approve ? 'Kegiatan disetujui! Poin telah ditambahkan.' : 'Kegiatan ditolak.') : 'Gagal memproses verifikasi'),
                                  backgroundColor: success ? (approve ? AppColors.accentGreen : AppColors.accentOrange) : AppColors.accentRed,
                                  behavior: SnackBarBehavior.floating,
                                ));
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: approve ? AppColors.accentGreen : AppColors.accentRed,
                        minimumSize: const Size(0, 48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: isLoading
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : Text(approve ? 'Setujui' : 'Tolak', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
