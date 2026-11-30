import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../../models/cafe_model.dart';
import '../../models/pickup_request_model.dart';
import '../../models/pickup_subscription_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cafe_provider.dart';
import '../../providers/pickup_provider.dart';

class CreatePickupDialog extends StatefulWidget {
  final CafeModel cafe;

  const CreatePickupDialog({
    super.key,
    required this.cafe,
  });

  @override
  State<CreatePickupDialog> createState() => _CreatePickupDialogState();
}

class _CreatePickupDialogState extends State<CreatePickupDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _notesController = TextEditingController();
  final _weightController = TextEditingController();

  late double _quantityKg;
  late DateTime _selectedDate;
  TimeOfDay _selectedTime = const TimeOfDay(hour: 15, minute: 0);
  bool _isRecurring = false;
  SubscriptionFrequency _frequency = SubscriptionFrequency.weekly;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    _nameController.text = auth.currentUser.name;
    _phoneController.text = auth.currentUser.phone;

    // Default quantity is min 5kg or max available
    _quantityKg = widget.cafe.availableStockKg >= 5 ? 5.0 : widget.cafe.availableStockKg;
    _weightController.text = _quantityKg.toStringAsFixed(1);
    _selectedDate = DateTime.now().add(const Duration(hours: 3));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  double get _totalPrice => _quantityKg * widget.cafe.pricePerKg;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 14)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _selectedTime.hour,
          _selectedTime.minute,
        );
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
        _selectedDate = DateTime(
          _selectedDate.year,
          _selectedDate.month,
          _selectedDate.day,
          picked.hour,
          picked.minute,
        );
      });
    }
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final pickupProvider = context.read<PickupProvider>();
    final cafeProvider = context.read<CafeProvider>();
    String? subscriptionId;

    if (_isRecurring) {
      subscriptionId = 'sub-${const Uuid().v4().substring(0, 8)}';
      final newSub = PickupSubscriptionModel(
        id: subscriptionId,
        cafeId: widget.cafe.id,
        cafeName: widget.cafe.name,
        cafeAddress: widget.cafe.address,
        cafePhone: widget.cafe.phone,
        buyerName: _nameController.text.trim(),
        buyerPhone: _phoneController.text.trim(),
        quantityKg: _quantityKg,
        pricePerKg: widget.cafe.pricePerKg,
        frequency: _frequency,
        nextPickupDate: _selectedDate.add(Duration(days: _frequency.intervalDays)),
        notes: _notesController.text.trim(),
      );
      await pickupProvider.createSubscription(newSub);
    }

    final newRequest = PickupRequestModel(
      id: const Uuid().v4(),
      cafeId: widget.cafe.id,
      cafeName: widget.cafe.name,
      cafeAddress: widget.cafe.address,
      cafePhone: widget.cafe.phone,
      buyerName: _nameController.text.trim(),
      buyerPhone: _phoneController.text.trim(),
      buyerId: auth.currentUser.id,
      buyerEmail: auth.currentUser.email,
      quantityKg: _quantityKg,
      totalPrice: _totalPrice,
      pickupDate: _selectedDate,
      notes: _notesController.text.trim(),
      subscriptionId: subscriptionId,
    );

    await pickupProvider.createPickupRequest(newRequest);
    cafeProvider.refreshFromRepo();

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.primaryGreen,
          content: Text(
            _isRecurring
                ? 'Langganan ${_frequency.label} (${_quantityKg.toStringAsFixed(1)} kg) & jadwal pertama berhasil dibuat!'
                : 'Permintaan penjemputan ${_quantityKg.toStringAsFixed(1)} kg ampas kopi berhasil dibuat!',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Jadwalkan Penjemputan Ampas Kopi',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
              Text(
                widget.cafe.name,
                style: const TextStyle(fontSize: 14, color: AppTheme.primaryGreen, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),

              // Quantity Slider & Direct Input
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Jumlah Ampas: ${_quantityKg.toStringAsFixed(1)} kg (Maks: ${widget.cafe.availableStockKg} kg)',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                  ),
                  SizedBox(
                    width: 90,
                    child: TextFormField(
                      controller: _weightController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      textAlign: TextAlign.center,
                      decoration: const InputDecoration(
                        isDense: true,
                        suffixText: 'kg',
                        contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                      ),
                      onChanged: (val) {
                        final parsed = double.tryParse(val.replaceAll(',', '.'));
                        if (parsed != null && parsed >= 0.5) {
                          final maxStock = widget.cafe.availableStockKg > 1.0
                              ? widget.cafe.availableStockKg
                              : 1.0;
                          setState(() {
                            _quantityKg = parsed.clamp(0.5, maxStock);
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
              Slider(
                value: _quantityKg.clamp(
                  0.5,
                  widget.cafe.availableStockKg > 1.0 ? widget.cafe.availableStockKg : 1.0,
                ),
                min: 0.5,
                max: widget.cafe.availableStockKg > 1.0 ? widget.cafe.availableStockKg : 1.0,
                divisions: widget.cafe.availableStockKg > 1 ? (widget.cafe.availableStockKg * 2).round() : 1,
                activeColor: AppTheme.primaryGreen,
                label: '${_quantityKg.toStringAsFixed(1)} kg',
                onChanged: (val) {
                  setState(() {
                    _quantityKg = val;
                    _weightController.text = val.toStringAsFixed(1);
                  });
                },
              ),
              const SizedBox(height: 8),

              // Recurring / Subscription Toggle
              Container(
                decoration: BoxDecoration(
                  color: _isRecurring ? AppTheme.primaryGreen.withOpacity(0.06) : Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _isRecurring ? AppTheme.primaryGreen.withOpacity(0.4) : Colors.grey.shade200,
                  ),
                ),
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                      title: const Text(
                        'Penjadwalan Berulang (Subscription)',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text(
                        'Otomatis jadwalkan pengambilan rutin dari cafe ini',
                        style: TextStyle(fontSize: 11),
                      ),
                      activeColor: AppTheme.primaryGreen,
                      value: _isRecurring,
                      onChanged: (val) => setState(() => _isRecurring = val),
                    ),
                    if (_isRecurring)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                        child: DropdownButtonFormField<SubscriptionFrequency>(
                          value: _frequency,
                          decoration: const InputDecoration(
                            labelText: 'Frekuensi Penjemputan',
                            isDense: true,
                            prefixIcon: Icon(Icons.repeat_rounded, size: 18),
                          ),
                          items: SubscriptionFrequency.values.map((freq) {
                            return DropdownMenuItem(
                              value: freq,
                              child: Text(freq.label, style: const TextStyle(fontSize: 13)),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _frequency = val);
                          },
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Total price info
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: widget.cafe.isFree ? Colors.green.shade50 : Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total Pembayaran:'),
                    Text(
                      _totalPrice <= 0
                          ? 'Gratis (Rp 0)'
                          : CurrencyFormatter.formatNominal(_totalPrice),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: widget.cafe.isFree ? Colors.green.shade800 : Colors.brown.shade800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Schedule: Date & Time pickers
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_today, size: 16),
                      label: Text(DateFormat('d MMM yyyy').format(_selectedDate)),
                      onPressed: _pickDate,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.access_time, size: 16),
                      label: Text(_selectedTime.format(context)),
                      onPressed: _pickTime,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Contact Name & Phone
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap Pemohon',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Nomor WhatsApp / HP',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                keyboardType: TextInputType.phone,
                validator: (val) => val == null || val.trim().isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Catatan (wadah yang dibawa, jam tiba, dll)',
                  prefixIcon: Icon(Icons.notes_outlined),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 20),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Kirim Janji Penjemputan'),
                  onPressed: _submit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
