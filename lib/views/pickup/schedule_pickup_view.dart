import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_theme.dart';
import '../../models/pickup_request_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cafe_provider.dart';
import '../../providers/pickup_provider.dart';
import '../auth/auth_shell.dart';
import '../common/purna_ui_components.dart';
import 'pickup_submitted_view.dart';

/// Layar P03 · Jadwalkan penjemputan (100% mengikuti desain Figma).
class SchedulePickupView extends StatefulWidget {
  final String cafeId;

  const SchedulePickupView({
    super.key,
    required this.cafeId,
  });

  @override
  State<SchedulePickupView> createState() => _SchedulePickupViewState();
}

class _SchedulePickupViewState extends State<SchedulePickupView> {
  static const List<String> _timeSlots = [
    '09.00–11.00',
    '13.00–15.00',
    '16.00–18.00',
  ];

  late final DateTime _baseDate;
  late DateTime _selectedDate;
  String _selectedTimeSlot = '13.00–15.00';
  int _selectedKg = 3;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _baseDate = DateTime(now.year, now.month, now.day);
    _selectedDate = _baseDate;

    final cafe = context.read<CafeProvider>().getCafeById(widget.cafeId);
    if (cafe != null) {
      final maxKg = cafe.availableStockKg.floor().clamp(1, 999);
      _selectedKg = maxKg >= 3 ? 3 : maxKg;
    }
  }

  String _conditionPhrase(CoffeeGroundCondition condition) {
    switch (condition) {
      case CoffeeGroundCondition.wet:
        return 'Ampas basah';
      case CoffeeGroundCondition.dry:
        return 'Ampas kering';
      case CoffeeGroundCondition.mixedFilter:
        return 'Ampas campur';
    }
  }

  Future<void> _pickCustomDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: _baseDate,
      lastDate: _baseDate.add(const Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: AppTheme.lightTheme.copyWith(
            colorScheme: AppTheme.lightTheme.colorScheme.copyWith(
              primary: AppTheme.primaryBrown,
              onPrimary: AppTheme.surfaceCard,
              surface: AppTheme.surfaceCard,
              onSurface: AppTheme.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  Future<void> _submitPickup() async {
    final cafeProvider = context.read<CafeProvider>();
    final pickupProvider = context.read<PickupProvider>();
    final auth = context.read<AuthProvider>();
    final cafe = cafeProvider.getCafeById(widget.cafeId);
    if (cafe == null || _isSubmitting) return;

    setState(() => _isSubmitting = true);

    final qty = _selectedKg.toDouble();
    final totalPrice = qty * cafe.pricePerKg;
    final codeNum =
        (DateTime.now().millisecondsSinceEpoch % 9000 + 1000).toString();

    final request = PickupRequestModel(
      id: '#PS-$codeNum',
      cafeId: cafe.id,
      cafeName: cafe.name,
      cafeAddress: cafe.address,
      cafePhone: cafe.phone,
      buyerName: auth.currentUser.name,
      buyerPhone: auth.currentUser.phone,
      buyerId: auth.currentUser.id,
      buyerEmail: auth.currentUser.email,
      quantityKg: qty,
      pricePerKg: cafe.pricePerKg,
      totalPrice: totalPrice,
      timeSlot: _selectedTimeSlot,
      condition: cafe.condition,
      pickupDate: _selectedDate,
      notes: 'Jadwal pengambilan $_selectedTimeSlot WIB',
      status: PickupStatus.pending,
    );

    await pickupProvider.createPickupRequest(request);
    cafeProvider.refreshFromRepo();

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => PickupSubmittedView(pickup: request),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cafe = context.watch<CafeProvider>().getCafeById(widget.cafeId);

    if (cafe == null) {
      return Scaffold(
        backgroundColor: AppTheme.bgCream,
        body: SafeArea(
          child: PurnaMobileFrame(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AuthTopBar(title: 'Jadwalkan penjemputan'),
                  const SizedBox(height: 24),
                  Text(
                    'Cafe tidak ditemukan',
                    style: AppTheme.displaySerif(fontSize: 24),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final maxKg = cafe.availableStockKg.floor().clamp(1, 999);
    if (_selectedKg > maxKg) {
      _selectedKg = maxKg;
    }

    final days = List<DateTime>.generate(
      5,
      (i) => _baseDate.add(Duration(days: i)),
    );
    final totalPrice = _selectedKg * cafe.pricePerKg;

    return Scaffold(
      backgroundColor: AppTheme.bgCream,
      body: SafeArea(
        child: PurnaMobileFrame(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AuthTopBar(title: 'Jadwalkan penjemputan'),
                const SizedBox(height: 22),

                Text(
                  'Atur penjemputan',
                  style: AppTheme.displaySerif(
                    fontSize: 32,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pilih tanggal, waktu, dan jumlah ampas.',
                  style: AppTheme.body(
                    fontSize: 13.5,
                    color: AppTheme.textMuted,
                  ),
                ),
                const SizedBox(height: 18),

                // Cafe summary card
                PurnaCard(
                  padding: const EdgeInsets.all(12),
                  borderColor: AppTheme.borderSubtle,
                  child: Row(
                    children: [
                      PurnaCafeImage(
                        imageUrl: cafe.imageUrl,
                        width: 60,
                        height: 59,
                        borderRadius: AppTheme.radiusMedium,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cafe.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.displaySerif(
                                fontSize: 19,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${_conditionPhrase(cafe.condition)}  •  Stok ${PurnaFormatUtils.formatWeight(cafe.availableStockKg)}',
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

                const SizedBox(height: 22),

                // Tanggal pengambilan + calendar icon
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Tanggal pengambilan',
                      style: AppTheme.body(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    GestureDetector(
                      onTap: _pickCustomDate,
                      child: const Icon(
                        Icons.calendar_today_outlined,
                        size: 20,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // 5 Day Selector Cards
                Row(
                  children: List.generate(days.length, (index) {
                    final day = days[index];
                    final isSelected = day.year == _selectedDate.year &&
                        day.month == _selectedDate.month &&
                        day.day == _selectedDate.day;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: index == days.length - 1 ? 0 : 10,
                        ),
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedDate = day),
                          child: Container(
                            height: 75,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppTheme.accentGold
                                  : AppTheme.surfaceCard,
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusMedium),
                              border: isSelected
                                  ? null
                                  : Border.all(
                                      color: AppTheme.borderSubtle,
                                      width: 1,
                                    ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  PurnaFormatUtils.shortDayUpper(day.weekday),
                                  style: AppTheme.body(
                                    fontSize: 10.5,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? AppTheme.textPrimary
                                        : AppTheme.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  day.day.toString().padLeft(2, '0'),
                                  style: AppTheme.body(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 10),
                Text(
                  PurnaFormatUtils.formatFullDate(_selectedDate),
                  style: AppTheme.body(
                    fontSize: 12,
                    color: AppTheme.textMuted,
                  ),
                ),

                const SizedBox(height: 22),

                // Waktu pengambilan
                Text(
                  'Waktu pengambilan',
                  style: AppTheme.body(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),

                Row(
                  children: List.generate(_timeSlots.length, (index) {
                    final slot = _timeSlots[index];
                    final isSelected = _selectedTimeSlot == slot;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: index == _timeSlots.length - 1 ? 0 : 10,
                        ),
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedTimeSlot = slot),
                          child: Container(
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppTheme.accentGoldBg
                                  : AppTheme.surfaceCard,
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusMedium),
                              border: Border.all(
                                color: isSelected
                                    ? AppTheme.accentGoldBorder
                                    : AppTheme.borderSubtle,
                                width: 1,
                              ),
                            ),
                            child: Text(
                              slot,
                              style: AppTheme.body(
                                fontSize: 12,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isSelected
                                    ? AppTheme.textPrimary
                                    : AppTheme.textMuted,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 26),

                // Jumlah ampas stepper row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Jumlah ampas',
                          style: AppTheme.body(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Maksimal ${PurnaFormatUtils.formatWeight(cafe.availableStockKg)}',
                          style: AppTheme.body(
                            fontSize: 12,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceCard,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppTheme.borderSubtle),
                      ),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: _selectedKg > 1
                                ? () => setState(() => _selectedKg -= 1)
                                : null,
                            child: SizedBox(
                              width: 36,
                              height: 36,
                              child: Icon(
                                Icons.remove_rounded,
                                size: 18,
                                color: _selectedKg > 1
                                    ? AppTheme.textPrimary
                                    : AppTheme.textMuted,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Text(
                              '$_selectedKg kg',
                              style: AppTheme.body(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: _selectedKg < maxKg
                                ? () => setState(() => _selectedKg += 1)
                                : null,
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: AppTheme.surfaceSand,
                                borderRadius: BorderRadius.circular(
                                  AppTheme.radiusMedium,
                                ),
                              ),
                              child: Icon(
                                Icons.add_rounded,
                                size: 18,
                                color: _selectedKg < maxKg
                                    ? AppTheme.textPrimary
                                    : AppTheme.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),
                Container(
                  height: 1,
                  width: double.infinity,
                  color: AppTheme.borderSubtle,
                ),
                const SizedBox(height: 16),

                // Price calculation row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$_selectedKg kg × ${PurnaFormatUtils.formatRupiah(cafe.pricePerKg)}',
                      style: AppTheme.body(
                        fontSize: 13.5,
                        color: AppTheme.textMuted,
                      ),
                    ),
                    Text(
                      PurnaFormatUtils.formatRupiah(totalPrice),
                      style: AppTheme.body(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                Text(
                  'Bayar langsung di cafe saat pengambilan.\nJangan lupa membawa wadah sendiri, ya.',
                  style: AppTheme.body(
                    fontSize: 12.5,
                    color: AppTheme.textMuted,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: PurnaStickyBottomBar(
        backgroundColor: AppTheme.surfaceBottomBar,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 14),
          child: PurnaPrimaryButton(
            label: 'Konfirmasi penjemputan',
            isLoading: _isSubmitting,
            onPressed: _submitPickup,
            icon: null,
          ),
        ),
      ),
    );
  }
}
