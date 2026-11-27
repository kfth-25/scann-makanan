import 'package:flutter/material.dart';
import '../utils/theme.dart';

class MealRecommendationScreen extends StatelessWidget {
  const MealRecommendationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgWhite,
      appBar: AppBar(
        title: const Text('Rekomendasi Makan'),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_rounded),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppTheme.cardGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.restaurant_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Rekomendasi Hari Ini',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          'Berdasarkan target 2,000 kcal',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Breakfast
            _buildMealSection(
              context,
              'Sarapan',
              '07:00 - 09:00',
              Icons.free_breakfast_rounded,
              AppTheme.warning,
              [
                _buildMealItem('🍳 Telur Rebus', '155 kcal', '13g protein'),
                _buildMealItem('🍞 Roti Tawar', '265 kcal', '8g protein'),
                _buildMealItem('🥛 Susu', '130 kcal', '8g protein'),
              ],
              550,
            ),
            const SizedBox(height: 16),

            // Lunch
            _buildMealSection(
              context,
              'Makan Siang',
              '12:00 - 13:00',
              Icons.restaurant_rounded,
              AppTheme.primary,
              [
                _buildMealItem('🍚 Nasi Putih', '175 kcal', '4.3g protein'),
                _buildMealItem('🍗 Ayam Goreng', '280 kcal', '26g protein'),
                _buildMealItem('🥬 Bayam Rebus', '23 kcal', '2.9g protein'),
              ],
              478,
            ),
            const SizedBox(height: 16),

            // Dinner
            _buildMealSection(
              context,
              'Makan Malam',
              '18:00 - 19:00',
              Icons.nightlight_round,
              AppTheme.accent,
              [
                _buildMealItem('🍚 Nasi Putih', '175 kcal', '4.3g protein'),
                _buildMealItem('🐟 Ikan Bakar', '200 kcal', '26g protein'),
                _buildMealItem('🥦 Brokoli', '35 kcal', '2.4g protein'),
              ],
              410,
            ),
            const SizedBox(height: 16),

            // Snacks
            _buildMealSection(
              context,
              'Snack',
              '15:00 - 16:00',
              Icons.cookie_rounded,
              AppTheme.danger,
              [
                _buildMealItem('🍌 Pisang', '89 kcal', '1.1g protein'),
                _buildMealItem('🍎 Apel', '52 kcal', '0.3g protein'),
              ],
              141,
            ),
            const SizedBox(height: 24),

            // Summary card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    'Total Estimasi Kalori',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '1,579 kcal',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sisa: 421 kcal dari target 2,000 kcal',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildSummaryItem('Protein', '52.6g', AppTheme.accent),
                      _buildSummaryItem('Karbo', '128.5g', AppTheme.warning),
                      _buildSummaryItem('Lemak', '35g', AppTheme.primary),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Accept button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Rekomendasi diterima! Semua makanan ditambahkan ke log.'),
                      backgroundColor: AppTheme.primary,
                    ),
                  );
                },
                icon: const Icon(Icons.check_rounded),
                label: const Text('Terima Rekomendasi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  // TODO: regenerate
                },
                icon: const Icon(Icons.refresh_rounded, color: AppTheme.primary),
                label: const Text(
                  'Muat Ulang',
                  style: TextStyle(color: AppTheme.primary),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppTheme.primary),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMealSection(
    BuildContext context,
    String title,
    String time,
    IconData icon,
    Color color,
    List<Widget> items,
    int totalCalories,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      time,
                      style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$totalCalories kcal',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...items,
        ],
      ),
    );
  }

  Widget _buildMealItem(String name, String calories, String protein) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            name,
            style: const TextStyle(
              color: AppTheme.textPrimary,
            ),
          ),
          Row(
            children: [
              Text(
                protein,
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                calories,
                style: const TextStyle(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}
