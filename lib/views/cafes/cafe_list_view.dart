import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/distance_calculator.dart';
import '../../models/cafe_model.dart';
import '../../providers/cafe_provider.dart';
import '../../providers/location_provider.dart';
import 'cafe_detail_view.dart';
import 'cafe_register_view.dart';

class CafeListView extends StatelessWidget {
  const CafeListView({super.key});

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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Mitra Cafe'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_location_alt_outlined),
            tooltip: 'Daftarkan Cafe Baru',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CafeRegisterView()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter & Search Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: Colors.white,
            child: Column(
              children: [
                // Search field
                TextField(
                  onChanged: (val) => cafeProvider.setSearchQuery(val),
                  decoration: InputDecoration(
                    hintText: 'Cari cafe atau area...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Sort Dropdown & Toggle Filters
                Row(
                  children: [
                    // Sort
                    Expanded(
                      child: DropdownButtonFormField<CafeSortOption>(
                        value: cafeProvider.sortOption,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: 'Urutkan',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: CafeSortOption.nearest,
                            child: Text('Terdekat (GPS)', style: TextStyle(fontSize: 13)),
                          ),
                          DropdownMenuItem(
                            value: CafeSortOption.mostStock,
                            child: Text('Stok Terbanyak', style: TextStyle(fontSize: 13)),
                          ),
                          DropdownMenuItem(
                            value: CafeSortOption.freeFirst,
                            child: Text('Gratis Dahulu', style: TextStyle(fontSize: 13)),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) cafeProvider.setSortOption(val);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Filter Stock Only
                    FilterChip(
                      label: const Text('Ada Stok', style: TextStyle(fontSize: 12)),
                      selected: cafeProvider.onlyHasStock,
                      onSelected: (val) => cafeProvider.toggleOnlyHasStock(val),
                      selectedColor: AppTheme.primaryGreen.withOpacity(0.15),
                      checkmarkColor: AppTheme.primaryGreen,
                    ),
                    const SizedBox(width: 6),

                    // Filter Free Only
                    FilterChip(
                      label: const Text('Gratis', style: TextStyle(fontSize: 12)),
                      selected: cafeProvider.onlyFree,
                      onSelected: (val) => cafeProvider.toggleOnlyFree(val),
                      selectedColor: Colors.green.shade100,
                      checkmarkColor: Colors.green.shade800,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Total Count bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.grey.shade100,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Menampilkan ${cafes.length} cafe (${maxRadius == 0 ? "Semua Radius" : "Radius < ${maxRadius.toInt()} km"})',
                  style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                ),
                Text(
                  'GPS: ${userLoc.latitude.toStringAsFixed(3)}, ${userLoc.longitude.toStringAsFixed(3)}',
                  style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                ),
              ],
            ),
          ),

          // List View
          Expanded(
            child: cafes.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.store_mall_directory_outlined, size: 54, color: Colors.grey),
                        const SizedBox(height: 12),
                        const Text(
                          'Tidak ada cafe yang sesuai kriteria',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Coba perbesar radius pencarian atau ubah kata kunci.',
                          style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            locationProvider.setSearchRadius(0);
                            cafeProvider.setSearchQuery('');
                            cafeProvider.toggleOnlyHasStock(false);
                            cafeProvider.toggleOnlyFree(false);
                          },
                          child: const Text('Reset Filter & Tampilkan Semua'),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: cafes.length,
                    itemBuilder: (context, index) {
                      final cafe = cafes[index];
                      return _buildCafeListItem(context, cafe: cafe, userLoc: userLoc);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCafeListItem(
    BuildContext context, {
    required CafeModel cafe,
    required LatLng userLoc,
  }) {
    final distKm = cafe.distanceTo(userLoc);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CafeDetailView(cafeId: cafe.id),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Thumbnail
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 72,
                  height: 72,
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

              // Details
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
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textDark,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.amber.shade100,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.star, size: 12, color: Colors.amber),
                              const SizedBox(width: 2),
                              Text(
                                cafe.rating.toString(),
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),

                    // Distance and Address
                    Row(
                      children: [
                        const Icon(Icons.near_me_outlined, size: 13, color: AppTheme.primaryGreen),
                        const SizedBox(width: 3),
                        Text(
                          GeoDistanceUtil.formatDistance(distKm),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryGreen,
                          ),
                        ),
                        const Text(' • ', style: TextStyle(color: Colors.grey)),
                        Expanded(
                          child: Text(
                            cafe.address,
                            style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Stock, condition, price badges
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: cafe.hasStock
                                ? AppTheme.primaryGreen.withOpacity(0.12)
                                : Colors.red.shade50,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            cafe.hasStock ? '${cafe.availableStockKg} kg' : 'Habis',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: cafe.hasStock ? AppTheme.primaryGreen : Colors.red,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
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
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: cafe.isFree ? Colors.green.shade50 : Colors.amber.shade50,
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
        ),
      ),
    );
  }
}
