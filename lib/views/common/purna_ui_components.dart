import 'package:flutter/material.dart';

import '../../core/constants/app_theme.dart';

/// Header utama PurnaSeduh sesuai Figma (`P01`, `C01`, `A01`, dll.)
/// Menampilkan logo teks "PurnaSeduh" di kiri dan opsional badge peran di kanan.
class PurnaHeader extends StatelessWidget {
  final String? roleLabel;
  final VoidCallback? onRoleTap;
  final Widget? trailing;

  const PurnaHeader({super.key, this.roleLabel, this.onRoleTap, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text('PurnaSeduh', style: AppTheme.brandLogo(fontSize: 20)),
          if (trailing != null)
            trailing!
          else if (roleLabel != null)
            GestureDetector(
              onTap: onRoleTap,
              child: Container(
                height: 29,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                  border: Border.all(color: AppTheme.borderBadge, width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      roleLabel!,
                      style: AppTheme.body(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryBrown,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Tombol kembali kotak 38x38 radius 8 warna `#FFFDF7` sesuai Figma (`A02`, `P02`, dll.)
class PurnaBackButton extends StatelessWidget {
  final VoidCallback? onTap;

  const PurnaBackButton({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () => Navigator.of(context).maybePop(),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppTheme.surfaceCard,
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          border: Border.all(color: AppTheme.borderSubtle, width: 1),
        ),
        child: const Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 16,
          color: AppTheme.textPrimary,
        ),
      ),
    );
  }
}

/// Badge/tag lembut warna `#F8ECC6` atau `#F2E6CB` dengan radius 6 sesuai Figma.
class PurnaBadge extends StatelessWidget {
  final String text;
  final Color backgroundColor;
  final Color textColor;
  final Color? borderColor;
  final IconData? icon;

  const PurnaBadge({
    super.key,
    required this.text,
    this.backgroundColor = AppTheme.accentGoldSoft,
    this.textColor = AppTheme.textPrimary,
    this.borderColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
        border: borderColor != null
            ? Border.all(color: borderColor!, width: 1)
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: textColor),
            const SizedBox(width: 5),
          ],
          Text(
            text,
            style: AppTheme.body(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu standar PurnaSeduh: `#FFFDF7`, radius 12, border `#E2D6BA` (1px), tanpa shadow.
class PurnaCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color backgroundColor;
  final Color borderColor;
  final double borderRadius;
  final VoidCallback? onTap;

  const PurnaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.backgroundColor = AppTheme.surfaceCard,
    this.borderColor = AppTheme.borderDefault,
    this.borderRadius = AppTheme.radiusLarge,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final container = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: child,
    );

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          child: container,
        ),
      );
    }
    return container;
  }
}

/// Input field dengan label di atasnya, fill `#FFFDF7`, border `#E2D6BA`, tinggi 48px, radius 8.
class PurnaTextField extends StatelessWidget {
  final String label;
  final String? hintText;
  final TextEditingController? controller;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final int maxLines;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final bool readOnly;
  final VoidCallback? onTap;

  const PurnaTextField({
    super.key,
    required this.label,
    this.hintText,
    this.controller,
    this.obscureText = false,
    this.keyboardType,
    this.prefixIcon,
    this.suffixIcon,
    this.maxLines = 1,
    this.validator,
    this.onChanged,
    this.readOnly = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.body(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          onChanged: onChanged,
          readOnly: readOnly,
          onTap: onTap,
          style: AppTheme.body(fontSize: 14, color: AppTheme.textPrimary),
          decoration: InputDecoration(
            hintText: hintText,
            prefixIcon: prefixIcon,
            suffixIcon: suffixIcon,
          ),
        ),
      ],
    );
  }
}

/// Tombol utama CTA warna `#60412D`, teks `#FFFDF7`, tinggi 48px, radius 8 (atau 12).
class PurnaPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final double height;
  final double borderRadius;
  final IconData? icon;

  const PurnaPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.height = 48,
    this.borderRadius = AppTheme.radiusMedium,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryBrown,
          foregroundColor: AppTheme.surfaceCard,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppTheme.surfaceCard,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    label,
                    style: AppTheme.body(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.surfaceCard,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Tombol sekunder / pilihan kondisi sesuai Figma (`C01`):
/// Terpilih: `#FBF0CC` + border `#BA963A`. Tidak terpilih: `#FFFDF7` + border `#F7EFDC`.
class PurnaSelectableChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool useGoldFillWhenSelected;

  const PurnaSelectableChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.useGoldFillWhenSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isSelected
        ? (useGoldFillWhenSelected
              ? AppTheme.accentGold
              : AppTheme.accentGoldBg)
        : AppTheme.surfaceCard;
    final borderColor = isSelected
        ? (useGoldFillWhenSelected
              ? AppTheme.accentGold
              : AppTheme.accentGoldBorder)
        : AppTheme.borderSubtle;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppTheme.body(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: AppTheme.textPrimary,
          ),
        ),
      ),
    );
  }
}

