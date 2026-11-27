import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

/// Register Screen
/// Desain 1:1 dari autohtml-project (3)/index.html + style.css
/// Referensi ukuran: lebar design 404px, tinggi 874px
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  // ── Warna dari sttyle.css ──
  static const Color _titleBlack = Color(0xFF000000);
  static const Color _greenButton = Color(0xFF359168); // rectangle-67
  static const Color _inputBgTop = Color(0xFFD9D9D9); // gradient atas
  static const Color _inputBgBottom = Color(0xFF737373); // gradient bawah

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _register() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (username.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan isi semua field')),
      );
      return;
    }

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password dan konfirmasi password tidak cocok')),
      );
      return;
    }

    try {
      final success = await AuthService.instance.register(username, password);
      if (success) {
        Navigator.of(context).pop(); // Tutup dialog register
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registrasi berhasil! Silakan login')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registrasi gagal, username mungkin sudah digunakan')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Registrasi gagal: \${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final scale = screenWidth / 404.0;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back, color: _titleBlack),
        ),
        title: Text(
          'Daftar',
          style: GoogleFonts.poppins(
            fontSize: 20 * scale,
            fontWeight: FontWeight.w800,
            color: _titleBlack,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 28 * scale),

            // ── Hero Image ──
            Center(
              child: Container(
                width: 220 * scale,
                height: 211 * scale,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/login/image-30.png'),
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            SizedBox(height: 34 * scale),

            // ── Title "Buat Akun Baru" ──
            Text(
              'Buat Akun Baru',
              style: GoogleFonts.poppins(
                fontSize: 16 * scale,
                fontWeight: FontWeight.w800,
                color: _titleBlack,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 17 * scale),

            // ── Username Input ──
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24 * scale),
              child: Container(
                height: 45 * scale,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [_inputBgTop, _inputBgBottom],
                  ),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x40000000),
                      blurRadius: 4.93,
                      offset: Offset(0, 4.93),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _usernameController,
                  style: GoogleFonts.poppins(
                    fontSize: 16 * scale,
                    fontWeight: FontWeight.w600,
                    color: _titleBlack,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Username',
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 16 * scale,
                      fontWeight: FontWeight.w600,
                      color: Color(0x85359168),
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 24 * scale,
                      vertical: 12 * scale,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 12 * scale),

            // ── Password Input ──
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24 * scale),
              child: Container(
                height: 45 * scale,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [_inputBgTop, _inputBgBottom],
                  ),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x40000000),
                      blurRadius: 4.93,
                      offset: Offset(0, 4.93),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _passwordController,
                  obscureText: !_isPasswordVisible,
                  style: GoogleFonts.poppins(
                    fontSize: 16 * scale,
                    fontWeight: FontWeight.w600,
                    color: _titleBlack,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Password',
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 16 * scale,
                      fontWeight: FontWeight.w600,
                      color: Color(0x85359168),
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 24 * scale,
                      vertical: 12 * scale,
                    ),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _isPasswordVisible = !_isPasswordVisible;
                        });
                      },
                      icon: Icon(
                        _isPasswordVisible ? Icons.visibility_off : Icons.visibility,
                        color: _titleBlack,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 12 * scale),

            // ── Confirm Password Input ──
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24 * scale),
              child: Container(
                height: 45 * scale,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [_inputBgTop, _inputBgBottom],
                  ),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x40000000),
                      blurRadius: 4.93,
                      offset: Offset(0, 4.93),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _confirmPasswordController,
                  obscureText: !_isConfirmPasswordVisible,
                  style: GoogleFonts.poppins(
                    fontSize: 16 * scale,
                    fontWeight: FontWeight.w600,
                    color: _titleBlack,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Konfirmasi Password',
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 16 * scale,
                      fontWeight: FontWeight.w600,
                      color: Color(0x85359168),
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 24 * scale,
                      vertical: 12 * scale,
                    ),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                        });
                      },
                      icon: Icon(
                        _isConfirmPasswordVisible ? Icons.visibility_off : Icons.visibility,
                        color: _titleBlack,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 20 * scale),

            // ── "Daftar" Button ──
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24 * scale),
              child: GestureDetector(
                onTap: _register,
                child: Container(
                  height: 50 * scale,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [_greenButton, Color(0xFF2E7A)],
                    ),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x40000000),
                        blurRadius: 4.93,
                        offset: Offset(0, 4.93),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      'Daftar',
                      style: GoogleFonts.poppins(
                        fontSize: 16 * scale,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}