// test/widget/top_app_bar_widget_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pam_p8_ifs23043/shared/widgets/top_app_bar_widget.dart';

Widget buildTestApp({required Widget child}) {
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, __) => child),
  ]);
  return MaterialApp.router(routerConfig: router);
}

void main() {
  group('TopAppBarWidget', () {
    testWidgets('menampilkan judul dengan benar', (tester) async {
      await tester.pumpWidget(buildTestApp(
        child: const Scaffold(
          appBar: TopAppBarWidget(title: 'Delcom Todos'),
          body: SizedBox(),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Delcom Todos'), findsOneWidget);
    });

    testWidgets('tidak menampilkan tombol back secara default', (tester) async {
      await tester.pumpWidget(buildTestApp(
        child: const Scaffold(
          appBar: TopAppBarWidget(title: 'Home'),
          body: SizedBox(),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);
    });

    testWidgets('menampilkan tombol back saat showBackButton = true', (tester) async {
      await tester.pumpWidget(buildTestApp(
        child: const Scaffold(
          appBar: TopAppBarWidget(title: 'Detail', showBackButton: true),
          body: SizedBox(),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
    });

    testWidgets('menampilkan ikon search saat withSearch = true', (tester) async {
      await tester.pumpWidget(buildTestApp(
        child: const Scaffold(
          appBar: TopAppBarWidget(title: 'Todos', withSearch: true),
          body: SizedBox(),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.search_rounded), findsOneWidget);
    });

    testWidgets('tidak menampilkan ikon search secara default', (tester) async {
      await tester.pumpWidget(buildTestApp(
        child: const Scaffold(
          appBar: TopAppBarWidget(title: 'Home'),
          body: SizedBox(),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.search_rounded), findsNothing);
    });

    testWidgets('menekan search menampilkan TextField', (tester) async {
      await tester.pumpWidget(buildTestApp(
        child: const Scaffold(
          appBar: TopAppBarWidget(title: 'Todos', withSearch: true),
          body: SizedBox(),
        ),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.search_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('menekan back di mode search menutup search', (tester) async {
      await tester.pumpWidget(buildTestApp(
        child: const Scaffold(
          appBar: TopAppBarWidget(title: 'Todos', withSearch: true),
          body: SizedBox(),
        ),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.search_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('onSearchChanged dipanggil saat mengetik di search', (tester) async {
      String lastQuery = '';
      await tester.pumpWidget(buildTestApp(
        child: Scaffold(
          appBar: TopAppBarWidget(
            title: 'Todos',
            withSearch: true,
            onSearchChanged: (q) => lastQuery = q,
          ),
          body: const SizedBox(),
        ),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.search_rounded));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'flutter');
      await tester.pump();
      expect(lastQuery, equals('flutter'));
    });
  });
}
