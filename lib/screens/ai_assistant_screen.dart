import 'package:flutter/material.dart';
import '../utils/theme.dart';
import 'chat_ai_screen.dart';
import 'chat_ai_screen.dart';
import 'chat_ai_screen.dart';
import 'chat_ai_screen.dart';
import 'chat_ai_screen.dart';
import 'chat_ai_screen.dart';
import 'chat_ai_screen.dart';
import 'chat_ai_screen.dart';
import 'chat_ai_screen.dart';
import 'chat_ai_screen.dart';
import 'chat_ai_screen.dart';
import 'chat_ai_screen.dart';
import 'chat_ai_screen.dart';
import 'chat_ai_screen.dart';
import 'chat_ai_screen.dart';
import 'chat_ai_screen.dart';
import 'chat_ai_screen.dart';
import 'chat_ai_screen.dart';
import 'chat_ai_screen.dart';
import 'chat_ai_screen.dart';
import 'chat_ai_screen.dart';
import 'chat_ai_screen.dart';
import 'chat_ai_screen.dart';
import 'chat_ai_screen.dart';
import 'chat_ai_screen.dart';
import 'chat_ai_screen.dart';
import 'chat_ai_screen.dart';
import 'chat_ai_screen.dart';
import 'chat_ai_screen.dart';
import 'chat_ai_screen.dart';
import 'chat_ai_screen.dart';
import 'chat_ai_screen.dart';

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<Map<String, dynamic>> _messages = [
    {
      'isUser': false,
      'message': 'Halo! Saya adalah AI Asisten Nutrisi. Ada yang bisa saya bantu tentang makanan dan nutrisi? 🍎',
      'time': '09:00',
    },
  ];

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;

    setState(() {
      _messages.add({
        'isUser': true,
        'message': _messageController.text,
        'time': TimeOfDay.now().format(context),
      });
    });

    final userMessage = _messageController.text;
    _messageController.clear();

    // Simulasi AI response
    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        _messages.add({
          'isUser': false,
          'message': _generateAIResponse(userMessage),
          'time': TimeOfDay.now().format(context),
        });
      });
    });
  }

  String _generateAIResponse(String message) {
    if (message.toLowerCase().contains('kalori') || message.toLowerCase().contains('kcal')) {
      return 'Untuk mengetahui kalori makanan, Anda bisa menggunakan fitur Scan Makanan dengan mengarahkan kamera ke makanan. Atau bisa juga mencari makanan secara manual di menu Cari.';
    } else if (message.toLowerCase().contains('protein')) {
      return 'Sumber protein baik antara lain: ayam, ikan, telur, tahu, tempe, dan kacang-kacangan. Rekomendasi asupan protein harian untuk orang dewasa adalah 0.8g per kg berat badan.';
    } else if (message.toLowerCase().contains('diet') || message.toLowerCase().contains('kurus')) {
      return 'Untuk program penurunan berat badan, disarankan: 1) Konsumsi kalori lebih sedikit dari kebutuhan, 2) Tingkatkan asupan protein, 3) Perbanyak sayur dan buah, 4) Rutin berolahraga. Gunakan fitur Meal Recommendation untuk saran makanan harian.';
    } else if (message.toLowerCase().contains('sayur') || message.toLowerCase().contains('buah')) {
      return 'Sayur dan buah sangat baik untuk kesehatan! Beberapa pilihan: Bayam (23 kcal), Brokoli (35 kcal), Pisang (89 kcal), Apel (52 kcal). Disarankan minimal 5 porsi sayur dan buah per hari.';
    } else {
      return 'Terima kasih atas pertanyaannya! Saya bisa membantu Anda dengan informasi tentang: kalori makanan, kandungan nutrisi, saran diet, dan rekomendasi makanan sehat. Silakan tanyakan lebih spesifik!';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgWhite,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.smart_toy_rounded, color: AppTheme.primary, size: 20),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Asisten',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Online',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_vert_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          // Messages
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return _buildMessageBubble(message);
              },
            ),
          ),

          // Quick actions
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildQuickAction('Berapa kalori nasi?'),
                  const SizedBox(width: 8),
                  _buildQuickAction('Makanan tinggi protein'),
                  const SizedBox(width: 8),
                  _buildQuickAction('Tips diet sehat'),
                ],
              ),
            ),
          ),

          // Input
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: TextField(
                      controller: _messageController,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: InputDecoration(
                        hintText: 'Tanya tentang makanan...',
                        hintStyle: TextStyle(color: AppTheme.textSecondary),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        suffixIcon: IconButton(
                          onPressed: () {},
                          icon: Icon(Icons.attach_file_rounded, color: AppTheme.textSecondary),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: _sendMessage,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.send_rounded, color: Colors.white, size: 24),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(Map<String, dynamic> message) {
    final isUser = message['isUser'];
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.smart_toy_rounded, color: AppTheme.primary, size: 20),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isUser ? AppTheme.primary : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isUser ? 16 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message['message'],
                    style: TextStyle(
                      color: isUser ? Colors.white : AppTheme.textPrimary,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message['time'],
                    style: TextStyle(
                      color: isUser ? Colors.white70 : AppTheme.textSecondary,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.person_rounded, color: AppTheme.primary, size: 20),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQuickAction(String text) {
    return GestureDetector(
      onTap: () {
        if (text == 'Chat AI') {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const ChatAiScreen()),
          );
          return;
        }
        _messageController.text = text;
        _sendMessage();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: AppTheme.primary,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

}
