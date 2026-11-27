# 📸 Scan Makanan — Cara Kerja (Panduan Belajar)

> Dokumentasi ini ditujukan untuk **pemula yang ingin belajar** bagaimana aplikasi Flutter bisa memindai makanan menggunakan kamera, lalu menganalisisnya dengan AI.

---

## 🧠 Apa Itu Fitur Scan?

Fitur scan memungkinkan pengguna:
1. **Ambil foto** makanan pakai kamera HP
2. **Pilih gambar** dari galeri HP
3. Kirim gambar ke **AI (Gemini)** untuk dianalisis
4. Dapatkan **hasil nutrisi** seperti kalori, protein, karbohidrat, dll

---

## 🔄 Alur Kerja Secara Singkat

```
User buka Scan → Kamera Aktif → Ambil/Pilih Gambar → Kirim ke AI → Tampilkan Hasil
```

Mari kita bahas satu per satu langkahnya.

---

## 📱 Langkah 1: Membuka Scan Screen

### Apa yang terjadi?
Ketika user menekan tombol **Scan** (lingkaran hijau di tengah navbar), aplikasi pindah ke halaman `ScanFoodScreen`.

### 📁 File: `lib/main.dart`
```dart
// Baris 43-49 — Daftar halaman yang bisa diakses dari navbar
final List<Widget> _screens = [
  const HomeScreen(),
  const SearchFoodScreen(),
  const ScanFoodScreen(),  // ← index ke-2 = halaman Scan
  const AiAssistantScreen(),
  const ProfileScreen(),
];
```

```dart
// Baris 75-81 — Tombol Scan di navbar
Widget _buildScanButton() {
  return GestureDetector(
    onTap: () {
      setState(() {
        _currentIndex = 2;  // pindah ke halaman Scan
      });
    },
    // ...
  );
}
```

### 📁 File: `lib/screens/scan_food_screen.dart`
```dart
// Baris 12 — ScanFoodScreen adalah StatefulWidget
class ScanFoodScreen extends StatefulWidget {
  const ScanFoodScreen({super.key});

  @override
  State<ScanFoodScreen> createState() => _ScanFoodScreenState();
}
```

### 📁 File: `lib/screens/scan_food_screen.dart` — State variables
```dart
// Baris 14-23 — Variabel yang berubah-ubah
class _ScanFoodScreenState extends State<ScanFoodScreen> {
  CameraController? _controller;          // nullable karena belum tentu tersedia
  bool _isCameraInitialized = false;      // status kamera siap
  bool _isScanning = false;               // sedang ambil foto
  bool _isAnalyzing = false;              // sedang analisis AI
  bool _showResult = false;               // menampilkan hasil
  bool _hasError = false;                 // terjadi error
  File? _capturedImage;                   // file gambar yang diambil
  Map<String, dynamic>? _scanResult;      // hasil JSON dari AI
  String _errorMessage = '';              // pesan error
```

### Konsep: StatefulWidget
Halaman scan menggunakan `StatefulWidget` karena punya **data yang berubah-ubah** (status kamera, gambar yang diambil, hasil scan, dll).

> **Kenapa pakai StatefulWidget?**
> - `StatelessWidget` = statis, tidak berubah
> - `StatefulWidget` = dinamis, bisa berubah (loading, error, hasil, dll)

---

## 📷 Langkah 2: Mengaktifkan Kamera

### Apa yang terjadi?
Aplikasi meminta **izin akses kamera** ke user, lalu menampilkan **live preview** (tampilan langsung dari kamera).

### 📁 File: `lib/screens/scan_food_screen.dart` — Inisialisasi kamera
```dart
// Baris 25-52 — Inisialisasi kamera
Future<void> _initCamera() async {
  // 1. Minta permission kamera
  final status = await Permission.camera.request();

  if (status.isGranted) {
    // 2. Ambil daftar kamera yang tersedia
    final cameras = await availableCameras();
    final camera = cameras.first;  // pakai kamera belakang

    // 3. Buat controller
    _controller = CameraController(
      camera,
      ResolutionPreset.high,  // resolusi tinggi
    );

    // 4. Inisialisasi (siap dipakai)
    await _controller!.initialize();

    // 5. Update state
    if (mounted) {
      setState(() {
        _isCameraInitialized = true;
      });
    }
  } else {
    // Permission ditolak → tampilkan placeholder
    setState(() {
      _isCameraInitialized = false;
    });
  }
}
```

