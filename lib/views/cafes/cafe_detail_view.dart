import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/distance_calculator.dart';
import '../../providers/cafe_provider.dart';
import '../../providers/location_provider.dart';
import '../pickup/create_pickup_dialog.dart';

class CafeDetailView extends StatelessWidget {
  final String cafeId;

  const CafeDetailView({
    super.key,
    required this.cafeId,
  });

  @override
  Widget build(BuildContext context) {
    final cafeProvider = context.watch<CafeProvider>();
    final locationProvider = context.watch<LocationProvider>();
    final cafe = cafeProvider.getCafeById(cafeId);

    if (cafe == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Cafe')),
        body: const Center(child: Text('Cafe tidak ditemukan')),
      );
    }

    final userLoc = locationProvider.currentLocation;
    final distKm = cafe.distanceTo(userLoc);

    return Scaffold(
      appBar: AppBar(
        title: Text(cafe.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Tautan cafe disalin ke clipboard!')),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.calendar_month_rounded),
                  label: Text(
                    cafe.hasStock ? 'Jadwalkan Penjemputan' : 'Stok Sedang Habis',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cafe.hasStock ? AppTheme.primaryGreen : Colors.grey,
                  ),
                  onPressed: cafe.hasStock
                      ? () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (_) => CreatePickupDialog(cafe: cafe),
                          );
                        }
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                icon: const Icon(Icons.chat_bubble_outline),
                label: const Text('Chat WA'),
                onPressed: () async {
                  final cleanPhone = cafe.phone.replaceAll(RegExp(r'\D'), '');
                  final url = Uri.parse(
                    'https://wa.me/62$cleanPhone?text=Halo%20${Uri.encodeComponent(cafe.name)},%20saya%20tertarik%20mengambil%20ampas%20kopi%20dari%20aplikasi%20PurnaSeduh.',
                  );
                  if (await canLaunchUrl(url)) {
                    await launchUrl(url, mode: LaunchMode.externalApplication);
                  }
                },
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cafe Cover Image or Visual Header
            Container(
              height: 220,
              width: double.infinity,
              color: AppTheme.surfaceGreen,
              child: cafe.imageUrl.isNotEmpty
                  ? Image.network(
                      cafe.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Center(
                        child: Icon(Icons.coffee_rounded, size: 64, color: AppTheme.primaryGreen),
                      ),
                    )
                  : const Center(
                      child: Icon(Icons.coffee_rounded, size: 64, color: AppTheme.primaryGreen),
                    ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title and Rating
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          cafe.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textDark,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.star, size: 16, color: Colors.amber),
                            const SizedBox(width: 4),
                            Text(
                              cafe.rating.toString(),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Distance and Address
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, color: AppTheme.primaryGreen, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        '${GeoDistanceUtil.formatDistance(distKm)} dari lokasi Anda',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    cafe.address,
                    style: const TextStyle(fontSize: 14, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 12),

                  // Open Google Maps Button
                  InkWell(
                    onTap: () async {
                      final url = Uri.parse(
                        'https://www.google.com/maps/search/?api=1&query=${cafe.latitude},${cafe.longitude}',
                      );
                      if (await canLaunchUrl(url)) {
                        await launchUrl(url, mode: LaunchMode.externalApplication);
                      }
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.directions_outlined, color: Colors.blue, size: 18),
                        SizedBox(width: 6),
                        Text(
                          'Petunjuk Arah (Buka di Google Maps)',
                          style: TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 14),

                  // Ketersediaan Ampas Kopi Box
                  const Text(
                    'Ketersediaan Ampas Kopi',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceGreen.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.lightGreen.withOpacity(0.5)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: const BoxDecoration(
                                color: AppTheme.primaryGreen,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.compost, color: Colors.white, size: 24),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Stok Siap Diambil Saat Ini',
                                    style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                                  ),
                                  Text(
                                    '${cafe.availableStockKg} Kilogram',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryGreen,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: cafe.isFree ? Colors.green.shade100 : Colors.amber.shade100,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                CurrencyFormatter.formatPrice(cafe.pricePerKg),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: cafe.isFree ? Colors.green.shade800 : Colors.brown.shade800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Divider(height: 1),
                        const SizedBox(height: 14),

                        // Specs
                        _buildSpecRow(
                          icon: Icons.grain_rounded,
                          title: 'Kondisi Ampas',
                          value: cafe.condition.label,
                          description: cafe.condition.description,
                        ),
                        const SizedBox(height: 10),
                        _buildSpecRow(
                          icon: Icons.shopping_bag_outlined,
                          title: 'Ketentuan Wadah',
                          value: cafe.requiresContainer
                              ? 'Bawa wadah / ember / karung sendiri'
                              : 'Wadah disediakan cafe',
                          description: 'Membantu mengurangi sampah plastik sekali pakai.',
                        ),
                        const SizedBox(height: 10),
                        _buildSpecRow(
                          icon: Icons.access_time_rounded,
                          title: 'Jam Operasional / Pengambilan',
                          value: cafe.openingHours,
                          description: 'Disarankan mengambil sebelum cafe tutup.',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Tentang Cafe & Kontak
                  const Text(
                    'Tentang Cafe & Penanganan Limbah',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    cafe.description,
                    style: const TextStyle(fontSize: 14, height: 1.5, color: AppTheme.textDark),
                  ),
                  const SizedBox(height: 16),

                  // Info PIC
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          backgroundColor: AppTheme.lightCoffee,
                          child: Icon(Icons.person, color: Colors.white),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                cafe.ownerName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                'Pengelola Cafe • ${cafe.phone}',
                                style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecRow({
    required IconData icon,
    required String title,
    required String value,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppTheme.primaryGreen),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
              ),
              Text(
                value,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
              Text(
                description,
                style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
