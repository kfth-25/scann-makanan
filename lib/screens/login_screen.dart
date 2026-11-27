import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import 'register_screen.dart';

/// Login Screen
/// Desain 1:1 dari autohtml-project (3)/index.html + style.css
/// Referensi ukuran: lebar design 404px, tinggi 874px
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isPasswordVisible = false;

  // ── Warna dari sttyle.css ──
  static const Color _titleBlack = Color(0xFF000000);
  static const Color _greenButton = Color(0xFF359168); // rectangle-67
  static const Color _inputBgTop = Color(0xFFD9D9D9); // gradient atas
  static const Color _inputBgBottom = Color(0xFF737373); // gradient bawah

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan isi username dan password')),
      );
      return;
    }

    try {
      final success = await AuthService.instance.login(username, password);
      if (success) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const MainNavigation()),
          (route) => false,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Username atau password salah')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login gagal: \${e.toString()}')),
      );
    }
  }

  void _socialLogin() {
    // Login dengan kredensial default
    _usernameController.text = 'user';
    _passwordController.text = '1234567';
    _login();
  }

  void _showRegisterDialog() {
    showDialog(
      context: context,
      builder: (context) => const RegisterScreen(),
    );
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

            // ── Title "Selamat Datang!" ──
            Text(
              'Selamat Datang!',
              style: GoogleFonts.poppins(
                fontSize: 20 * scale,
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
            SizedBox(height: 20 * scale),

            // ── "Masuk" Button ──
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24 * scale),
              child: GestureDetector(
                onTap: _login,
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
                      'Masuk',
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
            SizedBox(height: 15 * scale),

            // ── Social Login Buttons ──
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24 * scale),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: _socialLogin,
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
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SvgPicture.asset(
                              'assets/login/google2.svg',
                              width: 20 * scale,
                              height: 20 * scale,
                            ),
                            SizedBox(width: 10 * scale),
                            Text(
                              'Google',
                              style: GoogleFonts.poppins(
                                fontSize: 12 * scale,
                                fontWeight: FontWeight.w600,
                                color: _titleBlack,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12 * scale),
                  Expanded(
                    child: GestureDetector(
                      onTap: _socialLogin,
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
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SvgPicture.asset(
                              'assets/login/apple2.svg',
                              width: 20 * scale,
                              height: 20 * scale,
                            ),
                            SizedBox(width: 10 * scale),
                            Text(
                              'Apple',
                              style: GoogleFonts.poppins(
                                fontSize: 12 * scale,
                                fontWeight: FontWeight.w600,
                                color: _titleBlack,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20 * scale),

            // ── "Daftar" Link ──
            GestureDetector(
              onTap: _showRegisterDialog,
              child: Text(
                'Daftar',
                style: GoogleFonts.poppins(
                  fontSize: 14 * scale,
                  fontWeight: FontWeight.w600,
                  color: _greenButton,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}