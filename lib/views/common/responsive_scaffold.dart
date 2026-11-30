import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../account/account_view.dart';
import '../cafes/cafe_manage_stock_view.dart';
import '../map/map_explorer_view.dart';
import '../pickup/pickup_requests_view.dart';
import 'purna_ui_components.dart';

/// Controller navigasi utama agar child screens (`P05`, `C07`, `P07`, `C04`)
/// bisa berpindah tab atau membuka dashboard stok Coffee Shop (`C01`).
class MainShellController extends InheritedWidget {
  final int selectedIndex;
  final bool isShowingCoffeeShopStock;
  final ValueChanged<int> setTab;
  final VoidCallback openCoffeeShopStockDashboard;

  const MainShellController({
    super.key,
    required this.selectedIndex,
    required this.isShowingCoffeeShopStock,
    required this.setTab,
    required this.openCoffeeShopStockDashboard,
    required super.child,
  });

  static MainShellController? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<MainShellController>();
  }

  @override
  bool updateShouldNotify(MainShellController oldWidget) {
    return selectedIndex != oldWidget.selectedIndex ||
        isShowingCoffeeShopStock != oldWidget.isShowingCoffeeShopStock;
  }
}

class ResponsiveScaffold extends StatefulWidget {
  const ResponsiveScaffold({super.key});

  static void Function(int index, {bool showCoffeeShopStock})? _activeNavigator;

  static void navigateTo({int tabIndex = 0, bool showCoffeeShopStock = false}) {
    _activeNavigator?.call(tabIndex, showCoffeeShopStock: showCoffeeShopStock);
  }

  @override
  State<ResponsiveScaffold> createState() => _ResponsiveScaffoldState();
}

class _ResponsiveScaffoldState extends State<ResponsiveScaffold> {
  int _selectedIndex = 0;
  bool _showingCoffeeShopStock = false;
  UserRole? _lastRole;

  @override
  void initState() {
    super.initState();
    ResponsiveScaffold._activeNavigator = (int index, {bool showCoffeeShopStock = false}) {
      if (!mounted) return;
      setState(() {
        _selectedIndex = index;
        _showingCoffeeShopStock = showCoffeeShopStock;
      });
    };
  }

  @override
  void dispose() {
    ResponsiveScaffold._activeNavigator = null;
    super.dispose();
  }

  static const List<PurnaNavItem> _navItems = [
    PurnaNavItem(
      label: 'Jelajahi',
      icon: Icons.map_outlined,
      activeIcon: Icons.map_rounded,
    ),
    PurnaNavItem(
      label: 'Penjemputan',
      icon: Icons.assignment_outlined,
      activeIcon: Icons.assignment_rounded,
    ),
    PurnaNavItem(
      label: 'Akun',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
    ),
  ];

  void _setTab(int index) {
    setState(() {
      _selectedIndex = index;
      _showingCoffeeShopStock = false;
    });
  }

  void _openCoffeeShopStockDashboard() {
    setState(() {
      _showingCoffeeShopStock = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (_lastRole != auth.currentRole) {
      _lastRole = auth.currentRole;
      _selectedIndex = 0;
      _showingCoffeeShopStock = auth.isCafeOwner;
    }

    final Widget activeBody;
    if (auth.isCafeOwner && _showingCoffeeShopStock) {
      activeBody = const CafeManageStockView();
    } else {
      switch (_selectedIndex) {
        case 0:
          activeBody = const MapExplorerView();
          break;
        case 1:
          activeBody = const PickupRequestsView();
          break;
        case 2:
          activeBody = const AccountView();
          break;
        default:
          activeBody = const MapExplorerView();
      }
    }

    return MainShellController(
      selectedIndex: _selectedIndex,
      isShowingCoffeeShopStock: _showingCoffeeShopStock,
      setTab: _setTab,
      openCoffeeShopStockDashboard: _openCoffeeShopStockDashboard,
      child: Scaffold(
        backgroundColor: AppTheme.bgCream,
        body: SafeArea(
          bottom: false,
          child: PurnaMobileFrame(
            child: activeBody,
          ),
        ),
        bottomNavigationBar: PurnaBottomNavBar(
          currentIndex: (auth.isCafeOwner && _showingCoffeeShopStock)
              ? -1
              : _selectedIndex,
          onTap: _setTab,
          items: _navItems,
        ),
      ),
    );
  }
}
