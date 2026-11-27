import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'scan_food_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Warna dari CSS asli
  static const Color darkGreen = Color(0xFF014A2A);
  static const Color green = Color(0xFF34A853);
  static const Color brightGreen = Color(0xFF0ACE00);
  static const Color teal = Color(0xFF359168);
  static const Color lightGray = Color(0xFFD9D9D9);
  static const Color navGray = Color(0xFF757C75);
  static const Color descGray = Color(0xFF5E645E);
  static const Color whiteTransparent = Color.fromRGBO(255, 255, 255, 0.1);

  // Sample food images for recommendation cards
  static const List<Map<String, String>> foodItems = [
    {'name': 'Salad Segar', 'image': 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=400'},
    {'name': 'Nasi Goreng', 'image': 'https://images.unsplash.com/photo-1512058564366-18510be2db19?w=400'},
    {'name': 'Mie Ayam', 'image': 'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=400'},
    {'name': 'Gado-gado', 'image': 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=400'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final h = constraints.maxHeight;
            final sx = w / 390;
            final sy = h / 874;

            return Stack(
              children: [
                // ===== TOP SECTION =====

                // Gradient Background
                Positioned(
                  left: (w - 347.69 * sx) / 2,
                  top: 874 * 0.103 * sy,
                  width: 347.69 * sx,
                  height: 874 * 0.2412 * sy,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.01 * sy),
                      gradient: const LinearGradient(
                        colors: [
                          Colors.white,
                          Color(0xFF93DCBC),
                          Color(0xFF27BA79),
                        ],
                        stops: [0.0, 0.4377, 0.8698],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                ),

                // Hero Image - using food_icon.png as fallback
                Positioned(
                  left: 193 * sx,
                  top: 114 * sy,
                  child: Container(
                    width: 130 * sx,
                    height: 130 * sx,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(65 * sx),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.25),
                          blurRadius: 5.42 * sy,
                          offset: Offset(0, 5.42 * sy),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/food_icon.png',
                        width: 130 * sx,
                        height: 130 * sx,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),

                // Scan Icon (decorative)
                Positioned(
                  left: w * 0.4453,
                  top: h * 0.1133,
                  width: w * 0.4801,
                  height: h * 0.2208,
                  child: SvgPicture.asset(
                    'assets/icons/group-367211.svg',
                  ),
                ),

                // "Scan Makanan" Header
                Positioned(
                  left: (w / 2) - (159 * sx),
                  top: 114 * sy,
                  child: SizedBox(
                    width: 320 * sx,
                    child: Text(
                      'Scan Makanan,\nDapatkan Estimasi\nKalori & Nutrisi',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14 * sy,
                        fontWeight: FontWeight.w700,
                        color: darkGreen,
                        height: 1.3,
                      ),
                    ),
                  ),
                ),

                // Description Text
                Positioned(
                  left: 42 * sx,
                  top: 187.73 * sy,
                  child: SizedBox(
                    width: 280 * sx,
                    child: Text(
                      'Ambil foto makanan atau unggah\ngambar dari galeri untuk mengetahui\nnilai gizi dan kalorinya.',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 7.38 * sy,
                        fontWeight: FontWeight.w400,
                        color: descGray,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),

                // "Mulai scan" Button
                Positioned(
                  left: 42 * sx,
                  top: 244.32 * sy,
                  child: Container(
                    width: 139 * sx,
                    height: 35.04 * sy,
                    decoration: BoxDecoration(
                      color: teal,
                      borderRadius: BorderRadius.circular(11.49 * sy),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          left: 5 * sx,
                          top: 6 * sy,
                          child: SvgPicture.asset(
                            'assets/icons/camera0.svg',
                            width: 16 * sx,
                            height: 16 * sy,
                            colorFilter: const ColorFilter.mode(
                              Colors.white,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                        Positioned(
                          left: 36 * sx,
                          top: 10 * sy,
                          child: Text(
                            'Mulai scan',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11 * sy,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Positioned(
                          right: 8 * sx,
                          top: 8 * sy,
                          child: SvgPicture.asset(
                            'assets/icons/iconly-sharp-outline-arrow-right5.svg',
                            width: 14 * sx,
                            height: 14 * sy,
                            colorFilter: const ColorFilter.mode(
                              Colors.white,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // AI Assistant Icon
                Positioned(
                  left: 47 * sx,
                  top: 314 * sy,
                  child: Container(
                    width: 52 * sx,
                    height: 50 * sy,
                    decoration: BoxDecoration(
                      color: lightGray,
                      borderRadius: BorderRadius.circular(10 * sy),
                    ),
                    child: Icon(
                      Icons.smart_toy_outlined,
                      color: navGray,
                      size: 24 * sx,
                    ),
                  ),
                ),

                // AI Assistant Label
                Positioned(
                  left: 52 * sx,
                  top: 369 * sy,
                  child: Text(
                    'AI Asisstent',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 7.38 * sy,
                      fontWeight: FontWeight.w400,
                      color: descGray,
                    ),
                  ),
                ),

                // "Rekomendasi Untukmu" Header
                Positioned(
                  left: (w / 2) - (174 * sx),
                  top: 396 * sy,
                  child: Text(
                    'Rekomendasi Untukmu',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14.35 * sy,
                      fontWeight: FontWeight.w700,
                      color: darkGreen,
                    ),
                  ),
                ),

                // "Lihat Semua" Button
                Positioned(
                  left: 292 * sx,
                  top: 396 * sy,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Lihat Semua',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 10.60 * sy,
                          fontWeight: FontWeight.w500,
                          color: green,
                        ),
                      ),
                      SizedBox(width: 4 * sx),
                      SvgPicture.asset(
                        'assets/icons/iconly-sharp-outline-arrow-right0.svg',
                        width: 12 * sx,
                        height: 12 * sy,
                        colorFilter: const ColorFilter.mode(
                          green,
                          BlendMode.srcIn,
                        ),
                      ),
                    ],
                  ),
                ),

                // ===== CARDS SECTION =====

                // Card 1 (Top Left)
                Positioned(
                  left: 38 * sx,
                  top: 439 * sy,
                  child: _buildFoodCard(
                    width: 155.75 * sx,
                    height: 185 * sy,
                    foodName: foodItems[0]['name']!,
                    imageUrl: foodItems[0]['image']!,
                    scale: sy,
                  ),
                ),

                // Card 1 Arrow
                Positioned(
                  left: w * 0.4055,
                  top: h * 0.6854,
                  child: SvgPicture.asset(
                    'assets/icons/iconly-sharp-outline-arrow-right1.svg',
                    width: 12 * sx,
                    height: 12 * sy,
                    colorFilter: const ColorFilter.mode(
                      navGray,
                      BlendMode.srcIn,
                    ),
                  ),
                ),

                // Card 1 Arrow Bottom
                Positioned(
                  left: w * 0.4055,
                  top: h * 0.9142,
                  child: SvgPicture.asset(
                    'assets/icons/iconly-sharp-outline-arrow-right2.svg',
                    width: 12 * sx,
                    height: 12 * sy,
                    colorFilter: const ColorFilter.mode(
                      navGray,
                      BlendMode.srcIn,
                    ),
                  ),
                ),

                // Card 2 (Top Right)
                Positioned(
                  left: 207.71 * sx,
                  top: 439 * sy,
                  child: _buildFoodCard(
                    width: 155.75 * sx,
                    height: 185 * sy,
                    foodName: foodItems[1]['name']!,
                    imageUrl: foodItems[1]['image']!,
                    scale: sy,
                  ),
                ),

                // Card 2 Arrow
                Positioned(
                  right: w * 0.1368,
                  top: h * 0.6854,
                  child: SvgPicture.asset(
                    'assets/icons/iconly-sharp-outline-arrow-right3.svg',
                    width: 12 * sx,
                    height: 12 * sy,
                    colorFilter: const ColorFilter.mode(
                      navGray,
                      BlendMode.srcIn,
                    ),
                  ),
                ),

                // Card 2 Arrow Bottom
                Positioned(
                  right: w * 0.1368,
                  top: h * 0.9142,
                  child: SvgPicture.asset(
                    'assets/icons/iconly-sharp-outline-arrow-right4.svg',
                    width: 12 * sx,
                    height: 12 * sy,
                    colorFilter: const ColorFilter.mode(
                      navGray,
                      BlendMode.srcIn,
                    ),
                  ),
                ),

                // Card 3 (Bottom Left)
                Positioned(
                  left: 38 * sx,
                  top: 639 * sy,
                  child: _buildFoodCard(
                    width: 155.75 * sx,
                    height: 185 * sy,
                    foodName: foodItems[2]['name']!,
                    imageUrl: foodItems[2]['image']!,
                    scale: sy,
                  ),
                ),

                // Card 4 (Bottom Right)
                Positioned(
                  left: 207.71 * sx,
                  top: 639 * sy,
                  child: _buildFoodCard(
                    width: 155.75 * sx,
                    height: 185 * sy,
                    foodName: foodItems[3]['name']!,
                    imageUrl: foodItems[3]['image']!,
                    scale: sy,
                  ),
                ),

                // ===== BOTTOM NAV BAR (rectangle-1174) =====
                Positioned(
                  left: -20 * sx,
                  top: 799 * sy,
                  child: Container(
                    width: 442 * sx,
                    height: 129 * sy,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0x1A000000),
                          blurRadius: 4,
                          offset: const Offset(0, -4),
                        ),
                      ],
                    ),
                  ),
                ),

              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildFoodCard({
    required double width,
    required double height,
    required String foodName,
    required String imageUrl,
    required double scale,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15.81 * scale),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15.81 * scale),
        child: Column(
          children: [
            // Top section - Food Image
            Expanded(
              flex: 6,
              child: Container(
                width: double.infinity,
                color: Colors.grey.shade200,
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      color: Colors.grey.shade300,
                      child: const Center(child: CircularProgressIndicator()),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey.shade300,
                      child: const Icon(Icons.broken_image, color: Colors.grey),
                    );
                  },
                ),
              ),
            ),
            // Bottom section - Food Name & Arrow
            Expanded(
              flex: 4,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: teal,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(15.81 * scale),
                    bottomRight: Radius.circular(15.81 * scale),
                  ),
                ),
                padding: EdgeInsets.symmetric(horizontal: 12 * scale),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      foodName,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 8 * scale,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    SvgPicture.asset(
                      'assets/icons/iconly-sharp-outline-arrow-right0.svg',
                      width: 10 * scale,
                      height: 10 * scale,
                      colorFilter: const ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}