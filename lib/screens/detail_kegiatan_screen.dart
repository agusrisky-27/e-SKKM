import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/kegiatan_provider.dart';
import '../utils/constants.dart';
import '../widgets/shared_widgets.dart';
import 'tambah_kegiatan_screen.dart';

class DetailKegiatanScreen extends StatelessWidget {
  final KegiatanModel kegiatan;

  const DetailKegiatanScreen({super.key, required this.kegiatan});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 160,
            floating: false,
            pinned: true,
            backgroundColor: AppColors.primary,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded,
                  color: Colors.white, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              if (kegiatan.status == StatusKegiatan.draft ||
                  kegiatan.status == StatusKegiatan.ditolak)
                IconButton(
                  icon: const Icon(Icons.edit_rounded, color: Colors.white),
                  onPressed: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          TambahKegiatanScreen(kegiatan: kegiatan),
                    ),
                  ),
                ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              titlePadding:
                  const EdgeInsets.fromLTRB(16, 0, 16, 16),
              title: Text(
                kegiatan.namaKegiatan,
                style: GoogleFonts.sora(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF0F172A), Color(0xFF1A56DB)],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status + Poin
                  Row(
                    children: [
                      StatusBadge(status: kegiatan.status),
                      const SizedBox(width: 8),
                      PoinBadge(poin: kegiatan.poin, large: true),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Detail info cards
                  _buildInfoGrid(),
                  const SizedBox(height: 20),
                  // Deskripsi
                  _buildSection(
                    title: 'Deskripsi Kegiatan',
                    icon: Icons.description_rounded,
                    child: Text(
                      kegiatan.deskripsi,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                        height: 1.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Sertifikat
                  _buildSection(
                    title: 'Sertifikat',
                    icon: Icons.workspace_premium_rounded,
                    child: kegiatan.sertifikatPath != null
                        ? _buildSertifikatCard()
                        : _buildNoSertifikat(context),
                  ),
                  // Catatan verifikator
                  if (kegiatan.catatanVerifikator != null &&
                      kegiatan.catatanVerifikator!.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _buildSection(
                      title: 'Catatan Verifikator',
                      icon: Icons.rate_review_rounded,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: kegiatan.status == StatusKegiatan.ditolak
                              ? const Color(0xFFFEE2E2)
                              : AppColors.primarySurface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: kegiatan.status == StatusKegiatan.ditolak
                                ? const Color(0xFFFCA5A5)
                                : AppColors.primaryBorder,
                          ),
                        ),
                        child: Text(
                          kegiatan.catatanVerifikator!,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            color: kegiatan.status == StatusKegiatan.ditolak
                                ? AppColors.accentRed
                                : AppColors.primary,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  // Submit button if draft
                  if (kegiatan.status == StatusKegiatan.draft) ...[
                    AppButton(
                      label: 'Ajukan untuk Verifikasi',
                      icon: Icons.send_rounded,
                      onPressed: () =>
                          _submitKegiatan(context),
                    ),
                    const SizedBox(height: 12),
                  ],
                  // Timeline
                  _buildTimeline(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoGrid() {
    final items = [
      {
        'label': 'Kategori',
        'value': kegiatan.kategori,
        'icon': Icons.category_rounded
      },
      {
        'label': 'Tingkat',
        'value': kegiatan.tingkat,
        'icon': Icons.public_rounded
      },
      {
        'label': 'Peran',
        'value': kegiatan.peran,
        'icon': Icons.person_pin_rounded
      },
      {
        'label': 'Penyelenggara',
        'value': kegiatan.penyelenggara,
        'icon': Icons.business_rounded
      },
      {
        'label': 'Lokasi',
        'value': kegiatan.lokasi,
        'icon': Icons.location_on_rounded
      },
      {
        'label': 'Tanggal',
        'value':
            '${DateFormat('dd MMM yyyy').format(kegiatan.tanggalMulai)} - ${DateFormat('dd MMM yyyy').format(kegiatan.tanggalSelesai)}',
        'icon': Icons.calendar_today_rounded
      },
    ];

    return Column(
      children: items
          .map((item) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primarySurface,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(item['icon'] as IconData,
                          size: 16, color: AppColors.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['label'] as String,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              color: AppColors.textTertiary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            item['value'] as String,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ))
          .toList(),
    );
  }

  Widget _buildSection(
      {required String title,
      required IconData icon,
      required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(
              title,
              style: GoogleFonts.sora(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        child,
      ],
    );
  }

  Widget _buildSertifikatCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primaryBorder),
      ),
      child: Row(
        children: [
          const Icon(Icons.picture_as_pdf_rounded,
              color: AppColors.accentRed, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kegiatan.sertifikatNama ?? 'Sertifikat',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Sertifikat telah diunggah',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.check_circle_rounded,
              color: AppColors.accentGreen, size: 20),
        ],
      ),
    );
  }

  Widget _buildNoSertifikat(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: AppColors.border, style: BorderStyle.solid),
      ),
      child: Row(
        children: [
          const Icon(Icons.upload_file_rounded,
              color: AppColors.textTertiary, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Belum ada sertifikat diunggah',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: AppColors.textTertiary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Riwayat Status',
          style: GoogleFonts.sora(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        _buildTimelineItem(
          'Kegiatan dibuat',
          DateFormat('dd MMM yyyy, HH:mm').format(kegiatan.createdAt),
          Icons.add_circle_rounded,
          AppColors.primary,
          true,
        ),
        if (kegiatan.status != StatusKegiatan.draft)
          _buildTimelineItem(
            'Diajukan untuk verifikasi',
            DateFormat('dd MMM yyyy').format(kegiatan.updatedAt),
            Icons.send_rounded,
            AppColors.accentGold,
            kegiatan.status != StatusKegiatan.pending,
          ),
        if (kegiatan.status == StatusKegiatan.disetujui)
          _buildTimelineItem(
            'Kegiatan disetujui',
            kegiatan.tanggalVerifikasi != null
                ? DateFormat('dd MMM yyyy, HH:mm')
                    .format(kegiatan.tanggalVerifikasi!)
                : '-',
            Icons.check_circle_rounded,
            AppColors.accentGreen,
            false,
          ),
        if (kegiatan.status == StatusKegiatan.ditolak)
          _buildTimelineItem(
            'Kegiatan ditolak',
            kegiatan.tanggalVerifikasi != null
                ? DateFormat('dd MMM yyyy, HH:mm')
                    .format(kegiatan.tanggalVerifikasi!)
                : '-',
            Icons.cancel_rounded,
            AppColors.accentRed,
            false,
          ),
      ],
    );
  }

  Widget _buildTimelineItem(String title, String time, IconData icon,
      Color color, bool hasLine) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 16, color: color),
            ),
            if (hasLine)
              Container(
                width: 2,
                height: 28,
                color: AppColors.border,
                margin: const EdgeInsets.symmetric(vertical: 4),
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  time,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: AppColors.textTertiary,
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _submitKegiatan(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Ajukan Kegiatan',
            style: GoogleFonts.sora(fontWeight: FontWeight.w700)),
        content: Text(
          'Pastikan semua data sudah benar sebelum mengajukan. Data yang sudah diajukan tidak dapat diubah.',
          style: GoogleFonts.plusJakartaSans(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Batal',
                style: GoogleFonts.plusJakartaSans(
                    color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Ajukan',
                style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600, color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      final success = await context
          .read<KegiatanProvider>()
          .submitKegiatan(kegiatan);
      if (context.mounted) {
        if (success) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:
                  const Text('Kegiatan berhasil diajukan untuk verifikasi!'),
              backgroundColor: AppColors.accentGreen,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
      }
    }
  }
}
