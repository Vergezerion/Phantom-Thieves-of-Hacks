import 'package:flutter/material.dart';
import '../../core/constants/app_theme.dart';
import '../../models/pickup_request_model.dart';
import '../auth/auth_shell.dart';
import '../common/purna_ui_components.dart';
import '../common/responsive_scaffold.dart';

/// Layar P05 · Jadwal berhasil dikirim (100% mengikuti desain Figma).
class PickupSubmittedView extends StatelessWidget {
  final PickupRequestModel pickup;

  const PickupSubmittedView({
    super.key,
    required this.pickup,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgCream,
      body: SafeArea(
        child: PurnaMobileFrame(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AuthTopBar(title: 'Jadwal penjemputan'),
                const SizedBox(height: 24),

                // Status Pill (#E5BC49)
                Container(
                  height: 26,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.accentGold,
                    borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'PERMINTAAN TERKIRIM',
                        style: AppTheme.body(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ).copyWith(letterSpacing: 0.4),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                Text(
                  'Jadwalmu sudah\nterkirim.',
                  style: AppTheme.displaySerif(
                    fontSize: 34,
                    fontWeight: FontWeight.w500,
                    height: 1.08,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Tunggu konfirmasi coffee shop sebelum berangkat mengambil ampas kopi.',
                  style: AppTheme.body(
                    fontSize: 13.5,
                    color: AppTheme.textMuted,
                    height: 1.45,
                  ),
                ),

                const SizedBox(height: 22),

                // Cafe summary card
                PurnaCard(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const PurnaCafeImage(
                        imageUrl: 'assets/images/hero_cafe.jpg',
                        width: 60,
                        height: 60,
                        borderRadius: AppTheme.radiusMedium,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              pickup.cafeName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.displaySerif(
                                fontSize: 20,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${pickup.displayCode}  ·  ${PurnaFormatUtils.formatWeight(pickup.quantityKg)} ${pickup.lowerConditionPhrase}',
                              style: AppTheme.body(
                                fontSize: 12.5,
                                color: AppTheme.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // 5-row summary table
                PurnaCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 18,
                  ),
                  child: Column(
                    children: [
                      _SummaryRow(
                        label: 'Tanggal',
                        value: PurnaFormatUtils.formatFullDate(
                          pickup.pickupDate,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _SummaryRow(
                        label: 'Waktu',
                        value: '${pickup.timeSlot} WIB',
                      ),
                      const SizedBox(height: 16),
                      _SummaryRow(
                        label: 'Jumlah ampas',
                        value:
                            '${PurnaFormatUtils.formatWeight(pickup.quantityKg)} · ${pickup.shortConditionLabel}',
                      ),
                      const SizedBox(height: 16),
                      _SummaryRow(
                        label: 'Harga per kg',
                        value: PurnaFormatUtils.formatRupiah(pickup.pricePerKg),
                      ),
                      const SizedBox(height: 16),
                      _SummaryRow(
                        label: 'Total pembayaran',
                        value: PurnaFormatUtils.formatRupiah(pickup.totalPrice),
                        boldValue: true,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  'Bawa wadah sendiri saat datang ke cafe.',
                  style: AppTheme.body(
                    fontSize: 12.5,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: PurnaStickyBottomBar(
        backgroundColor: AppTheme.bgCream,
        showTopBorder: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 18),
          child: PurnaPrimaryButton(
            label: 'Lihat penjemputan',
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
              ResponsiveScaffold.navigateTo(tabIndex: 1);
            },
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool boldValue;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.boldValue = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTheme.body(
            fontSize: 13,
            color: AppTheme.textMuted,
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: AppTheme.body(
              fontSize: 13,
              fontWeight: boldValue ? FontWeight.w700 : FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
