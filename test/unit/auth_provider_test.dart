// test/unit/auth_provider_test.dart

import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:pam_p8_ifs23043/data/models/api_response_model.dart';
import 'package:pam_p8_ifs23043/data/models/user_model.dart';
import 'package:pam_p8_ifs23043/data/services/auth_repository.dart';
import 'package:pam_p8_ifs23043/providers/auth_provider.dart';

final _mockUser = UserModel(
  id: 'user-uuid-001',
  name: 'Geres Evelin',
  username: 'ifs23043',
  createdAt: '2024-01-01T00:00:00Z',
  updatedAt: '2024-01-01T00:00:00Z',
);

class MockAuthRepository extends AuthRepository {
  MockAuthRepository({
    this.shouldFail = false,
    this.shouldFailPassword = false,
  });

  final bool shouldFail;
  final bool shouldFailPassword;

  @override
  Future<ApiResponse<String>> register({
    required String name,
    required String username,
    required String password,
  }) async {
    if (shouldFail) {
      return const ApiResponse(success: false, message: 'Username sudah digunakan.');
    }
    return const ApiResponse(success: true, message: 'Berhasil mendaftar.', data: 'new-user-uuid');
  }

  @override
  Future<ApiResponse<Map<String, String>>> login({
    required String username,
    required String password,
  }) async {
    if (shouldFail) {
      return const ApiResponse(success: false, message: 'Username atau password salah.');
    }
    return const ApiResponse(
      success: true,
      message: 'Berhasil login.',
      data: {'authToken': 'mock-auth-token', 'refreshToken': 'mock-refresh-token'},
    );
  }

  @override
  Future<ApiResponse<void>> logout({required String authToken}) async {
    return const ApiResponse(success: true, message: 'Berhasil logout.');
  }

  @override
  Future<ApiResponse<UserModel>> getMe({required String authToken}) async {
    if (shouldFail) {
      return const ApiResponse(success: false, message: 'Token tidak valid.');
    }
    return ApiResponse(success: true, message: 'OK', data: _mockUser);
  }

  @override
  Future<ApiResponse<void>> updateMe({
    required String authToken,
    required String name,
    required String username,
  }) async {
    if (shouldFail) {
      return const ApiResponse(success: false, message: 'Gagal memperbarui profil.');
    }
    return const ApiResponse(success: true, message: 'Profil berhasil diperbarui.');
  }

  @override
  Future<ApiResponse<void>> updatePassword({
    required String authToken,
    required String password,
    required String newPassword,
  }) async {
    if (shouldFailPassword) {
      return const ApiResponse(success: false, message: 'Kata sandi lama tidak valid.');
    }
    return const ApiResponse(success: true, message: 'Kata sandi berhasil diubah.');
  }

  @override
  Future<ApiResponse<void>> updatePhoto({
    required String authToken,
    required Uint8List imageBytes,
    required String filename,
  }) async {
    if (shouldFail) {
      return const ApiResponse(success: false, message: 'Gagal upload foto.');
    }
    return const ApiResponse(success: true, message: 'Foto berhasil diubah.');
  }
}

void main() {
  group('AuthProvider', () {
    late AuthProvider provider;

    setUp(() {
      provider = AuthProvider(repository: MockAuthRepository());
    });

    tearDown(() {
      provider.dispose();
    });

    // ── Status Awal ───────────────────────────────────
    test('status awal adalah initial', () {
      expect(provider.status, equals(AuthStatus.initial));
    });

    test('user awal adalah null', () {
      expect(provider.user, isNull);
    });

    test('authToken awal adalah null', () {
      expect(provider.authToken, isNull);
    });

    test('isAuthenticated awal adalah false', () {
      expect(provider.isAuthenticated, isFalse);
    });

    // ── Register ─────────────────────────────────────
    test('register berhasil mengubah status ke unauthenticated', () async {
      final result = await provider.register(
          name: 'Geres Evelin', username: 'ifs23043', password: 'password123');
      expect(result, isTrue);
      expect(provider.status, equals(AuthStatus.unauthenticated));
    });

    test('register gagal mengubah status ke error dan errorMessage terisi', () async {
      provider = AuthProvider(repository: MockAuthRepository(shouldFail: true));
      final result = await provider.register(
          name: 'Test', username: 'test', password: 'pass');
      expect(result, isFalse);
      expect(provider.status, equals(AuthStatus.error));
      expect(provider.errorMessage, isNotEmpty);
    });

    // ── Login ─────────────────────────────────────────
    test('login berhasil mengubah status ke authenticated', () async {
      final result = await provider.login(username: 'ifs23043', password: 'password123');
      expect(result, isTrue);
      expect(provider.status, equals(AuthStatus.authenticated));
      expect(provider.isAuthenticated, isTrue);
      expect(provider.user, isNotNull);
      expect(provider.user!.username, equals('ifs23043'));
    });

    test('login berhasil mengisi authToken', () async {
      await provider.login(username: 'ifs23043', password: 'password123');
      expect(provider.authToken, isNotNull);
    });

    test('login gagal mengubah status ke error', () async {
      provider = AuthProvider(repository: MockAuthRepository(shouldFail: true));
      final result = await provider.login(username: 'wrong', password: 'wrong');
      expect(result, isFalse);
      expect(provider.status, equals(AuthStatus.error));
      expect(provider.errorMessage, isNotEmpty);
    });

    // ── Logout ────────────────────────────────────────
    test('logout mengubah status ke unauthenticated dan menghapus user', () async {
      await provider.login(username: 'ifs23043', password: 'password123');
      await provider.logout(authToken: provider.authToken!);
      expect(provider.status, equals(AuthStatus.unauthenticated));
      expect(provider.isAuthenticated, isFalse);
      expect(provider.user, isNull);
      expect(provider.authToken, isNull);
    });

    // ── updateMe ──────────────────────────────────────
    test('updateMe berhasil mengembalikan true', () async {
      await provider.login(username: 'ifs23043', password: 'password123');
      final result = await provider.updateMe(
          authToken: provider.authToken!,
          name: 'Nama Baru',
          username: 'username_baru');
      expect(result, isTrue);
    });

    test('updateMe gagal mengembalikan false', () async {
      provider = AuthProvider(repository: MockAuthRepository(shouldFail: true));
      final result = await provider.updateMe(
          authToken: 'token',
          name: 'Nama Baru',
          username: 'username_baru');
      expect(result, isFalse);
    });

    // ── updatePassword ────────────────────────────────
    test('updatePassword berhasil mengembalikan true', () async {
      await provider.login(username: 'ifs23043', password: 'password123');
      final result = await provider.updatePassword(
          authToken: provider.authToken!,
          password: 'password123',
          newPassword: 'newpassword456');
      expect(result, isTrue);
    });

    test('updatePassword gagal mengembalikan false', () async {
      provider = AuthProvider(repository: MockAuthRepository(shouldFailPassword: true));
      final result = await provider.updatePassword(
          authToken: 'token',
          password: 'salah',
          newPassword: 'baru123');
      expect(result, isFalse);
      expect(provider.errorMessage, isNotEmpty);
    });

    // ── updatePhoto ───────────────────────────────────
    test('updatePhoto berhasil mengembalikan true', () async {
      await provider.login(username: 'ifs23043', password: 'password123');
      final result = await provider.updatePhoto(
          authToken: provider.authToken!,
          imageBytes: Uint8List.fromList([1, 2, 3]),
          filename: 'photo.jpg');
      expect(result, isTrue);
    });
  });
}
