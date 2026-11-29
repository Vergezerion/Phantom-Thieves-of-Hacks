import '../core/constants/app_constants.dart';

class UserProfile {
  final String id;
  final String name;
  final String email;
  final String phone;
  final UserRole role;
  final String? associatedCafeId;

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.associatedCafeId,
  });

  bool get isCafeOwner => role == UserRole.cafeOwner;
  bool get isFertilizerMaker => role == UserRole.fertilizerMaker;

  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    UserRole? role,
    String? associatedCafeId,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      associatedCafeId: associatedCafeId ?? this.associatedCafeId,
    );
  }
}
