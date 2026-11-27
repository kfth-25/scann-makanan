import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:permission_handler/permission_handler.dart';
import '../utils/theme.dart';
import '../services/food_analyzer_service.dart';
import 'detail_scan_screen.dart';

class ScanFoodScreen extends StatefulWidget {
  const ScanFoodScreen({super.key});

  @override
  State<ScanFoodScreen> createState() => _ScanFoodScreenState();
}

class _ScanFoodScreenState extends State<ScanFoodScreen> {
  bool _isScanning = false;
  bool _showResult = false;
  bool _isAnalyzing = false;
  bool _hasError = false;
  String _errorMessage = '';

  // Hasil deteksi AI (real-time)
  Map<String, dynamic>? _scanResult;

  CameraController? _cameraController;
  Future<void>? _initializeControllerFuture;
  bool _isCameraInitialized = false;
  bool _useCamera = true; // Toggle antara kamera dan file picker

  // Untuk menyimpan gambar yang diambil/diunggah
  File? _capturedImage;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    // Minta permission kamera terlebih dahulu
    final status = await Permission.camera.status;
    if (!status.isGranted) {
      final result = await Permission.camera.request();
      if (!result.isGranted) {
        // Permission ditolak, fallback ke gallery
        setState(() {
          _isCameraInitialized = false;
          _useCamera = false;
        });
        return;
      }
    }

