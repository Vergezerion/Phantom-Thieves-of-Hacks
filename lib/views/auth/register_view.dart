import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../common/purna_ui_components.dart';
import '../common/responsive_scaffold.dart';
import 'auth_shell.dart';
import 'complete_cafe_profile_view.dart';

/// A03 · Daftar pemupuk & A05 · Daftar coffee shop
/// Mengikuti 100% desain Figma A03 & A05.
class RegisterView extends StatefulWidget {
  final UserRole role;

  const RegisterView({super.key, required this.role});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  String? _localError;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool get _isCafe => widget.role == UserRole.cafeOwner;

  Future<void> _handleSubmit() async {
    setState(() => _localError = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_isCafe) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => CompleteCafeProfileView(
            name: _nameController.text.trim(),
            email: _emailController.text.trim(),
            phone: _phoneController.text.trim(),
            password: _passwordController.text,
          ),
        ),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    final result = await auth.register(
      name: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      password: _passwordController.text,
      role: UserRole.fertilizerMaker,
    );

    if (!mounted) return;
    if (result.success) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const ResponsiveScaffold()),
        (route) => false,
      );
    } else {
      setState(() {
        _localError = result.message ?? 'Gagal membuat akun.';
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
          const AuthTopBar(title: 'Daftar akun'),
          const SizedBox(height: 20),
          AuthRolePill(role: widget.role),
          const SizedBox(height: 14),
          Text(
            _isCafe ? 'Daftarkan coffee shopmu.' : 'Buat akun pemupuk.',
            style: AppTheme.displaySerif(
              fontSize: 32,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (_isCafe) ...[
            const SizedBox(height: 6),
            Text(
              'Langkah 1 dari 2 · Identitas pemilik akun',
              style: AppTheme.body(
                fontSize: 12.5,
                color: AppTheme.textMuted,
              ),
            ),
          ],
          const SizedBox(height: 24),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PurnaTextField(
                  label: 'Nama lengkap',
                  hintText: _isCafe ? 'Raka Pratama' : 'Ayu Lestari',
                  controller: _nameController,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Nama lengkap wajib diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                PurnaTextField(
                  label: 'Email',
                  hintText: _isCafe ? 'halo@kopituku.id' : 'ayu@contoh.id',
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
                const SizedBox(height: 16),
                PurnaTextField(
                  label: 'Nomor WhatsApp',
                  hintText: _isCafe ? '0813 9876 5432' : '0812 3456 7890',
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  validator: (val) {
                    if (val == null || val.trim().length < 8) {
                      return 'Nomor WhatsApp tidak valid';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                PurnaTextField(
                  label: 'Kata sandi',
                  hintText: '••••••••',
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 18,
                      color: AppTheme.textMuted,
                    ),
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                  ),
                  validator: (val) {
                    if (val == null || val.length < 8) {
                      return 'Kata sandi minimal 8 karakter';
                    }
                    final hasLetter = RegExp(r'[A-Za-z]').hasMatch(val);
                    final hasDigit = RegExp(r'[0-9]').hasMatch(val);
                    if (!hasLetter || !hasDigit) {
                      return 'Gunakan kombinasi huruf dan angka';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Gunakan minimal 8 karakter, huruf dan angka.',
            style: AppTheme.body(
              fontSize: 11,
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Dengan mendaftar, kamu menyetujui ketentuan penggunaan dan kebijakan privasi PurnaSeduh.',
            style: AppTheme.body(
              fontSize: 11.5,
              color: AppTheme.textMuted,
              height: 1.45,
            ),
          ),
          if (_localError != null) ...[
            const SizedBox(height: 16),
            AuthErrorBanner(message: _localError!),
          ],
          const SizedBox(height: 32),
          Center(
            child: InkWell(
              onTap: () => Navigator.of(context).pop(),
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Text(
                  'Sudah punya akun? Masuk',
                  style: AppTheme.body(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          PurnaPrimaryButton(
            label: _isCafe
                ? 'Lanjutkan ke profil cafe'
                : 'Buat akun pemupuk',
            isLoading: auth.isLoading,
            onPressed: _handleSubmit,
          ),
        ],
      ),
    );
  }
}
