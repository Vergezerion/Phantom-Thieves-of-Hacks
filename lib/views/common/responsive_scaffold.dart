import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/location_provider.dart';
import '../cafes/cafe_list_view.dart';
import '../cafes/cafe_manage_stock_view.dart';
import '../cafes/cafe_register_view.dart';
import '../impact/eco_impact_view.dart';
import '../map/map_explorer_view.dart';
import '../pickup/pickup_requests_view.dart';
import 'role_switcher_sheet.dart';

class ResponsiveScaffold extends StatefulWidget {
  const ResponsiveScaffold({super.key});

  @override
  State<ResponsiveScaffold> createState() => _ResponsiveScaffoldState();
}

class _ResponsiveScaffoldState extends State<ResponsiveScaffold> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 800;
    final auth = context.watch<AuthProvider>();
    final locProvider = context.watch<LocationProvider>();

    // Dynamic views according to role
    final List<Widget> pages = [
      const MapExplorerView(),
      const CafeListView(),
      auth.isCafeOwner ? const CafeManageStockView() : const PickupRequestsView(),
      const EcoImpactView(),
    ];

    if (_selectedIndex >= pages.length) {
      _selectedIndex = 0;
    }

    if (isDesktop) {
      // Desktop Windows / Wide layout
      return Scaffold(
        body: Row(
          children: [
            // Left Sidebar
            Container(
              width: 260,
              color: Colors.white,
              child: Column(
                children: [
                  // App Brand Header
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryGreen,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.eco_rounded, color: Colors.white, size: 24),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppConstants.appName,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.darkGreen,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                'Ampas Kopi & Pupuk',
                                style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Role Card with Switcher button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: auth.isCafeOwner
                            ? AppTheme.coffeeBrown.withOpacity(0.08)
                            : AppTheme.primaryGreen.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: auth.isCafeOwner
                              ? AppTheme.coffeeBrown.withOpacity(0.3)
                              : AppTheme.primaryGreen.withOpacity(0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  auth.isCafeOwner ? 'MITRA CAFE' : 'PEMBUAT PUPUK',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: auth.isCafeOwner
                                        ? AppTheme.coffeeBrown
                                        : AppTheme.primaryGreen,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              InkWell(
                                onTap: () {
                                  showModalBottomSheet(
                                    context: context,
                                    builder: (_) => const RoleSwitcherSheet(),
                                  );
                                },
                                child: Text(
                                  'Ganti Peran',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue.shade700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            auth.currentUser.name,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1),
                  const SizedBox(height: 8),

                  // Nav Items
                  _buildDesktopNavItem(
                    index: 0,
                    icon: Icons.map_outlined,
                    activeIcon: Icons.map_rounded,
                    title: 'Peta & Lokasi GPS',
                  ),
                  _buildDesktopNavItem(
                    index: 1,
                    icon: Icons.storefront_outlined,
                    activeIcon: Icons.storefront_rounded,
                    title: 'Daftar Cafe',
                  ),
                  _buildDesktopNavItem(
                    index: 2,
                    icon: auth.isCafeOwner
                        ? Icons.inventory_2_outlined
                        : Icons.calendar_month_outlined,
                    activeIcon: auth.isCafeOwner
                        ? Icons.inventory_2_rounded
                        : Icons.calendar_month_rounded,
                    title: auth.isCafeOwner ? 'Kelola Stok Ampas' : 'Janji Penjemputan',
                  ),
                  _buildDesktopNavItem(
                    index: 3,
                    icon: Icons.public_outlined,
                    activeIcon: Icons.public_rounded,
                    title: 'Dampak Lingkungan',
                  ),

                  const Spacer(),
                  const Divider(height: 1),

                  // Daftarkan Cafe Baru Button
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.add_business_outlined, size: 18),
                        label: const Text('Daftarkan Cafe Baru', style: TextStyle(fontSize: 12)),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const CafeRegisterView()),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const VerticalDivider(width: 1, thickness: 1),

            // Main Content Area
            Expanded(
              child: Column(
                children: [
                  // Top Desktop Header
                  Container(
                    height: 56,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    color: Colors.white,
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            _getTitleByIndex(_selectedIndex, auth.isCafeOwner),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textDark,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 12),

                        // GPS Indicator
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: locProvider.isGpsActive ? Colors.green.shade50 : Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.gps_fixed,
                                size: 14,
                                color: locProvider.isGpsActive ? Colors.green.shade700 : Colors.blue.shade700,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                locProvider.isGpsActive ? 'GPS Aktif' : 'GPS Monas (Default)',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: locProvider.isGpsActive ? Colors.green.shade800 : Colors.blue.shade800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),

                        IconButton(
                          icon: const Icon(Icons.refresh, size: 20),
                          tooltip: 'Perbarui Lokasi GPS',
                          onPressed: () => locProvider.initLocation(),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),

                  // Active Screen
                  Expanded(
                    child: IndexedStack(
                      index: _selectedIndex,
                      children: pages,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Mobile Android Layout
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.eco_rounded, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            const Text(AppConstants.appName),
          ],
        ),
        actions: [
          // Quick Role Switcher Button
          TextButton.icon(
            icon: Icon(
              auth.isCafeOwner ? Icons.coffee_rounded : Icons.compost_rounded,
              size: 16,
              color: auth.isCafeOwner ? AppTheme.coffeeBrown : AppTheme.primaryGreen,
            ),
            label: Text(
              auth.isCafeOwner ? 'Cafe' : 'Pemupuk',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: auth.isCafeOwner ? AppTheme.coffeeBrown : AppTheme.primaryGreen,
              ),
            ),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                builder: (_) => const RoleSwitcherSheet(),
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.map_outlined),
            activeIcon: Icon(Icons.map_rounded),
            label: 'Peta',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.storefront_outlined),
            activeIcon: Icon(Icons.storefront_rounded),
            label: 'Cafe',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              auth.isCafeOwner ? Icons.inventory_2_outlined : Icons.calendar_month_outlined,
            ),
            activeIcon: Icon(
              auth.isCafeOwner ? Icons.inventory_2_rounded : Icons.calendar_month_rounded,
            ),
            label: auth.isCafeOwner ? 'Stok' : 'Jemput',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.public_outlined),
            activeIcon: Icon(Icons.public_rounded),
            label: 'Dampak',
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String title,
  }) {
    final isSelected = _selectedIndex == index;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          selected: isSelected,
          selectedTileColor: AppTheme.primaryGreen.withOpacity(0.1),
          leading: Icon(
            isSelected ? activeIcon : icon,
            color: isSelected ? AppTheme.primaryGreen : AppTheme.textMuted,
          ),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? AppTheme.primaryGreen : AppTheme.textDark,
            ),
          ),
          onTap: () {
            setState(() {
              _selectedIndex = index;
            });
          },
        ),
      ),
    );
  }

  String _getTitleByIndex(int index, bool isCafeOwner) {
    switch (index) {
      case 0:
        return 'Eksplorasi Peta & Cafe Terdekat';
      case 1:
        return 'Daftar Semua Mitra Cafe';
      case 2:
        return isCafeOwner ? 'Kelola Stok Ampas Kopi' : 'Riwayat Penjemputan Ampas';
      case 3:
        return 'Dampak Lingkungan & Keberlanjutan';
      default:
        return AppConstants.appName;
    }
  }
}
