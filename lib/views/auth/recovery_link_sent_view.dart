import 'package:flutter/material.dart';
import '../../core/constants/app_theme.dart';
import '../common/purna_ui_components.dart';
import 'auth_shell.dart';

/// A08 · Tautan pemulihan terkirim
/// Mengikuti 100% desain Figma A08 · Tautan pemulihan terkirim.svg.
class RecoveryLinkSentView extends StatelessWidget {
  const RecoveryLinkSentView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthPageContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AuthTopBar(title: 'Periksa email'),
          const SizedBox(height: 28),
          Text(
            'Tautan terkirim',
            style: AppTheme.displaySerif(
              fontSize: 32,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Tautan pemulihan sudah dikirim.',
            style: AppTheme.body(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Jika emailmu terdaftar, kamu akan menerima petunjuk untuk membuat kata sandi baru.',
            style: AppTheme.body(
              fontSize: 13,
              color: AppTheme.textMuted,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 24),
          const PurnaCard(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                _RecoveryStepRow(
                  number: '01',
                  title: 'Buka email PurnaSeduh',
                  subtitle: 'Cek kotak masuk dan folder spam.',
                ),
                SizedBox(height: 20),
                _RecoveryStepRow(
                  number: '02',
                  title: 'Ikuti tautan pemulihan',
                  subtitle: 'Tautan berlaku selama 30 menit.',
                ),
                SizedBox(height: 20),
                _RecoveryStepRow(
                  number: '03',
                  title: 'Buat kata sandi baru',
                  subtitle: 'Lalu masuk kembali ke akunmu.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          PurnaPrimaryButton(
            label: 'Kembali ke pilihan akun',
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
          const SizedBox(height: 16),
          Text(
            'Jangan bagikan tautan ini kepada siapa pun.',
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

class _RecoveryStepRow extends StatelessWidget {
  final String number;
  final String title;
  final String subtitle;

  const _RecoveryStepRow({
    required this.number,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 34,
          child: Text(
            number,
            style: AppTheme.body(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTheme.body(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: AppTheme.body(
                  fontSize: 12.5,
                  color: AppTheme.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
