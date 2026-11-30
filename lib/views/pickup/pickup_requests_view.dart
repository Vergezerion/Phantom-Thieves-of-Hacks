import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_theme.dart';
import '../../models/pickup_request_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cafe_provider.dart';
import '../../providers/pickup_provider.dart';
import '../common/purna_ui_components.dart';
import 'cafe_request_detail_view.dart';
import 'pickup_detail_view.dart';

/// Layar Penjemputan sesuai peran:
/// - Pemupuk: `P04 · Penjemputan pemupuk`
/// - Coffee Shop: `C02 · Penjemputan coffee shop`
class PickupRequestsView extends StatefulWidget {
  const PickupRequestsView({super.key});

  @override
  State<PickupRequestsView> createState() => _PickupRequestsViewState();
}

class _PickupRequestsViewState extends State<PickupRequestsView> {
  int _selectedSegment = 0; // 0 = Terbaru, 1 = Riwayat (for P04)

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

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final cafeProvider = context.watch<CafeProvider>();
    final pickupProvider = context.watch<PickupProvider>();

    if (auth.isCafeOwner) {
      return _buildCoffeeShopView(context, auth, cafeProvider, pickupProvider);
    }
    return _buildPemupukView(context, auth, pickupProvider);
  }

  // ===========================================================================
  // P04 · Penjemputan pemupuk
  // ===========================================================================
  Widget _buildPemupukView(
    BuildContext context,
    AuthProvider auth,
    PickupProvider pickupProvider,
  ) {
    final userPickups = pickupProvider.getPickupsForBuyer(
      userId: auth.currentUser.id,
      userEmail: auth.currentUser.email,
      userName: auth.currentUser.name,
    );
    final activePickups = userPickups
        .where(
          (p) =>
              p.status == PickupStatus.pending ||
              p.status == PickupStatus.accepted,
        )
        .toList();
    final historyPickups = userPickups
        .where(
          (p) =>
              p.status == PickupStatus.completed ||
              p.status == PickupStatus.cancelled,
        )
        .toList();

    return Container(
      color: AppTheme.bgCream,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CATATAN PERJALANAN',
              style: AppTheme.body(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ).copyWith(letterSpacing: 0.6),
            ),
            const SizedBox(height: 6),
            Text(
              'Penjemputan saya',
              style: AppTheme.displaySerif(
                fontSize: 32,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 18),

            // Segmented Control (#F7EFDC container + #E5BC49 active pill)
            Container(
              height: 46,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppTheme.borderSubtle,
                borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedSegment = 0),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _selectedSegment == 0
                              ? AppTheme.accentGold
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(
                            AppTheme.radiusMedium,
                          ),
                        ),
                        child: Text(
                          'Terbaru',
                          style: AppTheme.body(
                            fontSize: 13.5,
                            fontWeight: _selectedSegment == 0
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: _selectedSegment == 0
                                ? AppTheme.textPrimary
                                : AppTheme.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedSegment = 1),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _selectedSegment == 1
                              ? AppTheme.accentGold
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(
                            AppTheme.radiusMedium,
                          ),
                        ),
                        child: Text(
                          'Riwayat',
                          style: AppTheme.body(
                            fontSize: 13.5,
                            fontWeight: _selectedSegment == 1
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: _selectedSegment == 1
                                ? AppTheme.textPrimary
                                : AppTheme.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            if (_selectedSegment == 0) ...[
              Text(
                'PENJEMPUTAN TERBARU',
                style: AppTheme.body(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textMuted,
                ).copyWith(letterSpacing: 0.5),
              ),
              const SizedBox(height: 12),

              if (activePickups.isEmpty)
                PurnaCard(
                  borderColor: AppTheme.borderSubtle,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Belum ada penjemputan aktif',
                        style: AppTheme.displaySerif(fontSize: 20),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Pilih coffee shop di tab Jelajahi untuk menjadwalkan pengambilan.',
                        style: AppTheme.body(
                          fontSize: 12.5,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...activePickups.map(
                  (p) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _buildPemupukActiveCard(context, p),
                  ),
                ),

              if (activePickups.isNotEmpty) ...[
                Text(
                  activePickups.first.status == PickupStatus.pending
                      ? 'Coffee shop sedang meninjau permintaan ini.'
                      : 'Jadwal telah dikonfirmasi oleh coffee shop.',
                  style: AppTheme.body(
                    fontSize: 12,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],

              const SizedBox(height: 24),

              if (historyPickups.isNotEmpty) ...[
                Text(
                  'Terakhir diselesaikan',
                  style: AppTheme.displaySerif(
                    fontSize: 24,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                _buildPemupukHistoryItem(context, historyPickups.first),
              ],
            ] else ...[
              if (historyPickups.isEmpty)
                PurnaCard(
                  borderColor: AppTheme.borderSubtle,
                  child: Text(
                    'Belum ada riwayat penjemputan.',
                    style: AppTheme.body(
                      fontSize: 13,
                      color: AppTheme.textMuted,
                    ),
                  ),
                )
              else
                ...historyPickups.map(
                  (p) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildPemupukHistoryItem(context, p),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPemupukActiveCard(
    BuildContext context,
    PickupRequestModel pickup,
  ) {
    return PurnaCard(
      borderColor: AppTheme.borderSubtle,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                pickup.displayCode,
                style: AppTheme.body(
                  fontSize: 12,
                  color: AppTheme.textMuted,
                ),
              ),
              PurnaBadge(text: _statusLabel(pickup.status)),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            pickup.cafeName,
            style: AppTheme.displaySerif(
              fontSize: 22,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${PurnaFormatUtils.formatWeight(pickup.quantityKg)} ${pickup.lowerConditionPhrase}',
            style: AppTheme.body(
              fontSize: 13,
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(height: 16),
          Container(height: 1, color: AppTheme.borderSubtle),
          const SizedBox(height: 16),
          Text(
            PurnaFormatUtils.formatFullDate(pickup.pickupDate),
            style: AppTheme.body(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${pickup.timeSlot} WIB',
            style: AppTheme.body(
              fontSize: 13.5,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total pembayaran',
                style: AppTheme.body(
                  fontSize: 12.5,
                  color: AppTheme.textMuted,
                ),
              ),
              Text(
                PurnaFormatUtils.formatRupiah(pickup.totalPrice),
                style: AppTheme.body(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 38,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryBrown,
                foregroundColor: AppTheme.surfaceCard,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PickupDetailView(pickupId: pickup.id),
                  ),
                );
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Lihat detail penjemputan',
                    style: AppTheme.body(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.surfaceCard,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: AppTheme.surfaceCard,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPemupukHistoryItem(
    BuildContext context,
    PickupRequestModel pickup,
  ) {
    final suffix = pickup.status == PickupStatus.completed
        ? 'diselamatkan'
        : 'dibatalkan';
    return PurnaCard(
      borderColor: AppTheme.borderSubtle,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PickupDetailView(pickupId: pickup.id),
          ),
        );
      },
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppTheme.borderSubtle,
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            ),
            child: Icon(
              pickup.status == PickupStatus.completed
                  ? Icons.check_rounded
                  : Icons.close_rounded,
              size: 18,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pickup.cafeName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.displaySerif(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${PurnaFormatUtils.formatShortDate(pickup.pickupDate)}  •  ${PurnaFormatUtils.formatWeight(pickup.effectiveQuantityKg)} $suffix',
                  style: AppTheme.body(
                    fontSize: 12,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_rounded,
            size: 18,
            color: AppTheme.textPrimary,
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // C02 · Penjemputan coffee shop
  // ===========================================================================
  Widget _buildCoffeeShopView(
    BuildContext context,
    AuthProvider auth,
    CafeProvider cafeProvider,
    PickupProvider pickupProvider,
  ) {
    final activeCafe = cafeProvider.getCafeById(auth.activeCafeId) ??
        (cafeProvider.allCafes.isNotEmpty ? cafeProvider.allCafes.first : null);
    final cafePickups = activeCafe != null
        ? pickupProvider.getPickupsForCafe(activeCafe.id)
        : pickupProvider.pickups;

    final activeRequests = cafePickups
        .where(
          (p) =>
              p.status == PickupStatus.pending ||
              p.status == PickupStatus.accepted,
        )
        .toList();
    final completedRequests = cafePickups
        .where(
          (p) =>
              p.status == PickupStatus.completed ||
              p.status == PickupStatus.cancelled,
        )
        .toList();

    return Container(
      color: AppTheme.bgCream,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'COFFEE SHOP',
              style: AppTheme.body(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ).copyWith(letterSpacing: 0.6),
            ),
            const SizedBox(height: 6),
            Text(
              'Penjemputan cafe',
              style: AppTheme.displaySerif(
                fontSize: 32,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Atur pengambilan ampas dari cafemu.',
              style: AppTheme.body(
                fontSize: 13.5,
                color: AppTheme.textMuted,
              ),
            ),
            const SizedBox(height: 18),

            // Gold soft banner with Cafe Name (#F8ECC6, radius 8)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
              decoration: BoxDecoration(
                color: AppTheme.accentGoldSoft,
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              ),
              child: Text(
                activeCafe?.name ?? 'Kopi Tuku · Menteng',
                style: AppTheme.displaySerif(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            const SizedBox(height: 22),

            Text(
              'PERMINTAAN TERBARU',
              style: AppTheme.body(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppTheme.textMuted,
              ).copyWith(letterSpacing: 0.5),
            ),
            const SizedBox(height: 12),

            if (activeRequests.isEmpty)
              PurnaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Belum ada permintaan masuk',
                      style: AppTheme.displaySerif(fontSize: 20),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Permintaan penjemputan dari pemupuk akan muncul di sini.',
                      style: AppTheme.body(
                        fontSize: 12.5,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...activeRequests.map(
                (p) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: PurnaCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              p.displayCode,
                              style: AppTheme.body(
                                fontSize: 12,
                                color: AppTheme.textMuted,
                              ),
                            ),
                            PurnaBadge(text: _statusLabel(p.status)),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          p.buyerName,
                          style: AppTheme.displaySerif(
                            fontSize: 22,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${PurnaFormatUtils.formatWeight(p.quantityKg)} ${p.lowerConditionPhrase}  ·  ${PurnaFormatUtils.formatRupiah(p.totalPrice)}',
                          style: AppTheme.body(
                            fontSize: 13,
                            color: AppTheme.textMuted,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(height: 1, color: AppTheme.borderDefault),
                        const SizedBox(height: 16),
                        Text(
                          PurnaFormatUtils.formatFullDate(p.pickupDate),
                          style: AppTheme.body(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${p.timeSlot} WIB',
                          style: AppTheme.body(
                            fontSize: 13.5,
                            color: AppTheme.textMuted,
                          ),
                        ),
                        const SizedBox(height: 18),
                        PurnaPrimaryButton(
                          label: 'Tinjau permintaan',
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    CafeRequestDetailView(pickupId: p.id),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 4),
            Text(
              'Konfirmasi jadwal sebelum pemupuk datang.',
              style: AppTheme.body(
                fontSize: 12,
                color: AppTheme.textMuted,
              ),
            ),

            const SizedBox(height: 26),

            if (completedRequests.isNotEmpty) ...[
              Text(
                'Riwayat selesai',
                style: AppTheme.displaySerif(
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              ...completedRequests.map(
                (p) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: PurnaCard(
                    padding: const EdgeInsets.all(16),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              CafeRequestDetailView(pickupId: p.id),
                        ),
                      );
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                p.buyerName,
                                style: AppTheme.body(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            PurnaBadge(text: _statusLabel(p.status)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${PurnaFormatUtils.formatShortDate(p.pickupDate)}  ·  ${PurnaFormatUtils.formatWeight(p.effectiveQuantityKg)} ${p.lowerConditionPhrase}',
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
            ],
          ],
        ),
      ),
    );
  }
}
