import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cafe_provider.dart';
import '../../providers/location_provider.dart';
import '../auth/auth_shell.dart';
import '../common/purna_ui_components.dart';
import 'edit_profile_view.dart';

/// Layar Pengaturan sesuai peran:
/// - Pemupuk: `P09 · Pengaturan pemupuk`
/// - Coffee Shop: `C06 · Pengaturan coffee shop`
class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final cafeProvider = context.watch<CafeProvider>();
    final isCafeOwner = auth.isCafeOwner;
    final activeCafe = isCafeOwner
        ? (cafeProvider.getCafeById(auth.activeCafeId) ??
            (cafeProvider.allCafes.isNotEmpty
                ? cafeProvider.allCafes.first
                : null))
        : null;

    final subtitle = isCafeOwner
        ? 'Coffee shop · ${activeCafe?.name.split('·').first.trim() ?? auth.currentUser.name}'
        : 'Pemupuk · ${auth.currentUser.name}';

    return Scaffold(
      backgroundColor: AppTheme.bgCream,
      body: SafeArea(
        child: PurnaMobileFrame(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AuthTopBar(title: 'Pengaturan'),
                const SizedBox(height: 22),

                Text(
                  'Pengaturan akun',
                  style: AppTheme.displaySerif(
                    fontSize: 32,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AppTheme.body(
                    fontSize: 13.5,
                    color: AppTheme.textMuted,
                  ),
                ),

                const SizedBox(height: 24),

                Text(
                  'PROFIL & KEAMANAN',
                  style: AppTheme.body(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textMuted,
                  ).copyWith(letterSpacing: 0.5),
                ),
                const SizedBox(height: 10),

                PurnaCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _SettingsLinkRow(
                        title: 'Informasi profil',
                        subtitle: 'Kelola identitas dan kontak akun',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const EditProfileView(),
                            ),
                          );
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Container(
                          height: 1,
                          color: AppTheme.borderSubtle,
                        ),
                      ),
                      _SettingsLinkRow(
                        title: 'Ubah kata sandi',
                        subtitle: 'Gunakan kata sandi yang kuat dan unik',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ChangePasswordView(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                Text(
                  'PREFERENSI',
                  style: AppTheme.body(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textMuted,
                  ).copyWith(letterSpacing: 0.5),
                ),
                const SizedBox(height: 10),

                PurnaCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _SettingsToggleRow(
                        title: 'Notifikasi penjemputan',
                        subtitle: isCafeOwner
                            ? 'Kabar permintaan dari pemupuk'
                            : 'Kabar konfirmasi dan pengingat jadwal',
                        value: auth.currentUser.notifPickup,
                        onChanged: (v) {
                          auth.updatePreferences(notifPickup: v);
                        },
                      ),
                      if (isCafeOwner) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Container(
                            height: 1,
                            color: AppTheme.borderSubtle,
                          ),
                        ),
                        _SettingsToggleRow(
                          title: 'Pengingat stok harian',
                          subtitle: 'Ingatkan untuk memperbarui ketersediaan',
                          value: auth.currentUser.dailyStockReminder,
                          onChanged: (v) {
                            auth.updatePreferences(dailyStockReminder: v);
                          },
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                Text(
                  'AKSES LOKASI',
                  style: AppTheme.body(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textMuted,
                  ).copyWith(letterSpacing: 0.5),
                ),
                const SizedBox(height: 10),

                GestureDetector(
                  onTap: () async {
                    final active = await context
                        .read<LocationProvider>()
                        .refreshGpsLocation();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: AppTheme.textPrimary,
                        content: Text(
                          active
                              ? 'Akses lokasi GPS aktif dan diperbarui.'
                              : 'Menggunakan lokasi default. Aktifkan izin GPS di perangkat jika diperlukan.',
                          style: AppTheme.body(
                            color: AppTheme.surfaceCard,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    );
                  },
                  child: const AuthInfoBox(
                    title: 'Saat aplikasi digunakan',
                    subtitle:
                        'Izin GPS dikelola melalui pengaturan perangkat.',
                  ),
                ),

                const SizedBox(height: 24),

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
                      final nav = Navigator.of(context);
                      await auth.logout();
                      nav.popUntil((route) => route.isFirst);
                    },
                    child: Text(
                      'Keluar dari akun',
                      style: AppTheme.body(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                ),

                if (!isCafeOwner) ...[
                  const SizedBox(height: 20),
                  Text(
                    'PurnaSeduh · Pengaturan khusus akun pemupuk',
                    style: AppTheme.body(
                      fontSize: 11.5,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsLinkRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsLinkRow({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTheme.body(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: AppTheme.body(
                      fontSize: 12,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            const Icon(
              Icons.arrow_forward_rounded,
              size: 18,
              color: AppTheme.textPrimary,
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsToggleRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsToggleRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.body(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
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
            onTap: () => onChanged(!value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 44,
              height: 26,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: value ? AppTheme.accentGold : AppTheme.borderDefault,
                borderRadius: BorderRadius.circular(13),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 180),
                alignment:
                    value ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: const BoxDecoration(
                    color: AppTheme.surfaceCard,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Layar S01 · Ubah kata sandi (100% mengikuti desain Figma).
class ChangePasswordView extends StatefulWidget {
  const ChangePasswordView({super.key});

  @override
  State<ChangePasswordView> createState() => _ChangePasswordViewState();
}

class _ChangePasswordViewState extends State<ChangePasswordView> {
  final _formKey = GlobalKey<FormState>();
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _errorMessage = null);
    if (!_formKey.currentState!.validate()) return;

    final res = await context.read<AuthProvider>().changePassword(
          currentPassword: _currentCtrl.text,
          newPassword: _newCtrl.text,
        );

    if (!mounted) return;
    if (!res.success) {
      setState(() => _errorMessage = res.message);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppTheme.textPrimary,
        content: Text(
          'Kata sandi berhasil diperbarui.',
          style: AppTheme.body(color: AppTheme.surfaceCard, fontSize: 13),
        ),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      backgroundColor: AppTheme.bgCream,
      body: SafeArea(
        child: PurnaMobileFrame(
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AuthTopBar(title: 'Keamanan akun'),
                  const SizedBox(height: 22),

                  Text(
                    'Ubah kata sandi',
                    style: AppTheme.displaySerif(
                      fontSize: 32,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  if (_errorMessage != null) ...[
                    const SizedBox(height: 16),
                    AuthErrorBanner(message: _errorMessage!),
                  ],

                  const SizedBox(height: 22),

                  PurnaTextField(
                    label: 'Kata sandi saat ini',
                    hintText: '••••••••',
                    controller: _currentCtrl,
                    obscureText: true,
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 18),

                  PurnaTextField(
                    label: 'Kata sandi baru',
                    hintText: '••••••••',
                    controller: _newCtrl,
                    obscureText: true,
                    validator: (v) {
                      if (v == null || v.length < 8) {
                        return 'Minimal 8 karakter';
                      }
                      final hasLetter = RegExp(r'[A-Za-z]').hasMatch(v);
                      final hasDigit = RegExp(r'[0-9]').hasMatch(v);
                      if (!hasLetter || !hasDigit) {
                        return 'Gabungkan huruf dan angka';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),

                  PurnaTextField(
                    label: 'Ulangi kata sandi baru',
                    hintText: '••••••••',
                    controller: _confirmCtrl,
                    obscureText: true,
                    validator: (v) {
                      if (v != _newCtrl.text) {
                        return 'Kata sandi tidak cocok';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  const AuthInfoBox(
                    title: 'Kata sandi yang lebih aman',
                    subtitle:
                        'Minimal 8 karakter, gabungkan huruf dan angka.\nHindari nama atau tanggal lahirmu.',
                  ),

                  const SizedBox(height: 22),

                  Text(
                    'Perubahan berlaku untuk akun yang sedang masuk.',
                    style: AppTheme.body(
                      fontSize: 12,
                      color: AppTheme.textMuted,
                    ),
                  ),

                  const SizedBox(height: 36),

                  PurnaPrimaryButton(
                    label: 'Simpan kata sandi',
                    isLoading: isLoading,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