/// Bottom Navigation Bar eksak Figma (`#FFFCF4` + top divider `#F7EFDC`).
class PurnaBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<PurnaNavItem> items;

  const PurnaBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surfaceBottomBar,
        border: Border(top: BorderSide(color: AppTheme.borderSubtle, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SizedBox(
              height: 68,
              child: Row(
                children: List.generate(items.length, (index) {
                  final item = items[index];
                  final selected = index == currentIndex;
                  return Expanded(
                    child: InkWell(
                      onTap: () => onTap(index),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            selected ? item.activeIcon : item.icon,
                            size: 22,
                            color: selected
                                ? AppTheme.textPrimary
                                : AppTheme.textMuted,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.label,
                            style: AppTheme.body(
                              fontSize: 11,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: selected
                                  ? AppTheme.textPrimary
                                  : AppTheme.textMuted,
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

class PurnaNavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const PurnaNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}

/// Wrapper responsif agar layar utama & sub-halaman mengikuti kanvas 402-440px Figma.
/// Hanya digunakan pada `Scaffold.body` (bukan `bottomNavigationBar`).
class PurnaMobileFrame extends StatelessWidget {
  final Widget child;
  final Color backgroundColor;

  const PurnaMobileFrame({
    super.key,
    required this.child,
    this.backgroundColor = AppTheme.bgCream,
  });

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: backgroundColor,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    );
  }
}

/// Wrapper untuk sticky bottom action bar pada `Scaffold.bottomNavigationBar`
/// agar tinggi bar mengikuti konten (`heightFactor: 1.0`) dan konten tetap 440px.
class PurnaStickyBottomBar extends StatelessWidget {
  final Widget child;
  final Color backgroundColor;
  final bool showTopBorder;

  const PurnaStickyBottomBar({
    super.key,
    required this.child,
    this.backgroundColor = AppTheme.surfaceBottomBar,
    this.showTopBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        border: showTopBorder
            ? const Border(
                top: BorderSide(color: AppTheme.borderSubtle, width: 1),
              )
            : null,
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Gambar cafe standar: menggunakan asset lokal hero_cafe.jpg atau fallback ke asset jika network gagal.
class PurnaCafeImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final double borderRadius;

  const PurnaCafeImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.borderRadius = AppTheme.radiusMedium,
  });

  @override
  Widget build(BuildContext context) {
    final Widget imageWidget;
    if (imageUrl.isEmpty || imageUrl.startsWith('assets/')) {
      final path = imageUrl.isEmpty ? 'assets/images/hero_cafe.jpg' : imageUrl;
      imageWidget = Image.asset(
        path,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          width: width,
          height: height,
          color: AppTheme.surfaceWarm,
          child: const Icon(Icons.coffee_rounded, color: AppTheme.primaryBrown),
        ),
      );
    } else {
      imageWidget = Image.network(
        imageUrl,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Image.asset(
          'assets/images/hero_cafe.jpg',
          width: width,
          height: height,
          fit: BoxFit.cover,
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: imageWidget,
    );
  }
}

/// Helper format angka, harga, dan tanggal Bahasa Indonesia sesuai teks Figma.
class PurnaFormatUtils {
  static const List<String> _daysFull = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const List<String> _daysShortUpper = [
    'SEN',
    'SEL',
    'RAB',
    'KAM',
    'JUM',
    'SAB',
    'MIN',
  ];

  static const List<String> _daysShortTitle = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  static const List<String> _monthsFull = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const List<String> _monthsShort = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static String formatDecimal(double value) {
    if ((value - value.roundToDouble()).abs() < 0.01) {
      return value.round().toString();
    }
    return value.toStringAsFixed(1).replaceAll('.', ',');
  }

  static String formatWeight(double kg) => '${formatDecimal(kg)} kg';

  static String formatDistance(double km) =>
      '${km.toStringAsFixed(1).replaceAll('.', ',')} km';

  static String formatRupiah(double amount) {
    if (amount <= 0) return 'Gratis';
    final intVal = amount.round();
    final str = intVal.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(str[i]);
    }
    return 'Rp$buffer';
  }

  static String formatFullDate(DateTime dt) {
    return '${_daysFull[dt.weekday - 1]}, ${dt.day} ${_monthsFull[dt.month - 1]} ${dt.year}';
  }

  static String formatShortDate(DateTime dt) {
    return '${dt.day} ${_monthsShort[dt.month - 1]} ${dt.year}';
  }

  static String formatDayMonth(DateTime dt) {
    return '${_daysFull[dt.weekday - 1]}, ${dt.day} ${_monthsShort[dt.month - 1]}';
  }

  static String shortDayUpper(int weekday) => _daysShortUpper[weekday - 1];
  static String shortDayTitle(int weekday) => _daysShortTitle[weekday - 1];

  static String formatTimeHm(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h.$m';
  }
}
