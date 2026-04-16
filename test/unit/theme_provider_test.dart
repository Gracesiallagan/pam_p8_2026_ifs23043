// test/unit/theme_provider_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pam_p8_ifs23043/providers/theme_provider.dart';

void main() {
  group('ThemeProvider', () {
    late ThemeProvider provider;

    setUp(() {
      provider = ThemeProvider();
    });

    tearDown(() {
      provider.dispose();
    });

    test('themeMode awal tidak null', () {
      expect(provider.themeMode, isNotNull);
    });

    test('isDark awal adalah false (light mode default)', () {
      expect(provider.isDark, isFalse);
    });

    test('toggleTheme mengubah isDark dari false ke true', () async {
      expect(provider.isDark, isFalse);
      await provider.toggleTheme();
      expect(provider.isDark, isTrue);
    });

    test('toggleTheme dua kali kembali ke light', () async {
      await provider.toggleTheme();
      await provider.toggleTheme();
      expect(provider.isDark, isFalse);
    });

    test('themeMode adalah ThemeMode.dark setelah toggleTheme', () async {
      await provider.toggleTheme();
      expect(provider.themeMode, equals(ThemeMode.dark));
    });

    test('themeMode adalah ThemeMode.light setelah dua kali toggleTheme', () async {
      await provider.toggleTheme();
      await provider.toggleTheme();
      expect(provider.themeMode, equals(ThemeMode.light));
    });

    test('toggleTheme memanggil listener', () async {
      int callCount = 0;
      provider.addListener(() => callCount++);
      await provider.toggleTheme();
      expect(callCount, greaterThan(0));
    });
  });
}
