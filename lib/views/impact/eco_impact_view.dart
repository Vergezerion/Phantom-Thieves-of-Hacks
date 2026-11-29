import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_theme.dart';
import '../../providers/pickup_provider.dart';

class EcoImpactView extends StatelessWidget {
  const EcoImpactView({super.key});

  @override
  Widget build(BuildContext context) {
    final pickupProvider = context.watch<PickupProvider>();
    final metrics = pickupProvider.getEcoImpactMetrics();

    final double totalKg = metrics['totalKgRecycled'] ?? 0.0;
    final double co2Saved = metrics['co2SavedKg'] ?? 0.0;
    final double compostKg = metrics['compostProducedKg'] ?? 0.0;
    final int pickupsCount = metrics['totalPickupsCount'] ?? 0;
    final int partnersCount = metrics['activePartnersCount'] ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dampak Lingkungan (Eco Impact)'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Eco Banner
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primaryGreen, AppTheme.darkGreen],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryGreen.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.public_rounded, color: Colors.white, size: 28),
                      SizedBox(width: 10),
                      Text(
                        'Gerakan Sirkular Ekonomi Kopi',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Ampas Kopi Berhasil Dialihkan dari TPA:',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        totalKg.toStringAsFixed(1),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 38,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Kilogram',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Bersama $partnersCount cafe mitra dan $pickupsCount kali penjemputan berhasil.',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 3 Key Environmental Metrics
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    title: 'Emisi CO2e Dicegah',
                    value: '${co2Saved.toStringAsFixed(1)} kg',
                    subtitle: 'Pengurangan emisi metana di TPA',
                    icon: Icons.cloud_done_rounded,
                    color: Colors.teal,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricCard(
                    title: 'Pupuk Dihasilkan',
                    value: '${compostKg.toStringAsFixed(1)} kg',
                    subtitle: 'Estimasi pupuk kompos organik',
                    icon: Icons.compost_rounded,
                    color: AppTheme.coffeeBrown,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Mengapa Ampas Kopi Sangat Bagus untuk Pupuk?
            const Text(
              'Mengapa Daur Ulang Ampas Kopi?',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 12),

            _buildBenefitItem(
              icon: Icons.eco_rounded,
              title: 'Kaya Kandungan Nitrogen Organik (NPK)',
              description:
                  'Ampas kopi mengandung ~2.3% Nitrogen, Fosfor, dan Kalium alami. Sangat cocok sebagai unsur hijau (greens) dalam pembuatan kompos.',
            ),
            const SizedBox(height: 10),

            _buildBenefitItem(
              icon: Icons.grass_rounded,
              title: 'Memperbaiki Struktur & Aerasi Tanah',
              description:
                  'Tekstur mikro ampas kopi meningkatkan aerasi tanah, menahan kelembaban air tanah, dan memberi makan cacing tanah pengurai.',
            ),
            const SizedBox(height: 10),

            _buildBenefitItem(
              icon: Icons.pest_control_outlined,
              title: 'Pengusir Hama Alami Tanaman',
              description:
                  'Sifat alami ampas kopi dan baunya yang khas tidak disukai hama seperti bekicot, siput, dan semut pada kebun sayur.',
            ),
            const SizedBox(height: 10),

            _buildBenefitItem(
              icon: Icons.delete_sweep_outlined,
              title: 'Mencegah Gas Metana Berbahaya',
              description:
                  'Sampah organik yang tertimbun di TPA tanpa oksigen akan terurai menjadi gas metana dengan efek pemanasan global 28x lebih berbahaya dari CO2.',
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.textDark),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefitItem({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.surfaceGreen,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppTheme.primaryGreen, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textDark),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(fontSize: 12, height: 1.4, color: AppTheme.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
