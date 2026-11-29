import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../models/pickup_request_model.dart';
import '../services/cafe_repository.dart';

class PickupProvider extends ChangeNotifier {
  final CafeRepository _repo = CafeRepository();

  List<PickupRequestModel> _pickups = [];
  bool _isLoading = false;

  List<PickupRequestModel> get pickups => _pickups;
  bool get isLoading => _isLoading;

  PickupProvider() {
    loadPickups();
  }

  Future<void> loadPickups() async {
    _isLoading = true;
    notifyListeners();

    await _repo.init();
    _pickups = _repo.getAllPickups();

    _isLoading = false;
    notifyListeners();
  }

  List<PickupRequestModel> getPickupsForCafe(String cafeId) {
    return _pickups.where((p) => p.cafeId == cafeId).toList();
  }

  Future<void> createPickupRequest(PickupRequestModel request) async {
    await _repo.addPickupRequest(request);
    _pickups = _repo.getAllPickups();
    notifyListeners();
  }

  Future<void> updateStatus(String requestId, PickupStatus newStatus) async {
    await _repo.updatePickupStatus(requestId, newStatus);
    _pickups = _repo.getAllPickups();
    notifyListeners();
  }

  Map<String, dynamic> getEcoImpactMetrics() {
    return _repo.getEcoImpactMetrics();
  }
}
