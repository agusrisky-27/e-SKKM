import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../providers/kegiatan_provider.dart';
import '../providers/pengumuman_provider.dart';
import '../utils/constants.dart';
import '../widgets/shared_widgets.dart';
import 'tambah_kegiatan_screen.dart';

class SertifikatScreen extends StatefulWidget {
  const SertifikatScreen({super.key});

  @override
  State<SertifikatScreen> createState() => _SertifikatScreenState();
}

class _SertifikatScreenState extends State<SertifikatScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    final user = context.read<AuthProvider>().currentUser;
    if (user != null) {
      // loadKegiatan otomatis sync template baru dari admin
      await context.read<KegiatanProvider>().loadKegiatan(user.id);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final kp = context.watch<KegiatanProvider>();
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        automaticallyImplyLeading: false,
        title: Text('Sertifikat & Upload', style: GoogleFonts.sora(fontSize: 18, fontWeight: FontWeight.w700)),
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textTertiary,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelStyle: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600),
          tabs: [
            Tab(text: 'Kegiatan SKKM (${kp.kegiatanList.length})'),
            Tab(text: 'Upload Baru'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildKegiatanTab(kp, user),
          _buildUploadTab(context, user),
        ],
      ),
    );
  }

  Widget _buildKegiatanTab(KegiatanProvider kp, user) {
    final list = kp.kegiatanList;

    if (kp.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.workspace_premium_outlined, size: 64, color: AppColors.textTertiary.withOpacity(0.5)),
            const SizedBox(height: 16),
            Text('Belum ada kegiatan', style: GoogleFonts.sora(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textTertiary)),
            const SizedBox(height: 8),
            Text('Admin akan menambahkan kegiatan SKKM\natau tambah kegiatan sendiri', textAlign: TextAlign.center, style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textTertiary)),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) => _buildKegiatanCard(context, list[i], user),
    );
  }

  Widget _buildKegiatanCard(BuildContext context, KegiatanModel kegiatan, user) {
    final needsUpload = kegiatan.sertifikatPath == null && kegiatan.status == StatusKegiatan.draft;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: needsUpload ? AppColors.accentGold.withOpacity(0.4) : AppColors.border,
          width: needsUpload ? 1.5 : 1,
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(kegiatan.namaKegiatan, style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                    ),
                    const SizedBox(width: 8),
                    StatusBadge(status: kegiatan.status),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _infoChip(Icons.category_rounded, kegiatan.kategori, AppColors.primary),
                    const SizedBox(width: 8),
                    _infoChip(Icons.star_rounded, '${kegiatan.poin} poin', AppColors.accentGold),
                  ],
                ),
                if (kegiatan.isTemplate) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.admin_panel_settings_rounded, size: 12, color: AppColors.accentPurple),
                      const SizedBox(width: 4),
                      Text('Kegiatan dari Admin', style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.accentPurple, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ],
                if (kegiatan.sertifikatNama != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.attach_file_rounded, size: 14, color: AppColors.accentGreen),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(kegiatan.sertifikatNama!, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.accentGreen), overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (needsUpload) ...[
            Container(height: 1, color: AppColors.accentGold.withOpacity(0.2)),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: Row(
                children: [
                  Icon(Icons.upload_file_rounded, size: 14, color: AppColors.accentGold),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text('Upload sertifikat untuk mengajukan verifikasi', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.accentGold)),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => _showUploadDialog(context, kegiatan, user),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: AppColors.accentGold, borderRadius: BorderRadius.circular(8)),
                      child: Text('Upload', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w500, color: color)),
        ],
      ),
    );
  }

  Widget _buildUploadTab(BuildContext context, user) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primaryBorder),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_rounded, color: AppColors.primary, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Tambahkan kegiatan yang kamu ikuti dan upload sertifikat untuk mendapatkan poin SKKM.',
                    style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.primary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Tambah Kegiatan Baru', style: GoogleFonts.sora(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          Text('Isi form berikut untuk menambahkan kegiatan SKKM yang kamu ikuti', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textSecondary)),
          const SizedBox(height: 20),
          AppButton(
            label: 'Tambah Kegiatan SKKM',
            icon: Icons.add_rounded,
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TambahKegiatanScreen())),
          ),
          const SizedBox(height: 24),
          Container(height: 1, color: AppColors.border),
          const SizedBox(height: 24),
          Text('Cara Upload Sertifikat', style: GoogleFonts.sora(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 16),
          _buildStep('1', 'Pastikan kegiatan sudah terdaftar di tab "Kegiatan SKKM"'),
          const SizedBox(height: 12),
          _buildStep('2', 'Klik tombol "Upload" pada kegiatan yang statusnya Draft'),
          const SizedBox(height: 12),
          _buildStep('3', 'Pilih file sertifikat (PDF, JPG, PNG)'),
          const SizedBox(height: 12),
          _buildStep('4', 'Status akan berubah ke "Menunggu Verifikasi"'),
          const SizedBox(height: 12),
          _buildStep('5', 'Admin akan memverifikasi dan poin akan ditambahkan otomatis'),
        ],
      ),
    );
  }

  Widget _buildStep(String number, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
          child: Center(child: Text(number, style: GoogleFonts.sora(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white))),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(text, style: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.textPrimary)),
          ),
        ),
      ],
    );
  }

  Future<void> _showUploadDialog(BuildContext context, KegiatanModel kegiatan, user) async {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => _UploadSertifikatSheet(kegiatan: kegiatan, userId: user?.id ?? ''),
    );
  }
}

