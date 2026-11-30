import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../core/constants/app_constants.dart';
import '../services/location_service.dart';

class LocationProvider extends ChangeNotifier {
  LatLng _currentLocation = AppConstants.defaultLocation;
  double _searchRadiusKm = 3.0; // Default 3 km radius matching Figma
  bool _isLoading = false;
  bool _isGpsActive = false;

  LatLng get currentLocation => _currentLocation;
  double get searchRadiusKm => _searchRadiusKm;
  bool get isLoading => _isLoading;
  bool get isGpsActive => _isGpsActive;

  LocationProvider() {
    initLocation();
  }

  Future<void> initLocation() async {
    _isLoading = true;
    notifyListeners();

    try {
      final loc = await LocationService.getCurrentLocation();
      _currentLocation = loc;
      _isGpsActive = await LocationService.hasPermission();
    } catch (_) {
      _currentLocation = AppConstants.defaultLocation;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> refreshGpsLocation() async {
    await initLocation();
    return _isGpsActive;
  }

  void setSearchRadius(double radiusKm) {
    if (_searchRadiusKm != radiusKm) {
      _searchRadiusKm = radiusKm;
      notifyListeners();
    }
  }

  void setCustomLocation(LatLng newLocation) {
    _currentLocation = newLocation;
    notifyListeners();
  }
}
