import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../core/constants/app_constants.dart';
import '../models/user_profile.dart';
import 'api_service.dart';

/// Hasil operasi autentikasi yang seragam antara REST API (database) & local fallback.
class AuthResult {
  final bool success;
  final UserProfile? user;
  final String? token;
  final String? message;

  const AuthResult({
    required this.success,
    this.user,
    this.token,
    this.message,
  });
}

/// DTO profil coffee shop saat pendaftaran (Langkah 2 / A06).
class CafeRegistrationDraft {
  final String cafeName;
  final String address;
  final String city;
  final double latitude;
  final double longitude;
  final String openTime;
  final String closeTime;

  const CafeRegistrationDraft({
    required this.cafeName,
    required this.address,
    required this.city,
    required this.latitude,
    required this.longitude,
    required this.openTime,
    required this.closeTime,
  });

  String get fullAddress =>
      city.trim().isEmpty ? address.trim() : '${address.trim()}, ${city.trim()}';

  String get openingHours {
    String cleanTime(String raw) =>
        raw.replaceAll(RegExp(r'\s*WIB\s*$', caseSensitive: false), '').trim();
    return '${cleanTime(openTime)}–${cleanTime(closeTime)}';
  }

  Map<String, dynamic> toJson() {
    return {
      'name': cafeName,
      'address': fullAddress,
      'city': city,
      'latitude': latitude,
      'longitude': longitude,
      'openingHours': openingHours,
      'openTime': openTime,
      'closeTime': closeTime,
    };
  }
}

/// Kontrak layanan autentikasi siap-integrasi database.
///
/// Ketika backend database teman Anda sudah siap:
/// 1. Atur [ApiService.baseUrl] ke URL backend.
/// 2. Set [useRemoteApi] = `true`.
///
/// Endpoint REST API standar yang dipanggil:
/// - `POST /api/auth/login`            { email, password, role }
/// - `POST /api/auth/register`         { name, email, phone, password, role, cafeProfile? }
/// - `POST /api/auth/forgot-password`  { email }
class AuthService {
  static const String _accountsKey = 'purnaseduh_local_accounts_v1';
  static const String _sessionUserKey = 'purnaseduh_session_user_v1';
  static const String _sessionTokenKey = 'purnaseduh_session_token_v1';

  /// Ubah ke `true` saat backend database sudah aktif.
  static bool useRemoteApi = true;
  static bool allowLocalFallback = true;

  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final Uuid _uuid = const Uuid();

