import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

/// Service untuk menganalisis gambar makanan menggunakan model Gemini
class FoodAnalyzerService {
  // Endpoint, model & API key dari config lokal (lihat lib/config/api_config.example.dart)
  static const String _apiUrl = ApiConfig.apiUrl;
  static const String _model = ApiConfig.model;
  static const String _apiKey = ApiConfig.apiKey;

  /// Mengirim gambar ke Gemini untuk deteksi makanan dan analisis gizi
  static Future<Map<String, dynamic>> analyzeFoodImage(File imageFile) async {
    try {
      // Membaca gambar sebagai base64
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);

      // Payload untuk OpenAI-compatible API
      final payload = {
        'model': _model,
        'max_tokens': 2000,
        'stream': false,
        'messages': [
          {
            'role': 'user',
            'content': [
              {
                'type': 'text',
                'text': '''
Anda adalah seorang ahli nutrisi. Analisis gambar makanan ini dengan sangat cermat.

Tolong identifikasi:
1. Nama makanan apa yang terlihat
2. Perkiraan kandungan gizi lengkap:
   - Kalori (kcal)
   - Protein (g)
   - Karbohidrat (g)
   - Lemak Total (g)
   - Serat (g)
   - Gula (g)
   - Sodium (mg)

Format jawaban Anda SEHARUSNYA JSON yang valid dengan struktur berikut:
{
  "food_name": "nama makanan",
  "confidence": 0.95,
  "nutrition": {
    "calories": 544,
    "protein": 22,
    "carbohydrates": 68,
    "fat": 18,
    "fiber": 3.2,
    "sugar": 8,
    "sodium": 1200
  },
  "serving_size": "1 porsi",
  "description": "deskripsi singkat"
}

Hanya kirimkan JSON valid, tidak boleh ada teks tambahan di luar JSON.'''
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

      final headers = <String, String>{
        'Content-Type': 'application/json',
      };

      // Tambahkan API key jika ada
      if (_apiKey.isNotEmpty) {
        headers['Authorization'] = 'Bearer $_apiKey';
      }

      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: headers,
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']['content'];

        // Coba parse JSON dari response
        // Kadang AI mengembalikan markdown code block
        String jsonStr = content;
        if (content.contains('```json')) {
          jsonStr = content.split('```json')[1].split('```')[0].trim();
        } else if (content.contains('```')) {
          jsonStr = content.split('```')[1].split('```')[0].trim();
        }

        final result = jsonDecode(jsonStr);
        return result;
      } else {
        throw Exception('Gagal menghubungi model AI: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Error analisis gambar: $e');
    }
  }
}
