import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_theme.dart';
import '../../core/utils/map_crs.dart';
import '../../models/cafe_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cafe_provider.dart';
import '../../providers/location_provider.dart';
import '../cafes/cafe_detail_view.dart';
import '../cafes/cafe_list_view.dart';
import '../common/purna_ui_components.dart';
import '../common/responsive_scaffold.dart';
import '../common/role_switcher_sheet.dart';

/// Layar Eksplorasi Peta untuk Pemupuk (`P01 · Jelajahi pemupuk`)
/// dan Coffee Shop (`C07 · Jelajahi coffee shop`).
class MapExplorerView extends StatefulWidget {
  const MapExplorerView({super.key});

  @override
  State<MapExplorerView> createState() => _MapExplorerViewState();
}

class _MapExplorerViewState extends State<MapExplorerView> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  bool _mapReady = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _moveCamera(LatLng target, double zoom) {
    if (!_mapReady) return;
    try {
      _mapController.move(target, zoom);
    } catch (_) {}
  }

  double _zoomForRadius(double radiusKm) {
    if (radiusKm <= 0) return 12.2;
    if (radiusKm <= 1.0) return 15.0;
    if (radiusKm <= 3.0) return 13.8;
    if (radiusKm <= 5.0) return 13.0;
    return 12.0;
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

  void _openFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => const _ExploreFilterSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final locationProvider = context.watch<LocationProvider>();
    final cafeProvider = context.watch<CafeProvider>();

    final userLoc = locationProvider.currentLocation;
    final maxRadius = locationProvider.searchRadiusKm;
    final filteredCafes = cafeProvider.getFilteredCafes(
      userLocation: userLoc,
      maxRadiusKm: maxRadius,
      userId: auth.currentUser.id,
    );

    final ownCafe = cafeProvider.getCafeById(auth.activeCafeId);
    final CafeModel? featuredCafe = auth.isCafeOwner
        ? (ownCafe ??
            cafeProvider.selectedCafe ??
            (filteredCafes.isNotEmpty
                ? filteredCafes.first
                : (cafeProvider.allCafes.isNotEmpty
                    ? cafeProvider.allCafes.first
                    : null)))
        : (filteredCafes.contains(cafeProvider.selectedCafe)
            ? cafeProvider.selectedCafe
            : (filteredCafes.isNotEmpty
                ? filteredCafes.first
                : cafeProvider.selectedCafe));

    final visibleMarkersCafes =
        filteredCafes.isNotEmpty ? filteredCafes : cafeProvider.allCafes;

    return Container(
      color: AppTheme.bgCream,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header PurnaSeduh + badge peran
            PurnaHeader(
              roleLabel: auth.isCafeOwner ? 'Coffee shop' : 'Pemupuk',
              onRoleTap: () {
                showModalBottomSheet(
                  context: context,
                  backgroundColor: Colors.transparent,
                  builder: (_) => const RoleSwitcherSheet(),
                );
              },
            ),

            // Judul editorial & lokasi
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Jelajahi cafe',
                    style: AppTheme.displaySerif(
                      fontSize: 34,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Sekitar ${auth.currentUser.domicile.isNotEmpty ? auth.currentUser.domicile : 'Menteng, Jakarta'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.body(
                            fontSize: 13,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: AppTheme.textPrimary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Search Bar (#FFFDF7, border #F7EFDC, radius 12)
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
                              hintText: 'Cari cafe atau lokasi',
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
                        if (_searchController.text.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              _searchController.clear();
                              cafeProvider.setSearchQuery('');
                            },
                            child: const Padding(
                              padding: EdgeInsets.only(right: 6),
                              child: Icon(
                                Icons.close_rounded,
                                size: 17,
                                color: AppTheme.textMuted,
                              ),
                            ),
                          ),
                        GestureDetector(
                          onTap: () => _openFilterSheet(context),
                          child: const Icon(
                            Icons.tune_rounded,
                            size: 20,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Area Peta Interaktif (341px height, #EBE3D0)
            SizedBox(
              height: 341,
              width: double.infinity,
              child: Container(
                color: AppTheme.surfaceMapBg,
                child: Stack(
                  children: [
                    FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        crs: const Epsg3857NoRepeat(),
                        initialCenter: userLoc,
                        initialZoom: _zoomForRadius(maxRadius),
                        minZoom: 5.0,
                        maxZoom: 18.0,
                        cameraConstraint: CameraConstraint.contain(
                          bounds: LatLngBounds(
                            const LatLng(-85.0, -180.0),
                            const LatLng(85.0, 180.0),
                          ),
                        ),
                        onMapReady: () {
                          _mapReady = true;
                        },
                      ),
                      children: [
                        ColorFiltered(
                          colorFilter: AppMapStyle.warmTileFilter,
                          child: TileLayer(
                            urlTemplate:
                                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.purnaseduh.app',
                            panBuffer: 1,
                          ),
                        ),
                        MarkerLayer(
                          markers: [
                            // User GPS Marker (#60412D circle + #FFFDF7 stroke)
                            Marker(
                              point: userLoc,
                              width: 18,
                              height: 18,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryBrown,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppTheme.surfaceCard,
                                    width: 3,
                                  ),
                                ),
                              ),
                            ),

                            // Cafe Pill Markers
                            ...visibleMarkersCafes.map((cafe) {
                              final isSelected =
                                  featuredCafe?.id == cafe.id;
                              final weightLabel =
                                  PurnaFormatUtils.formatWeight(
                                cafe.availableStockKg,
                              );
                              return Marker(
                                point: cafe.location,
                                width: isSelected ? 116 : 88,
                                height: 38,
                                child: Center(
                                  child: GestureDetector(
                                    onTap: () {
                                      cafeProvider.selectCafe(cafe);
                                      _moveCamera(
                                        cafe.location,
                                        _zoomForRadius(maxRadius),
                                      );
                                    },
                                    child: Container(
                                      height: 36,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? AppTheme.primaryBrown
                                            : AppTheme.surfaceCard,
                                        borderRadius: BorderRadius.circular(
                                          AppTheme.radiusMedium,
                                        ),
                                        border: isSelected
                                            ? null
                                            : Border.all(
                                                color: AppTheme.borderDefault,
                                                width: 1,
                                              ),
                                      ),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (isSelected) ...[
                                              const Icon(
                                                Icons.coffee_outlined,
                                                size: 16,
                                                color: AppTheme.surfaceCard,
                                              ),
                                              const SizedBox(width: 5),
                                            ],
                                            Text(
                                              weightLabel,
                                              style: AppTheme.body(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color: isSelected
                                                    ? AppTheme.surfaceCard
                                                    : AppTheme.textPrimary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ],
                    ),

                    // Dashed radius overlay matching Figma
                    if (maxRadius > 0)
                      IgnorePointer(
                        child: Center(
                          child: CustomPaint(
                            size: const Size(258, 258),
                            painter: _DashedRadiusPainter(),
                          ),
                        ),
                      ),

                    // Top Radius Filter Chips (1 km, 3 km, 5 km, 10 km, Semua)
                    Positioned(
                      top: 14,
                      left: 0,
                      right: 0,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Row(
                          children: [
                            ...AppConstants.radiusOptions.map((r) {
                              final label = '${r.toInt()} km';
                              final isSelected = maxRadius == r;
                              return Padding(
                                padding: const EdgeInsets.only(right: 7),
                                child: _RadiusChip(
                                  label: label,
                                  isSelected: isSelected,
                                  onTap: () {
                                    locationProvider.setSearchRadius(r);
                                    _moveCamera(userLoc, _zoomForRadius(r));
                                  },
                                ),
                              );
                            }),
                            _RadiusChip(
                              label: 'Semua',
                              isSelected: maxRadius <= 0,
                              onTap: () {
                                locationProvider.setSearchRadius(0.0);
                                _moveCamera(userLoc, _zoomForRadius(0.0));
                              },
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Bottom-left © OpenStreetMap attribution
                    Positioned(
                      left: 12,
                      bottom: 10,
                      child: Text(
                        '© OpenStreetMap',
                        style: AppTheme.body(
                          fontSize: 10,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ),

                    // Bottom-right GPS Recenter Button (43x43, #FFFDF7, radius 8)
                    Positioned(
                      right: 24,
                      bottom: 16,
                      child: GestureDetector(
                        onTap: () async {
                          await locationProvider.initLocation();
                          _moveCamera(
                            locationProvider.currentLocation,
                            _zoomForRadius(locationProvider.searchRadiusKm),
                          );
                        },
                        child: Container(
                          width: 43,
                          height: 43,
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceCard,
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusMedium),
                            border: Border.all(
                              color: AppTheme.borderDefault,
                              width: 1,
                            ),
                          ),
                          child: const Icon(
                            Icons.gps_fixed_rounded,
                            size: 20,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Section: Cafe terdekat (P01) or Cafe kamu di peta (C07)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          auth.isCafeOwner
                              ? 'Cafe kamu di peta'
                              : 'Cafe terdekat',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.displaySerif(
                            fontSize: 24,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: () {
                          if (auth.isCafeOwner) {
                            MainShellController.maybeOf(context)
                                ?.openCoffeeShopStockDashboard();
                          } else {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const CafeListView(),
                              ),
                            );
                          }
                        },
                        child: Text(
                          auth.isCafeOwner ? 'Kelola' : 'Lihat semua',
                          style: AppTheme.body(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (featuredCafe == null)
                    PurnaCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Belum ada cafe di radius ini',
                            style: AppTheme.displaySerif(fontSize: 20),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Coba pilih radius lebih besar atau ketuk "Semua".',
                            style: AppTheme.body(
                              fontSize: 12.5,
                              color: AppTheme.textMuted,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    _FeaturedCafeCard(
                      cafe: featuredCafe,
                      distanceKm: featuredCafe.distanceTo(userLoc),
                      closingTime: _closingTime(featuredCafe.openingHours),
                      conditionPhrase:
                          _conditionPhrase(featuredCafe.condition),
                      actionLabel:
                          auth.isCafeOwner ? 'Kelola cafe' : 'Lihat cafe',
                      onTap: () {
                        if (auth.isCafeOwner) {
                          MainShellController.maybeOf(context)
                              ?.openCoffeeShopStockDashboard();
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  CafeDetailView(cafeId: featuredCafe.id),
                            ),
                          );
                        }
                      },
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

class _RadiusChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _RadiusChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.accentGold : AppTheme.surfaceCard,
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          border: isSelected
              ? null
              : Border.all(color: AppTheme.borderSubtle, width: 1),
        ),
        child: Text(
          label,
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

class _FeaturedCafeCard extends StatelessWidget {
  final CafeModel cafe;
  final double distanceKm;
  final String closingTime;
  final String conditionPhrase;
  final String actionLabel;
  final VoidCallback onTap;

  const _FeaturedCafeCard({
    required this.cafe,
    required this.distanceKm,
    required this.closingTime,
    required this.conditionPhrase,
    required this.actionLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final priceText = cafe.pricePerKg > 0
        ? '${PurnaFormatUtils.formatRupiah(cafe.pricePerKg)} / kg'
        : 'Gratis';

    return PurnaCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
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
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                      '${PurnaFormatUtils.formatDistance(distanceKm)}  ·  Buka hingga $closingTime',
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
                          '${PurnaFormatUtils.formatWeight(cafe.availableStockKg)} • $conditionPhrase',
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            height: 1,
            width: double.infinity,
            color: AppTheme.borderSubtle,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                priceText,
                style: AppTheme.body(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    actionLabel,
                    style: AppTheme.body(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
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
  }
}

class _DashedRadiusPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final fillPaint = Paint()
      ..color = AppTheme.textMuted.withValues(alpha: 0.06)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, fillPaint);

    final dashPaint = Paint()
      ..color = AppTheme.textMuted.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    const int dashes = 48;
    const double fullCircle = 2 * math.pi;
    const double step = fullCircle / dashes;
    for (int i = 0; i < dashes; i++) {
      final startAngle = i * step;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        step * 0.55,
        false,
        dashPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ExploreFilterSheet extends StatelessWidget {
  const _ExploreFilterSheet();

  @override
  Widget build(BuildContext context) {
    final cafeProvider = context.watch<CafeProvider>();

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
      decoration: const BoxDecoration(
        color: AppTheme.bgCream,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.radiusLarge),
        ),
        border: Border(top: BorderSide(color: AppTheme.borderDefault)),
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
            const SizedBox(height: 16),
            Text(
              'Filter pencarian',
              style: AppTheme.displaySerif(fontSize: 26),
            ),
            const SizedBox(height: 14),
            Text(
              'Urutkan berdasarkan',
              style: AppTheme.body(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                PurnaSelectableChip(
                  label: 'Terdekat',
                  isSelected: cafeProvider.sortOption == CafeSortOption.nearest,
                  onTap: () => cafeProvider.setSortOption(CafeSortOption.nearest),
                ),
                PurnaSelectableChip(
                  label: 'Stok terbanyak',
                  isSelected:
                      cafeProvider.sortOption == CafeSortOption.mostStock,
                  onTap: () =>
                      cafeProvider.setSortOption(CafeSortOption.mostStock),
                ),
                PurnaSelectableChip(
                  label: 'Harga terendah',
                  isSelected:
                      cafeProvider.sortOption == CafeSortOption.freeFirst,
                  onTap: () =>
                      cafeProvider.setSortOption(CafeSortOption.freeFirst),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Ketersediaan',
              style: AppTheme.body(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                PurnaSelectableChip(
                  label: 'Hanya ada stok',
                  isSelected: cafeProvider.onlyHasStock,
                  onTap: () =>
                      cafeProvider.toggleOnlyHasStock(!cafeProvider.onlyHasStock),
                ),
                PurnaSelectableChip(
                  label: 'Gratis saja',
                  isSelected: cafeProvider.onlyFree,
                  onTap: () => cafeProvider.toggleOnlyFree(!cafeProvider.onlyFree),
                ),
                PurnaSelectableChip(
                  label: 'Favorit saya',
                  isSelected: cafeProvider.onlyFavorites,
                  onTap: () => cafeProvider
                      .toggleOnlyFavorites(!cafeProvider.onlyFavorites),
                ),
              ],
            ),
            const SizedBox(height: 20),
            PurnaPrimaryButton(
              label: 'Terapkan filter',
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
