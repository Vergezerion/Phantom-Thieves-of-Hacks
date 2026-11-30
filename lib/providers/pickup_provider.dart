import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../models/pickup_request_model.dart';
import '../models/pickup_subscription_model.dart';
import '../services/cafe_repository.dart';

class PickupProvider extends ChangeNotifier {
  final CafeRepository _repo = CafeRepository();

  List<PickupRequestModel> _pickups = [];
  List<PickupSubscriptionModel> _subscriptions = [];
  bool _isLoading = false;

  List<PickupRequestModel> get pickups => _pickups;
  List<PickupSubscriptionModel> get subscriptions => _subscriptions;
  bool get isLoading => _isLoading;

  PickupProvider() {
    loadPickups();
  }

  Future<void> loadPickups() async {
    _isLoading = true;
    notifyListeners();

    await _repo.init();
    _pickups = _repo.getAllPickups();
    _subscriptions = _repo.getAllSubscriptions();

    _isLoading = false;
    notifyListeners();
  }

  List<PickupRequestModel> getPickupsForCafe(String cafeId) {
    return _pickups.where((p) => p.cafeId == cafeId).toList();
  }

  List<PickupRequestModel> getPickupsForBuyer({
    required String userId,
    required String userEmail,
    required String userName,
  }) {
    return _pickups
        .where(
          (p) => p.belongsToUser(
            userId: userId,
            userEmail: userEmail,
            userName: userName,
          ),
        )
        .toList();
  }

  List<PickupSubscriptionModel> getSubscriptionsForCafe(String cafeId) {
    return _subscriptions.where((s) => s.cafeId == cafeId).toList();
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

  Future<void> cancelPickup(String requestId) async {
    await _repo.cancelPickupAndRestoreStock(requestId);
    _pickups = _repo.getAllPickups();
    notifyListeners();
  }

  Future<void> adjustPickupWeight(String requestId, double actualWeightKg) async {
    await _repo.adjustPickupWeight(requestId, actualWeightKg);
    _pickups = _repo.getAllPickups();
    notifyListeners();
  }

  Future<void> createSubscription(PickupSubscriptionModel subscription) async {
    await _repo.addSubscription(subscription);
    _subscriptions = _repo.getAllSubscriptions();
    notifyListeners();
  }

  Future<void> toggleSubscriptionActive(String subscriptionId) async {
    await _repo.toggleSubscriptionActive(subscriptionId);
    _subscriptions = _repo.getAllSubscriptions();
    notifyListeners();
  }

  Future<void> updateSubscriptionWeight(
    String subscriptionId,
    double newQuantityKg,
  ) async {
    await _repo.updateSubscriptionWeight(subscriptionId, newQuantityKg);
    _subscriptions = _repo.getAllSubscriptions();
    notifyListeners();
  }

  Future<void> deleteSubscription(String subscriptionId) async {
    await _repo.deleteSubscription(subscriptionId);
    _subscriptions = _repo.getAllSubscriptions();
    notifyListeners();
  }

  Future<PickupRequestModel?> generateNextPickup(String subscriptionId) async {
    final created = await _repo.generateNextPickupFromSubscription(subscriptionId);
    _pickups = _repo.getAllPickups();
    _subscriptions = _repo.getAllSubscriptions();
    notifyListeners();
    return created;
  }

  Map<String, dynamic> getEcoImpactMetrics() {
    return _repo.getEcoImpactMetrics();
  }
}
