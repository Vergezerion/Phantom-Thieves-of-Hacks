import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_theme.dart';
import '../common/purna_ui_components.dart';
import 'auth_shell.dart';
import 'login_view.dart';

/// A01 · Pilih peran
/// Mengikuti 100% desain Figma A01 · Pilih peran.svg.
class RoleSelectionView extends StatelessWidget {
  const RoleSelectionView({super.key});

  void _openLogin(BuildContext context, UserRole role) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => LoginView(role: role)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthPageContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Text(
            AppConstants.appName,
            style: AppTheme.brandLogo(fontSize: 22),
          ),
          const SizedBox(height: 24),
          Text(
            'Pilih jenis akun',
            style: AppTheme.displaySerif(
              fontSize: 34,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Temukan ampas kopi atau bagikan stok cafemu.\nPilih peran untuk memulai.',
            style: AppTheme.body(
              fontSize: 13,
              color: AppTheme.textMuted,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 24),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
            child: Image.asset(
              'assets/images/hero_cafe.jpg',
              height: 154,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 154,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceWarm,
                    borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.local_cafe_rounded,
                      size: 40,
                      color: AppTheme.primaryBrown,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          _RoleCard(
            title: 'Saya pemupuk',
            description: 'Cari dan ambil ampas kopi untuk pupuk.',
            actionLabel: 'Masuk sebagai pemupuk',
            onTap: () => _openLogin(context, UserRole.fertilizerMaker),
          ),
          const SizedBox(height: 16),
          _RoleCard(
            title: 'Saya pemilik coffee shop',
            description: 'Kelola stok dan permintaan pengambilan.',
            actionLabel: 'Masuk sebagai coffee shop',
            onTap: () => _openLogin(context, UserRole.cafeOwner),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String title;
  final String description;
  final String actionLabel;
  final VoidCallback onTap;

  const _RoleCard({
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PurnaCard(
      onTap: onTap,
      padding: const EdgeInsets.all(20),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: AppTheme.displaySerif(
                fontSize: 22,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: AppTheme.body(
                fontSize: 13,
                color: AppTheme.textMuted,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              actionLabel,
              style: AppTheme.body(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
