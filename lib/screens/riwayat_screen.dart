import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../providers/kegiatan_provider.dart';
import '../utils/constants.dart';
import '../widgets/shared_widgets.dart';

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  int _touchedIndex = -1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<AuthProvider>().currentUser;
      if (user != null) {
        context.read<KegiatanProvider>().loadKegiatan(user.id);
      }
    });
  }

  static const List<Color> _chartColors = [
    Color(0xFF1A56DB),
    Color(0xFF0EA5E9),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
    Color(0xFFF97316),
    Color(0xFF8B5CF6),
    Color(0xFFEF4444),
    Color(0xFF06B6D4),
  ];

  @override
  Widget build(BuildContext context) {
    final kegiatanProv = context.watch<KegiatanProvider>();
    final user = context.watch<AuthProvider>().currentUser;
    final totalPoin = kegiatanProv.totalPoinDisetujui;
    final minPoin = AppConstants.minPointRequired;
    final progress = (totalPoin / minPoin).clamp(0.0, 1.0);
    final poinByKategori = kegiatanProv.getPoinByKategoriMap();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        title: Text(
          'Riwayat & Statistik Poin',
          style: GoogleFonts.sora(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          if (user != null) {
            await context.read<KegiatanProvider>().loadKegiatan(user.id);
          }
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Main poin card
              _buildMainPoinCard(totalPoin, minPoin, progress),
              const SizedBox(height: 20),
              // Summary stats
              _buildSummaryStats(kegiatanProv),
              const SizedBox(height: 20),
              // Chart
              if (poinByKategori.isNotEmpty) ...[
                Text(
                  'Distribusi Poin per Kategori',
                  style: GoogleFonts.sora(
                      fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                _buildPieChart(poinByKategori),
                const SizedBox(height: 20),
              ],
              // Kegiatan riwayat
              Text(
                'Riwayat Kegiatan Disetujui',
                style: GoogleFonts.sora(
                    fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              if (kegiatanProv.disetujuiList.isEmpty)
                EmptyState(
                  title: 'Belum ada kegiatan disetujui',
                  subtitle:
                      'Ajukan kegiatan dan tunggu verifikasi untuk mendapatkan poin',
                  icon: Icons.history_rounded,
                )
              else
                ...kegiatanProv.disetujuiList
                    .map((k) => _buildRiwayatItem(k)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainPoinCard(int totalPoin, int minPoin, double progress) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F172A), Color(0xFF1A56DB)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Poin SKKM',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$totalPoin',
                    style: GoogleFonts.sora(
                      fontSize: 48,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1,
                    ),
                  ),
                  Text(
                    'dari $minPoin poin yang dibutuhkan',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
              CircularPercentIndicator(
                radius: 48,
                lineWidth: 8,
                percent: progress,
                center: Text(
                  '${(progress * 100).toInt()}%',
                  style: GoogleFonts.sora(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                progressColor: const Color(0xFF34D399),
                backgroundColor: Colors.white.withOpacity(0.15),
                circularStrokeCap: CircularStrokeCap.round,
                animation: true,
                animationDuration: 1200,
              ),
            ],
          ),
          const SizedBox(height: 20),
          LinearPercentIndicator(
            lineHeight: 8,
            percent: progress,
            backgroundColor: Colors.white.withOpacity(0.2),
            linearGradient: const LinearGradient(
              colors: [Color(0xFF34D399), Color(0xFF059669)],
            ),
            barRadius: const Radius.circular(4),
            padding: EdgeInsets.zero,
            animation: true,
            animationDuration: 1200,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                totalPoin >= minPoin
                    ? '✅ Syarat SKKM terpenuhi!'
                    : 'Kurang ${minPoin - totalPoin} poin lagi',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: totalPoin >= minPoin
                      ? const Color(0xFF34D399)
                      : Colors.white.withOpacity(0.7),
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'Target: $minPoin poin',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: Colors.white.withOpacity(0.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryStats(KegiatanProvider kp) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.6,
      children: [
        InfoCard(
          label: 'Kegiatan Disetujui',
          value: '${kp.disetujuiList.length}',
          icon: Icons.check_circle_rounded,
          color: AppColors.accentGreen,
        ),
        InfoCard(
          label: 'Menunggu Verifikasi',
          value: '${kp.pendingUserList.length}',
          icon: Icons.access_time_rounded,
          color: AppColors.accentGold,
        ),
        InfoCard(
          label: 'Kegiatan Ditolak',
          value: '${kp.ditolakList.length}',
          icon: Icons.cancel_rounded,
          color: AppColors.accentRed,
        ),
        InfoCard(
          label: 'Total Kegiatan',
          value: '${kp.kegiatanList.length}',
          icon: Icons.event_rounded,
          color: AppColors.primary,
        ),
      ],
    );
  }

  Widget _buildPieChart(Map<String, int> poinByKategori) {
    final entries = poinByKategori.entries.toList();
    final total = entries.fold(0, (sum, e) => sum + e.value);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                pieTouchData: PieTouchData(
                  touchCallback: (event, pieTouchResponse) {
                    setState(() {
                      if (!event.isInterestedForInteractions ||
                          pieTouchResponse == null ||
                          pieTouchResponse.touchedSection == null) {
                        _touchedIndex = -1;
                        return;
                      }
                      _touchedIndex = pieTouchResponse
                          .touchedSection!.touchedSectionIndex;
                    });
                  },
                ),
                sections: List.generate(entries.length, (i) {
                  final isTouched = i == _touchedIndex;
                  final radius = isTouched ? 90.0 : 80.0;
                  final pct = (entries[i].value / total * 100).toInt();
                  return PieChartSectionData(
                    color: _chartColors[i % _chartColors.length],
                    value: entries[i].value.toDouble(),
                    title: '$pct%',
                    radius: radius,
                    titleStyle: GoogleFonts.plusJakartaSans(
                      fontSize: isTouched ? 14 : 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  );
                }),
                centerSpaceRadius: 40,
                sectionsSpace: 2,
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Legend
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: List.generate(entries.length, (i) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: _chartColors[i % _chartColors.length],
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${entries[i].key} (${entries[i].value})',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildRiwayatItem(KegiatanModel kegiatan) {
    return Container(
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
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                '+${kegiatan.poin}',
                style: GoogleFonts.sora(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kegiatan.namaKegiatan,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${kegiatan.kategori} · ${kegiatan.tingkat}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '+${kegiatan.poin} poin',
                style: GoogleFonts.sora(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.accentGreen,
                ),
              ),
              Text(
                kegiatan.tanggalVerifikasi != null
                    ? DateFormat('dd/MM/yy')
                        .format(kegiatan.tanggalVerifikasi!)
                    : '-',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
