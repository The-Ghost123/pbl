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

    // Switch to Keranjang tab and verify initial items & summary.
    await tester.tap(find.text('Keranjang'));
    await tester.pumpAndSettle();

    expect(find.text('Subtotal'), findsOneWidget);
    expect(find.text('Rp15.000'), findsOneWidget);
    expect(find.text('Rp18.000'), findsOneWidget);
  });
}
