import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cafe_provider.dart';
import '../common/purna_ui_components.dart';
import '../common/responsive_scaffold.dart';
import 'edit_profile_view.dart';
import 'settings_view.dart';

/// Layar Akun sesuai peran:
/// - Pemupuk: `P07 · Akun pemupuk`
/// - Coffee Shop: `C04 · Akun coffee shop`
class AccountView extends StatelessWidget {
  const AccountView({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final cafeProvider = context.watch<CafeProvider>();
    final isCafeOwner = auth.isCafeOwner;
    final activeCafe = isCafeOwner
        ? (cafeProvider.getCafeById(auth.activeCafeId) ??
            (cafeProvider.allCafes.isNotEmpty
                ? cafeProvider.allCafes.first
                : null))
        : null;

    final displayName = isCafeOwner
        ? (activeCafe?.name ?? auth.currentUser.name)
        : auth.currentUser.name;

    return Container(
      color: AppTheme.bgCream,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PurnaHeader(),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Akun saya',
                    style: AppTheme.displaySerif(
                      fontSize: 32,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Identity Card
                  PurnaCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style: AppTheme.displaySerif(
                            fontSize: 22,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          auth.currentUser.email,
                          style: AppTheme.body(
                            fontSize: 13,
                            color: AppTheme.textMuted,
                          ),
                        ),
                        const SizedBox(height: 14),
                        PurnaBadge(
                          text: isCafeOwner
                              ? 'Akun coffee shop'
                              : 'Akun pemupuk',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  Text(
                    'AKTIVITAS',
                    style: AppTheme.body(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textMuted,
                    ).copyWith(letterSpacing: 0.5),
                  ),
                  const SizedBox(height: 10),

                  PurnaCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        if (isCafeOwner) ...[
                          _AccountMenuRow(
                            title: 'Kelola stok cafe',
                            subtitle: 'Perbarui stok, kondisi, dan harga ampas',
                            onTap: () {
                              ResponsiveScaffold.navigateTo(
                                tabIndex: 0,
                                showCoffeeShopStock: true,
                              );
                            },
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Container(
                              height: 1,
                              color: AppTheme.borderSubtle,
                            ),
                          ),
                          _AccountMenuRow(
                            title: 'Permintaan penjemputan',
                            subtitle: 'Konfirmasi jadwal dari para pemupuk',
                            onTap: () {
                              ResponsiveScaffold.navigateTo(tabIndex: 1);
                            },
                          ),
                        ] else ...[
                          _AccountMenuRow(
                            title: 'Penjemputan saya',
                            subtitle: 'Jadwal aktif dan riwayat pengambilan',
                            onTap: () {
                              ResponsiveScaffold.navigateTo(tabIndex: 1);
                            },
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Container(
                              height: 1,
                              color: AppTheme.borderSubtle,
                            ),
                          ),
                          _AccountMenuRow(
                            title: 'Jelajahi cafe',
                            subtitle: 'Cari mitra coffee shop di sekitarmu',
                            onTap: () {
                              ResponsiveScaffold.navigateTo(tabIndex: 0);
                            },
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  Text(
                    'AKUN',
                    style: AppTheme.body(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textMuted,
                    ).copyWith(letterSpacing: 0.5),
                  ),
                  const SizedBox(height: 10),

                  PurnaCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        _AccountMenuRow(
                          title: 'Edit profil',
                          subtitle: isCafeOwner
                              ? 'Identitas pemilik dan informasi coffee shop'
                              : 'Nama, email, nomor telepon, dan domisili',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const EditProfileView(),
                              ),
                            );
                          },
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Container(
                            height: 1,
                            color: AppTheme.borderSubtle,
                          ),
                        ),
                        _AccountMenuRow(
                          title: 'Pengaturan akun',
                          subtitle: 'Kata sandi, notifikasi, dan akses lokasi',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SettingsView(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 26),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppTheme.surfaceCard,
                        foregroundColor: AppTheme.textPrimary,
                        side: const BorderSide(color: AppTheme.borderDefault),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusMedium),
                        ),
                      ),
                      onPressed: () async {
                        await auth.logout();
                      },
                      child: Text(
                        'Keluar dari akun',
                        style: AppTheme.body(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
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
}

class _AccountMenuRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _AccountMenuRow({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTheme.body(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: AppTheme.body(
                      fontSize: 12,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            const Icon(
              Icons.arrow_forward_rounded,
              size: 18,
              color: AppTheme.textPrimary,
            ),
          ],
        ),
      ),
    );
  }
}
