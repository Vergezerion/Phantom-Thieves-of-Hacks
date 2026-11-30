import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cafe_provider.dart';
import '../auth/role_selection_view.dart';

class RoleSwitcherSheet extends StatelessWidget {
  const RoleSwitcherSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final cafeProvider = context.watch<CafeProvider>();

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
      decoration: const BoxDecoration(
        color: AppTheme.bgCream,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.radiusLarge),
        ),
        border: Border(
          top: BorderSide(color: AppTheme.borderDefault),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.borderBadge,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Pilih peran akun',
              style: AppTheme.displaySerif(fontSize: 28),
            ),
            const SizedBox(height: 6),
            Text(
              'Ubah peran untuk melihat tampilan Pemupuk atau Mitra Coffee Shop.',
              style: AppTheme.body(
                fontSize: 13,
                color: AppTheme.textMuted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),

            // Option 1: Pemupuk
            _buildRoleCard(
              context: context,
              title: 'Pemupuk',
              subtitle:
                  'Jelajahi coffee shop sekitar dan jadwalkan pengambilan ampas kopi.',
              icon: Icons.compost_outlined,
              isSelected: auth.isFertilizerMaker,
              onTap: () {
                auth.switchRole(UserRole.fertilizerMaker);
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 12),

            // Option 2: Coffee Shop
            _buildRoleCard(
              context: context,
              title: 'Coffee shop',
              subtitle:
                  'Kelola stok ampas kopi harian dan konfirmasi jadwal pemupuk.',
              icon: Icons.coffee_outlined,
              isSelected: auth.isCafeOwner,
              onTap: () {
                auth.switchRole(UserRole.cafeOwner);
                if (cafeProvider.allCafes.isNotEmpty) {
                  auth.setActiveCafe(cafeProvider.allCafes.first.id);
                }
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppTheme.surfaceCard,
                  foregroundColor: AppTheme.textPrimary,
                  side: const BorderSide(color: AppTheme.borderDefault),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  ),
                ),
                onPressed: () async {
                  final navigator = Navigator.of(context);
                  await auth.logout();
                  navigator.pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (_) => const RoleSelectionView(),
                    ),
                    (route) => false,
                  );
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
    );
  }

  Widget _buildRoleCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.accentGoldBg : AppTheme.surfaceCard,
          borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
          border: Border.all(
            color: isSelected
                ? AppTheme.accentGoldBorder
                : AppTheme.borderDefault,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme.accentGoldSoft
                    : AppTheme.surfaceWarm,
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              ),
              child: Icon(icon, color: AppTheme.textPrimary, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: AppTheme.displaySerif(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (isSelected) ...[
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.check_rounded,
                          color: AppTheme.textPrimary,
                          size: 18,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTheme.body(
                      fontSize: 12,
                      color: AppTheme.textMuted,
                      height: 1.35,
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
