import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_theme.dart';
import '../../models/cafe_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cafe_provider.dart';
import '../../providers/location_provider.dart';
import '../auth/auth_shell.dart';
import '../common/purna_ui_components.dart';
import 'cafe_detail_view.dart';

/// Daftar seluruh mitra coffee shop yang diakses dari tombol "Lihat semua" pada P01.
class CafeListView extends StatefulWidget {
  const CafeListView({super.key});

  @override
  State<CafeListView> createState() => _CafeListViewState();
}

class _CafeListViewState extends State<CafeListView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _closingTime(String openingHours) {
    final parts = openingHours.split(RegExp(r'[-–]'));
    if (parts.length >= 2) {
      return parts.last.replaceAll('WIB', '').trim();
    }
    return openingHours;
  }

  String _conditionPhrase(CoffeeGroundCondition condition) {
    switch (condition) {
      case CoffeeGroundCondition.wet:
        return 'Ampas basah';
      case CoffeeGroundCondition.dry:
        return 'Ampas kering';
      case CoffeeGroundCondition.mixedFilter:
        return 'Ampas campur';
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final cafeProvider = context.watch<CafeProvider>();
    final locationProvider = context.watch<LocationProvider>();
    final userLoc = locationProvider.currentLocation;

    final cafes = cafeProvider.getFilteredCafes(
      userLocation: userLoc,
      maxRadiusKm: locationProvider.searchRadiusKm,
      userId: auth.currentUser.id,
    );

    return Scaffold(
      backgroundColor: AppTheme.bgCream,
      body: SafeArea(
        child: PurnaMobileFrame(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 16, 24, 12),
                child: AuthTopBar(title: 'Semua mitra cafe'),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mitra coffee shop',
                      style: AppTheme.displaySerif(fontSize: 30),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      height: 47,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceCard,
                        borderRadius:
                            BorderRadius.circular(AppTheme.radiusLarge),
                        border: Border.all(
                          color: AppTheme.borderSubtle,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.search_rounded,
                            size: 20,
                            color: AppTheme.textPrimary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              onChanged: (v) => cafeProvider.setSearchQuery(v),
                              style: AppTheme.body(
                                fontSize: 13.5,
                                color: AppTheme.textPrimary,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Cari nama cafe atau alamat',
                                hintStyle: AppTheme.body(
                                  fontSize: 13.5,
                                  color: AppTheme.textMuted,
                                ),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                                isDense: true,
                                filled: false,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          PurnaSelectableChip(
                            label: 'Terdekat',
                            useGoldFillWhenSelected: true,
                            isSelected:
                                cafeProvider.sortOption == CafeSortOption.nearest,
                            onTap: () => cafeProvider
                                .setSortOption(CafeSortOption.nearest),
                          ),
                          const SizedBox(width: 8),
                          PurnaSelectableChip(
                            label: 'Stok terbanyak',
                            useGoldFillWhenSelected: true,
                            isSelected: cafeProvider.sortOption ==
                                CafeSortOption.mostStock,
                            onTap: () => cafeProvider
                                .setSortOption(CafeSortOption.mostStock),
                          ),
                          const SizedBox(width: 8),
                          PurnaSelectableChip(
                            label: 'Ada stok',
                            useGoldFillWhenSelected: true,
                            isSelected: cafeProvider.onlyHasStock,
                            onTap: () => cafeProvider.toggleOnlyHasStock(
                                !cafeProvider.onlyHasStock),
                          ),
                          const SizedBox(width: 8),
                          PurnaSelectableChip(
                            label: 'Favorit',
                            useGoldFillWhenSelected: true,
                            isSelected: cafeProvider.onlyFavorites,
                            onTap: () => cafeProvider.toggleOnlyFavorites(
                                !cafeProvider.onlyFavorites),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: cafes.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: PurnaCard(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Tidak ada cafe ditemukan',
                                  style: AppTheme.displaySerif(fontSize: 22),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Ubah kata kunci pencarian atau perbesar radius peta.',
                                  textAlign: TextAlign.center,
                                  style: AppTheme.body(
                                    fontSize: 13,
                                    color: AppTheme.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(24, 2, 24, 24),
                        itemCount: cafes.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final CafeModel cafe = cafes[index];
                          final distKm = cafe.distanceTo(userLoc);
                          final priceText = cafe.pricePerKg > 0
                              ? '${PurnaFormatUtils.formatRupiah(cafe.pricePerKg)} / kg'
                              : 'Gratis';

                          return PurnaCard(
                            padding: const EdgeInsets.all(14),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      CafeDetailView(cafeId: cafe.id),
                                ),
                              );
                            },
                            child: Column(
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    PurnaCafeImage(
                                      imageUrl: cafe.imageUrl,
                                      width: 65,
                                      height: 68,
                                      borderRadius: AppTheme.radiusMedium,
                                    ),
                                    const SizedBox(width: 13),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            cafe.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTheme.displaySerif(
                                              fontSize: 20,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            '${PurnaFormatUtils.formatDistance(distKm)}  ·  Buka hingga ${_closingTime(cafe.openingHours)}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTheme.body(
                                              fontSize: 12,
                                              color: AppTheme.textMuted,
                                            ),
                                          ),
                                          const SizedBox(height: 7),
                                          PurnaBadge(
                                            text:
                                                '${PurnaFormatUtils.formatWeight(cafe.availableStockKg)} • ${_conditionPhrase(cafe.condition)}',
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  height: 1,
                                  color: AppTheme.borderSubtle,
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      priceText,
                                      style: AppTheme.body(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'Lihat cafe',
                                          style: AppTheme.body(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.chevron_right_rounded,
                                          size: 18,
                                          color: AppTheme.textPrimary,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
