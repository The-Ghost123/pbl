import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pbl/app.dart';

void main() {
  testWidgets('OISHI splash navigates to login and main home shell',
      (WidgetTester tester) async {
    await tester.pumpWidget(const OishiApp());

    // Splash screen renders OISHI branding and CTA.
    expect(find.text('OISHI'), findsOneWidget);
    expect(find.text('Pesan Makanan Favoritmu'), findsOneWidget);
    expect(find.text('Mulai Pesan'), findsOneWidget);

    // Tap Mulai Pesan to go to Login screen.
    await tester.tap(find.text('Mulai Pesan'));
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke Akun'), findsOneWidget);
    expect(find.text('Lanjutkan dengan Google'), findsOneWidget);

    // Tap Masuk ke Akun to enter MainShell (Beranda).
    await tester.tap(find.text('Masuk ke Akun'));
    await tester.pumpAndSettle();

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
