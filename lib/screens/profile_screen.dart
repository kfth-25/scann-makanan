import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/theme.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';
import 'chat_ai_screen.dart';

/// Profile Screen
/// Desain 1:1 dari C:\Users\Pongo\Downloads\figma\profil.html + sttyle.css
/// Referensi ukuran: lebar design 404px, tinggi 874px
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // ── Warna dari sttyle.css ──
  static const Color _titleBlack = Color(0xFF000000);
  static const Color _grayText = Color(0xFF8E8484); // label & subtitle
  static const Color _avatarGreen = Color(0xFF359168); // ellipse-52
  static const Color _badgeGray = Color(0xFFB6ADAD); // ellipse-53
  static const Color _logoutRed = Color(0xFFFF0000); // rectangle-52

  @override
  Widget build(BuildContext context) {
    // Skala proporsional terhadap desain asli (404px)
    final screenWidth = MediaQuery.of(context).size.width;
    final scale = screenWidth / 404.0;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 38.5 * scale),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: 23 * scale),

              // ── Judul "Profile" ──
              Center(
                child: Text(
                  'Profile',
                  style: GoogleFonts.poppins(
                    fontSize: 24 * scale,
                    fontWeight: FontWeight.w800,
                    color: _titleBlack,
                  ),
                ),
              ),
              SizedBox(height: 65 * scale),

              // ── Card 1: Info Profil (327×228) ──
              _buildProfileCard(context, scale),
              SizedBox(height: 24 * scale),

              // ── Card 2: Menu (327×414) ──
              _buildMenuCard(context, scale),
              SizedBox(height: 24 * scale),

              // ── Tombol Keluar ──
              _buildLogoutButton(context, scale),
              SizedBox(height: 32 * scale),
            ],
          ),
        ),
      ),
    );
  }

  // ────────────────────────────────────────────
  // CARD 1 — Info profil: avatar, nama, email, statistik
  // ────────────────────────────────────────────
  Widget _buildProfileCard(BuildContext context, double scale) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 13.5 * scale,
        vertical: 23 * scale,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 4,
            offset: Offset(0, -2),
            spreadRadius: -4,
          ),
        ],
      ),
      child: FutureBuilder<String?>(
        future: AuthService.instance.currentUsername(),
        builder: (context, snapshot) {
          final username = snapshot.data ?? 'User';
          return Column(
            children: [
              // Baris: Avatar + Nama/Email
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avatar (ellipse-52) 102.74px hijau
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 102.74 * scale,
                        height: 102.74 * scale,
                        decoration: const BoxDecoration(
                          color: _avatarGreen,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.person_rounded,
                          color: Colors.white,
                          size: 62 * scale,
                        ),
                      ),
                      // Badge edit (ellipse-53) 34px abu
                      Positioned(
                        right: -4 * scale,
                        bottom: -4 * scale,
                        child: Container(
                          width: 34 * scale,
                          height: 34 * scale,
                          decoration: const BoxDecoration(
                            color: _badgeGray,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.edit_rounded,
                            color: Colors.white,
                            size: 16 * scale,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(width: 10 * scale),

                  // Nama + Email
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 26 * scale),
                        Text(
                          username,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 20.14 * scale,
                            fontWeight: FontWeight.w600,
                            color: _titleBlack,
                          ),
                        ),
                        SizedBox(height: 4 * scale),
                        Text(
                          '$username@gmail.com',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 13 * scale,
                            fontWeight: FontWeight.w400,
                            color: _grayText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 24 * scale),

              // Statistik: Usia / Tinggi / Berat
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStat('20', 'Usia', scale),
                  _buildStat('165', 'Tinggi', scale),
                  _buildStat('49', 'Berat', scale),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStat(String value, String label, double scale) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 20.14 * scale,
            fontWeight: FontWeight.w600,
            color: _titleBlack,
          ),
        ),
        SizedBox(height: 2 * scale),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 16.79 * scale,
            fontWeight: FontWeight.w400,
            color: _grayText,
          ),
        ),
      ],
    );
  }

  // ────────────────────────────────────────────
  // CARD 2 — Menu (4 item, masing-masing 301×58)
  // ────────────────────────────────────────────
  Widget _buildMenuCard(BuildContext context, double scale) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 23 * scale),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 4,
            offset: Offset(0, -2),
            spreadRadius: -4,
          ),
        ],
      ),
      child: Column(
        children: [
          _buildMenuItem(
            scale,
            Icons.person_outline_rounded,
            'Edit Profil',
            'Ubah informasi akunmu',
            () {},
          ),
          SizedBox(height: 22 * scale),
          _buildMenuItem(
            scale,
            Icons.shield_outlined,
            'Keamanan Akun',
            'Kelola password dan keamanan',
            () {},
          ),
          SizedBox(height: 22 * scale),
          _buildMenuItem(
            scale,
            Icons.help_outline_rounded,
            'Ai Asisstant',
            'Chatbot',
            () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AiAssistantScreen()),
              );
            },
          ),
          SizedBox(height: 22 * scale),
          _buildMenuItem(
            scale,
            Icons.error_outline_rounded,
            'Tentang Aplikasi',
            'Versi aplikasi dan informasi lainnya',
            () {
              showAboutDialog(
                context: context,
                applicationName: 'Scan Bites',
                applicationVersion: '1.0.0',
                applicationLegalese: 'Aplikasi pemindai makanan & nutrisi',
              );
            },
          ),
        ],
      ),
    );
  }

  /// Item menu — 301×58, radius 25.5, putih dengan shadow
  Widget _buildMenuItem(
    double scale,
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 58 * scale,
        margin: EdgeInsets.symmetric(horizontal: 13 * scale),
        padding: EdgeInsets.symmetric(horizontal: 17 * scale),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25.5),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40000000),
              blurRadius: 4,
              offset: Offset(0, 4),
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
            Icon(icon, size: 24 * scale, color: _titleBlack),
            SizedBox(width: 19 * scale),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 12 * scale,
                      fontWeight: FontWeight.w600,
                      color: _titleBlack,
                    ),
                  ),
                  SizedBox(height: 2 * scale),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 10 * scale,
                      fontWeight: FontWeight.w400,
                      color: _grayText,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ────────────────────────────────────────────
  // TOMBOL KELUAR — 301×41, merah, radius 25.5
  // ────────────────────────────────────────────
  Widget _buildLogoutButton(BuildContext context, double scale) {
    return GestureDetector(
      onTap: () => _showLogoutDialog(context),
      child: Container(
        height: 41 * scale,
        margin: EdgeInsets.symmetric(horizontal: 13 * scale),
        decoration: BoxDecoration(
          color: _logoutRed,
          borderRadius: BorderRadius.circular(25.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout_rounded, color: Colors.white, size: 18 * scale),
            SizedBox(width: 8 * scale),
            Text(
              'Keluar',
              style: GoogleFonts.poppins(
                fontSize: 12 * scale,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Keluar?'),
        content: const Text('Apakah kamu yakin ingin keluar dari akun ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Batal',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              // Hapus sesi login lalu kembali ke halaman login
              await AuthService.instance.logout();
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _logoutRed,
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}
