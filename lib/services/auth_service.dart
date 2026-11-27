import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Auth Service — login/register terkoneksi database SQLite lokal
///
/// Tabel `users`:
///   id INTEGER PK, username TEXT UNIQUE, password TEXT, created_at TEXT
///
/// Sesi login disimpan di SharedPreferences (`is_logged_in`, `logged_username`)
/// supaya user tidak perlu login lagi setiap buka aplikasi.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  Database? _db;

  // ── Default user bawaan (sesuai permintaan: sandi 1234567) ──
  static const String defaultUsername = 'user';
  static const String defaultPassword = '1234567';

  /// Buka / buat database
  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _openDb();
    return _db!;
  }

  Future<Database> _openDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'scan_makanan_auth.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT NOT NULL UNIQUE,
            password TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');
      },
      onOpen: (db) async {
        // Seed default user kalau tabel masih kosong
        final rows = await db.query('users', limit: 1);
        if (rows.isEmpty) {
          await db.insert('users', {
            'username': defaultUsername,
            'password': defaultPassword,
            'created_at': DateTime.now().toIso8601String(),
          });
        }
      },
    );
  }

  // ────────────────────────────────────────────
  // AUTH
  // ────────────────────────────────────────────

  /// Validasi username & password terhadap database.
  /// Return `null` jika berhasil, atau pesan error jika gagal.
  Future<String?> login(String username, String password) async {
    final uname = username.trim();
    if (uname.isEmpty) return 'Username harus diisi';
    if (password.isEmpty) return 'Kata sandi harus diisi';

    final db = await database;
    final rows = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [uname, password],
      limit: 1,
    );

    if (rows.isEmpty) return 'Username atau kata sandi salah';

    // Simpan sesi
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', true);
    await prefs.setString('logged_username', uname);
    return null; // sukses
  }

  /// Registrasi user baru. Return `null` jika sukses, pesan error jika gagal.
  Future<String?> register(String username, String password) async {
    final uname = username.trim();
    if (uname.isEmpty) return 'Username harus diisi';
    if (uname.length < 3) return 'Username minimal 3 karakter';
    if (password.length < 6) return 'Kata sandi minimal 6 karakter';

    final db = await database;
    final existing = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [uname],
      limit: 1,
    );
    if (existing.isNotEmpty) return 'Username sudah terdaftar';

    await db.insert('users', {
      'username': uname,
      'password': password,
      'created_at': DateTime.now().toIso8601String(),
    });
    return null; // sukses
  }

  /// Cek apakah user sudah login sesi sebelumnya.
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('is_logged_in') ?? false;
  }

  /// Username yang sedang login (null jika belum login).
  Future<String?> currentUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('logged_username');
  }

  /// Logout — hapus sesi.
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('is_logged_in');
    await prefs.remove('logged_username');
  }
}
