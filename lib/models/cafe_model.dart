import 'package:latlong2/latlong.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/distance_calculator.dart';

class CafeModel {
  final String id;
  final String name;
  final String ownerName;
  final String phone;
  final String address;
  final double latitude;
  final double longitude;
  final String description;
  final String openingHours;
  final double availableStockKg;
  final CoffeeGroundCondition condition;
  final double pricePerKg; // 0 = gratis
  final bool requiresContainer; // true if buyer must bring own bag/bucket
  final String imageUrl;
  final double rating;
  final DateTime updatedAt;
  final List<CompostUseCase> suitableFor;
  final bool isContaminationFree;
  final bool isCommunityHub;
  final GroundSource groundSource;

  CafeModel({
    required this.id,
    required this.name,
    required this.ownerName,
    required this.phone,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.description,
    required this.openingHours,
    required this.availableStockKg,
    required this.condition,
    this.pricePerKg = 0.0,
    this.requiresContainer = true,
    this.imageUrl = '',
    this.rating = 4.8,
    DateTime? updatedAt,
    List<CompostUseCase>? suitableFor,
    this.isContaminationFree = true,
    this.isCommunityHub = false,
    this.groundSource = GroundSource.espressoPure,
  })  : updatedAt = updatedAt ?? DateTime.now(),
        suitableFor = suitableFor ??
            const [CompostUseCase.compost, CompostUseCase.vermicompost];

  LatLng get location => LatLng(latitude, longitude);

  bool get isFree => pricePerKg <= 0;
  bool get hasStock => availableStockKg > 0;

  double distanceTo(LatLng userLoc) {
    return GeoDistanceUtil.calculateDistanceKm(userLoc, location);
  }

  CafeModel copyWith({
    String? id,
    String? name,
    String? ownerName,
    String? phone,
    String? address,
    double? latitude,
    double? longitude,
    String? description,
    String? openingHours,
    double? availableStockKg,
    CoffeeGroundCondition? condition,
    double? pricePerKg,
    bool? requiresContainer,
    String? imageUrl,
    double? rating,
    DateTime? updatedAt,
    List<CompostUseCase>? suitableFor,
    bool? isContaminationFree,
    bool? isCommunityHub,
    GroundSource? groundSource,
  }) {
    return CafeModel(
      id: id ?? this.id,
      name: name ?? this.name,
      ownerName: ownerName ?? this.ownerName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      description: description ?? this.description,
      openingHours: openingHours ?? this.openingHours,
      availableStockKg: availableStockKg ?? this.availableStockKg,
      condition: condition ?? this.condition,
      pricePerKg: pricePerKg ?? this.pricePerKg,
      requiresContainer: requiresContainer ?? this.requiresContainer,
      imageUrl: imageUrl ?? this.imageUrl,
      rating: rating ?? this.rating,
      updatedAt: updatedAt ?? this.updatedAt,
      suitableFor: suitableFor ?? this.suitableFor,
      isContaminationFree: isContaminationFree ?? this.isContaminationFree,
      isCommunityHub: isCommunityHub ?? this.isCommunityHub,
      groundSource: groundSource ?? this.groundSource,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'ownerName': ownerName,
      'phone': phone,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'description': description,
      'openingHours': openingHours,
      'availableStockKg': availableStockKg,
      'condition': condition.name,
      'pricePerKg': pricePerKg,
      'requiresContainer': requiresContainer,
      'imageUrl': imageUrl,
      'rating': rating,
      'updatedAt': updatedAt.toIso8601String(),
      'suitableFor': suitableFor.map((e) => e.name).toList(),
      'isContaminationFree': isContaminationFree,
      'isCommunityHub': isCommunityHub,
      'groundSource': groundSource.name,
    };
  }

  factory CafeModel.fromJson(Map<String, dynamic> json) {
    CoffeeGroundCondition parsedCondition = CoffeeGroundCondition.wet;
    if (json['condition'] != null) {
      for (var c in CoffeeGroundCondition.values) {
        if (c.name == json['condition']) {
          parsedCondition = c;
          break;
        }
      }
    }

    return CafeModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      ownerName: json['ownerName'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      description: json['description'] ?? '',
      openingHours: json['openingHours'] ?? '08:00 - 22:00',
      availableStockKg: (json['availableStockKg'] as num?)?.toDouble() ?? 0.0,
      condition: parsedCondition,
      pricePerKg: (json['pricePerKg'] as num?)?.toDouble() ?? 0.0,
      requiresContainer: json['requiresContainer'] as bool? ?? true,
      imageUrl: json['imageUrl'] ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt']) ?? DateTime.now()
          : DateTime.now(),
      suitableFor: (json['suitableFor'] as List<dynamic>?)
              ?.map((item) => CompostUseCase.values.firstWhere(
                    (e) => e.name == item,
                    orElse: () => CompostUseCase.compost,
                  ))
              .toList() ??
          const [CompostUseCase.compost, CompostUseCase.vermicompost],
      isContaminationFree: json['isContaminationFree'] as bool? ?? true,
      isCommunityHub: json['isCommunityHub'] as bool? ?? false,
      groundSource: json['groundSource'] != null
          ? GroundSource.values.firstWhere(
                (e) => e.name == json['groundSource'],
                orElse: () => GroundSource.espressoPure,
              )
          : GroundSource.espressoPure,
    );
  }
}