  /// Seed akun demo default sesuai contoh di desain Figma.
  Future<List<Map<String, dynamic>>> _loadLocalAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_accountsKey);
    if (raw != null) {
      final List<dynamic> decoded = jsonDecode(raw);
      return decoded.cast<Map<String, dynamic>>();
    }

    final initialAccounts = <Map<String, dynamic>>[
      {
        'id': 'user-pemupuk-001',
        'name': 'Ayu Lestari',
        'email': 'ayu@contoh.id',
        'phone': '0812 3456 7890',
        'password': 'password123',
        'role': 'fertilizerMaker',
        'associatedCafeId': null,
      },
      {
        'id': 'user-cafe-001',
        'name': 'Raka Pratama',
        'email': 'halo@kopituku.id',
        'phone': '0813 9876 5432',
        'password': 'password123',
        'role': 'cafeOwner',
        'associatedCafeId': 'cafe-001',
      },
    ];
    await prefs.setString(_accountsKey, jsonEncode(initialAccounts));
    return initialAccounts;
  }

  Future<void> _saveLocalAccounts(List<Map<String, dynamic>> accounts) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accountsKey, jsonEncode(accounts));
  }

  Future<void> saveSession({
    required UserProfile user,
    required String token,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionUserKey, jsonEncode(user.toJson()));
    await prefs.setString(_sessionTokenKey, token);
  }

  Future<({UserProfile? user, String? token})> restoreSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userRaw = prefs.getString(_sessionUserKey);
      final token = prefs.getString(_sessionTokenKey);
      if (userRaw == null) return (user: null, token: null);
      final user = UserProfile.fromJson(jsonDecode(userRaw));
      return (user: user, token: token);
    } catch (e) {
      debugPrint('AuthService.restoreSession error: $e');
      return (user: null, token: null);
    }
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionUserKey);
    await prefs.remove(_sessionTokenKey);
  }

  Future<AuthResult> login({
    required String email,
    required String password,
    required UserRole expectedRole,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final roleStr =
        expectedRole == UserRole.cafeOwner ? 'cafeOwner' : 'fertilizerMaker';

    // 1. Coba Remote API (Database) jika diaktifkan
    if (useRemoteApi) {
      try {
        final uri = Uri.parse('${ApiService.baseUrl}/auth/login');
        final response = await http
            .post(
              uri,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'email': normalizedEmail,
                'password': password,
                'role': roleStr,
              }),
            )
            .timeout(const Duration(seconds: 6));

        final body = jsonDecode(response.body) as Map<String, dynamic>;
        if (response.statusCode == 200) {
          final user =
              UserProfile.fromJson(body['user'] as Map<String, dynamic>);
          final token = (body['token'] ?? '').toString();
          await saveSession(user: user, token: token);
          return AuthResult(success: true, user: user, token: token);
        }
        return AuthResult(
          success: false,
          message:
              (body['message'] ?? 'Email atau kata sandi salah.').toString(),
        );
      } catch (e) {
        debugPrint('AuthService.login remote error: $e');
        if (!allowLocalFallback) {
          return const AuthResult(
            success: false,
            message: 'Tidak dapat terhubung ke server. Periksa koneksi Anda.',
          );
        }
      }
    }

    // 2. Local Persistence Fallback (sementara sebelum database siap)
    await Future.delayed(const Duration(milliseconds: 200));
    final accounts = await _loadLocalAccounts();
    final match = accounts.cast<Map<String, dynamic>?>().firstWhere(
          (acc) =>
              (acc?['email']?.toString().toLowerCase() ?? '') ==
                  normalizedEmail &&
              (acc?['role']?.toString() ?? '') == roleStr,
          orElse: () => null,
        );

    if (match != null) {
      if ((match['password'] ?? '').toString() != password) {
        return const AuthResult(
          success: false,
          message: 'Kata sandi yang Anda masukkan salah.',
        );
      }
      final user = UserProfile.fromJson(match);
      final token = 'local-jwt-${user.id}';
      await saveSession(user: user, token: token);
      return AuthResult(success: true, user: user, token: token);
    }

    // Cek apakah email terdaftar di peran berbeda
    final wrongRole = accounts.cast<Map<String, dynamic>?>().firstWhere(
          (acc) =>
              (acc?['email']?.toString().toLowerCase() ?? '') == normalizedEmail,
          orElse: () => null,
        );
    if (wrongRole != null) {
      final registeredAs = wrongRole['role'] == 'cafeOwner'
          ? 'Coffee shop'
          : 'Pemupuk';
      return AuthResult(
        success: false,
        message:
            'Email ini terdaftar sebagai akun $registeredAs. Silakan ganti peran.',
      );
    }

    return const AuthResult(
      success: false,
      message:
          'Akun belum terdaftar. Silakan daftar sekarang atau coba akun demo (ayu@contoh.id / halo@kopituku.id).',
    );
  }

  Future<AuthResult> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required UserRole role,
    CafeRegistrationDraft? cafeDraft,
    String? createdCafeId,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final roleStr =
        role == UserRole.cafeOwner ? 'cafeOwner' : 'fertilizerMaker';

    // 1. Coba Remote API (Database) jika diaktifkan
    if (useRemoteApi) {
      try {
        final uri = Uri.parse('${ApiService.baseUrl}/auth/register');
        final response = await http
            .post(
              uri,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'name': name.trim(),
                'email': normalizedEmail,
                'phone': phone.trim(),
                'password': password,
                'role': roleStr,
                'createdCafeId': ?createdCafeId,
                if (cafeDraft != null) 'cafeProfile': cafeDraft.toJson(),
              }),
            )
            .timeout(const Duration(seconds: 6));

        final body = jsonDecode(response.body) as Map<String, dynamic>;
        if (response.statusCode == 200 || response.statusCode == 201) {
          final user =
              UserProfile.fromJson(body['user'] as Map<String, dynamic>);
          final token = (body['token'] ?? '').toString();
          await saveSession(user: user, token: token);
          return AuthResult(success: true, user: user, token: token);
        }
        return AuthResult(
          success: false,
          message: (body['message'] ?? 'Pendaftaran gagal.').toString(),
        );
      } catch (e) {
        debugPrint('AuthService.register remote error: $e');
        if (!allowLocalFallback) {
          return const AuthResult(
            success: false,
            message: 'Tidak dapat terhubung ke server. Coba lagi nanti.',
          );
        }
      }
    }

    // 2. Local Persistence Fallback
    await Future.delayed(const Duration(milliseconds: 250));
    final accounts = await _loadLocalAccounts();
    final exists = accounts.any(
      (acc) =>
          (acc['email']?.toString().toLowerCase() ?? '') == normalizedEmail,
    );
    if (exists) {
      return const AuthResult(
        success: false,
        message: 'Email sudah terdaftar. Silakan masuk menggunakan akun Anda.',
      );
    }

    final newId = 'user-${_uuid.v4().substring(0, 8)}';
    final newAccount = <String, dynamic>{
      'id': newId,
      'name': name.trim(),
      'email': normalizedEmail,
      'phone': phone.trim(),
      'password': password,
      'role': roleStr,
      'associatedCafeId': createdCafeId,
    };
    accounts.add(newAccount);
    await _saveLocalAccounts(accounts);

    final user = UserProfile.fromJson(newAccount);
    final token = 'local-jwt-$newId';
    await saveSession(user: user, token: token);
    return AuthResult(success: true, user: user, token: token);
  }

  Future<AuthResult> requestPasswordReset({required String email}) async {
    final normalizedEmail = email.trim().toLowerCase();

    if (useRemoteApi) {
      try {
        final uri = Uri.parse('${ApiService.baseUrl}/auth/forgot-password');
        final response = await http
            .post(
              uri,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({'email': normalizedEmail}),
            )
            .timeout(const Duration(seconds: 6));

        if (response.statusCode == 200 || response.statusCode == 201) {
          return const AuthResult(success: true);
        }
      } catch (e) {
        debugPrint('AuthService.requestPasswordReset remote error: $e');
        if (!allowLocalFallback) {
          return const AuthResult(
            success: false,
            message: 'Tidak dapat terhubung ke server.',
          );
        }
      }
    }

    await Future.delayed(const Duration(milliseconds: 200));
    return const AuthResult(
      success: true,
      message: 'Tautan pemulihan sudah dikirim.',
    );
  }

  Future<AuthResult> updateUserProfile({
    required UserProfile currentUser,
    required String name,
    required String email,
    required String phone,
    String? domicile,
    String? token,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    if (useRemoteApi) {
      try {
        final uri = Uri.parse('${ApiService.baseUrl}/users/profile');
        final response = await http
            .put(
              uri,
              headers: {
                'Content-Type': 'application/json',
                if (token != null && token.isNotEmpty)
                  'Authorization': 'Bearer $token',
              },
              body: jsonEncode({
                'userId': currentUser.id,
                'name': name.trim(),
                'email': normalizedEmail,
                'phone': phone.trim(),
                if (domicile != null) 'domicile': domicile.trim(),
              }),
            )
            .timeout(const Duration(seconds: 6));

        final body = jsonDecode(response.body) as Map<String, dynamic>;
        if (response.statusCode == 200) {
          final updated =
              UserProfile.fromJson(body['user'] as Map<String, dynamic>);
          await saveSession(user: updated, token: token ?? '');
          return AuthResult(success: true, user: updated, token: token);
        }
        return AuthResult(
          success: false,
          message: (body['message'] ?? 'Gagal memperbarui profil.').toString(),
        );
      } catch (e) {
        debugPrint('AuthService.updateUserProfile remote error: $e');
        if (!allowLocalFallback) {
          return const AuthResult(
            success: false,
            message: 'Tidak dapat terhubung ke server.',
          );
        }
      }
    }

    await Future.delayed(const Duration(milliseconds: 180));
    final accounts = await _loadLocalAccounts();
    final idx = accounts.indexWhere((a) => a['id'] == currentUser.id);
    if (idx != -1) {
      accounts[idx]['name'] = name.trim();
      accounts[idx]['email'] = normalizedEmail;
      accounts[idx]['phone'] = phone.trim();
      if (domicile != null) {
        accounts[idx]['domicile'] = domicile.trim();
      }
      await _saveLocalAccounts(accounts);
    }

    final updatedUser = currentUser.copyWith(
      name: name.trim(),
      email: normalizedEmail,
      phone: phone.trim(),
      domicile: domicile?.trim() ?? currentUser.domicile,
    );
    await saveSession(
      user: updatedUser,
      token: token ?? 'local-jwt-${updatedUser.id}',
    );
    return AuthResult(success: true, user: updatedUser, token: token);
  }

  Future<AuthResult> changePassword({
    required UserProfile currentUser,
    required String currentPassword,
    required String newPassword,
    String? token,
  }) async {
    if (useRemoteApi) {
      try {
        final uri = Uri.parse('${ApiService.baseUrl}/auth/change-password');
        final response = await http
            .post(
              uri,
              headers: {
                'Content-Type': 'application/json',
                if (token != null && token.isNotEmpty)
                  'Authorization': 'Bearer $token',
              },
              body: jsonEncode({
                'userId': currentUser.id,
                'currentPassword': currentPassword,
                'newPassword': newPassword,
              }),
            )
            .timeout(const Duration(seconds: 6));

        final body = jsonDecode(response.body) as Map<String, dynamic>;
        if (response.statusCode == 200) {
          return const AuthResult(
            success: true,
            message: 'Kata sandi berhasil diperbarui.',
          );
        }
        return AuthResult(
          success: false,
          message:
              (body['message'] ?? 'Kata sandi saat ini tidak sesuai.').toString(),
        );
      } catch (e) {
        debugPrint('AuthService.changePassword remote error: $e');
        if (!allowLocalFallback) {
          return const AuthResult(
            success: false,
            message: 'Tidak dapat terhubung ke server.',
          );
        }
      }
    }

    await Future.delayed(const Duration(milliseconds: 180));
    final accounts = await _loadLocalAccounts();
    final idx = accounts.indexWhere((a) => a['id'] == currentUser.id);
    if (idx != -1) {
      if ((accounts[idx]['password'] ?? '').toString() != currentPassword) {
        return const AuthResult(
          success: false,
          message: 'Kata sandi saat ini tidak sesuai.',
        );
      }
      accounts[idx]['password'] = newPassword;
      await _saveLocalAccounts(accounts);
    }

    return const AuthResult(
      success: true,
      message: 'Kata sandi berhasil diperbarui.',
    );
  }

  Future<UserProfile> updatePreferences({
    required UserProfile currentUser,
    bool? notifPickup,
    bool? dailyStockReminder,
    String? token,
  }) async {
    final nextNotif = notifPickup ?? currentUser.notifPickup;
    final nextReminder = dailyStockReminder ?? currentUser.dailyStockReminder;
    var updatedUser = currentUser.copyWith(
      notifPickup: nextNotif,
      dailyStockReminder: nextReminder,
    );

    if (useRemoteApi) {
      try {
        final uri = Uri.parse('${ApiService.baseUrl}/users/preferences');
        final response = await http
            .put(
              uri,
              headers: {
                'Content-Type': 'application/json',
                if (token != null && token.isNotEmpty)
                  'Authorization': 'Bearer $token',
              },
              body: jsonEncode({
                'userId': currentUser.id,
                'notifPickup': nextNotif,
                'dailyStockReminder': nextReminder,
              }),
            )
            .timeout(const Duration(seconds: 6));

        if (response.statusCode == 200) {
          final body = jsonDecode(response.body) as Map<String, dynamic>;
          if (body['user'] is Map<String, dynamic>) {
            updatedUser =
                UserProfile.fromJson(body['user'] as Map<String, dynamic>);
          }
        }
      } catch (e) {
        debugPrint('AuthService.updatePreferences remote fallback: $e');
      }
    }

    final accounts = await _loadLocalAccounts();
    final idx = accounts.indexWhere((a) => a['id'] == currentUser.id);
    if (idx != -1) {
      accounts[idx]['notifPickup'] = updatedUser.notifPickup;
      accounts[idx]['dailyStockReminder'] = updatedUser.dailyStockReminder;
      await _saveLocalAccounts(accounts);
    }

    await saveSession(
      user: updatedUser,
      token: token ?? 'local-jwt-${updatedUser.id}',
    );
    return updatedUser;
  }
}
