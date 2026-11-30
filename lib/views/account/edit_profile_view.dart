import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cafe_provider.dart';
import '../auth/auth_shell.dart';
import '../common/purna_ui_components.dart';
import '../map/location_picker_dialog.dart';

/// Layar Edit Profil sesuai peran:
/// - Pemupuk: `P08 · Edit profil pemupuk`
/// - Coffee Shop: `C05 · Edit profil coffee shop`
class EditProfileView extends StatefulWidget {
  const EditProfileView({super.key});

  @override
  State<EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<EditProfileView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _domicileController;
  late final TextEditingController _cafeNameController;
  late final TextEditingController _cafeAddressController;
  late final TextEditingController _openingHoursController;

  LatLng _cafeCoords = AppConstants.defaultLocation;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    final cafeProvider = context.read<CafeProvider>();
    final activeCafe = auth.isCafeOwner
        ? (cafeProvider.getCafeById(auth.activeCafeId) ??
            (cafeProvider.allCafes.isNotEmpty
                ? cafeProvider.allCafes.first
                : null))
        : null;

    _nameController = TextEditingController(text: auth.currentUser.name);
    _emailController = TextEditingController(text: auth.currentUser.email);
    _phoneController = TextEditingController(text: auth.currentUser.phone);
    _domicileController =
        TextEditingController(text: auth.currentUser.domicile);
    _cafeNameController = TextEditingController(
      text: activeCafe?.name.split('·').first.trim() ?? 'Kopi Tuku',
    );
    _cafeAddressController = TextEditingController(
      text: activeCafe?.address ?? 'Jl. Teuku Cik Ditiro No. 7, Menteng',
    );
    _openingHoursController = TextEditingController(
      text: activeCafe != null ? '${activeCafe.openingHours} WIB' : '09.00–20.00 WIB',
    );
    if (activeCafe != null) {
      _cafeCoords = activeCafe.location;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _domicileController.dispose();
    _cafeNameController.dispose();
    _cafeAddressController.dispose();
    _openingHoursController.dispose();
    super.dispose();
  }

  Future<void> _pickCafeLocation() async {
    final picked = await showDialog<LatLng>(
      context: context,
      builder: (_) => LocationPickerDialog(initialLocation: _cafeCoords),
    );
    if (picked != null && mounted) {
      setState(() => _cafeCoords = picked);
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final cafeProvider = context.read<CafeProvider>();

    final res = await auth.updateProfile(
      name: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      domicile: _domicileController.text,
    );

    if (!res.success) {
      setState(() => _errorMessage = res.message);
      return;
    }

    if (auth.isCafeOwner) {
      final activeCafe = cafeProvider.getCafeById(auth.activeCafeId) ??
          (cafeProvider.allCafes.isNotEmpty
              ? cafeProvider.allCafes.first
              : null);
      if (activeCafe != null) {
        final cleanedHours = _openingHoursController.text
            .replaceAll('WIB', '')
            .trim();
        final typedName = _cafeNameController.text.trim();
        final existingArea = activeCafe.name.contains('·')
            ? activeCafe.name.split('·').last.trim()
            : 'Menteng';
        final resolvedName = typedName.contains('·')
            ? typedName
            : '$typedName · ${existingArea.isEmpty ? 'Menteng' : existingArea}';
        await cafeProvider.updateCafeDetails(
          activeCafe.copyWith(
            ownerName: _nameController.text.trim(),
            phone: _phoneController.text.trim(),
            name: resolvedName,
            address: _cafeAddressController.text.trim(),
            openingHours:
                cleanedHours.isEmpty ? activeCafe.openingHours : cleanedHours,
            latitude: _cafeCoords.latitude,
            longitude: _cafeCoords.longitude,
            updatedAt: DateTime.now(),
          ),
        );
      }
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppTheme.textPrimary,
        content: Text(
          auth.isCafeOwner
              ? 'Profil coffee shop berhasil disimpan.'
              : 'Profil pemupuk berhasil disimpan.',
          style: AppTheme.body(color: AppTheme.surfaceCard, fontSize: 13),
        ),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isCafeOwner = auth.isCafeOwner;

    return Scaffold(
      backgroundColor: AppTheme.bgCream,
      body: SafeArea(
        child: PurnaMobileFrame(
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AuthTopBar(
                    title: isCafeOwner
                        ? 'Edit profil coffee shop'
                        : 'Edit profil',
                  ),
                  const SizedBox(height: 22),

                  Text(
                    isCafeOwner ? 'Profil coffee shop' : 'Profil pemupuk',
                    style: AppTheme.displaySerif(
                      fontSize: 32,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (!isCafeOwner) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Pastikan cafe bisa menghubungimu.',
                      style: AppTheme.body(
                        fontSize: 13,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],

                  if (_errorMessage != null) ...[
                    const SizedBox(height: 16),
                    AuthErrorBanner(message: _errorMessage!),
                  ],

                  const SizedBox(height: 20),

                  PurnaTextField(
                    label: isCafeOwner ? 'Nama pemilik' : 'Nama lengkap',
                    controller: _nameController,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 16),

                  PurnaTextField(
                    label: isCafeOwner ? 'Email akun' : 'Email',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) {
                      if (v == null || !v.contains('@')) {
                        return 'Masukkan email yang valid';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  PurnaTextField(
                    label: 'Nomor WhatsApp',
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 16),

                  if (isCafeOwner) ...[
                    PurnaTextField(
                      label: 'Nama coffee shop',
                      controller: _cafeNameController,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    PurnaTextField(
                      label: 'Alamat cafe',
                      controller: _cafeAddressController,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    PurnaTextField(
                      label: 'Jam pengambilan',
                      controller: _openingHoursController,
                    ),
                    const SizedBox(height: 14),
                    GestureDetector(
                      onTap: _pickCafeLocation,
                      child: Text(
                        'Lokasi: ${auth.currentUser.domicile} · ${_cafeCoords.latitude.toStringAsFixed(4).replaceAll('.', ',')}, ${_cafeCoords.longitude.toStringAsFixed(4).replaceAll('.', ',')}',
                        style: AppTheme.body(
                          fontSize: 12,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                  ] else ...[
                    PurnaTextField(
                      label: 'Domisili',
                      controller: _domicileController,
                    ),
                    const SizedBox(height: 22),
                    const AuthInfoBox(
                      title: 'Informasi kontakmu tetap terjaga.',
                      subtitle:
                          'Nomor WhatsApp digunakan untuk koordinasi pengambilan dengan coffee shop.',
                    ),
                    const SizedBox(height: 28),
                  ],

                  PurnaPrimaryButton(
                    label: isCafeOwner ? 'Simpan profil cafe' : 'Simpan profil',
                    isLoading: auth.isLoading,
                    onPressed: _saveProfile,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
