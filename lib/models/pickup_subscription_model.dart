import '../core/constants/app_constants.dart';

class PickupSubscriptionModel {
  final String id;
  final String cafeId;
  final String cafeName;
  final String cafeAddress;
  final String cafePhone;
  final String buyerName;
  final String buyerPhone;
  final double quantityKg;
  final double pricePerKg;
  final SubscriptionFrequency frequency;
  final DateTime nextPickupDate;
  final String notes;
  final bool isActive;
  final DateTime createdAt;

  PickupSubscriptionModel({
    required this.id,
    required this.cafeId,
    required this.cafeName,
    required this.cafeAddress,
    required this.cafePhone,
    required this.buyerName,
    required this.buyerPhone,
    required this.quantityKg,
    this.pricePerKg = 0.0,
    required this.frequency,
    required this.nextPickupDate,
    this.notes = '',
    this.isActive = true,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  double get estimatedTotalPrice => quantityKg * pricePerKg;

  PickupSubscriptionModel copyWith({
    String? id,
    String? cafeId,
    String? cafeName,
    String? cafeAddress,
    String? cafePhone,
    String? buyerName,
    String? buyerPhone,
    double? quantityKg,
    double? pricePerKg,
    SubscriptionFrequency? frequency,
    DateTime? nextPickupDate,
    String? notes,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return PickupSubscriptionModel(
      id: id ?? this.id,
      cafeId: cafeId ?? this.cafeId,
      cafeName: cafeName ?? this.cafeName,
      cafeAddress: cafeAddress ?? this.cafeAddress,
      cafePhone: cafePhone ?? this.cafePhone,
      buyerName: buyerName ?? this.buyerName,
      buyerPhone: buyerPhone ?? this.buyerPhone,
      quantityKg: quantityKg ?? this.quantityKg,
      pricePerKg: pricePerKg ?? this.pricePerKg,
      frequency: frequency ?? this.frequency,
      nextPickupDate: nextPickupDate ?? this.nextPickupDate,
      notes: notes ?? this.notes,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cafeId': cafeId,
      'cafeName': cafeName,
      'cafeAddress': cafeAddress,
      'cafePhone': cafePhone,
      'buyerName': buyerName,
      'buyerPhone': buyerPhone,
      'quantityKg': quantityKg,
      'pricePerKg': pricePerKg,
      'frequency': frequency.name,
      'nextPickupDate': nextPickupDate.toIso8601String(),
      'notes': notes,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory PickupSubscriptionModel.fromJson(Map<String, dynamic> json) {
    SubscriptionFrequency parsedFrequency = SubscriptionFrequency.weekly;
    if (json['frequency'] != null) {
      for (final f in SubscriptionFrequency.values) {
        if (f.name == json['frequency']) {
          parsedFrequency = f;
          break;
        }
      }
    }

    return PickupSubscriptionModel(
      id: json['id'] ?? '',
      cafeId: json['cafeId'] ?? '',
      cafeName: json['cafeName'] ?? '',
      cafeAddress: json['cafeAddress'] ?? '',
      cafePhone: json['cafePhone'] ?? '',
      buyerName: json['buyerName'] ?? '',
      buyerPhone: json['buyerPhone'] ?? '',
      quantityKg: (json['quantityKg'] as num?)?.toDouble() ?? 0.0,
      pricePerKg: (json['pricePerKg'] as num?)?.toDouble() ?? 0.0,
      frequency: parsedFrequency,
      nextPickupDate: json['nextPickupDate'] != null
          ? DateTime.tryParse(json['nextPickupDate']) ?? DateTime.now()
          : DateTime.now(),
      notes: json['notes'] ?? '',
      isActive: json['isActive'] as bool? ?? true,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt']) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