    try {
      final cameras = await availableCameras();
      final frontCamera = cameras.isNotEmpty
          ? cameras.firstWhere((c) => c.lensDirection == CameraLensDirection.back, orElse: () => cameras.first)
          : null;

      if (frontCamera != null) {
        _cameraController = CameraController(
          frontCamera,
          ResolutionPreset.high,
          enableAudio: false,
        );
        _initializeControllerFuture = _cameraController!.initialize();
        await _initializeControllerFuture;
        setState(() {
          _isCameraInitialized = true;
        });
      }
    } catch (e) {
      setState(() {
        _isCameraInitialized = false;
        _useCamera = false;
      });
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  /// Ambil foto dari kamera
  Future<void> _captureImage() async {
    setState(() {
      _isScanning = true;
      _hasError = false;
    });

    try {
      if (_useCamera && _isCameraInitialized) {
        final image = await _cameraController!.takePicture();
        setState(() {
          _capturedImage = File(image.path);
        });
      } else {
        // Gunakan file_picker untuk mengambil dari galeri
        final picker = ImagePicker();
        final pickedFile = await picker.pickImage(
          source: ImageSource.gallery,
          maxWidth: 1080,
          maxHeight: 1080,
          imageQuality: 85,
        );

        if (pickedFile != null) {
          setState(() {
            _capturedImage = File(pickedFile.path);
          });
        } else {
          setState(() {
            _isScanning = false;
            _errorMessage = 'Tidak ada gambar yang dipilih';
          });
          return;
        }
      }

      // Proses analisis AI
      await _analyzeImage();
    } catch (e) {
      setState(() {
        _hasError = true;
        _errorMessage = 'Gagal mengambil foto: $e';
      });
    } finally {
      setState(() {
        _isScanning = false;
      });
    }
  }

  /// Kirim gambar ke model AI Fable untuk analisis
  Future<void> _analyzeImage() async {
    setState(() {
      _isAnalyzing = true;
      _hasError = false;
    });

    try {
      if (_capturedImage == null) {
        throw Exception('Tidak ada gambar untuk dianalisis');
      }

      final result = await FoodAnalyzerService.analyzeFoodImage(_capturedImage!);

      setState(() {
        _scanResult = result;
        _showResult = true;
        _isAnalyzing = false;
      });
    } catch (e) {
      setState(() {
        _hasError = true;
        _errorMessage = e.toString().replaceAll('Exception:', '');
        _isAnalyzing = false;
        _isScanning = false;
      });
    }
  }

  /// Pilih dari galeri
  Future<void> _pickFromGallery() async {
    setState(() {
      _isScanning = true;
      _hasError = false;
    });

    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        setState(() {
          _capturedImage = File(pickedFile.path);
        });
        await _analyzeImage();
      } else {
        setState(() {
          _isScanning = false;
          _errorMessage = 'Tidak ada gambar yang dipilih';
        });
      }
    } catch (e) {
      setState(() {
        _hasError = true;
        _errorMessage = 'Gagal memilih gambar: $e';
      });
    } finally {
      setState(() {
        _isScanning = false;
      });
    }
  }

  void _resetScan() {
    setState(() {
      _showResult = false;
      _isScanning = false;
      _isAnalyzing = false;
      _hasError = false;
      _errorMessage = '';
      _scanResult = null;
      _capturedImage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final h = constraints.maxHeight;
            final sx = w / 390;
            final sy = h / 874;

            return Stack(
              children: [
                // 1. Camera preview sebagai background (atau fallback ke image0.png)
                Positioned.fill(
                  child: _isCameraInitialized && _useCamera && _cameraController != null
                      ? CameraPreview(_cameraController!)
                      : Image.asset(
                          'assets/images/image0.png',
                          fit: BoxFit.cover,
                        ),
                ),

                // 2. Dark overlay transparan
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withOpacity(0.3),
                  ),
                ),

                // 3. Header bar
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.7),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
                        ),
                        const Text(
                          'Scan Makanan',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        IconButton(
                          onPressed: () {},
                          icon: const Icon(Icons.flash_off_rounded, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),

                // 4. Scan frame overlay (group-600.svg)
                Positioned(
                  left: w * 0.5 - (w * 0.45),
                  top: h * 0.22,
                  child: SizedBox(
                    width: w * 0.9,
                    height: w * 0.9,
                    child: SvgPicture.asset(
                      'assets/icons/group-600.svg',
                      width: w * 0.9,
                      height: w * 0.9,
                    ),
                  ),
                ),

                // 5. "Pastikan objek berada di area scan" text
                Positioned(
                  left: w * 0.5 - 100 * sx,
                  top: h * 0.60,
                  width: 200 * sx,
                  child: const Text(
                    'Pastikan objek berada di area scan',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                // 6. Gallery button (kiri bawah)
                Positioned(
                  left: w * 0.10,
                  bottom: h * 0.06,
                  child: GestureDetector(
                    onTap: _pickFromGallery,
                    child: Container(
                      width: 48 * sx,
                      height: 48 * sx,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: Icon(Icons.photo_library_rounded, color: Colors.white, size: 24 * sx),
                    ),
                  ),
                ),

                // 7. Capture button (tengah bawah)
                Positioned(
                  left: w * 0.5 - (70 * sx) / 2,
                  bottom: h * 0.04,
                  child: GestureDetector(
                    onTap: _captureImage,
                    child: Container(
                      width: 70 * sx,
                      height: 70 * sx,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(
                          color: Colors.grey.shade300,
                          width: 1 * sx,
                        ),
                      ),
                      child: Center(
                        child: Container(
                          width: 55 * sx,
                          height: 55 * sx,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFF262121),
                          ),
                          child: Icon(Icons.camera_alt_rounded, color: Colors.white, size: 28 * sx),
                        ),
                      ),
                    ),
                  ),
                ),
                // 8. Scanning/Analyzing overlay
                if (_isScanning || _isAnalyzing)
                  Positioned.fill(
                    child: Container(
                      color: Colors.black.withOpacity(0.8),
                      child: Center(child: _buildScanningAnimation()),
                    ),
                  ),

                // 9. Error overlay
                if (_hasError)
                  Positioned.fill(
                    child: Container(
                      color: Colors.black.withOpacity(0.8),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error_outline, color: Colors.red, size: 60),
                            const SizedBox(height: 16),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 32),
                              child: Text(
                                _errorMessage,
                                style: const TextStyle(color: Colors.white, fontSize: 16),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton(
                              onPressed: _resetScan,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primary,
                                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('Coba Lagi', style: TextStyle(color: Colors.white)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                // 10. Result overlay
                if (_showResult)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: _buildResultOverlay(_scanResult),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }


  Widget _buildCameraPreview() {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return _buildCameraPlaceholder();
    }
    return CameraPreview(_cameraController!);
  }

  Widget _buildCameraPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.camera_alt_rounded,
          color: Colors.white.withOpacity(0.3),
          size: 100,
        ),
        const SizedBox(height: 16),
        Text(
          'Kamera tidak tersedia',
          style: TextStyle(
            color: Colors.white.withOpacity(0.5),
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Pilih gambar dari galeri',
          style: TextStyle(
            color: Colors.white.withOpacity(0.4),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildScanningAnimation() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 100,
          height: 100,
          child: CircularProgressIndicator(
            color: AppTheme.primary,
            strokeWidth: 4,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          _isAnalyzing ? 'Menganalisis makanan...' : 'Mengambil gambar...',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _isAnalyzing ? 'Mohon tunggu sebentar' : '',
          style: TextStyle(
            color: Colors.white.withOpacity(0.6),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildResultOverlay(Map<String, dynamic>? result) {
    // Gunakan hasil AI jika tersedia, atau gunakan dummy data saat development
    final foodName = result?['food_name'] ?? 'Nasi Goreng Spesial';
    final nutrition = result?['nutrition'] ?? {
          'calories': 544,
          'protein': 22,
          'carbohydrates': 68,
          'fat': 18,
          'fiber': 3.2,
          'sugar': 8,
          'sodium': 1200,
        };

    final calories = nutrition['calories']?.toStringAsFixed(0) ?? '544';
    final protein = nutrition['protein']?.toStringAsFixed(1) ?? '22';
    final carbs = nutrition['carbohydrates']?.toStringAsFixed(1) ?? '68';
    final fat = nutrition['fat']?.toStringAsFixed(1) ?? '18';
    final fiber = nutrition['fiber']?.toStringAsFixed(1) ?? '3.2';
    final sugar = nutrition['sugar']?.toStringAsFixed(1) ?? '8';
    final sodium = nutrition['sodium']?.toStringAsFixed(0) ?? '1200';

    return Container(
      height: MediaQuery.of(context).size.height * 0.65,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Content
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Success indicator
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryLight,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            color: AppTheme.primary,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Makanan Terdeteksi!',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              Text(
                                foodName,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Nutrition summary
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildNutrientStat('$calories', 'Kalori', Icons.local_fire_department, AppTheme.danger),
                        _buildDivider(),
                        _buildNutrientStat('${protein}g', 'Protein', Icons.fitness_center, AppTheme.accent),
                        _buildDivider(),
                        _buildNutrientStat('${carbs}g', 'Karbo', Icons.grain, AppTheme.warning),
                        _buildDivider(),
                        _buildNutrientStat('${fat}g', 'Lemak', Icons.water_drop, AppTheme.primary),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Detailed nutrition info
                    const Text(
                      'Kandungan Gizi Detail',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildNutritionDetail('Energi', '$calories kcal', AppTheme.danger),
                    _buildNutritionDetail('Protein', '${protein}g', AppTheme.accent),
                    _buildNutritionDetail('Karbohidrat', '${carbs}g', AppTheme.warning),
                    _buildNutritionDetail('Lemak Total', '${fat}g', AppTheme.primary),
                    _buildNutritionDetail('Serat', '${fiber}g', AppTheme.accent),
                    _buildNutritionDetail('Gula', '${sugar}g', AppTheme.warning),
                    _buildNutritionDetail('Sodium', '${sodium}mg', AppTheme.danger),
                    const SizedBox(height: 20),

                    // Buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _resetScan,
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppTheme.primary),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Scan Lagi',
                              style: TextStyle(color: AppTheme.primary),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => DetailScanScreen(
                                  imageFile: _capturedImage,
                                  foodName: _scanResult?['food_name'],
                                  nutrition: _scanResult?['nutrition'],
                                  confidence: _scanResult?['confidence']?.toDouble(),
                                )),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primary,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Lihat Detail'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutrientStat(String value, String label, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(width: 1, height: 40, color: Colors.grey.shade300);
  }

  Widget _buildNutritionDetail(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
          Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}