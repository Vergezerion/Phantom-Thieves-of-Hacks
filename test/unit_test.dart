import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:purna_seduh/core/constants/app_constants.dart';
import 'package:purna_seduh/core/utils/currency_formatter.dart';
import 'package:purna_seduh/core/utils/distance_calculator.dart';
import 'package:purna_seduh/models/cafe_model.dart';
import 'package:purna_seduh/models/pickup_request_model.dart';
import 'package:purna_seduh/models/user_profile.dart';
import 'package:purna_seduh/services/auth_service.dart';
import 'package:purna_seduh/services/cafe_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('PurnaSeduh Domain & Utility Unit Tests', () {
    test('GeoDistanceUtil calculates Haversine distance correctly', () {
      // Monas to Sabang (~1 km)
      const locA = LatLng(-6.175392, 106.827153);
      const locB = LatLng(-6.182412, 106.824982);

      final distance = GeoDistanceUtil.calculateDistanceKm(locA, locB);
      expect(distance, greaterThan(0.5));
      expect(distance, lessThan(2.0));

      // Test format
      expect(GeoDistanceUtil.formatDistance(0.35), equals('350 m'));
      expect(GeoDistanceUtil.formatDistance(2.45), equals('2.5 km'));
    });

    test('CurrencyFormatter formats price and free correctly', () {
      expect(CurrencyFormatter.formatPrice(0.0), equals('Gratis (Free)'));
      expect(CurrencyFormatter.formatPrice(2000.0), contains('2.000'));
    });

    test('CafeModel serialization and distance calculation', () {
      final cafe = CafeModel(
        id: 'cafe-test',
        name: 'Uji Coba Cafe',
        ownerName: 'Test Owner',
        phone: '08123456789',
        address: 'Jl. Test No. 1',
        latitude: -6.180000,
        longitude: 106.820000,
        description: 'Deskripsi test',
        openingHours: '08:00 - 20:00',
        availableStockKg: 10.0,
        condition: CoffeeGroundCondition.wet,
        pricePerKg: 0.0,
      );

      expect(cafe.isFree, isTrue);
      expect(cafe.hasStock, isTrue);

      final json = cafe.toJson();
      final parsed = CafeModel.fromJson(json);

      expect(parsed.id, equals('cafe-test'));
      expect(parsed.name, equals('Uji Coba Cafe'));
      expect(parsed.condition, equals(CoffeeGroundCondition.wet));
    });

    test('PickupRequestModel serialization and status handling', () {
      final pickup = PickupRequestModel(
        id: 'pickup-test',
        cafeId: 'cafe-test',
        cafeName: 'Uji Coba Cafe',
        cafeAddress: 'Jl. Test',
        cafePhone: '08123',
        buyerName: 'Buyer Test',
        buyerPhone: '08456',
        quantityKg: 5.0,
        totalPrice: 0.0,
        pickupDate: DateTime.now(),
        status: PickupStatus.pending,
      );

      expect(pickup.status, equals(PickupStatus.pending));
      final json = pickup.toJson();
      final parsed = PickupRequestModel.fromJson(json);

      expect(parsed.quantityKg, equals(5.0));
      expect(parsed.status, equals(PickupStatus.pending));
    });

    test('PickupRequestModel.belongsToUser isolates tickets per account', () {
      final ticket = PickupRequestModel(
        id: '#PS-0099',
        cafeId: 'cafe-001',
        cafeName: 'Kopi Tuku · Menteng',
        cafeAddress: 'Jl. Teuku Cik Ditiro No. 7',
        cafePhone: '0813',
        buyerName: 'Ayu Lestari',
        buyerPhone: '0812',
        buyerId: 'user-pemupuk-001',
        buyerEmail: 'ayu@contoh.id',
        quantityKg: 2.0,
        totalPrice: 6000.0,
        pickupDate: DateTime(2026, 11, 30),
      );

      expect(
        ticket.belongsToUser(
          userId: 'user-pemupuk-001',
          userEmail: 'ayu@contoh.id',
          userName: 'Ayu Lestari',
        ),
        isTrue,
      );
      expect(
        ticket.belongsToUser(
          userId: 'user-pemupuk-002',
          userEmail: 'budi@contoh.id',
          userName: 'Budi',
        ),
        isFalse,
      );
    });

    test('Eco Impact carbon reduction formulas match constants', () {
      const double coffeeKg = 100.0;
      final double co2Saved = coffeeKg * AppConstants.co2SavedPerKgCoffee;
      final double compostProduced = coffeeKg * AppConstants.compostProducedPerKgCoffee;

      expect(co2Saved, equals(40.0)); // 100 * 0.40
      expect(compostProduced, equals(60.0)); // 100 * 0.60
    });

    test('UserProfile preferences persist across sessions via AuthService', () async {
      SharedPreferences.setMockInitialValues({});
      AuthService.useRemoteApi = false;
      addTearDown(() => AuthService.useRemoteApi = true);

      final service = AuthService();
      final initialUser = UserProfile(
        id: 'user-pemupuk-001',
        name: 'Ayu Lestari',
        email: 'ayu@contoh.id',
        phone: '0812 3456 7890',
        role: UserRole.fertilizerMaker,
      );

      final updated = await service.updatePreferences(
        currentUser: initialUser,
        notifPickup: false,
        dailyStockReminder: false,
      );

      expect(updated.notifPickup, isFalse);
      expect(updated.dailyStockReminder, isFalse);

      final restored = await service.restoreSession();
      expect(restored.user?.notifPickup, isFalse);
      expect(restored.user?.dailyStockReminder, isFalse);
    });

    test('CafeRepository deducts and restores stock cleanly on pickup create/cancel', () async {
      SharedPreferences.setMockInitialValues({});
      final repo = CafeRepository();
      await repo.init();

      final initialCafe = repo.getCafeById('cafe-001');
      expect(initialCafe, isNotNull);
      final startingStock = initialCafe!.availableStockKg;

      final req = PickupRequestModel(
        id: '#PS-TEST-01',
        cafeId: 'cafe-001',
        cafeName: initialCafe.name,
        cafeAddress: initialCafe.address,
        cafePhone: initialCafe.phone,
        buyerName: 'Ayu Lestari',
        buyerPhone: '0812 3456 7890',
        buyerId: 'user-pemupuk-001',
        buyerEmail: 'ayu@contoh.id',
        quantityKg: 2.0,
        pricePerKg: initialCafe.pricePerKg,
        totalPrice: 2.0 * initialCafe.pricePerKg,
        pickupDate: DateTime(2026, 11, 30),
      );

      await repo.addPickupRequest(req);
      expect(
        repo.getCafeById('cafe-001')!.availableStockKg,
        equals((startingStock - 2.0).clamp(0.0, 99999.0)),
      );

      await repo.cancelPickupAndRestoreStock('#PS-TEST-01');
      expect(
        repo.getCafeById('cafe-001')!.availableStockKg,
        equals(startingStock),
      );
    });
  });
}
