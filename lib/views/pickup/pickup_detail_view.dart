import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_theme.dart';
import '../../providers/cafe_provider.dart';
import '../../providers/pickup_provider.dart';
import '../auth/auth_shell.dart';
import '../common/purna_ui_components.dart';

/// Layar P06 · Detail penjemputan (100% mengikuti desain Figma).
class PickupDetailView extends StatelessWidget {
  final String pickupId;

  const PickupDetailView({
    super.key,
    required this.pickupId,
  });

  String _statusLabel(PickupStatus status) {
    switch (status) {
      case PickupStatus.pending:
        return 'Menunggu konfirmasi';
      case PickupStatus.accepted:
        return 'Dikonfirmasi';
      case PickupStatus.completed:
        return 'Selesai';
      case PickupStatus.cancelled:
        return 'Dibatalkan';
    }
  }

  String _statusMessage(PickupStatus status) {
    switch (status) {
      case PickupStatus.pending:
        return 'Coffee shop sedang meninjau permintaan ini.';
      case PickupStatus.accepted:
        return 'Jadwal sudah dikonfirmasi. Datang sesuai waktu dan bawa wadah sendiri.';
      case PickupStatus.completed:
        return 'Penjemputan selesai. Terima kasih telah mengolah ampas kopi.';
      case PickupStatus.cancelled:
        return 'Penjemputan ini telah dibatalkan.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final pickupProvider = context.watch<PickupProvider>();
    final cafeProvider = context.read<CafeProvider>();
    final matches = pickupProvider.pickups.where((p) => p.id == pickupId);
    final pickup = matches.isNotEmpty ? matches.first : null;

    if (pickup == null) {
      return Scaffold(
        backgroundColor: AppTheme.bgCream,
        body: SafeArea(
          child: PurnaMobileFrame(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AuthTopBar(title: 'Detail penjemputan'),
                  const SizedBox(height: 24),
                  Text(
                    'Data penjemputan tidak ditemukan',
                    style: AppTheme.displaySerif(fontSize: 22),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final canCancel = pickup.status == PickupStatus.pending ||
        pickup.status == PickupStatus.accepted;

    return Scaffold(
      backgroundColor: AppTheme.bgCream,
      body: SafeArea(
        child: PurnaMobileFrame(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AuthTopBar(title: 'Detail penjemputan'),
                const SizedBox(height: 24),

                Text(
                  pickup.displayCode,
                  style: AppTheme.body(
                    fontSize: 12.5,
                    color: AppTheme.textMuted,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  pickup.cafeName,
                  style: AppTheme.displaySerif(
                    fontSize: 30,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),

                PurnaBadge(text: _statusLabel(pickup.status)),
                const SizedBox(height: 22),

                // Summary card
                PurnaCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 18,
                  ),
                  child: Column(
                    children: [
                      _DetailRow(
                        label: 'Tanggal',
                        value: PurnaFormatUtils.formatFullDate(
                          pickup.pickupDate,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _DetailRow(
                        label: 'Waktu',
                        value: '${pickup.timeSlot} WIB',
                      ),
                      const SizedBox(height: 16),
                      _DetailRow(
                        label: 'Jumlah ampas',
                        value:
                            '${PurnaFormatUtils.formatWeight(pickup.quantityKg)} · ${pickup.shortConditionLabel}',
                      ),
                      const SizedBox(height: 16),
                      _DetailRow(
                        label: 'Harga per kg',
                        value: PurnaFormatUtils.formatRupiah(pickup.pricePerKg),
                      ),
                      const SizedBox(height: 16),
                      _DetailRow(
                        label: 'Total pembayaran',
                        value: PurnaFormatUtils.formatRupiah(pickup.totalPrice),
                        isBold: true,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                Text(
                  'Lokasi pengambilan',
                  style: AppTheme.displaySerif(
                    fontSize: 23,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  pickup.cafeAddress,
                  style: AppTheme.body(
                    fontSize: 13.5,
                    color: AppTheme.textMuted,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Jakarta Pusat, DKI Jakarta',
                  style: AppTheme.body(
                    fontSize: 13.5,
                    color: AppTheme.textMuted,
                  ),
                ),

                const SizedBox(height: 22),

                // Status message box (#F8ECC6)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.accentGoldSoft,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  ),
                  child: Text(
                    _statusMessage(pickup.status),
                    style: AppTheme.body(
                      fontSize: 13,
                      color: AppTheme.textPrimary,
                      height: 1.45,
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                if (canCancel) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppTheme.surfaceCard,
                        foregroundColor: AppTheme.textPrimary,
                        side: const BorderSide(color: AppTheme.borderDefault),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusMedium),
                        ),
                      ),
                      onPressed: () async {
                        await pickupProvider.cancelPickup(pickup.id);
                        cafeProvider.refreshFromRepo();
                      },
                      child: Text(
                        'Batalkan penjemputan',
                        style: AppTheme.body(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                PurnaPrimaryButton(
                  label: 'Kembali ke penjemputan',
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;

  const _DetailRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTheme.body(fontSize: 13, color: AppTheme.textMuted),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: AppTheme.body(
              fontSize: 13,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