### 📁 File: `lib/screens/scan_food_screen.dart` — Panggil kamera saat screen muncul
```dart
// Baris 54-59 — initState memanggil _initCamera
@override
void initState() {
  super.initState();
  _initCamera();
}

@override
void dispose() {
  _controller?.dispose();  // cleanup kamera saat screen ditutup
  super.dispose();
}
```

### 📁 File: `android/app/src/main/AndroidManifest.xml` — Permission Android
```xml
<!-- Baris 3-4 — Izin kamera & galeri -->
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.PHOTO_LIBRARY" />
```

### 📁 File: `ios/Runner/Info.plist` — Permission iOS
```xml
<!-- Baris 11-14 — Izin kamera & galeri untuk iOS -->
<key>NSCameraUsageDescription</key>
<string>Aplikasi membutuhkan akses kamera untuk memindai makanan</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Aplikasi membutuhkan akses galeri untuk memilih gambar makanan</string>
```

### Konsep: Permission
Karena kamera adalah **hardware sensitif**, aplikasi harus minta izin dulu.

> **Tanpa izin = kamera tidak bisa dipakai.** User akan melihat placeholder gambar.

### Konsep: CameraController
`CameraController` adalah class Flutter untuk mengontrol kamera:
- Menghidupkan kamera
- Menampilkan preview ke layar
- Mengambil foto

### Konsep: Nullable (?)
```dart
CameraController? _controller;  // tanda ? artinya "bisa null"
```
- Kamera mungkin tidak tersedia (emulator, device lama)
- Permission mungkin ditolak
- Maka `_controller` bisa `null` → harus dicek dulu sebelum dipakai

```dart
// Cek dulu sebelum pakai (di dalam code)
if (_controller != null && _controller!.value.isInitialized) {
  // Aman pakai kamera
}
```

---

## 🖼️ Langkah 3: Menampilkan Preview Kamera

### Apa yang terjadi?
Tampilan langsung dari kamera ditampilkan di layar sebagai **background** halaman scan.

### 📁 File: `lib/screens/scan_food_screen.dart` — Build method utama
```dart
// Baris 61-90 — Build method: tumpukan layer (Stack)
@override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: Colors.black,
    body: Stack(
      children: [
        // Layer 1 (bawah): Preview kamera atau placeholder
        _buildCameraPreview(),

        // Layer 2 (atas kamera): Tombol-tombol
        if (!_showResult && !_hasError)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildBottomControls(),
          ),

        // Layer 3 (atas semua): Overlay scanning
        if (_isAnalyzing) _buildScanningOverlay(),

        // Layer 4: Overlay error
        if (_hasError) _buildErrorOverlay(),

        // Layer 5: Overlay hasil
        if (_showResult) _buildResultOverlay(),
      ],
    ),
  );
}
```

### 📁 File: `lib/screens/scan_food_screen.dart` — Fungsi tampilkan preview
```dart
// Baris 92-110 — Build preview kamera
Widget _buildCameraPreview() {
  if (_isCameraInitialized && _controller != null) {
    return SizedBox(
      width: double.infinity,
      height: double.infinity,
      child: CameraPreview(_controller!),  // ← live preview kamera
    );
  } else {
    // Fallback: tampilkan gambar placeholder
    return Image.asset(
      'assets/images/image0.png',
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
    );
  }
}
```

### Konsep: Stack (tumpuk)
Halaman scan menggunakan `Stack` untuk menumpuk layer:
```
Layer 4 (paling atas): Overlay error/hasil
Layer 3:              Overlay scanning
Layer 2:              Tombol-tombol (Capture, Galeri)
Layer 1 (bawah):      Preview kamera
```

> Seperti **Photoshop layers** — layer di atas menutupi layer di bawah.

---

## 📸 Langkah 4: Mengambil Gambar

### 📁 File: `lib/screens/scan_food_screen.dart` — Tombol-tombol di bawah
```dart
// Baris 112-165 — Build tombol bawah (Capture + Galeri + Scan frame)
Widget _buildBottomControls() {
  return Container(
    padding: const EdgeInsets.only(bottom: 40),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Tombol Galeri (kiri)
        GestureDetector(
          onTap: _pickFromGallery,
          child: _buildCircleButton(Icons.photo_library_rounded),
        ),

        // Tombol Capture (tengah — besar)
        GestureDetector(
          onTap: _captureImage,
          child: _buildCaptureButton(),
        ),

        // Placeholder kanan (agar simetris)
        const SizedBox(width: 56),
      ],
    ),
  );
}
```

