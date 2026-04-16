// test/screens/profile_screen_test.dart

import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:pam_p8_ifs23043/data/models/api_response_model.dart';
import 'package:pam_p8_ifs23043/data/models/user_model.dart';
import 'package:pam_p8_ifs23043/data/services/auth_repository.dart';
import 'package:pam_p8_ifs23043/features/profile/profile_screen.dart';
import 'package:pam_p8_ifs23043/providers/auth_provider.dart';
import 'package:pam_p8_ifs23043/providers/theme_provider.dart';

// ── Mock repository ───────────────────────────────────

class MockAuthRepository extends AuthRepository {
  @override
  Future<ApiResponse<Map<String, String>>> login({
    required String username,
    required String password,
  }) async =>
      const ApiResponse(
        success: true,
        message: 'OK',
        data: {'authToken': 'mock-token', 'refreshToken': 'mock-refresh'},
      );

  @override
  Future<ApiResponse<UserModel>> getMe({required String authToken}) async =>
      ApiResponse(
        success: true,
        message: 'OK',
        data: UserModel(
          id: 'user-001',
          name: 'Geres Evelin',
          username: 'ifs23043',
          bio: 'Mahasiswa Informatika',
          createdAt: '',
          updatedAt: '',
        ),
      );

  @override
  Future<ApiResponse<void>> updateMe({
    required String authToken,
    required String name,
    required String username,
  }) async =>
      const ApiResponse(success: true, message: 'Berhasil');

  @override
  Future<ApiResponse<void>> updatePassword({
    required String authToken,
    required String password,
    required String newPassword,
  }) async =>
      const ApiResponse(success: true, message: 'Berhasil');

  @override
  Future<ApiResponse<void>> updatePhoto({
    required String authToken,
    required Uint8List imageBytes,
    required String filename,
  }) async =>
      const ApiResponse(success: true, message: 'Berhasil');
}

// ── Helper builder ────────────────────────────────────

Widget buildProfileScreenTest() {
  final authProvider = AuthProvider(repository: MockAuthRepository());
  final themeProvider = ThemeProvider();

  authProvider.login(username: 'ifs23043', password: 'pass');

  final router = GoRouter(
    initialLocation: '/profile',
    routes: [
      GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
      GoRoute(path: '/login', builder: (_, __) => const SizedBox()),
    ],
  );

  return MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: themeProvider),
      ChangeNotifierProvider.value(value: authProvider),
    ],
    child: MaterialApp.router(routerConfig: router),
  );
}

// ── Tests ─────────────────────────────────────────────

void main() {
  group('ProfileScreen', () {
    testWidgets('merender tanpa error', (tester) async {
      await tester.pumpWidget(buildProfileScreenTest());
      await tester.pumpAndSettle();
      expect(find.byType(ProfileScreen), findsOneWidget);
    });

    testWidgets('menampilkan CircleAvatar untuk foto profil', (tester) async {
      await tester.pumpWidget(buildProfileScreenTest());
      await tester.pumpAndSettle();
      expect(find.byType(CircleAvatar), findsWidgets);
    });

    testWidgets('menampilkan section "Informasi Akun"', (tester) async {
      await tester.pumpWidget(buildProfileScreenTest());
      await tester.pumpAndSettle();
      expect(find.text('Informasi Akun'), findsOneWidget);
    });

    testWidgets('menampilkan section "Ubah Kata Sandi"', (tester) async {
      await tester.pumpWidget(buildProfileScreenTest());
      await tester.pumpAndSettle();
      expect(find.text('Ubah Kata Sandi'), findsOneWidget);
    });

    testWidgets('menampilkan field Nama Lengkap', (tester) async {
      await tester.pumpWidget(buildProfileScreenTest());
      await tester.pumpAndSettle();
      expect(find.text('Nama Lengkap'), findsOneWidget);
    });

    testWidgets('menampilkan field Username', (tester) async {
      await tester.pumpWidget(buildProfileScreenTest());
      await tester.pumpAndSettle();
      expect(find.text('Username'), findsOneWidget);
    });

    testWidgets('menampilkan tombol "Simpan Profil"', (tester) async {
      await tester.pumpWidget(buildProfileScreenTest());
      await tester.pumpAndSettle();
      expect(find.text('Simpan Profil'), findsOneWidget);
    });

    testWidgets('menampilkan tombol "Ubah Kata Sandi"', (tester) async {
      await tester.pumpWidget(buildProfileScreenTest());
      await tester.pumpAndSettle();
      expect(find.text('Ubah Kata Sandi'), findsWidgets);
    });

    testWidgets('menampilkan tombol "Keluar"', (tester) async {
      await tester.pumpWidget(buildProfileScreenTest());
      await tester.pumpAndSettle();
      expect(find.text('Keluar'), findsOneWidget);
    });

    testWidgets('halaman dapat di-scroll', (tester) async {
      await tester.pumpWidget(buildProfileScreenTest());
      await tester.pumpAndSettle();
      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });

    testWidgets('form edit profil memiliki TextFormField', (tester) async {
      await tester.pumpWidget(buildProfileScreenTest());
      await tester.pumpAndSettle();
      expect(find.byType(TextFormField), findsWidgets);
    });
  });
}
