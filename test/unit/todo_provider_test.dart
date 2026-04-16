// test/unit/todo_provider_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:pam_p8_ifs23043/data/models/api_response_model.dart';
import 'package:pam_p8_ifs23043/data/models/todo_model.dart';
import 'package:pam_p8_ifs23043/data/services/todo_repository.dart';
import 'package:pam_p8_ifs23043/providers/todo_provider.dart';

class MockTodoRepository extends TodoRepository {
  MockTodoRepository({
    required this.mockTodos,
    this.shouldFail = false,
  });

  final List<TodoModel> mockTodos;
  final bool shouldFail;

  @override
  Future<ApiResponse<List<TodoModel>>> getTodos({
    required String authToken,
    String search = '',
    int page = 1,
    int perPage = 10,
  }) async {
    if (shouldFail) {
      return ApiResponse(success: false, message: 'Gagal terhubung ke server.');
    }
    final start = (page - 1) * perPage;
    if (start >= mockTodos.length) {
      return ApiResponse(success: true, message: 'OK', data: []);
    }
    final end = (start + perPage).clamp(0, mockTodos.length);
    return ApiResponse(success: true, message: 'OK', data: mockTodos.sublist(start, end));
  }

  @override
  Future<ApiResponse<String>> createTodo({
    required String authToken,
    required String title,
    required String description,
  }) async {
    if (shouldFail) {
      return ApiResponse(success: false, message: 'Gagal menambahkan todo.');
    }
    return ApiResponse(success: true, message: 'Berhasil', data: 'new-todo-uuid');
  }

  @override
  Future<ApiResponse<void>> updateTodo({
    required String authToken,
    required String todoId,
    required String title,
    required String description,
    required bool isDone,
  }) async {
    if (shouldFail) {
      return ApiResponse(success: false, message: 'Gagal mengubah todo.');
    }
    return ApiResponse(success: true, message: 'Berhasil');
  }

  @override
  Future<ApiResponse<void>> deleteTodo({
    required String authToken,
    required String todoId,
  }) async {
    if (shouldFail) {
      return ApiResponse(success: false, message: 'Gagal menghapus todo.');
    }
    return ApiResponse(success: true, message: 'Berhasil');
  }

  @override
  Future<ApiResponse<TodoModel>> getTodoById({
    required String authToken,
    required String todoId,
  }) async {
    if (shouldFail) {
      return ApiResponse(success: false, message: 'Gagal mengambil todo.');
    }
    final found = mockTodos.where((t) => t.id == todoId).firstOrNull;
    if (found == null) {
      return ApiResponse(success: false, message: 'Todo tidak ditemukan.');
    }
    return ApiResponse(success: true, message: 'OK', data: found);
  }
}

final _testTodos = [
  TodoModel(id: 'uuid-1', title: 'Belajar Flutter', description: 'desc 1', isDone: false),
  TodoModel(id: 'uuid-2', title: 'Buat Laporan',    description: 'desc 2', isDone: true),
  TodoModel(id: 'uuid-3', title: 'Olahraga Pagi',   description: 'desc 3', isDone: false),
];

