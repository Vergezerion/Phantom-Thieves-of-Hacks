import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/distance_calculator.dart';
import '../../models/cafe_model.dart';
import '../../providers/cafe_provider.dart';
import '../../providers/location_provider.dart';
import '../cafes/cafe_detail_view.dart';

class MapExplorerView extends StatefulWidget {
  const MapExplorerView({super.key});

  @override
  State<MapExplorerView> createState() => _MapExplorerViewState();
}

class _MapExplorerViewState extends State<MapExplorerView> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _recenterToUser(LatLng userLoc) {
    _mapController.move(userLoc, 14.5);
  }

  void _zoomToCafe(CafeModel cafe) {
    _mapController.move(cafe.location, 15.5);
  }

  @override
  Widget build(BuildContext context) {
    final locationProvider = context.watch<LocationProvider>();
    final cafeProvider = context.watch<CafeProvider>();

    final userLoc = locationProvider.currentLocation;
    final maxRadius = locationProvider.searchRadiusKm;
    final cafes = cafeProvider.getFilteredCafes(
      userLocation: userLoc,
      maxRadiusKm: maxRadius,
    );
    final selectedCafe = cafeProvider.selectedCafe;

    return Scaffold(
      body: Stack(
        children: [
          // 1. OpenStreetMap
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: userLoc,
              initialZoom: 14.0,
              minZoom: 4.0,
              maxZoom: 18.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.purnaseduh.app',
              ),

              // Radius circle around user GPS
              if (maxRadius > 0)
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: userLoc,
                      radius: maxRadius * 1000, // in meters
                      useRadiusInMeter: true,
                      color: AppTheme.primaryGreen.withOpacity(0.08),
                      borderColor: AppTheme.primaryGreen.withOpacity(0.4),
                      borderStrokeWidth: 1.5,
                    ),
                  ],
                ),

              // Markers: User GPS + Cafes
              MarkerLayer(
                markers: [
                  // User GPS Marker
                  Marker(
                    point: userLoc,
                    width: 44,
                    height: 44,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.blue.withOpacity(0.2),
                          ),
                        ),
                        Container(
                          width: 18,
                          height: 18,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.blueAccent,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(Icons.person, color: Colors.white, size: 12),
                        ),
                      ],
                    ),
                  ),

                  // Cafe Markers
                  ...cafes.map((cafe) {
                    final isSelected = selectedCafe?.id == cafe.id;
                    return Marker(
                      point: cafe.location,
                      width: isSelected ? 56 : 46,
                      height: isSelected ? 56 : 46,
                      child: GestureDetector(
                        onTap: () {
                          cafeProvider.selectCafe(cafe);
                          _zoomToCafe(cafe);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: isSelected ? AppTheme.darkGreen : AppTheme.primaryGreen,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: isSelected ? 3 : 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: (isSelected ? AppTheme.darkGreen : Colors.black)
                                    .withOpacity(0.35),
                                blurRadius: 6,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Icon(
                                Icons.coffee_rounded,
                                color: Colors.white,
                                size: isSelected ? 26 : 22,
                              ),
                              if (cafe.availableStockKg > 0)
                                Positioned(
                                  top: 0,
                                  right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: const BoxDecoration(
                                      color: Colors.amber,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      '${cafe.availableStockKg.round()}',
                                      style: const TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),

          // 2. Top Floating Controls: Search & Radius Chips
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Search Bar
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (val) => cafeProvider.setSearchQuery(val),
                      decoration: InputDecoration(
                        hintText: 'Cari cafe terdekat atau daerah...',
                        prefixIcon: const Icon(Icons.search, color: AppTheme.primaryGreen),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 20),
                                onPressed: () {
                                  _searchController.clear();
                                  cafeProvider.setSearchQuery('');
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Radius Chips Horizontal Bar
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ...AppConstants.radiusOptions.map((radius) {
                          final isSelected = maxRadius == radius;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text('${radius.toInt()} km'),
                              selected: isSelected,
                              onSelected: (_) {
                                locationProvider.setSearchRadius(radius);
                              },
                              backgroundColor: Colors.white,
                              selectedColor: AppTheme.primaryGreen,
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : AppTheme.textDark,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                fontSize: 13,
                              ),
                              elevation: 2,
                              pressElevation: 4,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                                side: BorderSide(
                                  color: isSelected ? AppTheme.primaryGreen : Colors.transparent,
                                ),
                              ),
                            ),
                          );
                        }),
                        // Option: Semua Jarak
                        FilterChip(
                          label: const Text('Semua'),
                          selected: maxRadius == 0,
                          onSelected: (_) {
                            locationProvider.setSearchRadius(0);
                          },
                          backgroundColor: Colors.white,
                          selectedColor: AppTheme.primaryGreen,
                          labelStyle: TextStyle(
                            color: maxRadius == 0 ? Colors.white : AppTheme.textDark,
                            fontWeight: maxRadius == 0 ? FontWeight.bold : FontWeight.normal,
                            fontSize: 13,
                          ),
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              color: maxRadius == 0 ? AppTheme.primaryGreen : Colors.transparent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 3. Floating Re-Center Button
          Positioned(
            right: 16,
            bottom: selectedCafe != null ? 220 : 30,
            child: FloatingActionButton.small(
              heroTag: 'recenter_gps',
              backgroundColor: Colors.white,
              foregroundColor: AppTheme.primaryGreen,
              elevation: 4,
              onPressed: () => _recenterToUser(userLoc),
              tooltip: 'Pusatkan ke Lokasi GPS Saya',
              child: const Icon(Icons.my_location),
            ),
          ),

          // 4. Bottom Cafe Preview Card (when a cafe is selected)
          if (selectedCafe != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: SafeArea(
                child: _buildCafePreviewCard(
                  context,
                  cafe: selectedCafe,
                  userLoc: userLoc,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCafePreviewCard(
    BuildContext context, {
    required CafeModel cafe,
    required LatLng userLoc,
  }) {
    final distKm = cafe.distanceTo(userLoc);

    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Cafe Image or Icon Box
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 68,
                    height: 68,
                    color: AppTheme.surfaceGreen,
                    child: cafe.imageUrl.isNotEmpty
                        ? Image.network(
                            cafe.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.coffee_rounded,
                              size: 36,
                              color: AppTheme.primaryGreen,
                            ),
                          )
                        : const Icon(
                            Icons.coffee_rounded,
                            size: 36,
                            color: AppTheme.primaryGreen,
                          ),
                  ),
                ),
                const SizedBox(width: 14),

                // Cafe Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              cafe.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textDark,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.amber.shade100,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.star, size: 14, color: Colors.amber),
                                const SizedBox(width: 3),
                                Text(
                                  cafe.rating.toString(),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.near_me_outlined, size: 14, color: AppTheme.primaryGreen),
                          const SizedBox(width: 4),
                          Text(
                            GeoDistanceUtil.formatDistance(distKm),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primaryGreen,
                            ),
                          ),
                          const Text(' • ', style: TextStyle(color: Colors.grey)),
                          Expanded(
                            child: Text(
                              cafe.address,
                              style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Tags: Stock & Condition & Price
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: cafe.hasStock
                                  ? AppTheme.primaryGreen.withOpacity(0.12)
                                  : Colors.red.shade50,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              cafe.hasStock
                                  ? 'Stok: ${cafe.availableStockKg} kg'
                                  : 'Stok Habis',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: cafe.hasStock ? AppTheme.primaryGreen : Colors.red,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              cafe.condition.label,
                              style: const TextStyle(fontSize: 11, color: AppTheme.textDark),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: cafe.isFree
                                  ? Colors.green.shade50
                                  : Colors.amber.shade50,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              CurrencyFormatter.formatPrice(cafe.pricePerKg),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: cafe.isFree ? Colors.green.shade800 : Colors.brown.shade800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.info_outline, size: 18),
                    label: const Text('Lihat Detail & Jemput'),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CafeDetailView(cafeId: cafe.id),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filledTonal(
                  icon: const Icon(Icons.chat_bubble_outline, color: AppTheme.primaryGreen),
                  tooltip: 'Chat WhatsApp',
                  onPressed: () async {
                    final cleanPhone = cafe.phone.replaceAll(RegExp(r'\D'), '');
                    final url = Uri.parse('https://wa.me/62$cleanPhone?text=Halo%20${Uri.encodeComponent(cafe.name)},%20saya%20tertarik%20mengambil%20ampas%20kopi%20dari%20aplikasi%20PurnaSeduh.');
                    if (await canLaunchUrl(url)) {
                      await launchUrl(url, mode: LaunchMode.externalApplication);
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