### 📁 File: `lib/screens/scan_food_screen.dart` — Capture dari kamera
```dart
// Baris 167-185 — Fungsi ambil foto dari kamera
Future<void> _captureImage() async {
  if (_controller == null || !_controller!.value.isInitialized) return;

  setState(() => _isScanning = true);

  try {
    // Ambil foto dari kamera
    final XFile photo = await _controller!.takePicture();

    // Simpan sebagai File
    _capturedImage = File(photo.path);

    setState(() => _isScanning = false);

    // Lanjut ke analisis AI
    await _analyzeImage();
  } catch (e) {
    setState(() {
      _isScanning = false;
      _hasError = true;
      _errorMessage = 'Gagal mengambil foto: $e';
    });
  }
}
```

### 📁 File: `lib/screens/scan_food_screen.dart` — Pilih dari galeri
```dart
// Baris 187-207 — Fungsi pilih gambar dari galeri
Future<void> _pickFromGallery() async {
  try {
    // Buka galeri HP
    final XFile? image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );

    if (image != null) {
      _capturedImage = File(image.path);
      // Lanjut ke analisis AI
      await _analyzeImage();
    }
  } catch (e) {
    setState(() {
      _hasError = true;
      _errorMessage = 'Gagal memilih gambar: $e';
    });
  }
}
```

### Konsep: image_picker vs camera
| Package | Fungsi | Kode |
|---------|--------|------|
| `camera` | Mengambil foto langsung dari kamera | `takePicture()` di baris 177 |
| `image_picker` | Memilih gambar dari galeri HP | `pickImage()` di baris 196 |

---

## 🤖 Langkah 5: Analisis dengan AI (Gemini)

### Apa yang terjadi?
Gambar dikirim ke **model AI Gemini** untuk dianalisis. AI akan mengenali makanan dan menghitung kandungan gizinya.

### 📁 File: `lib/screens/scan_food_screen.dart` — Fungsi analisis
```dart
// Baris 209-250 — Fungsi analisis gambar
Future<void> _analyzeImage() async {
  if (_capturedImage == null) return;

  setState(() {
    _isAnalyzing = true;
    _hasError = false;
  });

  try {
    // Kirim gambar ke AI
    final result = await FoodAnalyzerService.analyzeFoodImage(_capturedImage!);

    setState(() {
      _scanResult = result;
      _isAnalyzing = false;
      _showResult = true;
    });
  } catch (e) {
    setState(() {
      _isAnalyzing = false;
      _hasError = true;
      _errorMessage = 'Gagal menganalisis: $e';
    });
  }
}
```

### 📁 File: `lib/services/food_analyzer_service.dart` — Service utama AI
```dart
// Baris 6-12 — Konfigurasi server AI
class FoodAnalyzerService {
  static const String _apiUrl = 'http://IP_KOMPUTER:20128/v1/chat/completions';
  static const String _model = 'ag/gemini-3.8-flash-high';
  static const String _apiKey = 'ISI_API_KEY (lihat lib/config/api_config.dart)';
```

### 📁 File: `lib/services/food_analyzer_service.dart` — Encode gambar ke base64
```dart
// Baris 14-18 — Baca gambar & ubah ke base64
static Future<Map<String, dynamic>> analyzeFoodImage(File imageFile) async {
  final bytes = await imageFile.readAsBytes();   // baca file gambar
  final base64Image = base64Encode(bytes);        // ubah ke base64
  // ...
}
```

### Konsep: Base64 Encoding
Gambar (file JPG/PNG) tidak bisa dikirim langsung via HTTP. Maka diubah ke **base64** (teks yang merepresentasikan gambar):

> **Base64** mengubah data biner (gambar) menjadi string teks.
> Contoh: `"data:image/jpeg;base64,/9j/4AAQSkZJRg..."` 

