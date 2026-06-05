import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../utils/constants.dart';

class PengumumanDetailScreen extends StatelessWidget {
  final PengumumanModel pengumuman;
  const PengumumanDetailScreen({super.key, required this.pengumuman});

  @override
  Widget build(BuildContext context) {
    Color catColor;
    switch (pengumuman.kategori) {
      case 'Penting': catColor = AppColors.accentRed; break;
      case 'Kegiatan': catColor = AppColors.primary; break;
      case 'Informasi': catColor = AppColors.accentGreen; break;
      default: catColor = AppColors.accentGold;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        title: Text('Detail Pengumuman', style: GoogleFonts.sora(fontSize: 18, fontWeight: FontWeight.w700)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category badge
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: catColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: catColor.withOpacity(0.3)),
                  ),
                  child: Text(pengumuman.kategori, style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600, color: catColor)),
                ),
                if (pengumuman.isPenting) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.accentRed, borderRadius: BorderRadius.circular(20)),
                    child: Text('PENTING', style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white)),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            Text(
              pengumuman.judul,
              style: GoogleFonts.sora(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.person_rounded, size: 14, color: AppColors.textTertiary),
                const SizedBox(width: 4),
                Text(pengumuman.penulis, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary)),
                const SizedBox(width: 16),
                Icon(Icons.calendar_today_rounded, size: 14, color: AppColors.textTertiary),
                const SizedBox(width: 4),
                Text(
                  DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(pengumuman.createdAt),
                  style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(height: 1, color: AppColors.border),
            const SizedBox(height: 20),
            Text(
              pengumuman.konten,
              style: GoogleFonts.plusJakartaSans(fontSize: 15, color: AppColors.textPrimary, height: 1.7),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
