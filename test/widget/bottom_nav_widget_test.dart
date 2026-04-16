// test/widget/bottom_nav_widget_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pam_p8_ifs23043/shared/widgets/bottom_nav_widget.dart';
import 'package:pam_p8_ifs23043/shared/shell_scaffold.dart';

Widget buildNavTestApp(String initialRoute) {
  final router = GoRouter(
    initialLocation: initialRoute,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, __, shell) => ShellScaffold(child: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/home',
                builder: (_, __) => const SizedBox(key: Key('home'))),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/todos',
                builder: (_, __) => const SizedBox(key: Key('todos'))),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/profile',
                builder: (_, __) => const SizedBox(key: Key('profile'))),
          ]),
        ],
      ),
    ],
  );

  return MaterialApp.router(routerConfig: router);
}

void main() {
  group('BottomNavWidget', () {
    testWidgets('merender tiga item navigasi', (tester) async {
      await tester.pumpWidget(buildNavTestApp('/home'));
      await tester.pumpAndSettle();
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Todos'), findsOneWidget);
      expect(find.text('Profil'), findsOneWidget);
    });

    testWidgets('menampilkan NavigationBar sebagai bottom bar', (tester) async {
      await tester.pumpWidget(buildNavTestApp('/home'));
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('menampilkan ikon Home', (tester) async {
      await tester.pumpWidget(buildNavTestApp('/home'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.home_outlined), findsOneWidget);
    });

    testWidgets('menekan Todos menavigasi ke halaman Todos', (tester) async {
      await tester.pumpWidget(buildNavTestApp('/home'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Todos'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('todos')), findsOneWidget);
    });

    testWidgets('menekan Profil menavigasi ke halaman Profile', (tester) async {
      await tester.pumpWidget(buildNavTestApp('/home'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('profile')), findsOneWidget);
    });

    testWidgets('menekan tab yang sama tidak menyebabkan error', (tester) async {
      await tester.pumpWidget(buildNavTestApp('/home'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('home')), findsOneWidget);
    });
  });
}
