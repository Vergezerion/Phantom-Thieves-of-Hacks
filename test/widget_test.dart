import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:purna_seduh/core/constants/app_constants.dart';
import 'package:purna_seduh/main.dart';
import 'package:purna_seduh/views/common/purna_ui_components.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('PurnaSeduhApp smoke test shows RoleSelectionView',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const PurnaSeduhApp());
    await tester.pumpAndSettle();

    expect(find.text(AppConstants.appName), findsWidgets);
    expect(find.text('Pilih jenis akun'), findsOneWidget);
  });

  testWidgets('Authenticated Pemupuk renders body above bottom nav on desktop size',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    SharedPreferences.setMockInitialValues({
      'purnaseduh_session_user_v1': jsonEncode({
        'id': 'user-pemupuk-001',
        'name': 'Ayu Lestari',
        'email': 'ayu@contoh.id',
        'phone': '0812 3456 7890',
        'role': 'fertilizerMaker',
        'domicile': 'Menteng, Jakarta Pusat',
      }),
      'purnaseduh_session_token_v1': 'local-jwt-test',
    });

    await tester.pumpWidget(const PurnaSeduhApp());
    await tester.pumpAndSettle();

    expect(find.text('Jelajahi cafe'), findsOneWidget);
    expect(find.text('Cafe terdekat'), findsOneWidget);

    final navRect = tester.getRect(find.byType(PurnaBottomNavBar));
    expect(navRect.height, lessThanOrEqualTo(80));
    expect(navRect.top, greaterThan(650));

    // Switch to Penjemputan (P04) and Akun (P07)
    await tester.tap(find.text('Penjemputan'));
    await tester.pumpAndSettle();
    expect(find.text('Penjemputan saya'), findsOneWidget);

    await tester.tap(find.text('Akun'));
    await tester.pumpAndSettle();
    expect(find.text('Akun saya'), findsOneWidget);
  });

  testWidgets('Authenticated Coffee Shop renders C01, C07, C02, C04',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    SharedPreferences.setMockInitialValues({
      'purnaseduh_session_user_v1': jsonEncode({
        'id': 'user-cafe-001',
        'name': 'Raka Pratama',
        'email': 'halo@kopituku.id',
        'phone': '0813 9876 5432',
        'role': 'cafeOwner',
        'associatedCafeId': 'cafe-001',
      }),
      'purnaseduh_session_token_v1': 'local-jwt-test',
    });

    await tester.pumpWidget(const PurnaSeduhApp());
    await tester.pumpAndSettle();

    expect(find.text('Selamat pagi, Mitra.'), findsOneWidget);

    final navRect = tester.getRect(find.byType(PurnaBottomNavBar));
    expect(navRect.height, lessThanOrEqualTo(80));
    expect(navRect.top, greaterThan(650));

    await tester.tap(find.text('Jelajahi'));
    await tester.pumpAndSettle();
    expect(find.text('Cafe kamu di peta'), findsOneWidget);

    await tester.tap(find.text('Penjemputan'));
    await tester.pumpAndSettle();
    expect(find.text('Penjemputan cafe'), findsOneWidget);

    await tester.tap(find.text('Akun'));
    await tester.pumpAndSettle();
    expect(find.text('Akun saya'), findsOneWidget);
  });

  testWidgets(
      'New Pemupuk account sees clean Penjemputan saya and can favorite a cafe',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    SharedPreferences.setMockInitialValues({
      'purnaseduh_session_user_v1': jsonEncode({
        'id': 'user-pemupuk-baru',
        'name': 'Pemupuk Baru',
        'email': 'baru@contoh.id',
        'phone': '0811 2222 3333',
        'role': 'fertilizerMaker',
        'domicile': 'Menteng, Jakarta Pusat',
      }),
      'purnaseduh_session_token_v1': 'local-jwt-baru',
    });

    await tester.pumpWidget(const PurnaSeduhApp());
    await tester.pumpAndSettle();

    // Open CafeDetailView (P02) and toggle favorite
    await tester.ensureVisible(find.text('Lihat cafe'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lihat cafe'));
    await tester.pumpAndSettle();
    expect(find.text('Detail cafe'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.favorite_border_rounded));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);

    // Navigate back to P01 then check Penjemputan saya (P04) is isolated
    await tester.tap(find.byType(PurnaBackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Penjemputan'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada penjemputan aktif'), findsOneWidget);
  });
}
