import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

/// Chat AI Screen — "Ai Asisstant"
/// Desain 1:1 dari autohtml-project (4)/index.html + style.css
/// Referensi ukuran: lebar design 404px, tinggi 874px
class ChatAiScreen extends StatefulWidget {
  const ChatAiScreen({super.key});

  @override
  State<ChatAiScreen> createState() => _ChatAiScreenState();
}

class _ChatAiScreenState extends State<ChatAiScreen> {
  // ── Warna dari sttyle.css ──
  static const Color _titleBlack = Color(0xFF000000);
  static const Color _userBubble = Color(0xFFA4FBD4); // rectangle-70
  static const Color _aiBubble = Color(0xFF4CE09E); // rectangle-69
  static const Color _inputBgTop = Color(0xFFD9D9D9); // gradient atas
  static const Color _popGreen = Color(0xFF359168); // topik populer
  static const Color _chipBg = Colors.white;

  final TextEditingController _controller = TextEditingController();
  final List<Map<String, dynamic>> _messages = [
    {
      'isUser': false,
      'text':
          'Halo!\nAku Bite, asisten pintarmu.\nTentu masih boleh! kamu\nmasih punya 450 kcal tersisa\nhari ini. Ayam panggang\n150g adalah pilihan yang baik.',
    },
    {
      'isUser': true,
      'text': 'Saya sudah makan nasi goreng, apakah masih boleh makan ayam ?',
    },
  ];

  final List<String> _popularTopics = ['Tips diet pemula', 'Rekomendasi camilan diet'];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add({'isUser': true, 'text': text});
      _controller.clear();
    });
    // Simulasi balasan AI
    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      setState(() {
        _messages.add({
          'isUser': false,
          'text': 'Terima kasih atas pertanyaannya! Aku sedang menganalisis... 😊',
        });
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final scale = screenWidth / 404.0;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 23 * scale),

            // ── Judul "Ai Asisstant" ──
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 40 * scale),
              child: Row(
                children: [
                  SvgPicture.asset(
                    'assets/chat/icon0.svg',
                    width: 11.1 * scale,
                    height: 11.1 * scale,
                  ),
                  SizedBox(width: 6 * scale),
                  Text(
                    'Ai Asisstant',
                    style: GoogleFonts.poppins(
                      fontSize: 24 * scale,
                      fontWeight: FontWeight.w800,
                      color: _titleBlack,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 18 * scale),

            // ── Chat messages ──
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 34 * scale),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  final isUser = msg['isUser'] as bool;
                  return Padding(
                    padding: EdgeInsets.only(bottom: 12 * scale),
                    child: Align(
                      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth: isUser ? 244 * scale : 206.79 * scale,
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: 11 * scale,
                          vertical: 9 * scale,
                        ),
                        decoration: BoxDecoration(
                          color: isUser ? _userBubble : _aiBubble,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          msg['text'] as String,
                          style: GoogleFonts.poppins(
                            fontSize: 11 * scale,
                            fontWeight: FontWeight.w600,
                            color: _titleBlack,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // ── Topik Populer ──
            Padding(
              padding: EdgeInsets.only(left: 29 * scale, top: 12 * scale),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Topik Populer',
                  style: GoogleFonts.poppins(
                    fontSize: 12 * scale,
                    fontWeight: FontWeight.w600,
                    color: _popGreen,
                  ),
                ),
              ),
            ),
            SizedBox(height: 8 * scale),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 37 * scale),
              child: Row(
                children: [
                  for (int i = 0; i < _popularTopics.length; i++) ...[
                    _buildChip(_popularTopics[i], scale),
                    if (i < _popularTopics.length - 1) SizedBox(width: 12 * scale),
                  ],
                ],
              ),
            ),
            SizedBox(height: 12 * scale),

            // ── Input bar ──
            Padding(
              padding: EdgeInsets.only(left: 24 * scale, right: 24 * scale, bottom: 44 * scale),
              child: Row(
                children: [
                  // Tombol kiri (icon)
                  _buildRoundButton(
                    scale,
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [_inputBgTop, Color(0xFF737373)],
                    ),
                    child: SvgPicture.asset(
                      'assets/chat/icon0.svg',
                      width: 18 * scale,
                      height: 18 * scale,
                    ),
                    onTap: () {},
                  ),
                  SizedBox(width: 12 * scale),

                  // Input field
                  Expanded(
                    child: Container(
                      height: 43 * scale,
                      padding: EdgeInsets.only(left: 17 * scale, right: 12 * scale),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFFD9D9D9), Color(0xFF737373)],
                        ),
                        borderRadius: BorderRadius.circular(30.78),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x40000000),
                            blurRadius: 4.93,
                            offset: Offset(0, 4.93),
                          ),
                          BoxShadow(
                            color: Color(0x40000000),
                            blurRadius: 4,
                            offset: Offset(0, -4),
                            spreadRadius: -4,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              onSubmitted: (_) => _send(),
                              style: GoogleFonts.poppins(
                                fontSize: 12 * scale,
                                fontWeight: FontWeight.w600,
                                color: _titleBlack,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Ketik Pesan...',
                                hintStyle: GoogleFonts.poppins(
                                  fontSize: 12 * scale,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0x85359168),
                                ),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(vertical: 12 * scale),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: 12 * scale),

                  // Tombol send
                  _buildRoundButton(
                    scale,
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF0B0B0B), Color(0xFF0B0B0B)],
                    ),
                    child: SvgPicture.asset(
                      'assets/chat/send0.svg',
                      width: 24 * scale,
                      height: 24 * scale,
                    ),
                    onTap: _send,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChip(String label, double scale) {
    return GestureDetector(
      onTap: () {
        _controller.text = label;
        _send();
      },
      child: Container(
        height: 33 * scale,
        padding: EdgeInsets.symmetric(horizontal: 12 * scale),
        decoration: BoxDecoration(
          color: _chipBg,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Color(0x2B000000),
              blurRadius: 4,
              offset: Offset(0, 4),
            ),
            BoxShadow(
              color: Color(0x24000000),
              blurRadius: 4,
              offset: Offset(0, -4),
              spreadRadius: -4,
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12 * scale,
            fontWeight: FontWeight.w600,
            color: _popGreen,
          ),
        ),
      ),
    );
  }

  Widget _buildRoundButton(
    double scale, {
    required Gradient gradient,
    required Widget child,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46 * scale,
        height: 43 * scale,
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(30.78),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40000000),
              blurRadius: 4.93,
              offset: Offset(0, 4.93),
            ),
            BoxShadow(
              color: Color(0x40000000),
              blurRadius: 4,
              offset: Offset(0, -4),
              spreadRadius: -4,
            ),
          ],
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}
