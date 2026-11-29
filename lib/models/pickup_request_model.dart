import '../core/constants/app_constants.dart';

class PickupRequestModel {
  final String id;
  final String cafeId;
  final String cafeName;
  final String cafeAddress;
  final String cafePhone;
  final String buyerName;
  final String buyerPhone;
  final double quantityKg;
  final double totalPrice;
  final DateTime pickupDate;
  final String notes;
  final PickupStatus status;
  final DateTime createdAt;
  final String? subscriptionId;
  final double? actualQuantityKg;

  PickupRequestModel({
    required this.id,
    required this.cafeId,
    required this.cafeName,
    required this.cafeAddress,
    required this.cafePhone,
    required this.buyerName,
    required this.buyerPhone,
    required this.quantityKg,
    required this.totalPrice,
    required this.pickupDate,
    this.notes = '',
    this.status = PickupStatus.pending,
    DateTime? createdAt,
    this.subscriptionId,
    this.actualQuantityKg,
  }) : createdAt = createdAt ?? DateTime.now();

  double get effectiveQuantityKg => actualQuantityKg ?? quantityKg;

  PickupRequestModel copyWith({
    String? id,
    String? cafeId,
    String? cafeName,
    String? cafeAddress,
    String? cafePhone,
    String? buyerName,
    String? buyerPhone,
    double? quantityKg,
    double? totalPrice,
    DateTime? pickupDate,
    String? notes,
    PickupStatus? status,
    DateTime? createdAt,
    String? subscriptionId,
    double? actualQuantityKg,
  }) {
    return PickupRequestModel(
      id: id ?? this.id,
      cafeId: cafeId ?? this.cafeId,
      cafeName: cafeName ?? this.cafeName,
      cafeAddress: cafeAddress ?? this.cafeAddress,
      cafePhone: cafePhone ?? this.cafePhone,
      buyerName: buyerName ?? this.buyerName,
      buyerPhone: buyerPhone ?? this.buyerPhone,
      quantityKg: quantityKg ?? this.quantityKg,
      totalPrice: totalPrice ?? this.totalPrice,
      pickupDate: pickupDate ?? this.pickupDate,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      subscriptionId: subscriptionId ?? this.subscriptionId,
      actualQuantityKg: actualQuantityKg ?? this.actualQuantityKg,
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
      'totalPrice': totalPrice,
      'pickupDate': pickupDate.toIso8601String(),
      'notes': notes,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'subscriptionId': subscriptionId,
      'actualQuantityKg': actualQuantityKg,
    };
  }

  factory PickupRequestModel.fromJson(Map<String, dynamic> json) {
    PickupStatus parsedStatus = PickupStatus.pending;
    if (json['status'] != null) {
      for (var s in PickupStatus.values) {
        if (s.name == json['status']) {
          parsedStatus = s;
          break;
        }
      }
    }

    return PickupRequestModel(
      id: json['id'] ?? '',
      cafeId: json['cafeId'] ?? '',
      cafeName: json['cafeName'] ?? '',
      cafeAddress: json['cafeAddress'] ?? '',
      cafePhone: json['cafePhone'] ?? '',
      buyerName: json['buyerName'] ?? '',
      buyerPhone: json['buyerPhone'] ?? '',
      quantityKg: (json['quantityKg'] as num?)?.toDouble() ?? 0.0,
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0.0,
      pickupDate: json['pickupDate'] != null
          ? DateTime.tryParse(json['pickupDate']) ?? DateTime.now()
          : DateTime.now(),
      notes: json['notes'] ?? '',
      status: parsedStatus,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt']) ?? DateTime.now()
          : DateTime.now(),
      subscriptionId: json['subscriptionId'],
      actualQuantityKg: (json['actualQuantityKg'] as num?)?.toDouble(),
    );
  }
}