### 📁 File: `lib/services/food_analyzer_service.dart` — Payload API
```dart
// Baris 20-73 — Buat payload untuk dikirim ke AI
final payload = {
  'model': _model,
  'max_tokens': 2000,
  'stream': false,  // ← response non-streaming
  'messages': [
    {
      'role': 'user',
      'content': [
        {
          'type': 'text',
          'text': 'Anda adalah seorang ahli nutrisi. Analisis gambar makanan ini...',
        },
        {
          'type': 'image_url',
          'image_url': {
            'url': 'data:image/jpeg;base64,$base64Image',
          }
        }
      ]
    }
  ]
};
```

### 📁 File: `lib/services/food_analyzer_service.dart` — Kirim HTTP request
```dart
// Baris 75-88 — Kirim request ke server
final headers = <String, String>{
  'Content-Type': 'application/json',
};

if (_apiKey.isNotEmpty) {
  headers['Authorization'] = 'Bearer $_apiKey';
}

final response = await http.post(
  Uri.parse(_apiUrl),
  headers: headers,
  body: jsonEncode(payload),
);
```

### Konsep: API (Application Programming Interface)
Aplikasi berkomunikasi dengan server AI menggunakan **HTTP request**:

> **Kenapa pakai IP `IP_KOMPUTER` bukan `localhost`?**
> - Komputer/server: `localhost` = dirinya sendiri ✅
> - HP Android: `localhost` = HP itu sendiri ❌ (bukan komputer!)
> - Maka dari HP, akses pakai IP komputer: `IP_KOMPUTER:20128`

### Konsep: OpenAI-Compatible API
Server kita menggunakan format yang sama dengan OpenAI API — `POST /v1/chat/completions` dengan model, messages, dan stream setting.

### Kenapa `stream: false`?
- `stream: true` = response dikirim bertahap (SSE - Server-Sent Events)
- `stream: false` = response dikirim sekaligus (lebih mudah di-handle)
- Kita pakai `false` supaya tidak perlu handle streaming

---

## 📊 Langkah 6: Parse Response AI

### Apa yang terjadi?
AI mengembalikan **JSON** berisi data makanan. Kita perlu membaca dan menampilkannya.

