import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../core/constants/app_theme.dart';
import '../../core/utils/map_crs.dart';

class LocationPickerDialog extends StatefulWidget {
  final LatLng initialLocation;

  const LocationPickerDialog({
    super.key,
    required this.initialLocation,
  });

  @override
  State<LocationPickerDialog> createState() => _LocationPickerDialogState();
}

class _LocationPickerDialogState extends State<LocationPickerDialog> {
  late LatLng _selectedPoint;
  late final MapController _mapController;

  @override
  void initState() {
    super.initState();
    _selectedPoint = widget.initialLocation;
    _mapController = MapController();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.bgCream,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        side: const BorderSide(color: AppTheme.borderDefault),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440, maxHeight: 540),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                color: AppTheme.primaryBrown,
                child: Row(
                  children: [
                    const Icon(Icons.pin_drop_rounded, color: AppTheme.surfaceCard, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Pilih Titik Lokasi Cafe',
                        style: AppTheme.body(
                          color: AppTheme.surfaceCard,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: AppTheme.surfaceCard, size: 20),
                      onPressed: () => Navigator.pop(context),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),

              // Interactive Map
              Expanded(
                child: Container(
                  color: AppTheme.surfaceMapBg,
                  child: Stack(
                    children: [
                      FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          crs: const Epsg3857NoRepeat(),
                          initialCenter: _selectedPoint,
                          initialZoom: 15.0,
                          minZoom: 5.0,
                          maxZoom: 18.0,
                          cameraConstraint: CameraConstraint.contain(
                            bounds: LatLngBounds(
                              const LatLng(-85.0, -180.0),
                              const LatLng(85.0, 180.0),
                            ),
                          ),
                          onTap: (tapPosition, point) {
                            setState(() {
                              _selectedPoint = point;
                            });
                          },
                        ),
                        children: [
                          ColorFiltered(
                            colorFilter: AppMapStyle.warmTileFilter,
                            child: TileLayer(
                              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName: 'com.purnaseduh.app',
                              panBuffer: 1,
                            ),
                          ),
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: _selectedPoint,
                                width: 48,
                                height: 48,
                                child: const Icon(
                                  Icons.location_on_rounded,
                                  color: AppTheme.primaryBrown,
                                  size: 44,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      // Instruction banner overlay
                      Positioned(
                        top: 12,
                        left: 12,
                        right: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppTheme.textPrimary.withValues(alpha: 0.88),
                            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                          ),
                          child: Text(
                            'Ketuk pada peta untuk menentukan lokasi coffee shop',
                            textAlign: TextAlign.center,
                            style: AppTheme.body(color: AppTheme.surfaceCard, fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom Coordinates & Confirmation
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: AppTheme.surfaceCard,
                  border: Border(top: BorderSide(color: AppTheme.borderSubtle)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Koordinat Terpilih',
                            style: AppTheme.body(fontSize: 11, color: AppTheme.textMuted),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${_selectedPoint.latitude.toStringAsFixed(4)}, ${_selectedPoint.longitude.toStringAsFixed(4)}',
                            style: AppTheme.body(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      height: 44,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 44),
                          backgroundColor: AppTheme.primaryBrown,
                          foregroundColor: AppTheme.surfaceCard,
                        ),
                        icon: const Icon(Icons.check, size: 17),
                        label: const Text('Gunakan Lokasi'),
                        onPressed: () {
                          Navigator.pop(context, _selectedPoint);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
