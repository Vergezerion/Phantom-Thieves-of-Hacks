import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';
import '../models/cafe_model.dart';
import '../models/pickup_request_model.dart';
import '../models/pickup_subscription_model.dart';
import 'api_service.dart';
import 'mock_data_service.dart';

class CafeRepository {
  static const String _cafesKey = 'purnaseduh_cafes_v2';
  static const String _pickupsKey = 'purnaseduh_pickups_v2';
  static const String _subscriptionsKey = 'purnaseduh_subscriptions_v2';
  static const String _favoritesKey = 'purnaseduh_favorites_v1';

  static final CafeRepository _instance = CafeRepository._internal();
  factory CafeRepository() => _instance;
  CafeRepository._internal();

  List<CafeModel> _cafes = [];
  List<PickupRequestModel> _pickups = [];
  List<PickupSubscriptionModel> _subscriptions = [];
  Map<String, List<String>> _favoritesByUser = {};
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final cafesJson = prefs.getString(_cafesKey);
      final pickupsJson = prefs.getString(_pickupsKey);
      final subscriptionsJson = prefs.getString(_subscriptionsKey);
      final favoritesJson = prefs.getString(_favoritesKey);

      final remoteCafes = await ApiService.fetchAllCafes();
      if (remoteCafes != null && remoteCafes.isNotEmpty) {
        _cafes = remoteCafes;
        await _saveCafesToPrefs();
      } else if (cafesJson != null) {
        final List<dynamic> decoded = jsonDecode(cafesJson);
        _cafes = decoded.map((e) => CafeModel.fromJson(e)).toList();
      } else {
        _cafes = MockDataService.getInitialCafes();
        await _saveCafesToPrefs();
      }

      final remotePickups = await ApiService.fetchAllPickups();
      if (remotePickups != null) {
        _pickups = remotePickups;
        await _savePickupsToPrefs();
      } else if (pickupsJson != null) {
        final List<dynamic> decoded = jsonDecode(pickupsJson);
        _pickups = decoded.map((e) => PickupRequestModel.fromJson(e)).toList();
      } else {
        _pickups = MockDataService.getInitialPickupRequests();
        await _savePickupsToPrefs();
      }

      if (subscriptionsJson != null) {
        final List<dynamic> decoded = jsonDecode(subscriptionsJson);
        _subscriptions =
            decoded.map((e) => PickupSubscriptionModel.fromJson(e)).toList();
      }

      if (favoritesJson != null) {
        final Map<String, dynamic> decoded = jsonDecode(favoritesJson);
        _favoritesByUser = decoded.map(
          (k, v) => MapEntry(
            k,
            (v as List<dynamic>).map((e) => e.toString()).toList(),
          ),
        );
      }

      await syncFavoritesForUser('user-pemupuk-001');

