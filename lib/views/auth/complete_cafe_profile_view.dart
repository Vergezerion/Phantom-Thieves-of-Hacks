import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_theme.dart';
import '../../models/cafe_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cafe_provider.dart';
import '../../services/auth_service.dart';
import '../common/purna_ui_components.dart';
import '../common/responsive_scaffold.dart';
import '../map/location_picker_dialog.dart';
import 'auth_shell.dart';

/// A06 · Lengkapi profil coffee shop
/// Langkah 2 dari 2 pendaftaran Coffee Shop, persis sesuai desain Figma A06.
class CompleteCafeProfileView extends StatefulWidget {
  final String name;
  final String email;
  final String phone;
  final String password;

  const CompleteCafeProfileView({
    super.key,
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
  });

  @override
  State<CompleteCafeProfileView> createState() =>
      _CompleteCafeProfileViewState();
}

class _CompleteCafeProfileViewState extends State<CompleteCafeProfileView> {
  final _formKey = GlobalKey<FormState>();
  final _cafeNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _coordController = TextEditingController();
  final _openTimeController = TextEditingController(text: '09.00 WIB');
  final _closeTimeController = TextEditingController(text: '20.00 WIB');

  LatLng _pickedLocation = AppConstants.defaultLocation;
  String? _localError;

  @override
  void dispose() {
    _cafeNameController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _coordController.dispose();
    _openTimeController.dispose();
    _closeTimeController.dispose();
    super.dispose();
  }

  Future<void> _openLocationPicker() async {
    final result = await showDialog<LatLng>(
      context: context,
      builder: (_) => LocationPickerDialog(initialLocation: _pickedLocation),
    );
    if (result != null && mounted) {
      setState(() {
        _pickedLocation = result;
        _coordController.text =
            '${result.latitude.toStringAsFixed(4)}, ${result.longitude.toStringAsFixed(4)}';
      });
    }
  }

  Future<void> _pickTime(TextEditingController target) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null && mounted) {
      final hh = picked.hour.toString().padLeft(2, '0');
      final mm = picked.minute.toString().padLeft(2, '0');
      target.text = '$hh.$mm WIB';
    }
  }

  LatLng _parseCoordinates(String raw) {
    final cleaned = raw.trim();
    if (cleaned.isEmpty) return _pickedLocation;
    // Mendukung format koma desimal Indonesia ("-6,1944, 106,8374") maupun titik ("-6.1944, 106.8374")
    final matches = RegExp(r'-?\d+(?:[.,]\d+)?').allMatches(cleaned).toList();
    if (matches.length >= 2) {
      final lat = double.tryParse(matches[0].group(0)!.replaceAll(',', '.'));
      final lng = double.tryParse(matches[1].group(0)!.replaceAll(',', '.'));
      if (lat != null && lng != null) {
        return LatLng(lat, lng);
      }
    }
    return _pickedLocation;
  }

  Future<void> _handleSubmit() async {
    setState(() => _localError = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final coords = _parseCoordinates(_coordController.text);
    final cafeDraft = CafeRegistrationDraft(
      cafeName: _cafeNameController.text.trim(),
      address: _addressController.text.trim(),
      city: _cityController.text.trim(),
      latitude: coords.latitude,
      longitude: coords.longitude,
      openTime: _openTimeController.text.trim().isEmpty
          ? '09.00 WIB'
          : _openTimeController.text.trim(),
      closeTime: _closeTimeController.text.trim().isEmpty
          ? '20.00 WIB'
          : _closeTimeController.text.trim(),
    );

    final newCafeId = 'cafe-${const Uuid().v4().substring(0, 8)}';
    final newCafe = CafeModel(
      id: newCafeId,
      name: cafeDraft.cafeName,
      ownerName: widget.name,
      phone: widget.phone,
      address: cafeDraft.fullAddress,
      latitude: cafeDraft.latitude,
      longitude: cafeDraft.longitude,
      description: 'Mitra coffee shop PurnaSeduh (${cafeDraft.city}).',
      openingHours: cafeDraft.openingHours,
      availableStockKg: 0.0,
      condition: CoffeeGroundCondition.wet,
      pricePerKg: 0.0,
    );

    final cafeProvider = context.read<CafeProvider>();
    final authProvider = context.read<AuthProvider>();

    await cafeProvider.registerCafe(newCafe);
    final result = await authProvider.register(
      name: widget.name,
      email: widget.email,
      phone: widget.phone,
      password: widget.password,
      role: UserRole.cafeOwner,
      cafeDraft: cafeDraft,
      createdCafeId: newCafeId,
    );

    if (!mounted) return;
    if (result.success) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const ResponsiveScaffold()),
        (route) => false,
      );
    } else {
      setState(() {
        _localError =
            result.message ?? 'Gagal membuat akun coffee shop.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return AuthPageContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AuthTopBar(title: 'Profil coffee shop'),
          const SizedBox(height: 20),
          Text(
            'Sedikit tentang cafemu.',
            style: AppTheme.displaySerif(
              fontSize: 32,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Langkah 2 dari 2 · Lokasi & jam pengambilan',
            style: AppTheme.body(
              fontSize: 12.5,
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(height: 22),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PurnaTextField(
                  label: 'Nama coffee shop',
                  hintText: 'Kopi Tuku',
                  controller: _cafeNameController,
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? 'Nama coffee shop wajib diisi'
                      : null,
                ),
                const SizedBox(height: 16),
                PurnaTextField(
                  label: 'Alamat cafe',
                  hintText: 'Jl. Teuku Cik Ditiro No. 7, Menteng',
                  controller: _addressController,
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? 'Alamat cafe wajib diisi'
                      : null,
                ),
                const SizedBox(height: 16),
                PurnaTextField(
                  label: 'Kota',
                  hintText: 'Jakarta Pusat, DKI Jakarta',
                  controller: _cityController,
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? 'Kota wajib diisi'
                      : null,
                ),
                const SizedBox(height: 16),
                PurnaTextField(
                  label: 'Titik lokasi cafe',
                  hintText: '-6,1944, 106,8374',
                  controller: _coordController,
                  suffixIcon: IconButton(
                    tooltip: 'Pilih di peta',
                    icon: const Icon(
                      Icons.location_on_outlined,
                      size: 20,
                      color: AppTheme.primaryBrown,
                    ),
                    onPressed: _openLocationPicker,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Koordinat lokasi akan ditampilkan pada peta mitra.',
                  style: AppTheme.body(
                    fontSize: 11,
                    color: AppTheme.textMuted,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: PurnaTextField(
                        label: 'Mulai pengambilan',
                        hintText: '09.00 WIB',
                        controller: _openTimeController,
                        onTap: () => _pickTime(_openTimeController),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: PurnaTextField(
                        label: 'Selesai pengambilan',
                        hintText: '20.00 WIB',
                        controller: _closeTimeController,
                        onTap: () => _pickTime(_closeTimeController),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const AuthInfoBox(
            title: 'Alamat dan jam ini dapat dilihat pemupuk.',
            subtitle: 'Kamu bisa mengubahnya di pengaturan cafe.',
          ),
          if (_localError != null) ...[
            const SizedBox(height: 16),
            AuthErrorBanner(message: _localError!),
          ],
          const SizedBox(height: 24),
          PurnaPrimaryButton(
            label: 'Buat akun coffee shop',
            isLoading: auth.isLoading,
            onPressed: _handleSubmit,
          ),
        ],
      ),
    );
  }
}
