import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cafe_provider.dart';
import '../../providers/location_provider.dart';
import '../auth/auth_shell.dart';
import '../common/purna_ui_components.dart';
import '../pickup/schedule_pickup_view.dart';

/// Layar P02 · Detail cafe (100% mengikuti desain Figma).
class CafeDetailView extends StatefulWidget {
  final String cafeId;

  const CafeDetailView({super.key, required this.cafeId});

  @override
  State<CafeDetailView> createState() => _CafeDetailViewState();
}

class _CafeDetailViewState extends State<CafeDetailView> {
  String _shortCondition(CoffeeGroundCondition condition) {
    switch (condition) {
      case CoffeeGroundCondition.wet:
        return 'Basah';
      case CoffeeGroundCondition.dry:
        return 'Kering';
      case CoffeeGroundCondition.mixedFilter:
        return 'Campur';
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final cafeProvider = context.watch<CafeProvider>();
    final locationProvider = context.watch<LocationProvider>();
    final cafe = cafeProvider.getCafeById(widget.cafeId);

    if (cafe == null) {
      return Scaffold(
        backgroundColor: AppTheme.bgCream,
        body: SafeArea(
          child: PurnaMobileFrame(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AuthTopBar(title: 'Detail cafe'),
                  const SizedBox(height: 32),
                  Text(
                    'Cafe tidak ditemukan',
                    style: AppTheme.displaySerif(fontSize: 26),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final userLoc = locationProvider.currentLocation;
    final distKm = cafe.distanceTo(userLoc);
    final nameParts = cafe.name.split('·');
    final primaryName = nameParts.first.trim();
    final areaSubtitle = nameParts.length > 1
        ? nameParts.last.trim()
        : 'Jakarta Pusat';
    final isFavorite = cafeProvider.isCafeFavorite(
      cafe.id,
      userId: auth.currentUser.id,
    );

    return Scaffold(
      backgroundColor: AppTheme.bgCream,
      body: SafeArea(
        child: PurnaMobileFrame(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AuthTopBar(title: 'Detail cafe'),
                const SizedBox(height: 18),

                // Hero Cafe Image with status pill & favorite button
                SizedBox(
                  height: 207,
                  width: double.infinity,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: PurnaCafeImage(
                          imageUrl: cafe.imageUrl,
                          borderRadius: AppTheme.radiusLarge,
                        ),
                      ),
                      Positioned(
                        top: 14,
                        left: 14,
                        child: Container(
                          height: 28,
                          padding: const EdgeInsets.symmetric(horizontal: 11),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceCard,
                            borderRadius: BorderRadius.circular(
                              AppTheme.radiusMedium,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: AppTheme.textPrimary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 7),
                              Text(
                                cafe.hasStock ? 'Buka sekarang' : 'Stok habis',
                                style: AppTheme.body(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 14,
                        right: 14,
                        child: GestureDetector(
                          onTap: () async {
                            final nowFavorite = await cafeProvider
                                .toggleFavoriteCafe(
                                  cafe.id,
                                  userId: auth.currentUser.id,
                                );
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: AppTheme.textPrimary,
                                content: Text(
                                  nowFavorite
                                      ? '$primaryName disimpan ke cafe favorit.'
                                      : '$primaryName dihapus dari cafe favorit.',
                                  style: AppTheme.body(
                                    color: AppTheme.surfaceCard,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            );
                          },
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceCard,
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusMedium,
                              ),
                            ),
                            child: Icon(
                              isFavorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 18,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  'MITRA SIRKULAR',
                  style: AppTheme.body(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ).copyWith(letterSpacing: 0.5),
                ),
                const SizedBox(height: 6),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        primaryName,
                        style: AppTheme.displaySerif(
                          fontSize: 32,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      constraints: const BoxConstraints(minWidth: 88),
                      height: 29,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceSand,
                        borderRadius: BorderRadius.circular(
                          AppTheme.radiusSmall,
                        ),
                      ),
                      child: Text(
                        PurnaFormatUtils.formatDistance(distKm),
                        style: AppTheme.body(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  areaSubtitle,
                  style: AppTheme.body(
                    fontSize: 13.5,
                    color: AppTheme.textMuted,
                  ),
                ),

                const SizedBox(height: 20),

                // Two summary stat boxes: #F0E3C8 & #F8ECC6
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 83,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceWarm,
                          borderRadius: BorderRadius.circular(
                            AppTheme.radiusMedium,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Stok tersedia',
                              style: AppTheme.body(
                                fontSize: 12,
                                color: AppTheme.textMuted,
                              ),
                            ),
                            Text(
                              PurnaFormatUtils.formatWeight(
                                cafe.availableStockKg,
                              ),
                              style: AppTheme.body(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        height: 83,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.accentGoldSoft,
                          borderRadius: BorderRadius.circular(
                            AppTheme.radiusMedium,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Kondisi ampas',
                              style: AppTheme.body(
                                fontSize: 12,
                                color: AppTheme.textMuted,
                              ),
                            ),
                            Text(
                              _shortCondition(cafe.condition),
                              style: AppTheme.displaySerif(
                                fontSize: 25,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                Text(
                  'Tentang ampas',
                  style: AppTheme.displaySerif(
                    fontSize: 23,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  cafe.description,
                  style: AppTheme.body(
                    fontSize: 13.5,
                    color: AppTheme.textMuted,
                    height: 1.55,
                  ),
                ),

                const SizedBox(height: 22),

                Text(
                  cafe.requiresContainer
                      ? 'Bawa wadah sendiri untuk mengambil ampas.'
                      : 'Wadah pengambilan sudah disiapkan oleh cafe.',
                  style: AppTheme.body(
                    fontSize: 12.5,
                    color: AppTheme.textMuted,
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  cafe.address,
                  style: AppTheme.body(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Jakarta Pusat • DKI Jakarta',
                  style: AppTheme.body(
                    fontSize: 12.5,
                    color: AppTheme.textMuted,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Pengambilan ${cafe.openingHours} WIB',
                  style: AppTheme.body(
                    fontSize: 12.5,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: PurnaStickyBottomBar(
        backgroundColor: AppTheme.surfaceBottomBar,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    PurnaFormatUtils.formatRupiah(cafe.pricePerKg),
                    style: AppTheme.body(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    cafe.isFree ? 'ampas gratis' : 'per kilogram',
                    style: AppTheme.body(
                      fontSize: 11.5,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 18),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: cafe.hasStock
                          ? AppTheme.primaryBrown
                          : AppTheme.borderDefault,
                      foregroundColor: cafe.hasStock
                          ? AppTheme.surfaceCard
                          : AppTheme.textMuted,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppTheme.radiusMedium,
                        ),
                      ),
                    ),
                    onPressed: cafe.hasStock
                        ? () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    SchedulePickupView(cafeId: cafe.id),
                              ),
                            );
                          }
                        : null,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            cafe.hasStock ? 'Jadwalkan ambil' : 'Stok habis',
                            style: AppTheme.body(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: cafe.hasStock
                                  ? AppTheme.surfaceCard
                                  : AppTheme.textMuted,
                            ),
                          ),
                          if (cafe.hasStock) ...[
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              size: 18,
                              color: AppTheme.surfaceCard,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