### 📁 File: `lib/services/food_analyzer_service.dart` — Parse JSON response
```dart
// Baris 90-108 — Baca & parse response dari AI
if (response.statusCode == 200) {
  final data = jsonDecode(response.body);
  final content = data['choices'][0]['message']['content'];

  // AI kadang bungkus JSON dalam markdown code block
  // Contoh: ```json\n{...}\n```
  String jsonStr = content;
  if (content.contains('```json')) {
    jsonStr = content.split('```json')[1].split('```')[0].trim();
  } else if (content.contains('```')) {
    jsonStr = content.split('```')[1].split('```')[0].trim();
  }

  // Parse JSON
  final result = jsonDecode(jsonStr);
  return result;
} else {
  throw Exception('Gagal: ${response.statusCode}');
}
```

### Struktur Response AI:
```json
{
  "food_name": "Nasi Goreng",
  "confidence": 0.95,
  "nutrition": {
    "calories": 544,
    "protein": 22,
    "carbohydrates": 68,
    "fat": 18,
    "fiber": 3.2,
    "sugar": 8,
    "sodium": 1200
  }
}
```

### Konsep: JSON Parsing
```dart
final data = jsonDecode(response.body);  // string → Map
final content = data['choices'][0]['message']['content'];  // akses nested key
```

---

## 🎯 Langkah 7: Menampilkan Hasil

### 📁 File: `lib/screens/scan_food_screen.dart` — Overlay hasil (di halaman scan)
```dart
// Baris 252-330 — Overlay hasil scan
Widget _buildResultOverlay() {
  final foodName = _scanResult?['food_name'] ?? 'Tidak Diketahui';
  final confidence = _scanResult?['confidence'] ?? 0;
  final nutrition = _scanResult?['nutrition'] ?? {};

  return Positioned(
    bottom: 0,
    left: 0,
    right: 0,
    child: Container(
      // Card putih dengan informasi:
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Nama makanan
          Text(foodName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),

          // Ringkasan gizi
          _buildNutritionSummary(nutrition),

          // Tombol aksi
          Row(
            children: [
              // Tombol Scan Lagi → reset
              Expanded(
                child: OutlinedButton(
                  onPressed: _resetScan,
                  child: const Text('Scan Lagi'),
                ),
              ),
              const SizedBox(width: 12),
              // Tombol Lihat Detail → navigasi ke detail screen
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => DetailScanScreen(
                        imageFile: _capturedImage,
                        foodName: foodName,
                        nutrition: Map<String, dynamic>.from(nutrition),
                        confidence: confidence?.toDouble(),
                      )),
                    );
                  },
                  child: const Text('Lihat Detail'),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
```

### 📁 File: `lib/screens/detail_scan_screen.dart` — Constructor (parameter masuk)
```dart
// Baris 5-17 — Parameter yang diterima dari scan screen
class DetailScanScreen extends StatelessWidget {
  final File? imageFile;               // foto makanan
  final String? foodName;              // nama makanan dari AI
  final Map<String, dynamic>? nutrition; // data nutrisi
  final double? confidence;            // skor kepercayaan AI

  const DetailScanScreen({
    super.key,
    this.imageFile,
    this.foodName,
    this.nutrition,
    this.confidence,
  });
```

### 📁 File: `lib/screens/detail_scan_screen.dart` — Tampilkan foto yang di-scan
```dart
// Baris 60-91 — Header: tampilkan gambar dari kamera/galeri
child: imageFile != null
    ? ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
        child: Image.file(
          imageFile!,         // ← foto asli dari kamera/galeri
          fit: BoxFit.cover,
          width: double.infinity,
          height: 300,
        ),
      )
    : Center(
        child: Container(
          padding: const EdgeInsets.all(40),
          // ... placeholder jika tidak ada gambar
          child: const Text('🍳', style: TextStyle(fontSize: 80)),
        ),
      ),
```

### 📁 File: `lib/screens/detail_scan_screen.dart` — Tampilkan data nutrisi
```dart
// Baris 126-173 — Card ringkasan gizi dengan gradient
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
```

```dart
// Baris 208-214 — Progress bar per nutrient (vs AKG harian)
_buildNutritionRow('Kalori', '$calories kcal', calories.toDouble(), 2000, AppTheme.danger),
_buildNutritionRow('Protein', '${protein}g', protein.toDouble(), 60, AppTheme.accent),
_buildNutritionRow('Karbohidrat', '${carbs}g', carbs.toDouble(), 250, AppTheme.warning),
_buildNutritionRow('Lemak', '${fat}g', fat.toDouble(), 65, AppTheme.primary),
_buildNutritionRow('Serat', '${fiber}g', fiber.toDouble(), 30, AppTheme.accent),
_buildNutritionRow('Gula', '${sugar}g', sugar.toDouble(), 50, AppTheme.warning),
_buildNutritionRow('Sodium', '${sodium}mg', sodium.toDouble(), 2300, AppTheme.danger),
```

### Tampilan Detail:
```
┌─────────────────────────────┐
│  [Foto Makanan dari HP]     │  ← Image.file() — baris 65
│                             │
├─────────────────────────────┤
│  Nasi Goreng Spesial        │  ← foodName — baris 134
│  Confidence: 95%            │  ← confidence × 100 — baris 163
│                             │
│  🔥 544  💪 22g  🍞 68g  🧈 18g  │  ← ringkasan — baris 186
│                             │
│  Detail Nutrisi:            │
│  Kalori  ████████░░  544/2000 │  ← progress bar — baris 208
│  Protein ███░░░░░░░  22/60   │
│  Karbo   ████████░░  68/250  │
│  ...                         │
│                             │
│  [Tambah ke Log Makan]      │  ← baris 218
└─────────────────────────────┘
```

---

## 📁 Struktur File Lengkap

```
lib/
├── main.dart                              ← Entry point + navigasi
│   ├── MainNavigation (StatefulWidget)    → navbar 5 item
│   │   ├── _currentIndex                  → index halaman aktif
│   │   ├── _screens[]                     → daftar halaman
│   │   ├── _buildNavItem()                → tombol navbar biasa
│   │   └── _buildScanButton()             → tombol scan (lingkaran hijau)
│   └── SystemChrome.setSystemUIOverlayStyle() → setting status bar
│
├── screens/
│   ├── scan_food_screen.dart              ← Halaman scan utama
│   │   ├── _controller (CameraController?)→ objek kamera
│   │   ├── _isCameraInitialized (bool)    → status kamera siap
│   │   ├── _isScanning (bool)             → status ambil foto
│   │   ├── _isAnalyzing (bool)            → status analisis AI
│   │   ├── _showResult (bool)             → status tampilkan hasil
│   │   ├── _hasError (bool)               → status error
│   │   ├── _capturedImage (File?)         → file gambar
│   │   ├── _scanResult (Map?)             → hasil dari AI
│   │   ├── _initCamera()                  → inisialisasi kamera
│   │   ├── _captureImage()                → ambil foto dari kamera
│   │   ├── _pickFromGallery()             → pilih dari galeri
│   │   ├── _analyzeImage()                → kirim ke AI
│   │   ├── _resetScan()                   → reset semua state
│   │   ├── _buildCameraPreview()          → tampilkan preview
│   │   ├── _buildBottomControls()         → tombol bawah
│   │   ├── _buildCaptureButton()          → tombol capture besar
│   │   ├── _buildScanningOverlay()        → overlay "sedang scan"
│   │   ├── _buildErrorOverlay()           → overlay error
│   │   └── _buildResultOverlay()          → overlay hasil scan
│   │
│   └── detail_scan_screen.dart            ← Detail nutrisi
│       ├── imageFile (File?)              → foto makanan
│       ├── foodName (String?)             → nama dari AI
│       ├── nutrition (Map?)               → data gizi
│       ├── confidence (double?)           → skor AI
│       ├── _buildCalorieStat()            → stat kalori
│       ├── _buildDivider()                → garis pemisah
│       └── _buildNutritionRow()           → progress bar nutrisi
│
├── services/
│   └── food_analyzer_service.dart         ← Service komunikasi AI
│       ├── _apiUrl (String)               → endpoint server
│       ├── _model (String)                → nama model AI
│       ├── _apiKey (String)               → kunci API
│       └── analyzeFoodImage(File)         → fungsi utama kirim gambar
│
└── utils/
    └── theme.dart                         ← Warna & tema aplikasi
        ├── primary (Color)                → hijau utama
        ├── primaryGradient (LinearGradient) → gradient hijau
        ├── danger (Color)                 → merah
        ├── warning (Color)                → kuning
        ├── accent (Color)                 → biru
        └── navGray (Color)                → abu-abu navbar
```

---

## 📦 Package yang Digunakan

| Package | Versi | Fungsi | Lokasi di pubspec.yaml |
|---------|-------|--------|------------------------|
| `camera` | ^0.10.5+7 | Akses kamera HP | baris 28 |
| `image_picker` | ^1.0.4 | Pilih gambar dari galeri | baris 29 |
| `permission_handler` | ^10.4.3 | Minta izin akses | baris 30 |
| `http` | ^1.1.0 | Kirim HTTP request | baris 31 |
| `flutter_svg` | ^2.0.9 | Render SVG | baris 32 |
| `google_fonts` | ^6.1.0 | Font Poppins | baris 33 |
| `path_provider` | ^2.1.1 | Akses path file | baris 34 |

---

## 🔐 Permissions (Izin)

### 📁 File: `android/app/src/main/AndroidManifest.xml`
```xml
<!-- Baris 3-4 -->
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.PHOTO_LIBRARY" />
```

### 📁 File: `ios/Runner/Info.plist`
```xml
<!-- Baris 11-14 -->
<key>NSCameraUsageDescription</key>
<string>Aplikasi membutuhkan akses kamera untuk memindai makanan</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Aplikasi membutuhkan akses galeri untuk memilih gambar makanan</string>
```

> **Tanpa permission = fitur tidak jalan.** User akan melihat error atau placeholder.

---

## 🔧 Konfigurasi AI

### 📁 File: `lib/services/food_analyzer_service.dart`

| Konfigurasi | Lokasi Baris | Nilai |
|-------------|-------------|-------|
| Endpoint (URL) | baris 8 | `http://IP_KOMPUTER:20128/v1/chat/completions` |
| Model | baris 9 | `ag/gemini-3.8-flash-high` |
| API Key | baris 11 | `ISI_API_KEY (lihat lib/config/api_config.dart)` |
| Stream | baris 24 | `false` |

> **Kenapa pakai IP `IP_KOMPUTER` bukan `localhost`?**
> - Komputer: `localhost` = dirinya sendiri ✅
> - HP Android: `localhost` = HP itu sendiri ❌
> - Maka dari HP, akses pakai IP komputer

---

## ⚠️ Troubleshooting (Masalah Umum)

### 1. "Connection Refused" / Tidak bisa koneksi
**File cek:** `lib/services/food_analyzer_service.dart` baris 8
**Solusi:**
- Pastikan HP dan komputer **satu jaringan WiFi**
- Cek IP komputer: `ipconfig` (Windows) / `ifconfig` (Mac/Linux)
- Ganti `localhost` → IP komputer

### 2. "401 API key required"
**File cek:** `lib/services/food_analyzer_service.dart` baris 11
**Solusi:** Pastikan API key tidak kosong

### 3. "Model not found"
**File cek:** `lib/services/food_analyzer_service.dart` baris 9
**Solusi:** Pastikan pakai prefix `ag/` → `ag/gemini-3.8-flash-high`

### 4. "503 Service Unavailable" / Timeout
**File cek:** `lib/services/food_analyzer_service.dart` baris 24
**Solusi:** Pastikan `'stream': false` di payload

### 5. Kamera tidak muncul
**File cek:** `lib/screens/scan_food_screen.dart` baris 25-52
**Solusi:**
- Cek izin kamera di Settings > Apps > Scan Makanan > Permissions
- Jika pakai emulator, kamera tidak tersedia → akan muncul placeholder

### 6. Foto tidak muncul di detail screen
**File cek:** `lib/screens/scan_food_screen.dart` baris 252-330
**Solusi:** Pastikan `_capturedImage` tidak null sebelum navigasi

---

## 🧪 Cara Testing

### 1. Pakai Device Fisik (Rekomendasi)
```bash
# Build APK debug
flutter build apk --debug

# Install ke HP
flutter install
```

### 2. Pakai Emulator
```bash
# Jalankan emulator
flutter emulators --launch Pixel_6

# Jalankan app
flutter run
```
> **Catatan:** Emulator punya akses kamera terbatas. Untuk testing scan, pakai device fisik.

### 3. Testing API tanpa Kamera
Bisa pakai `curl` untuk test endpoint AI langsung:
```bash
curl -X POST http://IP_KOMPUTER:20128/v1/chat/completions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer ISI_API_KEY (lihat lib/config/api_config.dart)" \
  -d '{
    "model": "ag/gemini-3.8-flash-high",
    "messages": [{"role": "user", "content": "Halo"}],
    "stream": false
  }'
```

---

## 📚 Istilah Teknis

| Istilah | Penjelasan |
|---------|------------|
| **StatefulWidget** | Widget Flutter yang bisa berubah state-nya (ada data dinamis) |
| **CameraController** | Class Flutter untuk mengontrol kamera (preview, capture) |
| **Base64** | Format encoding data biner (gambar) menjadi teks |
| **API** | Application Programming Interface — cara program berkomunikasi |
| **HTTP Request** | Permintaan data dari client ke server via web |
| **JSON** | JavaScript Object Notation — format data populer untuk API |
| **SSE** | Server-Sent Events — streaming data dari server ke client |
| **Nullable** | Tipe data yang bisa bernilai null (kosong) |
| **Stack** | Widget Flutter untuk menumpuk layer (seperti Photoshop layers) |

---

## ✅ Status Implementasi

- [x] Kamera nyata terintegrasi (package `camera`) — `scan_food_screen.dart`
- [x] Upload gambar dari galeri (`image_picker`) — `scan_food_screen.dart`
- [x] Analisis AI via Gemini (`ag/gemini-3.8-flash-high`) — `food_analyzer_service.dart`
- [x] Kamera langsung tampil di scan screen UI — `scan_food_screen.dart`
- [x] Hasil scan menampilkan gambar yang di-scan di detail screen — `detail_scan_screen.dart`
- [x] Data nutrisi real-time dari response AI — `food_analyzer_service.dart`
- [x] Navbar hanya 1 (tidak duplikat) — `main.dart`
- [x] Navbar tidak ketutup tombol system navigation — `main.dart`
- [ ] Riwayat scan makanan
- [ ] Simpan ke database lokal
- [ ] Real-time food detection

---

> 📝 **Dokumentasi ini dibuat untuk pembelajaran.**
> Setiap langkah dilengkapi dengan **lokasi file & baris kode** agar mudah diikuti.
> Jika ada pertanyaan atau masukan, silakan hubungi developer.
