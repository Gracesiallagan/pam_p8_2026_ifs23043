// test/screens/todos_screen_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:pam_p8_ifs23043/data/models/api_response_model.dart';
import 'package:pam_p8_ifs23043/data/models/todo_model.dart';
import 'package:pam_p8_ifs23043/data/models/user_model.dart';
import 'package:pam_p8_ifs23043/data/services/auth_repository.dart';
import 'package:pam_p8_ifs23043/data/services/todo_repository.dart';
import 'package:pam_p8_ifs23043/features/todos/todos_screen.dart';
import 'package:pam_p8_ifs23043/providers/auth_provider.dart';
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
          id: 'u1',
          name: 'Geres',
          username: 'ifs23043',
          createdAt: '',
          updatedAt: '',
        ),
      );
}

class MockTodoRepository extends TodoRepository {
  final List<TodoModel> todos;
  MockTodoRepository(this.todos);

  @override
  Future<ApiResponse<List<TodoModel>>> getTodos({
    required String authToken,
    String search = '',
    int page = 1,
    int perPage = 10,
  }) async {
    var result = todos;
    return ApiResponse(success: true, message: 'OK', data: result);
  }
}

// ── Test todos ────────────────────────────────────────

final testTodos = [
  TodoModel(
    id: 'uuid-1',
    title: 'Belajar Flutter',
    description: 'desc 1',
    isDone: false,
  ),
  TodoModel(
    id: 'uuid-2',
    title: 'Buat Laporan',
    description: 'desc 2',
    isDone: true,
  ),
];

// ── Helper builder ────────────────────────────────────

Widget buildTodosScreenTest(List<TodoModel> todos) {
  final authProvider = AuthProvider(repository: MockAuthRepository());
  final todoProvider = TodoProvider(repository: MockTodoRepository(todos));

  authProvider.login(username: 'ifs23043', password: 'pass');

  final router = GoRouter(
    initialLocation: '/todos',
    routes: [
      GoRoute(path: '/todos', builder: (_, __) => const TodosScreen()),
      GoRoute(path: '/todos/add', builder: (_, __) => const SizedBox()),
      GoRoute(path: '/todos/:id', builder: (_, __) => const SizedBox()),
    ],
  );

  return MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: authProvider),
      ChangeNotifierProvider.value(value: todoProvider),
    ],
    child: MaterialApp.router(routerConfig: router),
  );
}

// ── Tests ─────────────────────────────────────────────

void main() {
  group('TodosScreen', () {
    testWidgets('merender tanpa error', (tester) async {
      await tester.pumpWidget(buildTodosScreenTest(testTodos));
      await tester.pumpAndSettle();
      expect(find.byType(TodosScreen), findsOneWidget);
    });

    testWidgets('menampilkan daftar todo dari API', (tester) async {
      await tester.pumpWidget(buildTodosScreenTest(testTodos));
      await tester.pumpAndSettle();
      expect(find.text('Belajar Flutter'), findsOneWidget);
      expect(find.text('Buat Laporan'), findsOneWidget);
    });

    testWidgets('menampilkan pesan kosong jika tidak ada todo', (tester) async {
      await tester.pumpWidget(buildTodosScreenTest([]));
      await tester.pumpAndSettle();
      expect(find.text('Belum ada todo'), findsOneWidget);
    });

    testWidgets('menampilkan FAB untuk tambah todo', (tester) async {
      await tester.pumpWidget(buildTodosScreenTest(testTodos));
      await tester.pumpAndSettle();
      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.byIcon(Icons.add_rounded), findsOneWidget);
    });

    testWidgets('menampilkan tiga FilterChip (Semua, Selesai, Belum)', (tester) async {
      await tester.pumpWidget(buildTodosScreenTest(testTodos));
      await tester.pumpAndSettle();
      expect(find.text('Semua'), findsOneWidget);
      expect(find.text('Selesai'), findsOneWidget);
      expect(find.text('Belum'), findsOneWidget);
    });

    testWidgets('menampilkan FilterChip widget', (tester) async {
      await tester.pumpWidget(buildTodosScreenTest(testTodos));
      await tester.pumpAndSettle();
      expect(find.byType(FilterChip), findsWidgets);
    });

    testWidgets('menampilkan ikon search di AppBar', (tester) async {
      await tester.pumpWidget(buildTodosScreenTest(testTodos));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.search_rounded), findsOneWidget);
    });

    testWidgets('menampilkan RefreshIndicator', (tester) async {
      await tester.pumpWidget(buildTodosScreenTest(testTodos));
      await tester.pumpAndSettle();
      expect(find.byType(RefreshIndicator), findsOneWidget);
    });

    testWidgets('menampilkan ListView saat ada todo', (tester) async {
      await tester.pumpWidget(buildTodosScreenTest(testTodos));
      await tester.pumpAndSettle();
      expect(find.byType(ListView), findsOneWidget);
    });

    testWidgets('FilterChip Selesai hanya menampilkan todo yang selesai', (tester) async {
      await tester.pumpWidget(buildTodosScreenTest(testTodos));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Selesai'));
      await tester.pumpAndSettle();
      expect(find.text('Buat Laporan'), findsOneWidget);
      expect(find.text('Belajar Flutter'), findsNothing);
    });

    testWidgets('FilterChip Belum hanya menampilkan todo yang belum selesai', (tester) async {
      await tester.pumpWidget(buildTodosScreenTest(testTodos));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Belum'));
      await tester.pumpAndSettle();
      expect(find.text('Belajar Flutter'), findsOneWidget);
      expect(find.text('Buat Laporan'), findsNothing);
    });
  });
}
