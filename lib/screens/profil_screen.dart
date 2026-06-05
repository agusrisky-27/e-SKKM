import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/database_service.dart';
import '../utils/constants.dart';
import 'login_screen.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  bool _isEditing = false;
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _namaCtrl;
  late TextEditingController _noHpCtrl;
  late TextEditingController _prodiCtrl;
  late TextEditingController _alamatCtrl;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    _namaCtrl = TextEditingController(text: user?.nama ?? '');
    _noHpCtrl = TextEditingController(text: user?.noHp ?? '');
    _prodiCtrl = TextEditingController(text: user?.prodi ?? '');
    _alamatCtrl = TextEditingController(text: user?.alamat ?? '');
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _noHpCtrl.dispose();
    _prodiCtrl.dispose();
    _alamatCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final photo = await picker.pickImage(source: source, imageQuality: 80, maxWidth: 800);
      if (photo == null || !mounted) return;
      final auth = context.read<AuthProvider>();
      await auth.updateProfile(
        nama: auth.currentUser!.nama,
        noHp: auth.currentUser!.noHp,
        fotoUrl: photo.path,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Foto profil berhasil diperbarui'), backgroundColor: AppColors.accentGreen, behavior: SnackBarBehavior.floating),
        );
      }
    } catch (_) {}
  }

  void _showPhotoOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            Text('Ubah Foto Profil', style: GoogleFonts.sora(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _photoOption(Icons.camera_alt_rounded, 'Kamera', () {
                    Navigator.pop(context);
                    _pickPhoto(ImageSource.camera);
                  }),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _photoOption(Icons.photo_library_rounded, 'Galeri', () {
                    Navigator.pop(context);
                    _pickPhoto(ImageSource.gallery);
                  }),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _photoOption(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: AppColors.primarySurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.primaryBorder),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 28),
            const SizedBox(height: 8),
            Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primary)),
          ],
        ),
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final auth = context.read<AuthProvider>();
    final success = await auth.updateProfile(
      nama: _namaCtrl.text.trim(),
      noHp: _noHpCtrl.text.trim(),
      prodi: _prodiCtrl.text.trim(),
      alamat: _alamatCtrl.text.trim(),
    );
    setState(() {
      _isSaving = false;
      if (success) _isEditing = false;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(success ? 'Profil berhasil diperbarui!' : 'Gagal memperbarui profil'),
        backgroundColor: success ? AppColors.accentGreen : AppColors.accentRed,
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Keluar', style: GoogleFonts.sora(fontWeight: FontWeight.w700)),
        content: Text('Apakah Anda yakin ingin keluar?', style: GoogleFonts.plusJakartaSans(fontSize: 14)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentRed, minimumSize: const Size(80, 40)),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      await context.read<AuthProvider>().logout();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    if (user == null) return const SizedBox();
    final isAdmin = auth.isAdmin;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            automaticallyImplyLeading: false,
            backgroundColor: AppColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 16),
                      Stack(
                        children: [
                          Container(
                            width: 90,
                            height: 90,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white.withOpacity(0.4), width: 3),
                            ),
                            child: ClipOval(
                              child: user.fotoUrl != null && File(user.fotoUrl!).existsSync()
                                  ? Image.file(File(user.fotoUrl!), fit: BoxFit.cover)
                                  : Container(
                                      color: Colors.white.withOpacity(0.2),
                                      child: Center(
                                        child: Text(
                                          user.nama.isNotEmpty ? user.nama[0].toUpperCase() : 'U',
                                          style: GoogleFonts.sora(fontSize: 32, fontWeight: FontWeight.w800, color: Colors.white),
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: _showPhotoOptions,
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: AppColors.primary, width: 2),
                                ),
                                child: const Icon(Icons.camera_alt_rounded, size: 14, color: AppColors.primary),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(user.nama, style: GoogleFonts.sora(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                      Text(isAdmin ? 'Administrator STIKOM' : user.nim, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Colors.white.withOpacity(0.75))),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              if (!_isEditing)
                IconButton(
                  icon: const Icon(Icons.edit_rounded, color: Colors.white),
                  onPressed: () => setState(() => _isEditing = true),
                ),
              if (_isEditing) ...[
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                  onPressed: () {
                    setState(() => _isEditing = false);
                    final u = auth.currentUser;
                    if (u != null) {
                      _namaCtrl.text = u.nama;
                      _noHpCtrl.text = u.noHp;
                      _prodiCtrl.text = u.prodi;
                      _alamatCtrl.text = u.alamat ?? '';
                    }
                  },
                ),
              ],
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Info cards row
                    if (!isAdmin) ...[
                      Row(
                        children: [
                          _infoCard('${user.totalPoin}', 'Total Poin', AppColors.primary, Icons.stars_rounded),
                          const SizedBox(width: 12),
                          _infoCard(user.prodi, 'Program Studi', AppColors.accentPurple, Icons.school_rounded),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                    _sectionTitle('Informasi Akun'),
                    const SizedBox(height: 12),
                    _buildCard(
                      children: [
                        _infoRow(Icons.badge_rounded, 'NIM / ID', user.nim),
                        _divider(),
                        _infoRow(Icons.email_rounded, 'Email', user.email),
                        if (!isAdmin) ...[
                          _divider(),
                          _infoRow(Icons.school_rounded, 'Angkatan', user.angkatan),
                          _divider(),
                          _infoRow(Icons.business_rounded, 'Fakultas', user.fakultas),
                        ],
                      ],
                    ),
                    const SizedBox(height: 20),
                    _sectionTitle('Informasi Pribadi'),
                    const SizedBox(height: 12),
                    _buildCard(
                      children: [
                        if (_isEditing) ...[
                          _editField('Nama Lengkap', _namaCtrl, Icons.person_rounded, validator: (v) => v!.isEmpty ? 'Wajib diisi' : null),
                          _divider(),
                          _editField('No. HP / WhatsApp', _noHpCtrl, Icons.phone_rounded, keyboardType: TextInputType.phone),
                          if (!isAdmin) ...[
                            _divider(),
                            _editField('Program Studi', _prodiCtrl, Icons.school_rounded),
                            _divider(),
                            _editField('Alamat', _alamatCtrl, Icons.location_on_rounded, maxLines: 2),
                          ],
                        ] else ...[
                          _infoRow(Icons.person_rounded, 'Nama Lengkap', user.nama),
                          _divider(),
                          _infoRow(Icons.phone_rounded, 'No. HP', user.noHp.isNotEmpty ? user.noHp : '-'),
                          if (!isAdmin) ...[
                            _divider(),
                            _infoRow(Icons.school_rounded, 'Program Studi', user.prodi),
                            _divider(),
                            _infoRow(Icons.location_on_rounded, 'Alamat', user.alamat?.isNotEmpty == true ? user.alamat! : '-'),
                          ],
                        ],
                      ],
                    ),
                    if (_isEditing) ...[
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _isSaving ? null : _saveProfile,
                          child: _isSaving
                              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                              : Text('Simpan Perubahan', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    _sectionTitle('Pengaturan'),
                    const SizedBox(height: 12),
                    _buildCard(
                      children: [
                        _actionRow(Icons.lock_reset_rounded, 'Ubah Password', AppColors.primary, () => _showChangePasswordSheet(context)),
                        _divider(),
                        _actionRow(Icons.logout_rounded, 'Keluar', AppColors.accentRed, _logout),
                      ],
                    ),
                    if (!isAdmin) ...[
                      const SizedBox(height: 12),
                      _buildCard(
                        children: [
                          _actionRow(Icons.delete_forever_rounded, 'Hapus Akun', AppColors.accentRed, () => _confirmDeleteAccount(context)),
                        ],
                      ),
                    ],
                    const SizedBox(height: 40),
                    Center(
                      child: Column(
                        children: [
                          Text(AppStrings.appFullName, style: GoogleFonts.sora(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textTertiary)),
                          Text('Versi 1.0.0', style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textTertiary)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(String value, String label, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.07),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.15)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value, style: GoogleFonts.sora(fontSize: 17, fontWeight: FontWeight.w800, color: color), overflow: TextOverflow.ellipsis),
                  Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(text, style: GoogleFonts.sora(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary));
  }

  Widget _buildCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(children: children),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textTertiary)),
                const SizedBox(height: 2),
                Text(value, style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _editField(String label, TextEditingController ctrl, IconData icon, {TextInputType? keyboardType, String? Function(String?)? validator, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Icon(icon, size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: TextFormField(
              controller: ctrl,
              keyboardType: keyboardType,
              maxLines: maxLines,
              validator: validator,
              decoration: InputDecoration(
                labelText: label,
                isDense: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionRow(IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 14),
            Expanded(child: Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w500, color: color))),
            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: color.withOpacity(0.5)),
          ],
        ),
      ),
    );
  }

  Widget _divider() => Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: 16), color: AppColors.divider);

  void _showChangePasswordSheet(BuildContext context) {
    final oldCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool obscureOld = true, obscureNew = true, obscureConfirm = true;
    bool isLoading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Container(
          decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
          padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 16),
                Text('Ubah Password', style: GoogleFonts.sora(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 20),
                TextFormField(
                  controller: oldCtrl,
                  obscureText: obscureOld,
                  decoration: InputDecoration(
                    labelText: 'Password Lama',
                    suffixIcon: IconButton(icon: Icon(obscureOld ? Icons.visibility_outlined : Icons.visibility_off_outlined), onPressed: () => setS(() => obscureOld = !obscureOld)),
                  ),
                  validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: newCtrl,
                  obscureText: obscureNew,
                  decoration: InputDecoration(
                    labelText: 'Password Baru',
                    suffixIcon: IconButton(icon: Icon(obscureNew ? Icons.visibility_outlined : Icons.visibility_off_outlined), onPressed: () => setS(() => obscureNew = !obscureNew)),
                  ),
                  validator: (v) => v!.length < 6 ? 'Minimal 6 karakter' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: confirmCtrl,
                  obscureText: obscureConfirm,
                  decoration: InputDecoration(
                    labelText: 'Konfirmasi Password Baru',
                    suffixIcon: IconButton(icon: Icon(obscureConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined), onPressed: () => setS(() => obscureConfirm = !obscureConfirm)),
                  ),
                  validator: (v) => v != newCtrl.text ? 'Password tidak cocok' : null,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : () async {
                            if (!formKey.currentState!.validate()) return;
                            final auth = context.read<AuthProvider>();
                            final user = auth.currentUser;
                            if (user == null) return;
                            if (user.password != oldCtrl.text) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password lama salah'), backgroundColor: AppColors.accentRed, behavior: SnackBarBehavior.floating));
                              return;
                            }
                            setS(() => isLoading = true);
                            final updatedUser = user.copyWith(password: newCtrl.text);
                            await DatabaseService().updateUser(updatedUser);
                            setS(() => isLoading = false);
                            if (ctx.mounted) Navigator.pop(ctx);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password berhasil diubah'), backgroundColor: AppColors.accentGreen, behavior: SnackBarBehavior.floating));
                            }
                          },
                    child: isLoading
                        ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                        : Text('Simpan Password', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Hapus Akun', style: GoogleFonts.sora(fontWeight: FontWeight.w700, color: AppColors.accentRed)),
        content: Text('Semua data Anda termasuk riwayat kegiatan akan terhapus permanen. Tindakan ini tidak dapat dibatalkan.', style: GoogleFonts.plusJakartaSans(fontSize: 14)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentRed, minimumSize: const Size(80, 40)),
            child: const Text('Hapus Akun'),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      final success = await context.read<AuthProvider>().deleteCurrentUser();
      if (success && mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }
}