void main() {
  group('TodoProvider', () {
    late TodoProvider provider;

    setUp(() {
      provider = TodoProvider(
        repository: MockTodoRepository(mockTodos: _testTodos),
      );
    });

    tearDown(() {
      provider.dispose();
    });

    // ── Status Awal ───────────────────────────────────
    test('status awal adalah initial', () {
      expect(provider.status, equals(TodoStatus.initial));
    });

    test('filter awal adalah all', () {
      expect(provider.filter, equals(TodoFilter.all));
    });

    test('todos awal kosong', () {
      expect(provider.todos, isEmpty);
    });

    test('totalTodos awal adalah 0', () {
      expect(provider.totalTodos, equals(0));
    });

    test('doneTodos awal adalah 0', () {
      expect(provider.doneTodos, equals(0));
    });

    test('pendingTodos awal adalah 0', () {
      expect(provider.pendingTodos, equals(0));
    });

    // ── loadTodos ─────────────────────────────────────
    test('loadTodos berhasil mengubah status ke loaded', () async {
      await provider.loadTodos(authToken: 'token-test');
      expect(provider.status, equals(TodoStatus.loaded));
      expect(provider.todos.length, equals(3));
    });

    test('loadTodos gagal mengubah status ke error', () async {
      provider = TodoProvider(
        repository: MockTodoRepository(mockTodos: [], shouldFail: true),
      );
      await provider.loadTodos(authToken: 'token-test');
      expect(provider.status, equals(TodoStatus.error));
      expect(provider.errorMessage, isNotEmpty);
    });

    test('loadTodos refresh mereset data lama', () async {
      await provider.loadTodos(authToken: 'token-test');
      await provider.loadTodos(authToken: 'token-test');
      expect(provider.todos.length, equals(3));
    });

    // ── Stats ─────────────────────────────────────────
    test('doneTodos benar setelah loadTodos', () async {
      await provider.loadTodos(authToken: 'token-test');
      expect(provider.doneTodos, equals(1));
    });

    test('pendingTodos benar setelah loadTodos', () async {
      await provider.loadTodos(authToken: 'token-test');
      expect(provider.pendingTodos, equals(2));
    });

    test('totalTodos benar setelah loadTodos', () async {
      await provider.loadTodos(authToken: 'token-test');
      expect(provider.totalTodos, equals(3));
    });

    // ── Filter ────────────────────────────────────────
    test('setFilter ke done hanya menampilkan todo selesai', () async {
      await provider.loadTodos(authToken: 'token-test');
      provider.setFilter(TodoFilter.done);
      expect(provider.todos.every((t) => t.isDone), isTrue);
    });

    test('setFilter ke pending hanya menampilkan todo belum selesai', () async {
      await provider.loadTodos(authToken: 'token-test');
      provider.setFilter(TodoFilter.pending);
      expect(provider.todos.every((t) => !t.isDone), isTrue);
    });

    test('setFilter ke all menampilkan semua todo', () async {
      await provider.loadTodos(authToken: 'token-test');
      provider.setFilter(TodoFilter.done);
      provider.setFilter(TodoFilter.all);
      expect(provider.todos.length, equals(3));
    });

    // ── Search ────────────────────────────────────────
    test('updateSearchQuery mengubah nilai searchQuery', () {
      provider.updateSearchQuery('flutter');
      expect(provider.searchQuery, equals('flutter'));
    });

    // ── addTodo ───────────────────────────────────────
    test('addTodo berhasil mengembalikan true', () async {
      final result = await provider.addTodo(
        authToken: 'token-test',
        title: 'Todo Baru',
        description: 'Deskripsi todo baru',
      );
      expect(result, isTrue);
    });

    test('addTodo gagal mengembalikan false dan errorMessage terisi', () async {
      provider = TodoProvider(
        repository: MockTodoRepository(mockTodos: [], shouldFail: true),
      );
      final result = await provider.addTodo(
        authToken: 'token-test',
        title: 'Todo Baru',
        description: 'desc',
      );
      expect(result, isFalse);
      expect(provider.errorMessage, isNotEmpty);
    });

    // ── removeTodo ────────────────────────────────────
    test('removeTodo berhasil menghapus item dari list', () async {
      await provider.loadTodos(authToken: 'token-test');
      final result = await provider.removeTodo(
          authToken: 'token-test', todoId: 'uuid-1');
      expect(result, isTrue);
      expect(provider.todos.any((t) => t.id == 'uuid-1'), isFalse);
    });

    test('removeTodo gagal mengembalikan false', () async {
      provider = TodoProvider(
        repository: MockTodoRepository(mockTodos: _testTodos, shouldFail: true),
      );
      final result = await provider.removeTodo(
          authToken: 'token-test', todoId: 'uuid-1');
      expect(result, isFalse);
    });

    // ── Pagination ────────────────────────────────────
    test('hasMore adalah false jika data kurang dari perPage', () async {
      await provider.loadTodos(authToken: 'token-test');
      expect(provider.hasMore, isFalse);
    });

    test('isLoadingMore awal adalah false', () {
      expect(provider.isLoadingMore, isFalse);
    });

    // ── donePercent ───────────────────────────────────
    test('donePercent adalah 0 saat tidak ada todo', () {
      expect(provider.donePercent, equals(0));
    });

    test('donePercent benar setelah loadTodos', () async {
      await provider.loadTodos(authToken: 'token-test');
      expect(provider.donePercent, closeTo(1 / 3, 0.01));
    });
  });
}
