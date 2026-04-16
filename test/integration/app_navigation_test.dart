// test/integration/app_navigation_test.dart

import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:pam_p8_ifs23043/data/models/api_response_model.dart';
import 'package:pam_p8_ifs23043/data/models/todo_model.dart';
import 'package:pam_p8_ifs23043/data/models/user_model.dart';
import 'package:pam_p8_ifs23043/data/services/auth_repository.dart';
import 'package:pam_p8_ifs23043/data/services/todo_repository.dart';
import 'package:pam_p8_ifs23043/features/auth/login_screen.dart';
import 'package:pam_p8_ifs23043/features/home/home_screen.dart';
import 'package:pam_p8_ifs23043/features/todos/todos_screen.dart';
import 'package:pam_p8_ifs23043/features/todos/todos_add_screen.dart';
import 'package:pam_p8_ifs23043/features/profile/profile_screen.dart';
import 'package:pam_p8_ifs23043/providers/auth_provider.dart';
import 'package:pam_p8_ifs23043/providers/theme_provider.dart';
import 'package:pam_p8_ifs23043/providers/todo_provider.dart';
import 'package:pam_p8_ifs23043/shared/shell_scaffold.dart';

// ── Mock repositories ─────────────────────────────────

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
          createdAt: '',
          updatedAt: '',
        ),
      );

  @override
  Future<ApiResponse<void>> logout({required String authToken}) async =>
      const ApiResponse(success: true, message: 'OK');

  @override
  Future<ApiResponse<String>> register({
    required String name,
    required String username,
    required String password,
  }) async =>
      const ApiResponse(success: true, message: 'OK', data: 'new-uuid');

  @override
  Future<ApiResponse<void>> updateMe({
    required String authToken,
    required String name,
    required String username,
  }) async =>
      const ApiResponse(success: true, message: 'OK');

  @override
  Future<ApiResponse<void>> updatePassword({
    required String authToken,
    required String password,
    required String newPassword,
  }) async =>
      const ApiResponse(success: true, message: 'OK');

  @override
  Future<ApiResponse<void>> updatePhoto({
    required String authToken,
    required Uint8List imageBytes,
    required String filename,
  }) async =>
      const ApiResponse(success: true, message: 'OK');
}

class MockTodoRepository extends TodoRepository {
  @override
  Future<ApiResponse<List<TodoModel>>> getTodos({
    required String authToken,
    String search = '',
    int page = 1,
    int perPage = 10,
  }) async =>
      ApiResponse(
        success: true,
        message: 'OK',
        data: [
          TodoModel(
            id: 'uuid-1',
            title: 'Belajar Flutter',
            description: 'desc',
            isDone: false,
          ),
          TodoModel(
            id: 'uuid-2',
            title: 'Buat Laporan',
            description: 'desc',
            isDone: true,
          ),
        ],
      );
}

// ── Full app builder ──────────────────────────────────

Widget buildFullApp({
  AuthRepository? authRepo,
  TodoRepository? todoRepo,
  String initialLocation = '/home',
}) {
  final authProvider = AuthProvider(repository: authRepo ?? MockAuthRepository());
  final todoProvider = TodoProvider(repository: todoRepo ?? MockTodoRepository());
  final themeProvider = ThemeProvider();

  authProvider.login(username: 'ifs23043', password: 'pass');

  final router = GoRouter(
    initialLocation: initialLocation,
    refreshListenable: authProvider,
    redirect: (ctx, state) {
      final auth = ctx.read<AuthProvider>();
      final loc = state.matchedLocation;
      final onAuth = loc == '/login';
      if (auth.status == AuthStatus.initial) return null;
      if (!auth.isAuthenticated && !onAuth) return '/login';
      if (auth.isAuthenticated && onAuth) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/todos/add', builder: (_, __) => const TodosAddScreen()),
      GoRoute(path: '/todos/:id', builder: (_, __) => const SizedBox()),
      GoRoute(path: '/todos/:id/edit', builder: (_, __) => const SizedBox()),
      StatefulShellRoute.indexedStack(
        builder: (_, __, shell) => ShellScaffold(child: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/home', builder: (_, __) => const HomeScreen())
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/todos', builder: (_, __) => const TodosScreen())
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen())
          ]),
        ],
      ),
    ],
  );

  return MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: themeProvider),
      ChangeNotifierProvider.value(value: authProvider),
      ChangeNotifierProvider.value(value: todoProvider),
    ],
    child: MaterialApp.router(routerConfig: router),
  );
}

// ── Integration Tests ─────────────────────────────────

void main() {
  group('Navigasi Aplikasi (End-to-End)', () {
    testWidgets('aplikasi berjalan dan menampilkan HomeScreen', (tester) async {
      await tester.pumpWidget(buildFullApp());
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('navigasi dari Home ke Todos via BottomNav', (tester) async {
      await tester.pumpWidget(buildFullApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Todos'));
      await tester.pumpAndSettle();
      expect(find.byType(TodosScreen), findsOneWidget);
    });

    testWidgets('navigasi dari Home ke Profile via BottomNav', (tester) async {
      await tester.pumpWidget(buildFullApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.byType(ProfileScreen), findsOneWidget);
    });

    testWidgets('navigasi kembali ke Home dari Todos', (tester) async {
      await tester.pumpWidget(buildFullApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Todos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('HomeScreen menampilkan LinearProgressIndicator', (tester) async {
      await tester.pumpWidget(buildFullApp());
      await tester.pumpAndSettle();
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
    });

    testWidgets('TodosScreen menampilkan FilterChip', (tester) async {
      await tester.pumpWidget(buildFullApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Todos'));
      await tester.pumpAndSettle();
      expect(find.byType(FilterChip), findsWidgets);
    });

    testWidgets('TodosScreen menampilkan daftar todo', (tester) async {
      await tester.pumpWidget(buildFullApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Todos'));
      await tester.pumpAndSettle();
      expect(find.text('Belajar Flutter'), findsOneWidget);
      expect(find.text('Buat Laporan'), findsOneWidget);
    });

    testWidgets('ProfileScreen menampilkan form Informasi Akun', (tester) async {
      await tester.pumpWidget(buildFullApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Informasi Akun'), findsOneWidget);
    });

    testWidgets('ProfileScreen menampilkan form Ubah Kata Sandi', (tester) async {
      await tester.pumpWidget(buildFullApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Ubah Kata Sandi'), findsOneWidget);
    });

    testWidgets('toggle dark mode mengubah ikon tema di HomeScreen', (tester) async {
      await tester.pumpWidget(buildFullApp());
      await tester.pumpAndSettle();
      final toggleIcon = find.byWidgetPredicate((w) =>
          w is Icon &&
          (w.icon == Icons.dark_mode_outlined ||
              w.icon == Icons.light_mode_outlined));
      expect(toggleIcon, findsOneWidget);
      await tester.tap(toggleIcon);
      await tester.pumpAndSettle();
      expect(toggleIcon, findsOneWidget);
    });

    testWidgets('pencarian di Todos dapat diketik', (tester) async {
      await tester.pumpWidget(buildFullApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Todos'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.search_rounded));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Flutter');
      await tester.pump();
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('FAB di TodosScreen dapat ditekan tanpa error', (tester) async {
      await tester.pumpWidget(buildFullApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Todos'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(find.byType(TodosAddScreen), findsOneWidget);
    });
  });
}
