import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../models/user_profile.dart';

class AuthProvider extends ChangeNotifier {
  UserProfile _currentUser = UserProfile(
    id: 'user-001',
    name: 'Komunitas Pupuk Organik Mandiri',
    email: 'komunitas@pupukorganik.id',
    phone: '081298765432',
    role: UserRole.fertilizerMaker,
  );

  // If role is cafeOwner, this is the cafe they manage
  String _activeCafeId = 'cafe-001';

  UserProfile get currentUser => _currentUser;
  UserRole get currentRole => _currentUser.role;
  bool get isCafeOwner => _currentUser.role == UserRole.cafeOwner;
  bool get isFertilizerMaker => _currentUser.role == UserRole.fertilizerMaker;
  String get activeCafeId => _activeCafeId;

  void switchRole(UserRole newRole) {
    if (_currentUser.role != newRole) {
      _currentUser = _currentUser.copyWith(
        role: newRole,
        name: newRole == UserRole.cafeOwner
            ? 'Budi Santoso (Owner Cafe)'
            : 'Komunitas Pupuk Organik Mandiri',
      );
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