      _initialized = true;
    } catch (e) {
      debugPrint('Error initializing CafeRepository: $e');
      _cafes = MockDataService.getInitialCafes();
      _pickups = MockDataService.getInitialPickupRequests();
      _subscriptions = [];
      _favoritesByUser = {};
      _initialized = true;
    }
  }

  Future<void> _saveCafesToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(_cafes.map((c) => c.toJson()).toList());
      await prefs.setString(_cafesKey, encoded);
    } catch (e) {
      debugPrint('Error saving cafes to prefs: $e');
    }
  }

  Future<void> _savePickupsToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(_pickups.map((p) => p.toJson()).toList());
      await prefs.setString(_pickupsKey, encoded);
    } catch (e) {
      debugPrint('Error saving pickups to prefs: $e');
    }
  }

  Future<void> _saveSubscriptionsToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(_subscriptions.map((s) => s.toJson()).toList());
      await prefs.setString(_subscriptionsKey, encoded);
    } catch (e) {
      debugPrint('Error saving subscriptions to prefs: $e');
    }
  }

  Future<void> _saveFavoritesToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_favoritesKey, jsonEncode(_favoritesByUser));
    } catch (e) {
      debugPrint('Error saving favorites to prefs: $e');
    }
  }

  // --- Favorite Cafes CRUD ---
  Future<List<String>> syncFavoritesForUser(String userId) async {
    final key = userId.trim().isEmpty ? 'user-pemupuk-001' : userId;
    final remoteFavs = await ApiService.fetchFavorites(key);
    if (remoteFavs != null) {
      _favoritesByUser[key] = remoteFavs;
      await _saveFavoritesToPrefs();
    }
    return getFavoriteCafeIds(userId: key);
  }

  List<String> getFavoriteCafeIds({String userId = 'user-pemupuk-001'}) {
    final key = userId.trim().isEmpty ? 'user-pemupuk-001' : userId;
    return List.unmodifiable(_favoritesByUser[key] ?? const []);
  }

  bool isFavoriteCafe(String cafeId, {String userId = 'user-pemupuk-001'}) {
    final key = userId.trim().isEmpty ? 'user-pemupuk-001' : userId;
    return (_favoritesByUser[key] ?? const []).contains(cafeId);
  }

  Future<bool> toggleFavoriteCafe(
    String cafeId, {
    String userId = 'user-pemupuk-001',
  }) async {
    final key = userId.trim().isEmpty ? 'user-pemupuk-001' : userId;
    final list = List<String>.from(_favoritesByUser[key] ?? const []);
    final bool nowFavorite;
    if (list.contains(cafeId)) {
      list.remove(cafeId);
      nowFavorite = false;
    } else {
      list.add(cafeId);
      nowFavorite = true;
    }
    _favoritesByUser[key] = list;
    await _saveFavoritesToPrefs();
    await ApiService.toggleFavorite(userId: key, cafeId: cafeId);
    return nowFavorite;
  }

  // --- Cafe CRUD ---
  List<CafeModel> getAllCafes() {
    return List.unmodifiable(_cafes);
  }

  CafeModel? getCafeById(String id) {
    try {
      return _cafes.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> addCafe(CafeModel cafe) async {
    _cafes.insert(0, cafe);
    await _saveCafesToPrefs();
    await ApiService.createCafe(cafe);
  }

  Future<void> updateCafe(CafeModel updatedCafe) async {
    final index = _cafes.indexWhere((c) => c.id == updatedCafe.id);
    if (index != -1) {
      _cafes[index] = updatedCafe;
      await _saveCafesToPrefs();
      await ApiService.updateCafe(updatedCafe);
    }
  }

  Future<void> updateCafeStock({
    required String cafeId,
    required double newStockKg,
    required CoffeeGroundCondition condition,
    required double pricePerKg,
  }) async {
    final index = _cafes.indexWhere((c) => c.id == cafeId);
    if (index != -1) {
      _cafes[index] = _cafes[index].copyWith(
        availableStockKg: newStockKg,
        condition: condition,
        pricePerKg: pricePerKg,
        updatedAt: DateTime.now(),
      );
      await _saveCafesToPrefs();
      await ApiService.updateCafeStock(
        cafeId: cafeId,
        newStockKg: newStockKg,
        condition: condition,
        pricePerKg: pricePerKg,
      );
    }
  }

  // --- Pickup Requests CRUD ---
  List<PickupRequestModel> getAllPickups() {
    return List.unmodifiable(_pickups);
  }

  List<PickupRequestModel> getPickupsByCafeId(String cafeId) {
    return _pickups.where((p) => p.cafeId == cafeId).toList();
  }

  Future<void> addPickupRequest(PickupRequestModel request) async {
    _pickups.insert(0, request);
    // Deduct stock locally; backend POST /api/pickups atomically deducts stock on Supabase.
    final cafeIndex = _cafes.indexWhere((c) => c.id == request.cafeId);
    CafeModel? updatedLocalCafe;
    if (cafeIndex != -1) {
      final cafe = _cafes[cafeIndex];
      final newStock =
          (cafe.availableStockKg - request.quantityKg).clamp(0.0, 99999.0);
      updatedLocalCafe = cafe.copyWith(
        availableStockKg: newStock,
        updatedAt: DateTime.now(),
      );
      _cafes[cafeIndex] = updatedLocalCafe;
      await _saveCafesToPrefs();
    }
    await _savePickupsToPrefs();
    final ok = await ApiService.createPickupRequest(request);
    if (!ok && updatedLocalCafe != null) {
      await ApiService.updateCafe(updatedLocalCafe);
    }
  }

  Future<void> updatePickupStatus(String requestId, PickupStatus status) async {
    final index = _pickups.indexWhere((p) => p.id == requestId);
    if (index != -1) {
      _pickups[index] = _pickups[index].copyWith(status: status);
      await _savePickupsToPrefs();
      await ApiService.updatePickupStatus(requestId, status);
    }
  }

  Future<void> cancelPickupAndRestoreStock(String requestId) async {
    final index = _pickups.indexWhere((p) => p.id == requestId);
    if (index == -1) return;

    final request = _pickups[index];
    if (request.status == PickupStatus.cancelled) return;

    final cafeIndex = _cafes.indexWhere((c) => c.id == request.cafeId);
    CafeModel? restoredLocalCafe;
    if (cafeIndex != -1) {
      final cafe = _cafes[cafeIndex];
      final restoredStock =
          (cafe.availableStockKg + request.quantityKg).clamp(0.0, 99999.0);
      restoredLocalCafe = cafe.copyWith(
        availableStockKg: restoredStock,
        updatedAt: DateTime.now(),
      );
      _cafes[cafeIndex] = restoredLocalCafe;
      await _saveCafesToPrefs();
    }

    _pickups[index] = request.copyWith(status: PickupStatus.cancelled);
    await _savePickupsToPrefs();
    final ok = await ApiService.updatePickupStatus(
      requestId,
      PickupStatus.cancelled,
    );
    if (!ok && restoredLocalCafe != null) {
      await ApiService.updateCafe(restoredLocalCafe);
    }
  }

  Future<void> adjustPickupWeight(String requestId, double actualWeightKg) async {
    final index = _pickups.indexWhere((p) => p.id == requestId);
    if (index == -1 || actualWeightKg <= 0) return;

    final current = _pickups[index];
    final previousEffective = current.effectiveQuantityKg;
    final delta = actualWeightKg - previousEffective;

    final cafe = getCafeById(current.cafeId);
    double updatedTotalPrice = current.totalPrice;
    if (cafe != null) {
      final newStock = (cafe.availableStockKg - delta).clamp(0.0, 99999.0);
      await updateCafe(cafe.copyWith(availableStockKg: newStock));
      updatedTotalPrice = actualWeightKg * cafe.pricePerKg;
    }

    _pickups[index] = current.copyWith(
      actualQuantityKg: actualWeightKg,
      totalPrice: updatedTotalPrice,
    );
    await _savePickupsToPrefs();
  }

  // --- Pickup Subscriptions CRUD ---
  List<PickupSubscriptionModel> getAllSubscriptions() {
    return List.unmodifiable(_subscriptions);
  }

  List<PickupSubscriptionModel> getSubscriptionsByCafeId(String cafeId) {
    return _subscriptions.where((s) => s.cafeId == cafeId).toList();
  }

  Future<void> addSubscription(PickupSubscriptionModel subscription) async {
    _subscriptions.insert(0, subscription);
    await _saveSubscriptionsToPrefs();
  }

  Future<void> toggleSubscriptionActive(String subscriptionId) async {
    final index = _subscriptions.indexWhere((s) => s.id == subscriptionId);
    if (index != -1) {
      _subscriptions[index] =
          _subscriptions[index].copyWith(isActive: !_subscriptions[index].isActive);
      await _saveSubscriptionsToPrefs();
    }
  }

  Future<void> updateSubscriptionWeight(
    String subscriptionId,
    double newQuantityKg,
  ) async {
    if (newQuantityKg <= 0) return;
    final index = _subscriptions.indexWhere((s) => s.id == subscriptionId);
    if (index != -1) {
      _subscriptions[index] =
          _subscriptions[index].copyWith(quantityKg: newQuantityKg);
      await _saveSubscriptionsToPrefs();
    }
  }

  Future<void> deleteSubscription(String subscriptionId) async {
    _subscriptions.removeWhere((s) => s.id == subscriptionId);
    await _saveSubscriptionsToPrefs();
  }

  Future<PickupRequestModel?> generateNextPickupFromSubscription(
    String subscriptionId,
  ) async {
    final index = _subscriptions.indexWhere((s) => s.id == subscriptionId);
    if (index == -1) return null;

    final sub = _subscriptions[index];
    final cafe = getCafeById(sub.cafeId);
    final effectiveQty = cafe != null
        ? sub.quantityKg.clamp(0.5, cafe.availableStockKg > 0 ? cafe.availableStockKg : sub.quantityKg)
        : sub.quantityKg;

    final request = PickupRequestModel(
      id: 'pickup-${DateTime.now().millisecondsSinceEpoch}',
      cafeId: sub.cafeId,
      cafeName: sub.cafeName,
      cafeAddress: sub.cafeAddress,
      cafePhone: sub.cafePhone,
      buyerName: sub.buyerName,
      buyerPhone: sub.buyerPhone,
      quantityKg: effectiveQty,
      totalPrice: effectiveQty * (cafe?.pricePerKg ?? sub.pricePerKg),
      pickupDate: sub.nextPickupDate,
      notes: sub.notes.isEmpty
          ? 'Penjemputan rutin (${sub.frequency.label})'
          : '${sub.notes} • Rutin (${sub.frequency.label})',
      subscriptionId: sub.id,
    );

    await addPickupRequest(request);
    _subscriptions[index] = sub.copyWith(
      nextPickupDate: sub.nextPickupDate.add(Duration(days: sub.frequency.intervalDays)),
    );
    await _saveSubscriptionsToPrefs();
    return request;
  }

  // --- Eco Impact Calculation ---
  Map<String, dynamic> getEcoImpactMetrics() {
    final completedPickups = _pickups.where((p) => p.status == PickupStatus.completed);
    final double totalKg =
        completedPickups.fold(0.0, (sum, p) => sum + p.effectiveQuantityKg);
    final double co2Saved = totalKg * AppConstants.co2SavedPerKgCoffee;
    final double compostProduced = totalKg * AppConstants.compostProducedPerKgCoffee;

    return {
      'totalKgRecycled': totalKg,
      'co2SavedKg': co2Saved,
      'compostProducedKg': compostProduced,
      'totalPickupsCount': completedPickups.length,
      'activePartnersCount': _cafes.length,
    };
  }
}
