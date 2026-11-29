import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../models/cafe_model.dart';
import '../models/pickup_request_model.dart';

class ApiService {
  // Configurable base URL:
  // For Android emulator: 'http://10.0.2.2:3000/api'
  // For Windows desktop / Web: 'http://localhost:3000/api'
  static String baseUrl = 'http://localhost:3000/api';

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

      final response = await http.get(uri).timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);
        return jsonList.map((j) => CafeModel.fromJson(j)).toList();
      }
    } catch (e) {
      debugPrint('ApiService.fetchNearbyCafes fallback to local repo: $e');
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
          .timeout(const Duration(seconds: 4));

      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      debugPrint('ApiService.createPickupRequest fallback to local repo: $e');
      return false;
    }
  }
}
