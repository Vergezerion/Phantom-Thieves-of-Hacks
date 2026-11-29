import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../../models/cafe_model.dart';
import '../../models/pickup_request_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cafe_provider.dart';
import '../../providers/pickup_provider.dart';
import 'cafe_register_view.dart';

class CafeManageStockView extends StatefulWidget {
  const CafeManageStockView({super.key});

  @override
  State<CafeManageStockView> createState() => _CafeManageStockViewState();
}

class _CafeManageStockViewState extends State<CafeManageStockView> {
  final _stockController = TextEditingController();
  final _priceController = TextEditingController();
  CoffeeGroundCondition _condition = CoffeeGroundCondition.wet;
  String? _loadedCafeId;

  @override
  void dispose() {
    _stockController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _syncCafeData(CafeModel cafe) {
    if (_loadedCafeId != cafe.id) {
      _stockController.text = cafe.availableStockKg.toString();
      _priceController.text = cafe.pricePerKg.toString();
      _condition = cafe.condition;
      _loadedCafeId = cafe.id;
    }
  }

  void _saveStock(CafeModel cafe) async {
    final newStock = double.tryParse(_stockController.text) ?? cafe.availableStockKg;
    final newPrice = double.tryParse(_priceController.text) ?? cafe.pricePerKg;

    await context.read<CafeProvider>().updateCafeStock(
          cafeId: cafe.id,
          newStockKg: newStock,
          condition: _condition,
          pricePerKg: newPrice,
        );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.primaryGreen,
          content: Text('Stok ampas kopi ${cafe.name} berhasil diperbarui!'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final cafeProvider = context.watch<CafeProvider>();
    final pickupProvider = context.watch<PickupProvider>();

    if (cafeProvider.allCafes.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Kelola Stok Cafe')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Belum ada cafe yang terdaftar.'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CafeRegisterView()),
                  );
                },
                child: const Text('Daftarkan Cafe Sekarang'),
              ),
            ],
          ),
        ),
      );
    }

    // Cafe being managed
    final activeCafe = cafeProvider.getCafeById(auth.activeCafeId) ?? cafeProvider.allCafes.first;
    _syncCafeData(activeCafe);

    final incomingPickups = pickupProvider.getPickupsForCafe(activeCafe.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Stok Ampas Kopi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_business_outlined),
            tooltip: 'Tambah Cafe Baru',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CafeRegisterView()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cafe Selector Dropdown (if user has access to multiple or switches)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  const Icon(Icons.storefront_rounded, color: AppTheme.primaryGreen),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: activeCafe.id,
                        isExpanded: true,
                        items: cafeProvider.allCafes.map((c) {
                          return DropdownMenuItem(
                            value: c.id,
                            child: Text(
                              c.name,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (newId) {
                          if (newId != null) {
                            auth.setActiveCafe(newId);
                            setState(() {
                              _loadedCafeId = null; // force resync
                            });
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Daily Stock Update Card
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.inventory_2_rounded, color: AppTheme.primaryGreen),
                        SizedBox(width: 10),
                        Text(
                          'Update Stok Ampas Hari Ini',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Masukkan total kilogram ampas kopi yang siap dijemput oleh pembuat pupuk.',
                      style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                    ),
                    const SizedBox(height: 16),

                    // Quick Add buttons (+5kg, +10kg, +15kg)
                    Wrap(
                      spacing: 8,
                      children: [5, 10, 15, 20].map((addKg) {
                        return ActionChip(
                          avatar: const Icon(Icons.add, size: 14),
                          label: Text('+$addKg kg'),
                          onPressed: () {
                            final current = double.tryParse(_stockController.text) ?? 0.0;
                            setState(() {
                              _stockController.text = (current + addKg).toString();
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),

                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _stockController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Stok Tersedia (kg)',
                              suffixText: 'kg',
                              prefixIcon: Icon(Icons.scale_rounded),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _priceController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Harga / kg (0 = Gratis)',
                              prefixText: 'Rp ',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    DropdownButtonFormField<CoffeeGroundCondition>(
                      value: _condition,
                      decoration: const InputDecoration(
                        labelText: 'Kondisi Ampas Kopi Saat Ini',
                        prefixIcon: Icon(Icons.grain),
                      ),
                      items: CoffeeGroundCondition.values.map((c) {
                        return DropdownMenuItem(
                          value: c,
                          child: Text(c.label),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _condition = val);
                      },
                    ),
                    const SizedBox(height: 18),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text('Simpan Perubahan Stok'),
                        onPressed: () => _saveStock(activeCafe),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Incoming Pickups for this Cafe
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Permintaan Jemput (${incomingPickups.length})',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 10),

            if (incomingPickups.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: const [
                    Icon(Icons.inbox_outlined, size: 40, color: Colors.grey),
                    SizedBox(height: 8),
                    Text(
                      'Belum ada janji penjemputan untuk cafe ini.',
                      style: TextStyle(color: AppTheme.textMuted),
                    ),
                  ],
                ),
              )
            else
              ...incomingPickups.map((pickup) {
                return _buildPickupItem(context, pickup);
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildPickupItem(BuildContext context, PickupRequestModel pickup) {
    final pickupProvider = context.read<PickupProvider>();

    Color statusColor;
    switch (pickup.status) {
      case PickupStatus.pending:
        statusColor = Colors.orange;
        break;
      case PickupStatus.accepted:
        statusColor = Colors.blue;
        break;
      case PickupStatus.completed:
        statusColor = Colors.green;
        break;
      case PickupStatus.cancelled:
        statusColor = Colors.red;
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  pickup.buyerName,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    pickup.status.label,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Jadwal: ${CurrencyFormatter.formatDateTime(pickup.pickupDate)}',
              style: const TextStyle(fontSize: 12, color: AppTheme.primaryGreen, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 2),
            Text(
              'Jumlah: ${pickup.quantityKg} kg • HP: ${pickup.buyerPhone}',
              style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
            ),
            if (pickup.notes.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Catatan: "${pickup.notes}"',
                style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
              ),
            ],
            const SizedBox(height: 10),

            // Action Buttons for Cafe
            if (pickup.status == PickupStatus.pending)
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryGreen,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                      onPressed: () {
                        pickupProvider.updateStatus(pickup.id, PickupStatus.accepted);
                      },
                      child: const Text('Setujui Penjemputan', style: TextStyle(fontSize: 12)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    onPressed: () {
                      pickupProvider.updateStatus(pickup.id, PickupStatus.cancelled);
                    },
                    child: const Text('Tolak', style: TextStyle(fontSize: 12)),
                  ),
                ],
              )
            else if (pickup.status == PickupStatus.accepted)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.check, size: 16),
                  label: const Text('Tandai Telah Selesai Diambil', style: TextStyle(fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                  onPressed: () {
                    pickupProvider.updateStatus(pickup.id, PickupStatus.completed);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
