import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_theme.dart';
import '../../models/cafe_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cafe_provider.dart';
import '../../providers/pickup_provider.dart';
import '../account/edit_profile_view.dart';
import '../common/purna_ui_components.dart';
import '../common/role_switcher_sheet.dart';
import '../pickup/cafe_request_detail_view.dart';

/// Layar C01 · Kelola stok coffee shop (100% mengikuti desain Figma).
class CafeManageStockView extends StatefulWidget {
  const CafeManageStockView({super.key});

  @override
  State<CafeManageStockView> createState() => _CafeManageStockViewState();
}

class _CafeManageStockViewState extends State<CafeManageStockView> {
  final TextEditingController _stockController = TextEditingController();
  CoffeeGroundCondition _condition = CoffeeGroundCondition.wet;
  List<CompostUseCase> _suitableFor = [
    CompostUseCase.compost,
    CompostUseCase.vermicompost,
  ];
  bool _isContaminationFree = true;
  bool _isCommunityHub = false;
  String? _loadedCafeId;

  @override
  void dispose() {
    _stockController.dispose();
    super.dispose();
  }

  void _syncCafeData(CafeModel cafe) {
    if (_loadedCafeId != cafe.id) {
      _stockController.text = PurnaFormatUtils.formatDecimal(
        cafe.availableStockKg,
      ).replaceAll(',', '.');
      _condition = cafe.condition == CoffeeGroundCondition.dry
          ? CoffeeGroundCondition.dry
          : CoffeeGroundCondition.wet;
      _suitableFor = List<CompostUseCase>.from(cafe.suitableFor);
      _isContaminationFree = cafe.isContaminationFree;
      _isCommunityHub = cafe.isCommunityHub;
      _loadedCafeId = cafe.id;
    }
  }

