import '../core/constants/app_constants.dart';

class PickupRequestModel {
  final String id;
  final String cafeId;
  final String cafeName;
  final String cafeAddress;
  final String cafePhone;
  final String buyerName;
  final String buyerPhone;
  final String? buyerId;
  final String? buyerEmail;
  final double quantityKg;
  final double totalPrice;
  final DateTime pickupDate;
  final String notes;
  final PickupStatus status;
  final DateTime createdAt;
  final String? subscriptionId;
  final double? actualQuantityKg;
  final String timeSlot;
  final CoffeeGroundCondition condition;
  final double pricePerKg;

  PickupRequestModel({
    required this.id,
    required this.cafeId,
    required this.cafeName,
    required this.cafeAddress,
    required this.cafePhone,
    required this.buyerName,
    required this.buyerPhone,
    this.buyerId,
    this.buyerEmail,
    required this.quantityKg,
    required this.totalPrice,
    required this.pickupDate,
    this.notes = '',
    this.status = PickupStatus.pending,
    DateTime? createdAt,
    this.subscriptionId,
    this.actualQuantityKg,
    this.timeSlot = '13.00–15.00',
    this.condition = CoffeeGroundCondition.wet,
    double? pricePerKg,
  })  : createdAt = createdAt ?? DateTime.now(),
        pricePerKg = pricePerKg ??
            (quantityKg > 0 ? totalPrice / quantityKg : 0.0);

  double get effectiveQuantityKg => actualQuantityKg ?? quantityKg;

  bool belongsToUser({
    required String userId,
    required String userEmail,
    required String userName,
  }) {
    if (buyerId != null && buyerId!.isNotEmpty) {
      return buyerId == userId;
    }
    if (buyerEmail != null && buyerEmail!.isNotEmpty) {
      return buyerEmail!.trim().toLowerCase() ==
          userEmail.trim().toLowerCase();
    }
    // Fallback kompatibilitas tiket seed demo lama tanpa buyerId di localStorage
    if (userId == 'user-pemupuk-001' &&
        (id == '#PS-0031' || id == '#PS-0028')) {
      return true;
    }
    return buyerName.trim().toLowerCase() == userName.trim().toLowerCase();
  }

  String get displayCode {
    if (id.startsWith('#PS-')) return id;
    final digits = id.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isNotEmpty) {
      final padded = digits.length >= 4
          ? digits.substring(digits.length - 4)
          : digits.padLeft(4, '0');
      return '#PS-$padded';
    }
    final hash = (id.hashCode.abs() % 9000) + 1000;
    return '#PS-$hash';
  }

  String get shortConditionLabel {
    switch (condition) {
      case CoffeeGroundCondition.wet:
        return 'Basah';
      case CoffeeGroundCondition.dry:
        return 'Kering';
      case CoffeeGroundCondition.mixedFilter:
        return 'Campur';
    }
  }

  String get lowerConditionPhrase {
    switch (condition) {
      case CoffeeGroundCondition.wet:
        return 'ampas basah';
      case CoffeeGroundCondition.dry:
        return 'ampas kering';
      case CoffeeGroundCondition.mixedFilter:
        return 'ampas campur';
    }
  }

  PickupRequestModel copyWith({
    String? id,
    String? cafeId,
    String? cafeName,
    String? cafeAddress,
    String? cafePhone,
    String? buyerName,
    String? buyerPhone,
    String? buyerId,
    String? buyerEmail,
    double? quantityKg,
    double? totalPrice,
    DateTime? pickupDate,
    String? notes,
    PickupStatus? status,
    DateTime? createdAt,
    String? subscriptionId,
    double? actualQuantityKg,
    String? timeSlot,
    CoffeeGroundCondition? condition,
    double? pricePerKg,
  }) {
    return PickupRequestModel(
      id: id ?? this.id,
      cafeId: cafeId ?? this.cafeId,
      cafeName: cafeName ?? this.cafeName,
      cafeAddress: cafeAddress ?? this.cafeAddress,
      cafePhone: cafePhone ?? this.cafePhone,
      buyerName: buyerName ?? this.buyerName,
      buyerPhone: buyerPhone ?? this.buyerPhone,
      buyerId: buyerId ?? this.buyerId,
      buyerEmail: buyerEmail ?? this.buyerEmail,
      quantityKg: quantityKg ?? this.quantityKg,
      totalPrice: totalPrice ?? this.totalPrice,
      pickupDate: pickupDate ?? this.pickupDate,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      subscriptionId: subscriptionId ?? this.subscriptionId,
      actualQuantityKg: actualQuantityKg ?? this.actualQuantityKg,
      timeSlot: timeSlot ?? this.timeSlot,
      condition: condition ?? this.condition,
      pricePerKg: pricePerKg ?? this.pricePerKg,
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
      'buyerId': buyerId,
      'buyerEmail': buyerEmail,
      'quantityKg': quantityKg,
      'totalPrice': totalPrice,
      'pickupDate': pickupDate.toIso8601String(),
      'notes': notes,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'subscriptionId': subscriptionId,
      'actualQuantityKg': actualQuantityKg,
      'timeSlot': timeSlot,
      'condition': condition.name,
      'pricePerKg': pricePerKg,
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

    CoffeeGroundCondition parsedCondition = CoffeeGroundCondition.wet;
    if (json['condition'] != null) {
      for (var c in CoffeeGroundCondition.values) {
        if (c.name == json['condition']) {
          parsedCondition = c;
          break;
        }
      }
    }

    final qty = (json['quantityKg'] as num?)?.toDouble() ?? 0.0;
    final total = (json['totalPrice'] as num?)?.toDouble() ?? 0.0;
    final perKg = (json['pricePerKg'] as num?)?.toDouble() ??
        (qty > 0 ? total / qty : 0.0);

    return PickupRequestModel(
      id: json['id'] ?? '',
      cafeId: json['cafeId'] ?? '',
      cafeName: json['cafeName'] ?? '',
      cafeAddress: json['cafeAddress'] ?? '',
      cafePhone: json['cafePhone'] ?? '',
      buyerName: json['buyerName'] ?? '',
      buyerPhone: json['buyerPhone'] ?? '',
      buyerId: json['buyerId'],
      buyerEmail: json['buyerEmail'],
      quantityKg: qty,
      totalPrice: total,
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
      timeSlot: json['timeSlot'] ?? '13.00–15.00',
      condition: parsedCondition,
      pricePerKg: perKg,
    );
  }
}
