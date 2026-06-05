import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/pengumuman_provider.dart';
import '../utils/constants.dart';
import 'home_screen.dart';
import 'sertifikat_screen.dart';
import 'riwayat_screen.dart';
import 'profil_screen.dart';
import 'admin_verifikasi_screen.dart';
import 'admin_kegiatan_screen.dart';
import 'admin_pengumuman_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  List<Widget> get _studentScreens => const [
        HomeScreen(),
        SertifikatScreen(),
        RiwayatScreen(),
        ProfilScreen(),
      ];

  List<_NavItem> get _studentNavItems => [
        _NavItem(icon: Icons.home_rounded, iconOutlined: Icons.home_outlined, label: 'Beranda'),
        _NavItem(icon: Icons.workspace_premium_rounded, iconOutlined: Icons.workspace_premium_outlined, label: 'Sertifikat'),
        _NavItem(icon: Icons.bar_chart_rounded, iconOutlined: Icons.bar_chart_outlined, label: 'Riwayat'),
        _NavItem(icon: Icons.person_rounded, iconOutlined: Icons.person_outlined, label: 'Profil'),
      ];

  List<Widget> get _adminScreens => const [
        AdminVerifikasiScreen(),
        AdminKegiatanScreen(),
        AdminPengumumanScreen(),
        ProfilScreen(),
      ];

  List<_NavItem> get _adminNavItems => [
        _NavItem(icon: Icons.verified_rounded, iconOutlined: Icons.verified_outlined, label: 'Verifikasi'),
        _NavItem(icon: Icons.event_rounded, iconOutlined: Icons.event_outlined, label: 'Kegiatan'),
        _NavItem(icon: Icons.campaign_rounded, iconOutlined: Icons.campaign_outlined, label: 'Pengumuman'),
        _NavItem(icon: Icons.person_rounded, iconOutlined: Icons.person_outlined, label: 'Profil'),
      ];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final pengumuman = context.watch<PengumumanProvider>();
    final isAdmin = auth.isAdmin;
    final screens = isAdmin ? _adminScreens : _studentScreens;
    final navItems = isAdmin ? _adminNavItems : _studentNavItems;
    final selectedIndex = _currentIndex.clamp(0, screens.length - 1);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: IndexedStack(
          index: selectedIndex,
          children: screens,
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.border, width: 1)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            child: SizedBox(
              height: 64,
              child: Row(
                children: List.generate(navItems.length, (i) {
                  final item = navItems[i];
                  final isSelected = selectedIndex == i;
                  final showBadge = !isAdmin && i == 0 && pengumuman.unreadCount > 0;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _currentIndex = i),
                      behavior: HitTestBehavior.opaque,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primary.withOpacity(0.1)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  isSelected ? item.icon : item.iconOutlined,
                                  color: isSelected ? AppColors.primary : AppColors.textTertiary,
                                  size: 24,
                                ),
                              ),
                              if (showBadge)
                                Positioned(
                                  top: 2,
                                  right: 2,
                                  child: Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: AppColors.accentRed,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.label,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                              color: isSelected ? AppColors.primary : AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData iconOutlined;
  final String label;
  const _NavItem({required this.icon, required this.iconOutlined, required this.label});
}
