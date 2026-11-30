import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../common/purna_ui_components.dart';
import 'auth_shell.dart';
import 'recovery_link_sent_view.dart';

/// A07 · Lupa kata sandi
/// Mengikuti 100% desain Figma A07 · Lupa kata sandi.svg.
class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({super.key});

  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  String? _localError;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSend() async {
    setState(() => _localError = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final auth = context.read<AuthProvider>();
    final result = await auth.requestPasswordReset(email: _emailController.text);

    if (!mounted) return;
    if (result.success) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const RecoveryLinkSentView()),
      );
    } else {
      setState(() {
        _localError = result.message ?? 'Gagal mengirim tautan pemulihan.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return AuthPageContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AuthTopBar(title: 'Pemulihan akun'),
          const SizedBox(height: 28),
          Text(
            'Lupa kata sandi?',
            style: AppTheme.displaySerif(
              fontSize: 32,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tidak apa-apa. Masukkan email akunmu untuk menerima tautan pengaturan ulang.',
            style: AppTheme.body(
              fontSize: 13,
              color: AppTheme.textMuted,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 28),
          Form(
            key: _formKey,
            child: PurnaTextField(
              label: 'Email terdaftar',
              hintText: 'nama@email.com',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Email wajib diisi';
                }
                if (!val.contains('@') || !val.contains('.')) {
                  return 'Format email tidak valid';
                }
                return null;
              },
            ),
          ),
          const SizedBox(height: 20),
          const AuthInfoBox(
            title: 'Berlaku untuk kedua jenis akun',
            subtitle:
                'Gunakan email pemupuk atau coffee shop yang kamu pakai saat mendaftar.',
          ),
          if (_localError != null) ...[
            const SizedBox(height: 16),
            AuthErrorBanner(message: _localError!),
          ],
          const SizedBox(height: 28),
          PurnaPrimaryButton(
            label: 'Kirim tautan pemulihan',
            isLoading: auth.isLoading,
            onPressed: _handleSend,
          ),
          const SizedBox(height: 16),
          Text(
            'Tautan dikirim hanya ke email yang terdaftar.',
            style: AppTheme.body(
              fontSize: 11,
              color: AppTheme.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
