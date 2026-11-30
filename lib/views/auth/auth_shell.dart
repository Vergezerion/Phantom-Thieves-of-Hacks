import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_theme.dart';
import '../common/purna_ui_components.dart';

/// Wrapper responsif agar seluruh layar Auth memiliki kanvas yang identik dengan Figma (402px)
/// di layar lebar (Desktop/Web) namun tetap penuh dan rapi di Mobile.
class AuthPageContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const AuthPageContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(24, 16, 24, 28),
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgCream,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Padding(
                      padding: padding,
                      child: child,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Top navigation bar standar Auth: tombol back `#FFFDF7` 38x38 + judul halaman.
class AuthTopBar extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;

  const AuthTopBar({
    super.key,
    required this.title,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        PurnaBackButton(onTap: onBack),
        const SizedBox(width: 14),
        Text(
          title,
          style: AppTheme.body(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }
}

/// Pill badge peran `#F8ECC6` radius 6 ("Pemupuk" / "Coffee shop").
class AuthRolePill extends StatelessWidget {
  final UserRole role;

  const AuthRolePill({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    final label =
        role == UserRole.cafeOwner ? 'Coffee shop' : 'Pemupuk';

    return Container(
      constraints: const BoxConstraints(minWidth: 88),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.accentGoldSoft,
        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: AppTheme.body(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppTheme.textPrimary,
        ),
      ),
    );
  }
}

/// Kotak informasi/catatan `#F8ECC6` sesuai desain A06 & A07.
class AuthInfoBox extends StatelessWidget {
  final String title;
  final String subtitle;

  const AuthInfoBox({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppTheme.accentGoldSoft,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTheme.body(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: AppTheme.body(
              fontSize: 12,
              color: AppTheme.textMuted,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

/// Banner error validasi / autentikasi yang tetap menyatu dengan palet warna PurnaSeduh.
class AuthErrorBanner extends StatelessWidget {
  final String message;

  const AuthErrorBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xFFFCEAE8),
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        border: Border.all(color: const Color(0xFFE0B4B0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 18,
            color: Color(0xFF8C2D25),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: AppTheme.body(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF6E211B),
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
