import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../core/constants/app_constants.dart';
import '../models/cafe_model.dart';
import '../models/pickup_request_model.dart';

class ApiService {
  // Configurable base URL:
  // For Android emulator: 'http://10.0.2.2:3000/api'
  // For Windows desktop / Web: 'http://localhost:3000/api'
  static String baseUrl = 'http://localhost:3000/api';
  static const Duration _timeout = Duration(seconds: 3);

  static Future<List<CafeModel>?> fetchAllCafes() async {
    try {
      final uri = Uri.parse('$baseUrl/cafes');
      final response = await http.get(uri).timeout(_timeout);
      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);
        return jsonList.map((j) => CafeModel.fromJson(j)).toList();
      }
    } catch (e) {
      debugPrint('ApiService.fetchAllCafes fallback to local repo: $e');
    }
    return null;
  }

  static Future<List<CafeModel>?> fetchNearbyCafes({
    required LatLng userLocation,
    required double radiusKm,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/cafes/nearby').replace(
        queryParameters: {
          'lat': userLocation.latitude.toString(),
          'lng': userLocation.longitude.toString(),
          'radius': radiusKm.toString(),
        },
      );

      final response = await http.get(uri).timeout(_timeout);
      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);
        return jsonList.map((j) => CafeModel.fromJson(j)).toList();
      }
    } catch (e) {
      debugPrint('ApiService.fetchNearbyCafes fallback to local repo: $e');
    }
    return null;
  }

  static Future<bool> createCafe(CafeModel cafe) async {
    try {
      final uri = Uri.parse('$baseUrl/cafes');
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(cafe.toJson()),
          )
          .timeout(_timeout);
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      debugPrint('ApiService.createCafe fallback to local repo: $e');
      return false;
    }
  }

  static Future<bool> updateCafe(CafeModel cafe) async {
    try {
      final uri = Uri.parse('$baseUrl/cafes/${Uri.encodeComponent(cafe.id)}');
      final response = await http
          .put(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(cafe.toJson()),
          )
          .timeout(_timeout);
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('ApiService.updateCafe fallback to local repo: $e');
      return false;
    }
  }

  static Future<bool> updateCafeStock({
    required String cafeId,
    required double newStockKg,
    required CoffeeGroundCondition condition,
    required double pricePerKg,
  }) async {
    try {
      final uri =
          Uri.parse('$baseUrl/cafes/${Uri.encodeComponent(cafeId)}/stock');
      final response = await http
          .put(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'availableStockKg': newStockKg,
              'condition': condition.name,
              'pricePerKg': pricePerKg,
            }),
          )
          .timeout(_timeout);
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('ApiService.updateCafeStock fallback to local repo: $e');
      return false;
    }
  }

  static Future<List<PickupRequestModel>?> fetchAllPickups() async {
    try {
      final uri = Uri.parse('$baseUrl/pickups');
      final response = await http.get(uri).timeout(_timeout);
      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);
        return jsonList.map((j) => PickupRequestModel.fromJson(j)).toList();
      }
    } catch (e) {
      debugPrint('ApiService.fetchAllPickups fallback to local repo: $e');
    }
    return null;
  }

  static Future<bool> createPickupRequest(PickupRequestModel request) async {
    try {
      final uri = Uri.parse('$baseUrl/pickups');
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(request.toJson()),
          )
          .timeout(_timeout);

      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      debugPrint('ApiService.createPickupRequest fallback to local repo: $e');
      return false;
    }
  }

  static Future<bool> updatePickupStatus(
    String requestId,
    PickupStatus status,
  ) async {
    try {
      final uri = Uri.parse(
        '$baseUrl/pickups/${Uri.encodeComponent(requestId)}/status',
      );
      final response = await http
          .put(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'status': status.name}),
          )
          .timeout(_timeout);
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('ApiService.updatePickupStatus fallback to local repo: $e');
      return false;
    }
  }

  static Future<List<String>?> fetchFavorites(String userId) async {
    try {
      final uri = Uri.parse('$baseUrl/favorites').replace(
        queryParameters: {'userId': userId},
      );
      final response = await http.get(uri).timeout(_timeout);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final ids = body['favoriteCafeIds'] as List<dynamic>? ?? const [];
        return ids.map((e) => e.toString()).toList();
      }
    } catch (e) {
      debugPrint('ApiService.fetchFavorites fallback to local repo: $e');
    }
    return null;
  }

  static Future<bool?> toggleFavorite({
    required String userId,
    required String cafeId,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/favorites/toggle');
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'userId': userId, 'cafeId': cafeId}),
          )
          .timeout(_timeout);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return body['isFavorite'] as bool?;
      }
    } catch (e) {
      debugPrint('ApiService.toggleFavorite fallback to local repo: $e');
    }
    return null;
  }
}
