import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_theme.dart';
import '../../providers/cafe_provider.dart';
import '../../providers/pickup_provider.dart';
import '../auth/auth_shell.dart';
import '../common/purna_ui_components.dart';

/// Layar C03 · Detail permintaan pemupuk (100% mengikuti desain Figma).
class CafeRequestDetailView extends StatelessWidget {
  final String pickupId;

  const CafeRequestDetailView({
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
        return 'Ditolak / Dibatalkan';
    }
  }

  String _statusInfoText(PickupStatus status) {
    switch (status) {
      case PickupStatus.pending:
        return 'Coffee shop sedang meninjau permintaan ini.';
      case PickupStatus.accepted:
        return 'Permintaan sudah dikonfirmasi. Tandai selesai setelah pemupuk mengambil ampas.';
      case PickupStatus.completed:
        return 'Penjemputan telah selesai dilakukan.';
      case PickupStatus.cancelled:
        return 'Permintaan penjemputan telah ditolak atau dibatalkan.';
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
                  const AuthTopBar(title: 'Detail permintaan'),
                  const SizedBox(height: 24),
                  Text(
                    'Permintaan tidak ditemukan',
                    style: AppTheme.displaySerif(fontSize: 22),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final firstName = pickup.buyerName.trim().split(' ').first;

    return Scaffold(
      backgroundColor: AppTheme.bgCream,
      body: SafeArea(
        child: PurnaMobileFrame(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AuthTopBar(title: 'Detail permintaan'),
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
                  'Permintaan $firstName',
                  style: AppTheme.displaySerif(
                    fontSize: 32,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),

                PurnaBadge(text: _statusLabel(pickup.status)),
                const SizedBox(height: 20),

                // Buyer info card
                PurnaCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pickup.buyerName,
                        style: AppTheme.displaySerif(
                          fontSize: 21,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Pemupuk  ·  ${pickup.buyerPhone}',
                        style: AppTheme.body(
                          fontSize: 13,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // 5-row summary card
                PurnaCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 18,
                  ),
                  child: Column(
                    children: [
                      _RequestRow(
                        label: 'Tanggal',
                        value: PurnaFormatUtils.formatFullDate(
                          pickup.pickupDate,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _RequestRow(
                        label: 'Waktu',
                        value: '${pickup.timeSlot} WIB',
                      ),
                      const SizedBox(height: 16),
                      _RequestRow(
                        label: 'Jumlah ampas',
                        value:
                            '${PurnaFormatUtils.formatWeight(pickup.quantityKg)} · ${pickup.shortConditionLabel}',
                      ),
                      const SizedBox(height: 16),
                      _RequestRow(
                        label: 'Harga per kg',
                        value: PurnaFormatUtils.formatRupiah(pickup.pricePerKg),
                      ),
                      const SizedBox(height: 16),
                      _RequestRow(
                        label: 'Total pembayaran',
                        value: PurnaFormatUtils.formatRupiah(pickup.totalPrice),
                        isBold: true,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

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
                    _statusInfoText(pickup.status),
                    style: AppTheme.body(
                      fontSize: 13,
                      color: AppTheme.textPrimary,
                      height: 1.45,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  'Pastikan stok siap dan wadah dibawa pemupuk.',
                  style: AppTheme.body(
                    fontSize: 12,
                    color: AppTheme.textMuted,
                  ),
                ),

                const SizedBox(height: 28),

                if (pickup.status == PickupStatus.pending)
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              backgroundColor: AppTheme.surfaceCard,
                              foregroundColor: AppTheme.textPrimary,
                              side: const BorderSide(
                                color: AppTheme.borderDefault,
                              ),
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
                              'Tolak',
                              style: AppTheme.body(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: PurnaPrimaryButton(
                          label: 'Konfirmasi',
                          onPressed: () async {
                            await pickupProvider.updateStatus(
                              pickup.id,
                              PickupStatus.accepted,
                            );
                          },
                        ),
                      ),
                    ],
                  )
                else if (pickup.status == PickupStatus.accepted)
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              backgroundColor: AppTheme.surfaceCard,
                              foregroundColor: AppTheme.textPrimary,
                              side: const BorderSide(
                                color: AppTheme.borderDefault,
                              ),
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
                              'Batalkan',
                              style: AppTheme.body(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: PurnaPrimaryButton(
                          label: 'Tandai selesai',
                          onPressed: () async {
                            await pickupProvider.updateStatus(
                              pickup.id,
                              PickupStatus.completed,
                            );
                          },
                        ),
                      ),
                    ],
                  )
                else
                  PurnaPrimaryButton(
                    label: 'Kembali',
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

class _RequestRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;

  const _RequestRow({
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
