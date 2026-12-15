import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pbl/app.dart';
import 'package:pbl/data/mock/oishi_mock_data.dart';
import 'package:pbl/data/models/menu_item.dart';
import 'package:pbl/data/services/oishi_api_service.dart';
import 'package:pbl/screens/auth/login_screen.dart';
import 'package:pbl/screens/main_shell.dart';
import 'package:pbl/state/app_state.dart';

class _FakeOishiApiService extends OishiApiService {
  @override
  Future<Map<String, dynamic>> login({
    required String phone,
    required String password,
  }) async {
    accessToken = 'fake-jwt-token';
    return {
      'name': 'Nama Pengguna',
      'phone': phone,
      'email': 'customer@oishi.id',
      'points': 120,
    };
  }

  @override
  Future<Map<String, dynamic>> getMe() async {
    return {
      'name': 'Nama Pengguna',
      'phone': '081234567890',
      'email': 'customer@oishi.id',
      'points': 120,
    };
  }

  @override
  Future<List<MenuItem>> fetchMenu({
    MenuCategory? category,
    String? search,
  }) async =>
      OishiMockData.menuItems;

  @override
  Future<List<CartItem>> fetchCart() async => OishiMockData.initialCart;

  @override
  Future<List<VoucherItem>> fetchVouchers() async => OishiMockData.vouchers;

  @override
  Future<List<OrderRecord>> fetchMyOrders() async =>
      OishiMockData.initialOrders;

  @override
  void connectOrdersSocket({
    required void Function(String orderNumber, String status) onOrderUpdated,
  }) {}
}

void main() {
  testWidgets(
      'OISHI splash navigates to phone login without Google or email',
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
  });

  testWidgets('Phone + password login navigates to MainShell',
      (WidgetTester tester) async {
    final appState = AppState(api: _FakeOishiApiService());
    addTearDown(appState.dispose);

    await tester.pumpWidget(
      AppStateScope(
        notifier: appState,
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '081234567890');
    await tester.enterText(fields.at(1), 'Oishi123!');
    await tester.tap(find.text('Masuk ke Akun'));
    await tester.pumpAndSettle();

    expect(find.text('Kategori Menu'), findsOneWidget);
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

    expect(find.text('Halo, Nama!'), findsOneWidget);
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
