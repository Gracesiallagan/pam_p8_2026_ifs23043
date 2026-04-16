// test/unit/todo_model_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:pam_p8_ifs23043/data/models/todo_model.dart';

void main() {
  group('TodoModel', () {
    const uuid = '550e8400-e29b-41d4-a716-446655440000';

    final todo = TodoModel(
      id: uuid,
      title: 'Belajar Flutter',
      description: 'Belajar membuat aplikasi todo dengan Flutter.',
      isDone: false,
    );

    test('membuat objek dengan semua field yang benar', () {
      expect(todo.id, equals(uuid));
      expect(todo.title, equals('Belajar Flutter'));
      expect(todo.isDone, isFalse);
      expect(todo.urlCover, isNull);
    });

    test('fromJson memetakan semua field dengan benar', () {
      final json = {
        'id': uuid,
        'title': 'Belajar Flutter',
        'description': 'Belajar membuat aplikasi todo dengan Flutter.',
        'isDone': false,
        'urlCover': null,
        'createdAt': '2024-01-01T00:00:00Z',
        'updatedAt': '2024-01-01T00:00:00Z',
      };

      final result = TodoModel.fromJson(json);
      expect(result.id, equals(uuid));
      expect(result.title, equals('Belajar Flutter'));
      expect(result.isDone, isFalse);
    });

    test('fromJson menggunakan nilai default jika field null', () {
      final json = {
        'id': uuid,
        'title': null,
        'description': null,
        'isDone': null,
        'createdAt': null,
        'updatedAt': null,
      };

      final result = TodoModel.fromJson(json);
      expect(result.title, equals(''));
      expect(result.description, equals(''));
      expect(result.isDone, isFalse);
    });

    test('fromJson memetakan urlCover jika ada', () {
      final json = {
        'id': uuid,
        'title': 'Todo dengan Cover',
        'description': 'desc',
        'isDone': false,
        'urlCover': 'uploads/todos/cover.jpg',
        'createdAt': '2024-01-01T00:00:00Z',
        'updatedAt': '2024-01-01T00:00:00Z',
      };

      final result = TodoModel.fromJson(json);
      expect(result.urlCover, equals('uploads/todos/cover.jpg'));
    });

    test('fromJson memetakan createdAt sebagai DateTime', () {
      final json = {
        'id': uuid,
        'title': 'Test',
        'description': 'desc',
        'isDone': false,
        'createdAt': '2024-01-01T00:00:00Z',
        'updatedAt': '2024-01-01T00:00:00Z',
      };

      final result = TodoModel.fromJson(json);
      expect(result.createdAt, isA<DateTime>());
    });

    test('isDone bisa bernilai true', () {
      final t = TodoModel(
        id: 'id-002',
        title: 'Todo Selesai',
        description: 'desc',
        isDone: true,
      );
      expect(t.isDone, isTrue);
    });

    test('copyWith mengubah field yang diberikan', () {
      final updated = todo.copyWith(title: 'Flutter Lanjut', isDone: true);
      expect(updated.title, equals('Flutter Lanjut'));
      expect(updated.isDone, isTrue);
      expect(updated.id, equals(uuid));
    });

    test('copyWith tidak mengubah field yang tidak diberikan', () {
      final updated = todo.copyWith(isDone: true);
      expect(updated.title, equals(todo.title));
      expect(updated.description, equals(todo.description));
    });
  });
}
