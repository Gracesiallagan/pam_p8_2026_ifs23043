// lib/providers/todo_provider.dart

import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import '../data/models/todo_model.dart';
import '../data/services/todo_repository.dart';

enum TodoStatus { initial, loading, loaded, error }

enum TodoFilter { all, done, pending }

class TodoProvider extends ChangeNotifier {
  TodoProvider({TodoRepository? repository})
      : _repository = repository ?? TodoRepository();

  final TodoRepository _repository;

  // ── State ──────────────────────────────────────
  TodoStatus _status = TodoStatus.initial;
  String _errorMessage = '';
  List<TodoModel> _todos = [];
  TodoModel? _selectedTodo;
  String _searchQuery = '';
  TodoFilter _filter = TodoFilter.all;

  // ── Pagination ─────────────────────────────────
  int _currentPage = 1;
  static const int _perPage = 10;
  bool _hasMore = true;
  bool _isLoadingMore = false;

  // ── Getters ────────────────────────────────────
  TodoStatus get status => _status;
  String get errorMessage => _errorMessage;
  TodoModel? get selectedTodo => _selectedTodo;
  String get searchQuery => _searchQuery;
  TodoFilter get filter => _filter;
  bool get hasMore => _hasMore;
  bool get isLoadingMore => _isLoadingMore;

  List<TodoModel> get todos {
    switch (_filter) {
      case TodoFilter.done:
        return _todos.where((t) => t.isDone).toList();
      case TodoFilter.pending:
        return _todos.where((t) => !t.isDone).toList();
      case TodoFilter.all:
        return List.unmodifiable(_todos);
    }
  }

  int get totalTodos => _todos.length;
  int get doneTodos => _todos.where((t) => t.isDone).length;
  int get pendingTodos => _todos.where((t) => !t.isDone).length;
  double get donePercent => totalTodos == 0 ? 0 : doneTodos / totalTodos;

  // ── Load Todos (with pagination) ───────────────
  Future<void> loadTodos({
    required String authToken,
    bool refresh = true,
  }) async {
    if (refresh) {
      _currentPage = 1;
      _hasMore = true;
      _todos = [];
      _status = TodoStatus.loading;
      notifyListeners();
    }

    final result = await _repository.getTodos(
      authToken: authToken,
      search: _searchQuery,
      page: _currentPage,
      perPage: _perPage,
    );

    if (result.success && result.data != null) {
      final newItems = result.data!;
      if (refresh) {
        _todos = newItems;
      } else {
        _todos = [..._todos, ...newItems];
      }
      _hasMore = newItems.length >= _perPage;
      _status = TodoStatus.loaded;
    } else {
      _status = TodoStatus.error;
      _errorMessage = result.message;
    }
    notifyListeners();
  }

  // ── Load More (pagination) ─────────────────────
  Future<void> loadMore({required String authToken}) async {
    if (_isLoadingMore || !_hasMore) return;
    _isLoadingMore = true;
    _currentPage++;
    notifyListeners();

    final result = await _repository.getTodos(
      authToken: authToken,
      search: _searchQuery,
      page: _currentPage,
      perPage: _perPage,
    );

    if (result.success && result.data != null) {
      final newItems = result.data!;
      _todos = [..._todos, ...newItems];
      _hasMore = newItems.length >= _perPage;
    } else {
      _currentPage--; // rollback on error
      _errorMessage = result.message;
    }
    _isLoadingMore = false;
    notifyListeners();
  }

  // ── Load Single Todo ───────────────────────────
  Future<void> loadTodoById({
    required String authToken,
    required String todoId,
  }) async {
    _status = TodoStatus.loading;
    notifyListeners();

    final result = await _repository.getTodoById(
      authToken: authToken,
      todoId: todoId,
    );

    if (result.success && result.data != null) {
      _selectedTodo = result.data;
      _status = TodoStatus.loaded;
    } else {
      _status = TodoStatus.error;
      _errorMessage = result.message;
    }
    notifyListeners();
  }

  // ── Add Todo ───────────────────────────────────
  Future<bool> addTodo({
    required String authToken,
    required String title,
    required String description,
  }) async {
    final result = await _repository.createTodo(
      authToken: authToken,
      title: title,
      description: description,
    );
    if (result.success) {
      return true;
    }
    _errorMessage = result.message;
    notifyListeners();
    return false;
  }

  // ── Edit Todo ──────────────────────────────────
  Future<bool> editTodo({
    required String authToken,
    required String todoId,
    required String title,
    required String description,
    required bool isDone,
  }) async {
    final result = await _repository.updateTodo(
      authToken: authToken,
      todoId: todoId,
      title: title,
      description: description,
      isDone: isDone,
    );
    if (result.success) {
      // Update local list optimistically
      final idx = _todos.indexWhere((t) => t.id == todoId);
      if (idx != -1) {
        _todos[idx] = _todos[idx].copyWith(
          title: title,
          description: description,
          isDone: isDone,
        );
        notifyListeners();
      }
      return true;
    }
    _errorMessage = result.message;
    notifyListeners();
    return false;
  }

  // ── Update Cover ───────────────────────────────
  Future<bool> updateCover({
    required String authToken,
    required String todoId,
    File? imageFile,
    Uint8List? imageBytes,
    String imageFilename = 'cover.jpg',
  }) async {
    final result = await _repository.updateTodoCover(
      authToken: authToken,
      todoId: todoId,
      imageFile: imageFile,
      imageBytes: imageBytes,
      imageFilename: imageFilename,
    );
    if (result.success) {
      // Reload the selected todo to get updated cover URL
      await loadTodoById(authToken: authToken, todoId: todoId);
      return true;
    }
    _errorMessage = result.message;
    notifyListeners();
    return false;
  }

  // ── Remove Todo ────────────────────────────────
  Future<bool> removeTodo({
    required String authToken,
    required String todoId,
  }) async {
    final result = await _repository.deleteTodo(
      authToken: authToken,
      todoId: todoId,
    );
    if (result.success) {
      _todos.removeWhere((t) => t.id == todoId);
      if (_selectedTodo?.id == todoId) _selectedTodo = null;
      notifyListeners();
      return true;
    }
    _errorMessage = result.message;
    notifyListeners();
    return false;
  }

  // ── Search & Filter ────────────────────────────
  void updateSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setFilter(TodoFilter filter) {
    _filter = filter;
    notifyListeners();
  }

  void clearSelectedTodo() {
    _selectedTodo = null;
    notifyListeners();
  }
}