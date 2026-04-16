// test/widget/loading_widget_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pam_p8_ifs23043/shared/widgets/loading_widget.dart';

void main() {
  group('LoadingWidget', () {
    testWidgets('merender tanpa error', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: LoadingWidget())),
      );
      expect(find.byType(LoadingWidget), findsOneWidget);
    });

    testWidgets('menampilkan CircularProgressIndicator', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: LoadingWidget())),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('menampilkan teks pesan jika message tidak null', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: LoadingWidget(message: 'Memuat data...')),
        ),
      );
      expect(find.text('Memuat data...'), findsOneWidget);
    });

    testWidgets('tidak menampilkan teks jika message null', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: LoadingWidget())),
      );
      expect(find.byType(Text), findsNothing);
    });

    testWidgets('widget berada di posisi tengah layar', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: LoadingWidget())),
      );
      expect(find.byType(Center), findsWidgets);
    });

    testWidgets('menampilkan Column sebagai wrapper', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
            home: Scaffold(body: LoadingWidget(message: 'Loading...'))),
      );
      expect(find.byType(Column), findsWidgets);
    });
  });
}
