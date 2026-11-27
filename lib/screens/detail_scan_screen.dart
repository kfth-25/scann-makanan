import 'dart:io';
import 'package:flutter/material.dart';
import '../utils/theme.dart';

class DetailScanScreen extends StatelessWidget {
  final File? imageFile;
  final String? foodName;
  final Map<String, dynamic>? nutrition;
  final double? confidence;

  const DetailScanScreen({
    super.key,
    this.imageFile,
    this.foodName,
    this.nutrition,
    this.confidence,
  });

  @override
  Widget build(BuildContext context) {
    final name = foodName ?? 'Nasi Goreng Spesial';
    final nut = nutrition ?? {
      'calories': 544,
      'protein': 22,
      'carbohydrates': 68,
      'fat': 18,
      'fiber': 3.2,
      'sugar': 8,
      'sodium': 1200,
    };
    final conf = ((confidence ?? 0.95) * 100).toInt();

    final calories = nut['calories']?.toInt() ?? 544;
    final protein = nut['protein']?.toInt() ?? 22;
    final carbs = nut['carbohydrates']?.toInt() ?? 68;
    final fat = nut['fat']?.toInt() ?? 18;
    final fiber = nut['fiber']?.toInt() ?? 3;
    final sugar = nut['sugar']?.toInt() ?? 8;
    final sodium = nut['sodium']?.toInt() ?? 1200;

    return Scaffold(
      backgroundColor: AppTheme.bgWhite,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header image - tampilkan gambar yang di-scan
              Stack(
                children: [
                  Container(
                    height: 300,
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: AppTheme.primaryLight,
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(24),
                      ),
                    ),
                    child: imageFile != null
                        ? ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(24),
                            ),
                            child: Image.file(
                              imageFile!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: 300,
                            ),
                          )
                        : Center(
                            child: Container(
                              padding: const EdgeInsets.all(40),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.primary.withOpacity(0.2),
                                    blurRadius: 20,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: const Text(
                                '🍳',
                                style: TextStyle(fontSize: 80),
                              ),
                            ),
                          ),
                  ),
                  Positioned(
                    top: 16,
                    left: 16,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_rounded,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // Detail content
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Makanan Utuh • 1 Porsi',
                                style: TextStyle(
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryLight,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle, color: AppTheme.primary, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                '$conf%',
                                style: const TextStyle(
                                  color: AppTheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Calorie highlight
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildCalorieStat('$calories', 'Kalori', Icons.local_fire_department),
                          _buildDivider(),
                          _buildCalorieStat('${protein}g', 'Protein', Icons.fitness_center),
                          _buildDivider(),
                          _buildCalorieStat('${carbs}g', 'Karbo', Icons.grain),
                          _buildDivider(),
                          _buildCalorieStat('${fat}g', 'Lemak', Icons.water_drop),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Nutrition detail
                    const Text(
                      'Detail Nutrisi',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildNutritionRow('Kalori', '$calories kcal', calories.toDouble(), 2000, AppTheme.danger),
                    _buildNutritionRow('Protein', '${protein}g', protein.toDouble(), 60, AppTheme.accent),
                    _buildNutritionRow('Karbohidrat', '${carbs}g', carbs.toDouble(), 250, AppTheme.warning),
                    _buildNutritionRow('Lemak', '${fat}g', fat.toDouble(), 65, AppTheme.primary),
                    _buildNutritionRow('Serat', '${fiber}g', fiber.toDouble(), 30, AppTheme.accent),
                    _buildNutritionRow('Gula', '${sugar}g', sugar.toDouble(), 50, AppTheme.warning),
                    _buildNutritionRow('Sodium', '${sodium}mg', sodium.toDouble(), 2300, AppTheme.danger),
                    const SizedBox(height: 24),

                    // Add to log button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Berhasil ditambahkan ke log makan!'),
                              backgroundColor: AppTheme.primary,
                            ),
                          );
                        },
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Tambah ke Log Makan'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCalorieStat(String value, String label, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 1,
      height: 40,
      color: Colors.white.withOpacity(0.3),
    );
  }

  Widget _buildNutritionRow(String label, String value, double current, double target, Color color) {
    double progress = (current / target).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey.shade100,
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
}
