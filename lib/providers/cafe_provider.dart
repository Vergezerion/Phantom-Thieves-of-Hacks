import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../core/constants/app_constants.dart';
import '../models/cafe_model.dart';
import '../services/cafe_repository.dart';

enum CafeSortOption {
  nearest,
  mostStock,
  freeFirst,
}

class CafeProvider extends ChangeNotifier {
  final CafeRepository _repo = CafeRepository();

  List<CafeModel> _allCafes = [];
  bool _isLoading = true;
  String _searchQuery = '';
  CafeSortOption _sortOption = CafeSortOption.nearest;
  bool _onlyHasStock = false;
  bool _onlyFree = false;
  bool _onlyFavorites = false;
  CompostUseCase? _selectedUseCase;
  bool _onlyCommunityHub = false;
  GroundSource? _selectedGroundSource;
  CafeModel? _selectedCafe;

  List<CafeModel> get allCafes => _allCafes;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  CafeSortOption get sortOption => _sortOption;
  bool get onlyHasStock => _onlyHasStock;
  bool get onlyFree => _onlyFree;
  bool get onlyFavorites => _onlyFavorites;
  CompostUseCase? get selectedUseCase => _selectedUseCase;
  bool get onlyCommunityHub => _onlyCommunityHub;
  GroundSource? get selectedGroundSource => _selectedGroundSource;
  CafeModel? get selectedCafe => _selectedCafe;

  CafeProvider() {
    loadCafes();
  }

  Future<void> loadCafes() async {
    _isLoading = true;
    notifyListeners();

    await _repo.init();
    _allCafes = _repo.getAllCafes();
    if (_allCafes.isNotEmpty && _selectedCafe == null) {
      _selectedCafe = _allCafes.first;
    }

    _isLoading = false;
    notifyListeners();
  }

  void selectCafe(CafeModel cafe) {
    _selectedCafe = cafe;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSortOption(CafeSortOption option) {
    _sortOption = option;
    notifyListeners();
  }

  void toggleOnlyHasStock(bool value) {
    _onlyHasStock = value;
    notifyListeners();
  }

  void toggleOnlyFree(bool value) {
    _onlyFree = value;
    notifyListeners();
  }

  void setSelectedUseCase(CompostUseCase? useCase) {
    _selectedUseCase = useCase;
    notifyListeners();
  }

  void toggleOnlyCommunityHub(bool value) {
    _onlyCommunityHub = value;
    notifyListeners();
  }

  void setSelectedGroundSource(GroundSource? source) {
    _selectedGroundSource = source;
    notifyListeners();
  }

  void toggleOnlyFavorites(bool value) {
    _onlyFavorites = value;
    notifyListeners();
  }

  bool isCafeFavorite(String cafeId, {String userId = 'user-pemupuk-001'}) {
    return _repo.isFavoriteCafe(cafeId, userId: userId);
  }

  List<String> getFavoriteCafeIds({String userId = 'user-pemupuk-001'}) {
    return _repo.getFavoriteCafeIds(userId: userId);
  }

  Future<bool> toggleFavoriteCafe(
    String cafeId, {
    String userId = 'user-pemupuk-001',
  }) async {
    final result = await _repo.toggleFavoriteCafe(cafeId, userId: userId);
    notifyListeners();
    return result;
  }

  /// Get filtered & sorted cafes according to user's GPS location and radius
  List<CafeModel> getFilteredCafes({
    required LatLng userLocation,
    required double maxRadiusKm,
    String userId = 'user-pemupuk-001',
  }) {
    var filtered = _allCafes.where((cafe) {
      // Radius filter: maxRadiusKm <= 0 means all distances
      if (maxRadiusKm > 0) {
        final dist = cafe.distanceTo(userLocation);
        if (dist > maxRadiusKm) return false;
      }

      // Stock filter
      if (_onlyHasStock && !cafe.hasStock) return false;

      // Free filter
      if (_onlyFree && !cafe.isFree) return false;

      // Use-case filter (ShareWaste)
      if (_selectedUseCase != null && !cafe.suitableFor.contains(_selectedUseCase)) {
        return false;
      }

      // Community Hub filter (ShareWaste)
      if (_onlyCommunityHub && !cafe.isCommunityHub) return false;

      // Favorite filter
      if (_onlyFavorites && !_repo.isFavoriteCafe(cafe.id, userId: userId)) {
        return false;
      }

      // Search query filter
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matchName = cafe.name.toLowerCase().contains(q);
        final matchAddress = cafe.address.toLowerCase().contains(q);
        final matchDesc = cafe.description.toLowerCase().contains(q);
        if (!matchName && !matchAddress && !matchDesc) return false;
      }

      return true;
    }).toList();

    // Sorting
    switch (_sortOption) {
      case CafeSortOption.nearest:
        filtered.sort((a, b) =>
            a.distanceTo(userLocation).compareTo(b.distanceTo(userLocation)));
        break;
      case CafeSortOption.mostStock:
        filtered.sort((a, b) => b.availableStockKg.compareTo(a.availableStockKg));
        break;
      case CafeSortOption.freeFirst:
        filtered.sort((a, b) => a.pricePerKg.compareTo(b.pricePerKg));
        break;
    }

    return filtered;
  }

  Future<void> registerCafe(CafeModel newCafe) async {
    await _repo.addCafe(newCafe);
    _allCafes = _repo.getAllCafes();
    _selectedCafe = newCafe;
    notifyListeners();
  }

  Future<void> updateCafeDetails(CafeModel updatedCafe) async {
    await _repo.updateCafe(updatedCafe);
    _allCafes = _repo.getAllCafes();
    if (_selectedCafe?.id == updatedCafe.id) {
      _selectedCafe = _repo.getCafeById(updatedCafe.id);
    }
    notifyListeners();
  }

  Future<void> updateCafeStock({
    required String cafeId,
    required double newStockKg,
    required CoffeeGroundCondition condition,
    required double pricePerKg,
    List<CompostUseCase>? suitableFor,
    bool? isContaminationFree,
    bool? isCommunityHub,
  }) async {
    await _repo.updateCafeStock(
      cafeId: cafeId,
      newStockKg: newStockKg,
      condition: condition,
      pricePerKg: pricePerKg,
      suitableFor: suitableFor,
      isContaminationFree: isContaminationFree,
      isCommunityHub: isCommunityHub,
    );
    _allCafes = _repo.getAllCafes();
    if (_selectedCafe?.id == cafeId) {
      _selectedCafe = _repo.getCafeById(cafeId);
    }
    notifyListeners();
  }

  CafeModel? getCafeById(String id) {
    return _repo.getCafeById(id);
  }

  void refreshFromRepo() {
    _allCafes = _repo.getAllCafes();
    if (_selectedCafe != null) {
      _selectedCafe = _repo.getCafeById(_selectedCafe!.id);
    }
    notifyListeners();
  }
}