  Future<void> _saveStock(CafeModel cafe) async {
    final normalized = _stockController.text.trim().replaceAll(',', '.');
    final newStock = double.tryParse(normalized) ?? cafe.availableStockKg;

    await context.read<CafeProvider>().updateCafeStock(
          cafeId: cafe.id,
          newStockKg: newStock.clamp(0.0, 99999.0),
          condition: _condition,
          pricePerKg: cafe.pricePerKg,
          suitableFor: _suitableFor,
          isContaminationFree: _isContaminationFree,
          isCommunityHub: _isCommunityHub,
        );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppTheme.textPrimary,
        content: Text(
          'Stok ampas ${cafe.name} berhasil disimpan.',
          style: AppTheme.body(color: AppTheme.surfaceCard, fontSize: 13),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final cafeProvider = context.watch<CafeProvider>();
    final pickupProvider = context.watch<PickupProvider>();

    final activeCafe = cafeProvider.getCafeById(auth.activeCafeId) ??
        (cafeProvider.allCafes.isNotEmpty ? cafeProvider.allCafes.first : null);

    if (activeCafe == null) {
      return Container(
        color: AppTheme.bgCream,
        child: Center(
          child: Text(
            'Belum ada data cafe.',
            style: AppTheme.body(color: AppTheme.textMuted),
          ),
        ),
      );
    }

    _syncCafeData(activeCafe);

    final pendingPickups = pickupProvider
        .getPickupsForCafe(activeCafe.id)
        .where((p) => p.status == PickupStatus.pending)
        .toList();

    return Container(
      color: AppTheme.bgCream,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PurnaHeader(
              roleLabel: 'Coffee shop',
              onRoleTap: () {
                showModalBottomSheet(
                  context: context,
                  backgroundColor: Colors.transparent,
                  builder: (_) => const RoleSwitcherSheet(),
                );
              },
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Selamat pagi, Mitra.',
                    style: AppTheme.displaySerif(
                      fontSize: 32,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Cafe identity card (#FFFDF7, border #F7EFDC, radius 12)
                  PurnaCard(
                    padding: const EdgeInsets.all(10),
                    borderColor: AppTheme.borderSubtle,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const EditProfileView(),
                        ),
                      );
                    },
                    child: Row(
                      children: [
                        PurnaCafeImage(
                          imageUrl: activeCafe.imageUrl,
                          width: 48,
                          height: 48,
                          borderRadius: AppTheme.radiusMedium,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                activeCafe.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.displaySerif(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Profil cafe & lokasi',
                                style: AppTheme.body(
                                  fontSize: 12,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.only(right: 6),
                          child: Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Stok tersedia hari ini card (#F0E3C8, radius 8)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceWarm,
                      borderRadius:
                          BorderRadius.circular(AppTheme.radiusMedium),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Stok tersedia hari ini',
                          style: AppTheme.body(
                            fontSize: 12.5,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              PurnaFormatUtils.formatWeight(
                                activeCafe.availableStockKg,
                              ),
                              style: AppTheme.body(
                                fontSize: 26,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            Text(
                              'Diperbarui ${PurnaFormatUtils.formatTimeHm(activeCafe.updatedAt)} WIB',
                              style: AppTheme.body(
                                fontSize: 11.5,
                                color: AppTheme.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  Text(
                    'Perbarui ketersediaan',
                    style: AppTheme.displaySerif(
                      fontSize: 24,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 14),

                  Text(
                    'Jumlah ampas',
                    style: AppTheme.body(
                      fontSize: 12.5,
                      color: AppTheme.textMuted,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Jumlah ampas input box
                  Container(
                    height: 46,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceCard,
                      borderRadius:
                          BorderRadius.circular(AppTheme.radiusLarge),
                      border: Border.all(
                        color: AppTheme.borderSubtle,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _stockController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            style: AppTheme.body(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                              isDense: true,
                              filled: false,
                            ),
                          ),
                        ),
                        Text(
                          'kg',
                          style: AppTheme.body(
                            fontSize: 13.5,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  Text(
                    'Kondisi ampas',
                    style: AppTheme.body(
                      fontSize: 12.5,
                      color: AppTheme.textMuted,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // 2 Condition toggle cards: Basah & Kering
                  Row(
                    children: [
                      Expanded(
                        child: _ConditionCard(
                          label: 'Basah',
                          isSelected: _condition == CoffeeGroundCondition.wet,
                          onTap: () => setState(
                            () => _condition = CoffeeGroundCondition.wet,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ConditionCard(
                          label: 'Kering',
                          isSelected: _condition == CoffeeGroundCondition.dry,
                          onTap: () => setState(
                            () => _condition = CoffeeGroundCondition.dry,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // ShareWaste: Cocok untuk (Use-case tagging)
                  Text(
                    'Cocok untuk',
                    style: AppTheme.body(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: CompostUseCase.values.map((useCase) {
                      final selected = _suitableFor.contains(useCase);
                      return FilterChip(
                        label: Text(
                          useCase.label,
                          style: AppTheme.body(
                            fontSize: 12,
                            color: selected
                                ? AppTheme.surfaceCard
                                : AppTheme.textPrimary,
                          ),
                        ),
                        selected: selected,
                        selectedColor: AppTheme.primaryGreen,
                        checkmarkColor: AppTheme.surfaceCard,
                        backgroundColor: AppTheme.surfaceCard,
                        onSelected: (val) {
                          setState(() {
                            if (val) {
                              _suitableFor.add(useCase);
                            } else if (_suitableFor.length > 1) {
                              _suitableFor.remove(useCase);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),

                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Bebas kontaminan (plastik/tisu/susu)',
                      style: AppTheme.body(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    subtitle: Text(
                      'Pastikan ampas sudah dipilah bersih',
                      style: AppTheme.body(fontSize: 11.5, color: AppTheme.textMuted),
                    ),
                    activeColor: AppTheme.primaryGreen,
                    value: _isContaminationFree,
                    onChanged: (val) => setState(() => _isContaminationFree = val),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Titik Kumpul Komunitas (Drop-off Hub)',
                      style: AppTheme.body(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    subtitle: Text(
                      'Tandai jika lokasi ini menerima/menghimpun ampas komunitas',
                      style: AppTheme.body(fontSize: 11.5, color: AppTheme.textMuted),
                    ),
                    activeColor: AppTheme.primaryGreen,
                    value: _isCommunityHub,
                    onChanged: (val) => setState(() => _isCommunityHub = val),
                  ),

                  const SizedBox(height: 18),

                  PurnaPrimaryButton(
                    label: 'Simpan stok',
                    icon: Icons.check_rounded,
                    height: 45,
                    borderRadius: AppTheme.radiusLarge,
                    onPressed: () => _saveStock(activeCafe),
                  ),

                  const SizedBox(height: 26),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          'Permintaan masuk',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.displaySerif(
                            fontSize: 24,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        constraints: const BoxConstraints(minWidth: 39),
                        height: 24,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppTheme.accentGoldSoft,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusSmall),
                        ),
                        child: Text(
                          '${pendingPickups.length}',
                          style: AppTheme.body(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (pendingPickups.isEmpty)
                    PurnaCard(
                      borderColor: AppTheme.borderSubtle,
                      child: Text(
                        'Belum ada permintaan baru.',
                        style: AppTheme.body(
                          fontSize: 13,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    )
                  else
                    ...pendingPickups.map(
                      (pickup) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: PurnaCard(
                          borderColor: AppTheme.borderSubtle,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 16,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${PurnaFormatUtils.formatWeight(pickup.quantityKg)} • ${PurnaFormatUtils.formatDayMonth(pickup.pickupDate)}',
                                      style: AppTheme.body(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${pickup.timeSlot}  ·  ${PurnaFormatUtils.formatRupiah(pickup.totalPrice)}',
                                      style: AppTheme.body(
                                        fontSize: 12,
                                        color: AppTheme.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => CafeRequestDetailView(
                                        pickupId: pickup.id,
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
                                  width: 71,
                                  height: 33,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: AppTheme.surfaceSand,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    'Tinjau',
                                    style: AppTheme.body(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConditionCard extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ConditionCard({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.accentGoldBg : AppTheme.surfaceCard,
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          border: Border.all(
            color:
                isSelected ? AppTheme.accentGoldBorder : AppTheme.borderSubtle,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: AppTheme.body(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? AppTheme.textPrimary : AppTheme.textMuted,
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_rounded,
                size: 16,
                color: AppTheme.textPrimary,
              ),
          ],
        ),
      ),
    );
  }
}