class _UploadSertifikatSheet extends StatefulWidget {
  final KegiatanModel kegiatan;
  final String userId;
  const _UploadSertifikatSheet({required this.kegiatan, required this.userId});

  @override
  State<_UploadSertifikatSheet> createState() => __UploadSertifikatSheetState();
}

class __UploadSertifikatSheetState extends State<_UploadSertifikatSheet> {
  String? _filePath;
  String? _fileName;
  bool _isLoading = false;

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );
      if (result != null && result.files.single.path != null) {
        setState(() {
          _filePath = result.files.single.path;
          _fileName = result.files.single.name;
        });
      }
    } catch (_) {
      // fallback to camera
      _pickFromCamera();
    }
  }

  Future<void> _pickFromCamera() async {
    try {
      final picker = ImagePicker();
      final photo = await picker.pickImage(source: ImageSource.camera, imageQuality: 80);
      if (photo != null) {
        setState(() {
          _filePath = photo.path;
          _fileName = photo.name;
        });
      }
    } catch (_) {}
  }

  Future<void> _submit() async {
    if (_filePath == null) return;
    setState(() => _isLoading = true);
    
    final success = await context.read<KegiatanProvider>().uploadSertifikatDanAjukan(
      kegiatanId: widget.kegiatan.id,
      sertifikatPath: _filePath!,
      sertifikatNama: _fileName!,
      userId: widget.userId,
    );

    // Send notification
    if (success) {
      await context.read<PengumumanProvider>().sendNotifikasiVerifikasi(
        userId: widget.userId,
        namaKegiatan: widget.kegiatan.namaKegiatan,
        status: 'pending',
        catatan: 'Menunggu verifikasi admin',
      );
    }

    setState(() => _isLoading = false);
    if (mounted) Navigator.pop(context);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(success ? 'Sertifikat berhasil diupload. Menunggu verifikasi.' : 'Gagal upload sertifikat'),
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
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
          ),
          const SizedBox(height: 20),
          Text('Upload Sertifikat', style: GoogleFonts.sora(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(widget.kegiatan.namaKegiatan, style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textSecondary)),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: _pickFile,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _filePath != null ? AppColors.accentGreen.withOpacity(0.08) : AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _filePath != null ? AppColors.accentGreen : AppColors.border,
                  width: _filePath != null ? 1.5 : 1,
                  style: _filePath != null ? BorderStyle.solid : BorderStyle.solid,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    _filePath != null ? Icons.check_circle_rounded : Icons.upload_file_rounded,
                    size: 36,
                    color: _filePath != null ? AppColors.accentGreen : AppColors.textTertiary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _filePath != null ? _fileName! : 'Pilih file sertifikat',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: _filePath != null ? AppColors.accentGreen : AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (_filePath == null) ...[
                    const SizedBox(height: 4),
                    Text('PDF, JPG, PNG', style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textTertiary)),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton.icon(
                onPressed: _pickFromCamera,
                icon: const Icon(Icons.camera_alt_rounded, size: 16),
                label: Text('Ambil dari Kamera', style: GoogleFonts.plusJakartaSans(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AppButton(
            label: 'Ajukan Verifikasi',
            isLoading: _isLoading,
            onPressed: _filePath != null ? _submit : null,
          ),
        ],
      ),
    );
  }
}
