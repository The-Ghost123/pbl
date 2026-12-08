import 'package:flutter/material.dart';

import '../data/mock/oishi_mock_data.dart';
import '../data/models/menu_item.dart';

/// Shared application state managing cart, orders, vouchers, user session,
/// and bottom-navigation tabs.
class AppState extends ChangeNotifier {
  AppState()
      : _cartItems = List<CartItem>.from(OishiMockData.initialCart),
        _orders = List<OrderRecord>.from(OishiMockData.initialOrders);

  static const int baseDeliveryFee = 3000;

  int _currentTabIndex = 0;
  String _userName = 'Nama Pengguna';
  String _userPhone = '0812-3456-7890';
  String _userEmail = 'nama@email.com';
  String _deliveryAddress = 'Jl. Khatib Sulaiman No. 123, Padang';
  String _addressDetail = 'Rumah • Nama penerima • 08xx xxxx xxxx';
  int _points = 120;
  VoucherItem? _appliedVoucher;

  final List<CartItem> _cartItems;
  final List<OrderRecord> _orders;

  int get currentTabIndex => _currentTabIndex;
  String get userName => _userName;
  String get userPhone => _userPhone;
  String get userEmail => _userEmail;
  String get deliveryAddress => _deliveryAddress;
  String get addressDetail => _addressDetail;
  int get points => _points;
  VoucherItem? get appliedVoucher => _appliedVoucher;
  List<CartItem> get cartItems => List.unmodifiable(_cartItems);
  List<OrderRecord> get orders => List.unmodifiable(_orders);

  int get totalCartCount =>
      _cartItems.fold(0, (sum, item) => sum + item.quantity);

  int get subtotal => _cartItems.fold(0, (sum, item) => sum + item.subtotal);

  int get deliveryFee => _cartItems.isEmpty ? 0 : baseDeliveryFee;

  int get voucherDiscount {
    final voucher = _appliedVoucher;
    if (voucher == null || _cartItems.isEmpty) return 0;
    return voucher.computeDiscount(
      subtotal: subtotal,
      deliveryFee: deliveryFee,
    );
  }

  int get totalPayment =>
      (subtotal + deliveryFee - voucherDiscount).clamp(0, 999999999);

  void setTabIndex(int index) {
    if (_currentTabIndex == index) return;
    _currentTabIndex = index;
    notifyListeners();
  }

  void updateUserSession({
    String? name,
    String? phone,
    String? email,
  }) {
    if (name != null && name.trim().isNotEmpty) _userName = name.trim();
    if (phone != null && phone.trim().isNotEmpty) _userPhone = phone.trim();
    if (email != null && email.trim().isNotEmpty) _userEmail = email.trim();
    notifyListeners();
  }

  void updateAddress({required String address, required String detail}) {
    if (address.trim().isNotEmpty) _deliveryAddress = address.trim();
    if (detail.trim().isNotEmpty) _addressDetail = detail.trim();
    notifyListeners();
  }

  void addToCart(MenuItem item, {int quantity = 1, String note = ''}) {
    final index = _cartItems.indexWhere((e) => e.menuItem.id == item.id);
    if (index >= 0) {
      final existing = _cartItems[index];
      _cartItems[index] = existing.copyWith(
        quantity: existing.quantity + quantity,
        note: note.isNotEmpty ? note : existing.note,
      );
    } else {
      _cartItems.add(CartItem(menuItem: item, quantity: quantity, note: note));
    }
    notifyListeners();
  }

  void updateCartQuantity(String menuId, int delta) {
    final index = _cartItems.indexWhere((e) => e.menuItem.id == menuId);
    if (index < 0) return;

    final nextQty = _cartItems[index].quantity + delta;
    if (nextQty <= 0) {
      _cartItems.removeAt(index);
    } else {
      _cartItems[index] = _cartItems[index].copyWith(quantity: nextQty);
    }
    notifyListeners();
  }

  void applyVoucher(VoucherItem? voucher) {
    _appliedVoucher = voucher;
    notifyListeners();
  }

  OrderRecord placeOrder({
    required String paymentMethod,
    String note = '',
  }) {
    final nextCode = '#OS${(123457 + _orders.length).toString()}';
    final record = OrderRecord(
      orderNumber: nextCode,
      dateLabel: 'Hari ini, Baru saja',
      items: List<CartItem>.from(_cartItems),
      totalAmount: totalPayment,
      paymentMethod: paymentMethod,
      address: _deliveryAddress,
      status: OrderStatus.diterima,
      note: note,
    );
    _orders.insert(0, record);
    _points += 15;
    _cartItems.clear();
    _appliedVoucher = null;
    notifyListeners();
    return record;
  }
}

/// Provides [AppState] to descendant widgets without external packages.
class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState notifier,
    required super.child,
  }) : super(notifier: notifier);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'No AppStateScope found in context');
    return scope!.notifier!;
  }
}
