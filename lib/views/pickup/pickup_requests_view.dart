import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../../models/pickup_request_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/pickup_provider.dart';

class PickupRequestsView extends StatelessWidget {
  const PickupRequestsView({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final pickupProvider = context.watch<PickupProvider>();

    final pickups = auth.isCafeOwner
        ? pickupProvider.getPickupsForCafe(auth.activeCafeId)
        : pickupProvider.pickups;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          auth.isCafeOwner ? 'Permintaan Masuk' : 'Riwayat Penjemputan Ampas',
        ),
      ),
      body: pickups.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.calendar_today_outlined, size: 54, color: Colors.grey),
                  SizedBox(height: 14),
                  Text(
                    'Belum ada janji penjemputan',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Cari cafe di peta dan jadwalkan penjemputan ampas kopi Anda.',
                    style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: pickups.length,
              itemBuilder: (context, index) {
                final pickup = pickups[index];
                return _buildPickupCard(context, pickup, auth.isCafeOwner);
              },
            ),
    );
  }

  Widget _buildPickupCard(BuildContext context, PickupRequestModel pickup, bool isCafeOwner) {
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
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Cafe Name & Status Badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    pickup.cafeName,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    pickup.status.label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Pickup Date & Time
            Row(
              children: [
                const Icon(Icons.access_time_rounded, size: 16, color: AppTheme.primaryGreen),
                const SizedBox(width: 6),
                Text(
                  'Waktu Jemput: ${CurrencyFormatter.formatDateTime(pickup.pickupDate)}',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 6),

            // Quantity & Total Price
            Row(
              children: [
                const Icon(Icons.scale_rounded, size: 16, color: AppTheme.coffeeBrown),
                const SizedBox(width: 6),
                Text(
                  'Jumlah: ${pickup.quantityKg} kg ampas kopi',
                  style: const TextStyle(fontSize: 13, color: AppTheme.textDark),
                ),
                const Text(' • ', style: TextStyle(color: Colors.grey)),
                Text(
                  pickup.totalPrice <= 0
                      ? 'Gratis'
                      : CurrencyFormatter.formatNominal(pickup.totalPrice),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: pickup.totalPrice <= 0 ? Colors.green.shade700 : AppTheme.coffeeBrown,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),

            // Address
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on_outlined, size: 16, color: Colors.grey),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    pickup.cafeAddress,
                    style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                  ),
                ),
              ],
            ),

            if (pickup.notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.notes, size: 14, color: Colors.grey),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Catatan: ${pickup.notes}',
                        style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 10),

            // Contact Actions & Status updates
            Row(
              children: [
                // Chat WhatsApp
                OutlinedButton.icon(
                  icon: const Icon(Icons.chat_bubble_outline, size: 16),
                  label: const Text('Hubungi', style: TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  ),
                  onPressed: () async {
                    final targetPhone = isCafeOwner ? pickup.buyerPhone : pickup.cafePhone;
                    final cleanPhone = targetPhone.replaceAll(RegExp(r'\D'), '');
                    final url = Uri.parse('https://wa.me/62$cleanPhone');
                    if (await canLaunchUrl(url)) {
                      await launchUrl(url, mode: LaunchMode.externalApplication);
                    }
                  },
                ),
                const Spacer(),

                // Status actions for Cafe
                if (isCafeOwner && pickup.status == PickupStatus.pending) ...[
                  TextButton(
                    onPressed: () =>
                        pickupProvider.updateStatus(pickup.id, PickupStatus.cancelled),
                    child: const Text('Tolak', style: TextStyle(color: Colors.red, fontSize: 12)),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    ),
                    onPressed: () =>
                        pickupProvider.updateStatus(pickup.id, PickupStatus.accepted),
                    child: const Text('Setujui', style: TextStyle(fontSize: 12)),
                  ),
                ] else if (isCafeOwner && pickup.status == PickupStatus.accepted) ...[
                  ElevatedButton.icon(
                    icon: const Icon(Icons.check, size: 16),
                    label: const Text('Selesai Dijemput', style: TextStyle(fontSize: 12)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade700,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    ),
                    onPressed: () =>
                        pickupProvider.updateStatus(pickup.id, PickupStatus.completed),
                  ),
                ] else if (!isCafeOwner && pickup.status == PickupStatus.pending) ...[
                  TextButton(
                    onPressed: () =>
                        pickupProvider.updateStatus(pickup.id, PickupStatus.cancelled),
                    child: const Text('Batalkan Janji', style: TextStyle(color: Colors.red, fontSize: 12)),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
