import 'package:latlong2/latlong.dart';

class AppConstants {
  static const String appName = 'PurnaSeduh';
  static const String appTagline = 'Ubah Ampas Kopi Menjadi Pupuk Kaya Nutrisi';

  // Default coordinate (Menteng, Jakarta Pusat as fallback when GPS is not active)
  static const LatLng defaultLocation = LatLng(-6.1944, 106.8374);

  // CO2 conversion factor: 1 kg spent coffee grounds diverted from landfill ~ 0.4 kg CO2e saved
  static const double co2SavedPerKgCoffee = 0.40;
  // Compost conversion: 1 kg ampas kopi menghasilkan ~0.6 kg pupuk organik
  static const double compostProducedPerKgCoffee = 0.60;

  // Search radius options in kilometers (matches Figma chips: 1 km, 3 km, 5 km, 10 km)
  static const List<double> radiusOptions = [1.0, 3.0, 5.0, 10.0];
}

enum UserRole {
  fertilizerMaker, // Pembuat pupuk / petani / pembeli ampas kopi
  cafeOwner,       // Pemilik cafe / penghasil ampas kopi
}

enum CoffeeGroundCondition {
  wet,             // Basah segar (baru diekstraksi dari mesin espresso/manual brew)
  dry,             // Sudah dijemur / kering
  mixedFilter,     // Bercampur kertas filter (paper filter biodegradable)
}

extension CoffeeGroundConditionExtension on CoffeeGroundCondition {
  String get label {
    switch (this) {
      case CoffeeGroundCondition.wet:
        return 'Basah Segar';
      case CoffeeGroundCondition.dry:
        return 'Kering / Dijemur';
      case CoffeeGroundCondition.mixedFilter:
        return 'Bercampur Kertas Filter';
    }
  }

  String get description {
    switch (this) {
      case CoffeeGroundCondition.wet:
        return 'Cocok untuk vermikompos atau starter biopori';
      case CoffeeGroundCondition.dry:
        return 'Awet disimpan lebih lama, tidak mudah berjamur';
      case CoffeeGroundCondition.mixedFilter:
        return 'Filter kertas dapat terurai alami bersama kompos';
    }
  }
}

enum PickupStatus {
  pending,
  accepted,
  completed,
  cancelled,
}

extension PickupStatusExtension on PickupStatus {
  String get label {
    switch (this) {
      case PickupStatus.pending:
        return 'Menunggu Konfirmasi';
      case PickupStatus.accepted:
        return 'Disetujui / Siap Dijemput';
      case PickupStatus.completed:
        return 'Selesai Dijemput';
      case PickupStatus.cancelled:
        return 'Dibatalkan';
    }
  }
}

enum SubscriptionFrequency {
  daily,
  everyTwoDays,
  weekly,
  biweekly,
}

extension SubscriptionFrequencyExtension on SubscriptionFrequency {
  String get label {
    switch (this) {
      case SubscriptionFrequency.daily:
        return 'Setiap Hari';
      case SubscriptionFrequency.everyTwoDays:
        return 'Setiap 2 Hari';
      case SubscriptionFrequency.weekly:
        return 'Mingguan (7 Hari)';
      case SubscriptionFrequency.biweekly:
        return '2 Minggu Sekali';
    }
  }

  int get intervalDays {
    switch (this) {
      case SubscriptionFrequency.daily:
        return 1;
      case SubscriptionFrequency.everyTwoDays:
        return 2;
      case SubscriptionFrequency.weekly:
        return 7;
      case SubscriptionFrequency.biweekly:
        return 14;
    }
  }
}

enum CompostUseCase {
  compost,
  vermicompost,
  bsfMaggot,
  mushroomMedia,
}

extension CompostUseCaseExtension on CompostUseCase {
  String get label {
    switch (this) {
      case CompostUseCase.compost:
        return 'Kompos Aerob';
      case CompostUseCase.vermicompost:
        return 'Vermikompos (Cacing)';
      case CompostUseCase.bsfMaggot:
        return 'Pakan Maggot BSF';
      case CompostUseCase.mushroomMedia:
        return 'Media Jamur';
    }
  }
}

/// Tipe kemurnian / sumber ampas kopi yang ditandai oleh kafe.
enum GroundSource {
  espressoPure, // Espresso murni
  coldBrew,       // Cold brew
  filterPaper,    // Campur filter kertas
  chaff,          // Campur chaff / kulit ari
}

extension GroundSourceExtension on GroundSource {
  String get label {
    switch (this) {
      case GroundSource.espressoPure:
        return 'Espresso Murni';
      case GroundSource.coldBrew:
        return 'Cold Brew';
      case GroundSource.filterPaper:
        return 'Campur Filter Kertas';
      case GroundSource.chaff:
        return 'Campur Chaff/Kulit Ari';
    }
  }
}

/// Checklist bebas kontaminan untuk staf kafe sebelum stok dipublikasikan.
class ContaminationChecklist {
  static const List<String> items = [
    'Bebas tisu / tissue',
    'Bebas sedotan plastik',
    'Bebas puntung rokok',
    'Bebas sisa susu / sirup',
  ];
}
