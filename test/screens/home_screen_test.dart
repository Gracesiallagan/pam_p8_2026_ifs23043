// test/screens/home_screen_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:pam_p8_ifs23043/data/models/api_response_model.dart';
import 'package:pam_p8_ifs23043/data/models/todo_model.dart';
import 'package:pam_p8_ifs23043/data/models/user_model.dart';
import 'package:pam_p8_ifs23043/data/services/auth_repository.dart';
import 'package:pam_p8_ifs23043/data/services/todo_repository.dart';
import 'package:pam_p8_ifs23043/features/home/home_screen.dart';
import 'package:pam_p8_ifs23043/providers/auth_provider.dart';
import 'package:pam_p8_ifs23043/providers/theme_provider.dart';
import 'package:pam_p8_ifs23043/providers/todo_provider.dart';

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

// ── Helper builder ────────────────────────────────────

Widget buildHomeScreenTest() {
  final authProvider = AuthProvider(repository: MockAuthRepository());
  final todoProvider = TodoProvider(repository: MockTodoRepository());
  final themeProvider = ThemeProvider();

  authProvider.login(username: 'ifs23043', password: 'pass');

  final router = GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
      GoRoute(path: '/todos', builder: (_, __) => const SizedBox()),
      GoRoute(path: '/todos/add', builder: (_, __) => const SizedBox()),
      GoRoute(path: '/todos/:id', builder: (_, __) => const SizedBox()),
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

// ── Tests ─────────────────────────────────────────────

void main() {
  group('HomeScreen', () {
    testWidgets('merender tanpa error', (tester) async {
      await tester.pumpWidget(buildHomeScreenTest());
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('menampilkan CustomScrollView', (tester) async {
      await tester.pumpWidget(buildHomeScreenTest());
      await tester.pumpAndSettle();
      expect(find.byType(CustomScrollView), findsOneWidget);
    });

    testWidgets('menampilkan teks "Ringkasan Todo"', (tester) async {
      await tester.pumpWidget(buildHomeScreenTest());
      await tester.pumpAndSettle();
      expect(find.text('Ringkasan Todo'), findsOneWidget);
    });

    testWidgets('menampilkan LinearProgressIndicator', (tester) async {
      await tester.pumpWidget(buildHomeScreenTest());
      await tester.pumpAndSettle();
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
    });

    testWidgets('menampilkan label "Total", "Selesai", "Belum"', (tester) async {
      await tester.pumpWidget(buildHomeScreenTest());
      await tester.pumpAndSettle();
      expect(find.text('Total'), findsOneWidget);
      expect(find.text('Selesai'), findsOneWidget);
      expect(find.text('Belum'), findsOneWidget);
    });

    testWidgets('menampilkan teks "Todo Terbaru"', (tester) async {
      await tester.pumpWidget(buildHomeScreenTest());
      await tester.pumpAndSettle();
      expect(find.text('Todo Terbaru'), findsOneWidget);
    });

    testWidgets('menampilkan tombol "Lihat Semua"', (tester) async {
      await tester.pumpWidget(buildHomeScreenTest());
      await tester.pumpAndSettle();
      expect(find.text('Lihat Semua'), findsOneWidget);
    });

    testWidgets('menampilkan ikon toggle tema di AppBar', (tester) async {
      await tester.pumpWidget(buildHomeScreenTest());
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate((w) =>
            w is Icon &&
            (w.icon == Icons.dark_mode_outlined ||
                w.icon == Icons.light_mode_outlined)),
        findsOneWidget,
      );
    });

    testWidgets('menampilkan ikon logout di AppBar', (tester) async {
      await tester.pumpWidget(buildHomeScreenTest());
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.logout_rounded), findsOneWidget);
    });

    testWidgets('halaman dapat di-refresh dengan pull-to-refresh', (tester) async {
      await tester.pumpWidget(buildHomeScreenTest());
      await tester.pumpAndSettle();
      expect(find.byType(RefreshIndicator), findsOneWidget);
    });
  });
}
