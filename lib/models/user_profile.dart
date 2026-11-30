import '../core/constants/app_constants.dart';

class UserProfile {
  final String id;
  final String name;
  final String email;
  final String phone;
  final UserRole role;
  final String? associatedCafeId;
  final String domicile;

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.associatedCafeId,
    this.domicile = 'Menteng, Jakarta Pusat',
  });

  bool get isCafeOwner => role == UserRole.cafeOwner;
  bool get isFertilizerMaker => role == UserRole.fertilizerMaker;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final roleRaw = (json['role'] ?? 'fertilizerMaker').toString();
    final parsedRole = (roleRaw == 'cafeOwner' || roleRaw == 'cafe_owner')
        ? UserRole.cafeOwner
        : UserRole.fertilizerMaker;

    return UserProfile(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      role: parsedRole,
      associatedCafeId:
          (json['associatedCafeId'] ?? json['associated_cafe_id'])?.toString(),
      domicile: (json['domicile'] ?? 'Menteng, Jakarta Pusat').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role == UserRole.cafeOwner ? 'cafeOwner' : 'fertilizerMaker',
      'associatedCafeId': associatedCafeId,
      'domicile': domicile,
    };
  }

  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    UserRole? role,
    String? associatedCafeId,
    String? domicile,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      associatedCafeId: associatedCafeId ?? this.associatedCafeId,
      domicile: domicile ?? this.domicile,
    );
  }
}
