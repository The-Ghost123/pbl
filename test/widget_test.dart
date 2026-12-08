import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pbl/app.dart';
import 'package:pbl/screens/main_shell.dart';
import 'package:pbl/state/app_state.dart';

void main() {
  testWidgets(
      'OISHI splash navigates to phone login without Google or email and enters home',
      (WidgetTester tester) async {
    await tester.pumpWidget(const OishiApp());

    // Splash screen renders OISHI branding and CTA.
    expect(find.text('OISHI'), findsOneWidget);
    expect(find.text('Pesan Makanan Favoritmu'), findsOneWidget);
    expect(find.text('Mulai Pesan'), findsOneWidget);

    // Tap Mulai Pesan to go to Login screen.
    await tester.tap(find.text('Mulai Pesan'));
    await tester.pumpAndSettle();

    expect(find.text('Nomor HP'), findsOneWidget);
    expect(find.text('Kata Sandi'), findsOneWidget);
    expect(find.text('Masuk ke Akun'), findsOneWidget);
    expect(find.text('Email atau Nomor HP'), findsNothing);
    expect(find.text('Lanjutkan dengan Google'), findsNothing);

    // Tap Masuk ke Akun to enter MainShell (Beranda).
    await tester.tap(find.text('Masuk ke Akun'));
    await tester.pumpAndSettle();

    expect(find.text('Halo, Selamat Datang!'), findsOneWidget);
  });

  testWidgets('Main home shell renders and switches to cart', (
    WidgetTester tester,
  ) async {
    final appState = AppState();
    addTearDown(appState.dispose);
    await tester.pumpWidget(
      AppStateScope(
        notifier: appState,
        child: const MaterialApp(home: MainShell()),
      ),
    );

    expect(find.text('Halo, Selamat Datang!'), findsOneWidget);
    expect(find.text('Kategori Menu'), findsOneWidget);
    expect(find.text('Menu Favorit'), findsOneWidget);
    expect(find.text('Lontong Gulai Cubadak'), findsOneWidget);

    final pillFinder = find.byKey(const ValueKey('sliding_pill_indicator'));
    expect(pillFinder, findsOneWidget);
    final initialPillLeft = tester.getTopLeft(pillFinder).dx;

    // Switch to Keranjang tab and verify pill slides right & cart summary renders.
    await tester.tap(find.byTooltip('Keranjang'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 160));
    final midSlideLeft = tester.getTopLeft(pillFinder).dx;
    expect(midSlideLeft, greaterThan(initialPillLeft));

    await tester.pumpAndSettle();
    final finalPillLeft = tester.getTopLeft(pillFinder).dx;
    expect(finalPillLeft, greaterThan(midSlideLeft));

    expect(find.text('Subtotal'), findsOneWidget);
    expect(find.text('Rp15.000'), findsOneWidget);
    expect(find.text('Rp18.000'), findsOneWidget);
  });
}
