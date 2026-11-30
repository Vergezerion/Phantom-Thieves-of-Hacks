import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

/// Custom EPSG:3857 CRS with horizontal world replication disabled.
/// Fixes flutter_map Web DDC assertion:
/// "Infinite loop going beyond 30 for world width ..." & mouse_tracker re-entrancy.
class Epsg3857NoRepeat extends Epsg3857 {
  const Epsg3857NoRepeat();

  @override
  bool get replicatesWorldLongitude => false;
}

/// Warm parchment/sepia tint filter for OpenStreetMap tiles so the map
/// integrates seamlessly with the #EBE3D0 / #FBF5E7 Figma palette.
class AppMapStyle {
  static const ColorFilter warmTileFilter = ColorFilter.matrix(<double>[
    0.45, 0.35, 0.12, 0, 28,
    0.34, 0.38, 0.16, 0, 22,
    0.20, 0.28, 0.24, 0, 14,
    0,    0,    0,    1, 0,
  ]);
}
