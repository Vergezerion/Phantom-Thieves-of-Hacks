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
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Pilih Peran Akun',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Ubah peran untuk mencoba aplikasi dari sudut pandang Pembeli Pupuk atau Pemilik Cafe.',
            style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 18),

          // Option 1: Fertilizer Maker / Buyer
          _buildRoleCard(
            context: context,
            title: 'Pembeli / Pembuat Pupuk',
            subtitle: 'Cari cafe terdekat via GPS, booking ampas kopi untuk bahan pupuk/kompos.',
            icon: Icons.compost_rounded,
            color: AppTheme.primaryGreen,
            isSelected: auth.isFertilizerMaker,
            onTap: () {
              auth.switchRole(UserRole.fertilizerMaker);
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 12),

          // Option 2: Cafe Owner
          _buildRoleCard(
            context: context,
            title: 'Mitra Cafe (Penghasil Ampas)',
            subtitle: 'Daftarkan cafe, update stok ampas harian, dan pantau penjemputan pupuk.',
            icon: Icons.coffee_rounded,
            color: AppTheme.coffeeBrown,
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
            child: OutlinedButton.icon(
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('Keluar Akun (Kembali ke Login)'),
              onPressed: () async {
                final navigator = Navigator.of(context);
                await auth.logout();
                navigator.pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const RoleSelectionView()),
                  (route) => false,
                );
              },
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildRoleCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.08) : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? color : Colors.grey.shade200,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 26),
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
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? color : AppTheme.textDark,
                        ),
                      ),
                      if (isSelected) ...[
                        const SizedBox(width: 6),
                        Icon(Icons.check_circle_rounded, color: color, size: 18),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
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
