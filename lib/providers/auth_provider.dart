import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserProfile _currentUser = UserProfile(
    id: 'user-pemupuk-001',
    name: 'Ayu Lestari',
    email: 'ayu@contoh.id',
    phone: '0812 3456 7890',
    role: UserRole.fertilizerMaker,
  );

  String _activeCafeId = 'cafe-001';
  String? _authToken;
  bool _isAuthenticated = false;
  bool _isInitializing = true;
  bool _isLoading = false;
  String? _errorMessage;

  UserProfile get currentUser => _currentUser;
  UserRole get currentRole => _currentUser.role;
  bool get isCafeOwner => _currentUser.role == UserRole.cafeOwner;
  bool get isFertilizerMaker => _currentUser.role == UserRole.fertilizerMaker;
  String get activeCafeId => _activeCafeId;
  String? get authToken => _authToken;
  bool get isAuthenticated => _isAuthenticated;
  bool get isInitializing => _isInitializing;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  AuthProvider() {
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    final session = await _authService.restoreSession();
    if (session.user != null) {
      _currentUser = session.user!;
      _authToken = session.token;
      if (_currentUser.associatedCafeId != null &&
          _currentUser.associatedCafeId!.isNotEmpty) {
        _activeCafeId = _currentUser.associatedCafeId!;
      }
      _isAuthenticated = true;
    }
    _isInitializing = false;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<AuthResult> login({
    required String email,
    required String password,
    required UserRole role,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _authService.login(
      email: email,
      password: password,
      expectedRole: role,
    );

    _isLoading = false;
    if (result.success && result.user != null) {
      _currentUser = result.user!;
      _authToken = result.token;
      if (_currentUser.associatedCafeId != null &&
          _currentUser.associatedCafeId!.isNotEmpty) {
        _activeCafeId = _currentUser.associatedCafeId!;
      }
      _isAuthenticated = true;
    } else {
      _errorMessage = result.message;
    }
    notifyListeners();
    return result;
  }

  Future<AuthResult> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required UserRole role,
    CafeRegistrationDraft? cafeDraft,
    String? createdCafeId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _authService.register(
      name: name,
      email: email,
      phone: phone,
      password: password,
      role: role,
      cafeDraft: cafeDraft,
      createdCafeId: createdCafeId,
    );

    _isLoading = false;
    if (result.success && result.user != null) {
      _currentUser = result.user!;
      _authToken = result.token;
      if (createdCafeId != null && createdCafeId.isNotEmpty) {
        _activeCafeId = createdCafeId;
      } else if (_currentUser.associatedCafeId != null &&
          _currentUser.associatedCafeId!.isNotEmpty) {
        _activeCafeId = _currentUser.associatedCafeId!;
      }
      _isAuthenticated = true;
    } else {
      _errorMessage = result.message;
    }
    notifyListeners();
    return result;
  }

  Future<AuthResult> requestPasswordReset({required String email}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _authService.requestPasswordReset(email: email);

    _isLoading = false;
    if (!result.success) {
      _errorMessage = result.message;
    }
    notifyListeners();
    return result;
  }

  Future<void> logout() async {
    await _authService.clearSession();
    _authToken = null;
    _isAuthenticated = false;
    _errorMessage = null;
    notifyListeners();
  }

  Future<AuthResult> updateProfile({
    required String name,
    required String email,
    required String phone,
    String? domicile,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _authService.updateUserProfile(
      currentUser: _currentUser,
      name: name,
      email: email,
      phone: phone,
      domicile: domicile,
      token: _authToken,
    );

    _isLoading = false;
    if (result.success && result.user != null) {
      _currentUser = result.user!;
    } else if (!result.success) {
      _errorMessage = result.message;
    }
    notifyListeners();
    return result;
  }

  Future<AuthResult> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _authService.changePassword(
      currentUser: _currentUser,
      currentPassword: currentPassword,
      newPassword: newPassword,
      token: _authToken,
    );

    _isLoading = false;
    if (!result.success) {
      _errorMessage = result.message;
    }
    notifyListeners();
    return result;
  }

  Future<void> updatePreferences({
    bool? notifPickup,
    bool? dailyStockReminder,
  }) async {
    _currentUser = _currentUser.copyWith(
      notifPickup: notifPickup ?? _currentUser.notifPickup,
      dailyStockReminder:
          dailyStockReminder ?? _currentUser.dailyStockReminder,
    );
    notifyListeners();

    final updated = await _authService.updatePreferences(
      currentUser: _currentUser,
      notifPickup: notifPickup,
      dailyStockReminder: dailyStockReminder,
      token: _authToken,
    );
    _currentUser = updated;
    notifyListeners();
  }

  void switchRole(UserRole newRole) {
    if (_currentUser.role != newRole) {
      final isCafe = newRole == UserRole.cafeOwner;
      _currentUser = _currentUser.copyWith(
        id: isCafe ? 'user-cafe-001' : 'user-pemupuk-001',
        email: isCafe ? 'halo@kopituku.id' : 'ayu@contoh.id',
        role: newRole,
        name: isCafe ? 'Raka Pratama' : 'Ayu Lestari',
        associatedCafeId: isCafe ? _activeCafeId : null,
      );
      _authToken = 'local-jwt-${_currentUser.id}';
      notifyListeners();
    }
  }

  void setActiveCafe(String cafeId) {
    _activeCafeId = cafeId;
    _currentUser = _currentUser.copyWith(
      role: UserRole.cafeOwner,
      associatedCafeId: cafeId,
    );
    notifyListeners();
  }
}
