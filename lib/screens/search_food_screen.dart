import 'package:flutter/material.dart';
import '../utils/theme.dart';
import 'detail_scan_screen.dart';

class SearchFoodScreen extends StatefulWidget {
  const SearchFoodScreen({super.key});

  @override
  State<SearchFoodScreen> createState() => _SearchFoodScreenState();
}

class _SearchFoodScreenState extends State<SearchFoodScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'Semua';
  List<Map<String, dynamic>> _filteredFoods = [];

  final List<Map<String, dynamic>> _foods = [
    {'name': 'Nasi Putih', 'category': 'Makanan Utuh', 'calories': 175, 'icon': '🍚', 'protein': 4.3, 'carbs': 38.6, 'fat': 0.4},
    {'name': 'Ayam Goreng', 'category': 'Lauk Pauk', 'calories': 280, 'icon': '🍗', 'protein': 26, 'carbs': 12, 'fat': 16},
    {'name': 'Telur Rebus', 'category': 'Lauk Pauk', 'calories': 155, 'icon': '🥚', 'protein': 13, 'carbs': 1.1, 'fat': 11},
    {'name': 'Bayam Rebus', 'category': 'Sayuran', 'calories': 23, 'icon': '🥬', 'protein': 2.9, 'carbs': 3.6, 'fat': 0.4},
    {'name': 'Pisang', 'category': 'Buah-buahan', 'calories': 89, 'icon': '🍌', 'protein': 1.1, 'carbs': 22.8, 'fat': 0.3},
    {'name': 'Tahu Goreng', 'category': 'Lauk Pauk', 'calories': 271, 'icon': '🧊', 'protein': 17, 'carbs': 3.5, 'fat': 21},
    {'name': 'Mie Instan Goreng', 'category': 'Makanan Olahan', 'calories': 440, 'icon': '🍜', 'protein': 10, 'carbs': 62, 'fat': 18},
    {'name': 'Brokoli Rebus', 'category': 'Sayuran', 'calories': 35, 'icon': '🥦', 'protein': 2.4, 'carbs': 7.2, 'fat': 0.4},
    {'name': 'Roti Tawar', 'category': 'Makanan Utuh', 'calories': 265, 'icon': '🍞', 'protein': 8, 'carbs': 49, 'fat': 3.2},
    {'name': 'Apel', 'category': 'Buah-buahan', 'calories': 52, 'icon': '🍎', 'protein': 0.3, 'carbs': 13.8, 'fat': 0.2},
  ];

  final List<String> _categories = ['Semua', 'Makanan Utuh', 'Lauk Pauk', 'Sayuran', 'Buah-buahan', 'Minuman', 'Snack', 'Makanan Olahan'];

  @override
  void initState() {
    super.initState();
    _filteredFoods = List.from(_foods);
  }

  void _filterFoods() {
    setState(() {
      _filteredFoods = _foods.where((food) {
        bool matchesSearch = food['name'].toLowerCase().contains(_searchController.text.toLowerCase());
        bool matchesCategory = _selectedCategory == 'Semua' || food['category'] == _selectedCategory;
        return matchesSearch && matchesCategory;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgWhite,
      body: SafeArea(
        child: Column(
          children: [
            // Search header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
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
                  const Text(
                    'Cari Makanan',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Search bar
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (_) => _filterFoods(),
                      decoration: InputDecoration(
                        hintText: 'Cari makanan...',
                        prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.textSecondary),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  _filterFoods();
                                },
                                icon: const Icon(Icons.clear_rounded, color: AppTheme.textSecondary),
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Category filter
                  SizedBox(
                    height: 36,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _categories.length,
                      itemBuilder: (context, index) {
                        final category = _categories[index];
                        final isSelected = category == _selectedCategory;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () {
                              setState(() => _selectedCategory = category);
                              _filterFoods();
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              decoration: BoxDecoration(
                                color: isSelected ? AppTheme.primary : Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: isSelected ? AppTheme.primary : Colors.grey.shade300,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  category,
                                  style: TextStyle(
                                    color: isSelected ? Colors.white : AppTheme.textPrimary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            // Results
            Expanded(
              child: _filteredFoods.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off_rounded, size: 64, color: Colors.grey.shade300),
                          const SizedBox(height: 16),
                          Text(
                            'Makanan tidak ditemukan',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: _filteredFoods.length,
                      itemBuilder: (context, index) {
                        final food = _filteredFoods[index];
                        return _buildFoodCard(food);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFoodCard(Map<String, dynamic> food) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const DetailScanScreen()),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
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
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppTheme.primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  food['icon'],
                  style: const TextStyle(fontSize: 28),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    food['name'],
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    food['category'],
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _buildMiniNutrient('${food['protein']}g', AppTheme.accent),
                      const SizedBox(width: 8),
                      _buildMiniNutrient('${food['carbs']}g', AppTheme.warning),
                      const SizedBox(width: 8),
                      _buildMiniNutrient('${food['fat']}g', AppTheme.primary),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${food['calories']}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primary,
                    fontSize: 18,
                  ),
                ),
                Text(
                  'kcal',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniNutrient(String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        value,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
