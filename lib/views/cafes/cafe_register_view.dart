import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_theme.dart';
import '../../models/cafe_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cafe_provider.dart';
import '../../providers/location_provider.dart';
import '../../services/location_service.dart';
import '../map/location_picker_dialog.dart';

class CafeRegisterView extends StatefulWidget {
  const CafeRegisterView({super.key});

  @override
  State<CafeRegisterView> createState() => _CafeRegisterViewState();
}

class _CafeRegisterViewState extends State<CafeRegisterView> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _ownerController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _descController = TextEditingController();
  final _openingHoursController = TextEditingController(text: '08:00 - 22:00');
  final _stockController = TextEditingController(text: '10.0');
  final _priceController = TextEditingController(text: '0');

  late LatLng _selectedLocation;
  CoffeeGroundCondition _selectedCondition = CoffeeGroundCondition.wet;
  bool _requiresContainer = true;
  bool _isLoadingGps = false;

  @override
  void initState() {
    super.initState();
    final locProvider = context.read<LocationProvider>();
    _selectedLocation = locProvider.currentLocation;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ownerController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _descController.dispose();
    _openingHoursController.dispose();
    _stockController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _fetchCurrentGps() async {
    setState(() => _isLoadingGps = true);
    final pos = await LocationService.getCurrentLocation();
    setState(() {
      _selectedLocation = pos;
      _isLoadingGps = false;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lokasi GPS berhasil diperbarui!')),
      );
    }
  }

  Future<void> _pickOnMap() async {
    final picked = await showDialog<LatLng>(
      context: context,
      builder: (_) => LocationPickerDialog(initialLocation: _selectedLocation),
    );
    if (picked != null) {
      setState(() {
        _selectedLocation = picked;
      });
    }
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final double initialStock = double.tryParse(_stockController.text) ?? 0.0;
    final double price = double.tryParse(_priceController.text) ?? 0.0;

    final newCafe = CafeModel(
      id: 'cafe-${const Uuid().v4().substring(0, 8)}',
      name: _nameController.text.trim(),
      ownerName: _ownerController.text.trim(),
      phone: _phoneController.text.trim(),
      address: _addressController.text.trim(),
      latitude: _selectedLocation.latitude,
      longitude: _selectedLocation.longitude,
      description: _descController.text.trim().isNotEmpty
          ? _descController.text.trim()
          : 'Cafe ramah lingkungan yang menyediakan ampas kopi siap daur ulang.',
      openingHours: _openingHoursController.text.trim(),
      availableStockKg: initialStock,
      condition: _selectedCondition,
      pricePerKg: price,
      requiresContainer: _requiresContainer,
      imageUrl: 'https://images.unsplash.com/photo-1554118811-1e0d58224f24?auto=format&fit=crop&w=600&q=80',
    );

    final cafeProvider = context.read<CafeProvider>();
    final authProvider = context.read<AuthProvider>();

    await cafeProvider.registerCafe(newCafe);
    authProvider.setActiveCafe(newCafe.id);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.primaryGreen,
          content: Text('Selamat! ${newCafe.name} berhasil terdaftar di PurnaSeduh.'),
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftarkan Cafe Baru'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Banner info
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.eco_rounded, color: AppTheme.primaryGreen, size: 28),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Dengan mendaftarkan cafe Anda, pembuat pupuk dan petani sekitar dapat menemukan dan menjemput ampas kopi Anda secara rutin.',
                        style: TextStyle(fontSize: 13, color: AppTheme.darkGreen, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                '1. Informasi Cafe',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textDark),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Cafe *',
                  hintText: 'Contoh: Kopi Seduh Nusantara',
                  prefixIcon: Icon(Icons.coffee_rounded),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Nama cafe wajib diisi' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _ownerController,
                decoration: const InputDecoration(
                  labelText: 'Nama Pemilik / Manajer *',
                  hintText: 'Contoh: Budi Santoso',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Nama pemilik wajib diisi' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Nomor WhatsApp Cafe *',
                  hintText: 'Contoh: 081234567890',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Nomor telepon wajib diisi' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _addressController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Alamat Lengkap Cafe *',
                  hintText: 'Contoh: Jl. Sabang No. 12, Menteng, Jakarta Pusat',
                  prefixIcon: Icon(Icons.home_outlined),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Alamat wajib diisi' : null,
              ),
              const SizedBox(height: 20),

              // 2. GPS Location
              const Text(
                '2. Titik Lokasi GPS',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textDark),
              ),
              const SizedBox(height: 8),
              const Text(
                'Titik koordinat ini digunakan agar pembuat pupuk terdekat dapat menemukan cafe Anda di peta.',
                style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: Colors.redAccent, size: 28),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Koordinat Terpilih:', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                              Text(
                                'Lat: ${_selectedLocation.latitude.toStringAsFixed(6)}, Lng: ${_selectedLocation.longitude.toStringAsFixed(6)}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: _isLoadingGps
                                ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                                : const Icon(Icons.my_location, size: 16),
                            label: const Text('Pakai GPS HP/PC', style: TextStyle(fontSize: 12)),
                            onPressed: _isLoadingGps ? null : _fetchCurrentGps,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.map, size: 16),
                            label: const Text('Pilih di Peta', style: TextStyle(fontSize: 12)),
                            onPressed: _pickOnMap,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 3. Coffee Grounds Stock & Terms
              const Text(
                '3. Ketersediaan & Ketentuan Ampas Kopi',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textDark),
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _stockController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Stok Awal (kg)',
                        suffixText: 'kg',
                      ),
                      validator: (val) => val == null || double.tryParse(val) == null ? 'Angka valid' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _priceController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Harga per kg',
                        hintText: '0 = Gratis',
                        prefixText: 'Rp ',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<CoffeeGroundCondition>(
                value: _selectedCondition,
                decoration: const InputDecoration(
                  labelText: 'Kondisi Ampas Kopi',
                  prefixIcon: Icon(Icons.grain),
                ),
                items: CoffeeGroundCondition.values.map((c) {
                  return DropdownMenuItem(
                    value: c,
                    child: Text(c.label),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedCondition = val);
                },
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _openingHoursController,
                decoration: const InputDecoration(
                  labelText: 'Jam Operasional / Jam Penjemputan',
                  hintText: 'Contoh: 08:00 - 22:00',
                  prefixIcon: Icon(Icons.access_time),
                ),
              ),
              const SizedBox(height: 8),

              SwitchListTile(
                title: const Text('Pembeli wajib membawa wadah sendiri (ember/karung)'),
                subtitle: const Text('Rekomendasi untuk zero waste.'),
                value: _requiresContainer,
                activeColor: AppTheme.primaryGreen,
                contentPadding: EdgeInsets.zero,
                onChanged: (val) => setState(() => _requiresContainer = val),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _descController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi Singkat / Catatan untuk Pembuat Pupuk',
                  hintText: 'Contoh: Ampas espresso murni, disimpan di ember bersih belakang kasir.',
                ),
              ),
              const SizedBox(height: 24),

              // Submit button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.save_rounded),
                  label: const Text('Daftarkan Cafe Sekarang'),
                  onPressed: _submit,
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
