// test/unit/user_model_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:pam_p8_ifs23043/data/models/user_model.dart';

void main() {
  group('UserModel', () {
    const uuid = 'user-uuid-550e8400';

    final user = UserModel(
      id: uuid,
      name: 'Geres Evelin',
      username: 'ifs23043',
      createdAt: '2024-01-01T00:00:00Z',
      updatedAt: '2024-01-01T00:00:00Z',
    );

    test('membuat objek dengan semua field yang benar', () {
      expect(user.id, equals(uuid));
      expect(user.name, equals('Geres Evelin'));
      expect(user.username, equals('ifs23043'));
      expect(user.urlPhoto, isNull);
      expect(user.bio, isNull);
    });

    test('fromJson memetakan semua field dengan benar', () {
      final json = {
        'id': uuid,
        'name': 'Geres Evelin',
        'username': 'ifs23043',
        'photo': null,
        'bio': null,
        'createdAt': '2024-01-01T00:00:00Z',
        'updatedAt': '2024-01-01T00:00:00Z',
      };

      final result = UserModel.fromJson(json);
      expect(result.id, equals(uuid));
      expect(result.name, equals('Geres Evelin'));
      expect(result.username, equals('ifs23043'));
      expect(result.urlPhoto, isNull);
      expect(result.bio, isNull);
    });

    test('fromJson memetakan urlPhoto dari field photo', () {
      final json = {
        'id': uuid,
        'name': 'Geres Evelin',
        'username': 'ifs23043',
        'photo': 'uploads/users/photo.jpg',
        'bio': 'Mahasiswa Informatika',
        'createdAt': '2024-01-01T00:00:00Z',
        'updatedAt': '2024-01-01T00:00:00Z',
      };

      final result = UserModel.fromJson(json);
      expect(result.urlPhoto, equals('uploads/users/photo.jpg'));
      expect(result.bio, equals('Mahasiswa Informatika'));
    });

    test('fromJson menangani bio null dengan benar', () {
      final json = {
        'id': uuid,
        'name': 'Test User',
        'username': 'testuser',
        'createdAt': '',
        'updatedAt': '',
      };

      final result = UserModel.fromJson(json);
      expect(result.bio, isNull);
    });
  });
}
