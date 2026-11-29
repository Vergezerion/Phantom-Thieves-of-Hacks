import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';
import '../models/cafe_model.dart';
import '../models/pickup_request_model.dart';
import 'mock_data_service.dart';

class CafeRepository {
  static const String _cafesKey = 'purnaseduh_cafes';
  static const String _pickupsKey = 'purnaseduh_pickups';

  static final CafeRepository _instance = CafeRepository._internal();
  factory CafeRepository() => _instance;
  CafeRepository._internal();

  List<CafeModel> _cafes = [];
  List<PickupRequestModel> _pickups = [];
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final cafesJson = prefs.getString(_cafesKey);
      final pickupsJson = prefs.getString(_pickupsKey);

      if (cafesJson != null) {
        final List<dynamic> decoded = jsonDecode(cafesJson);
        _cafes = decoded.map((e) => CafeModel.fromJson(e)).toList();
      } else {
        _cafes = MockDataService.getInitialCafes();
        await _saveCafesToPrefs();
      }

      if (pickupsJson != null) {
        final List<dynamic> decoded = jsonDecode(pickupsJson);
        _pickups = decoded.map((e) => PickupRequestModel.fromJson(e)).toList();
      } else {
        _pickups = MockDataService.getInitialPickupRequests();
        await _savePickupsToPrefs();
      }

      _initialized = true;
    } catch (e) {
      debugPrint('Error initializing CafeRepository: $e');
      _cafes = MockDataService.getInitialCafes();
      _pickups = MockDataService.getInitialPickupRequests();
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
  }

  Future<void> updateCafe(CafeModel updatedCafe) async {
    final index = _cafes.indexWhere((c) => c.id == updatedCafe.id);
    if (index != -1) {
      _cafes[index] = updatedCafe;
      await _saveCafesToPrefs();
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
    // Deduct stock from cafe
    final cafe = getCafeById(request.cafeId);
    if (cafe != null) {
      final newStock = (cafe.availableStockKg - request.quantityKg).clamp(0.0, 99999.0);
      await updateCafe(cafe.copyWith(availableStockKg: newStock));
    }
    await _savePickupsToPrefs();
  }

  Future<void> updatePickupStatus(String requestId, PickupStatus status) async {
    final index = _pickups.indexWhere((p) => p.id == requestId);
    if (index != -1) {
      _pickups[index] = _pickups[index].copyWith(status: status);
      await _savePickupsToPrefs();
    }
  }

  // --- Eco Impact Calculation ---
  Map<String, dynamic> getEcoImpactMetrics() {
    final completedPickups = _pickups.where((p) => p.status == PickupStatus.completed);
    final double totalKg = completedPickups.fold(0.0, (sum, p) => sum + p.quantityKg);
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
