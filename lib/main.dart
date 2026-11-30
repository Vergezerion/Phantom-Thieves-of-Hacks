import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_constants.dart';
import 'core/constants/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/cafe_provider.dart';
import 'providers/location_provider.dart';
import 'providers/pickup_provider.dart';
import 'views/auth/role_selection_view.dart';
import 'views/common/responsive_scaffold.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PurnaSeduhApp());
}

class PurnaSeduhApp extends StatelessWidget {
  const PurnaSeduhApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => LocationProvider()),
        ChangeNotifierProvider(create: (_) => CafeProvider()),
        ChangeNotifierProvider(create: (_) => PickupProvider()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.isInitializing) {
      return const Scaffold(
        backgroundColor: AppTheme.bgCream,
        body: Center(
          child: CircularProgressIndicator(
            color: AppTheme.primaryBrown,
          ),
        ),
      );
    }

    if (auth.isAuthenticated) {
      return const ResponsiveScaffold();
    }

    return const RoleSelectionView();
  }
}
