// lib/providers/auth_provider.dart
//
// CATATAN: Ini adalah contoh AuthProvider yang sudah dilengkapi
// dengan method yang dibutuhkan ProfileScreen.
// Sesuaikan dengan AuthProvider yang sudah kamu miliki.

import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import '../data/models/user_model.dart';
import '../data/services/auth_repository.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthRepository? repository})
      : _repository = repository ?? AuthRepository();

  final AuthRepository _repository;

  AuthStatus _status = AuthStatus.initial;
  String? _authToken;
  String? _refreshToken;
  UserModel? _user;
  String _errorMessage = '';

  AuthStatus get status => _status;
  String? get authToken => _authToken;
  String? get refreshToken => _refreshToken;
  UserModel? get user => _user;
  String get errorMessage => _errorMessage;
  bool get isAuthenticated =>
      _status == AuthStatus.authenticated;
  // ── Init ───────────────────────────────────────
  Future<void> init() async {
    if (_authToken == null) {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }
    _status = AuthStatus.authenticated;
    notifyListeners();
    await fetchMe(authToken: _authToken!);
  }

  // ── Register ───────────────────────────────────
  Future<bool> register({
    required String name,
    required String username,
    required String password,
  }) async {
    _status = AuthStatus.loading;
    notifyListeners();
    final result = await _repository.register(
        name: name, username: username, password: password);
    if (result.success) {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return true;
    }
    _status = AuthStatus.error;
    _errorMessage = result.message;
    notifyListeners();
    return false;
  }

  // ── Login ──────────────────────────────────────
  Future<bool> login({
    required String username,
    required String password,
  }) async {
    _status = AuthStatus.loading;
    notifyListeners();
    final result =
    await _repository.login(username: username, password: password);
    if (result.success && result.data != null) {
      _authToken = result.data!['authToken'];
      _refreshToken = result.data!['refreshToken'];
      _status = AuthStatus.authenticated;
      notifyListeners();
      await fetchMe(authToken: _authToken!);
      return true;
    }
    _status = AuthStatus.error;
    _errorMessage = result.message;
    notifyListeners();
    return false;
  }

  // ── Logout ─────────────────────────────────────
  Future<void> logout({required String authToken}) async {
    await _repository.logout(authToken: authToken);
    _authToken = null;
    _refreshToken = null;
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  // ── Fetch Me ───────────────────────────────────
  Future<void> fetchMe({required String authToken}) async {
    final result = await _repository.getMe(authToken: authToken);
    if (result.success && result.data != null) {
      _user = result.data;
      notifyListeners();
    }
  }

  // ── Update Me (nama & username) ─────────────────
  Future<bool> updateMe({
    required String authToken,
    required String name,
    required String username,
  }) async {
    final result = await _repository.updateMe(
        authToken: authToken, name: name, username: username);
    if (result.success) return true;
    _errorMessage = result.message;
    notifyListeners();
    return false;
  }

  // ── Update Password ────────────────────────────
  // ✅ Fix: uses 'password' not 'currentPassword'
  Future<bool> updatePassword({
    required String authToken,
    required String password,
    required String newPassword,
  }) async {
    final result = await _repository.updatePassword(
      authToken: authToken,
      password: password,
      newPassword: newPassword,
    );
    if (result.success) return true;
    _errorMessage = result.message;
    notifyListeners();
    return false;
  }

  // ── Update Photo ───────────────────────────────
  // ✅ Fix: uses Uint8List + filename (cross-platform: Web, Android, iOS)
  Future<bool> updatePhoto({
    required String authToken,
    required Uint8List imageBytes,
    required String filename,
  }) async {
    final result = await _repository.updatePhoto(
      authToken: authToken,
      imageBytes: imageBytes,
      filename: filename,
    );
    if (result.success) return true;
    _errorMessage = result.message;
    notifyListeners();
    return false;
  }
}