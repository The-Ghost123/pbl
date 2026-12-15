import 'package:flutter/material.dart';

import '../data/mock/oishi_mock_data.dart';
import '../data/models/menu_item.dart';
import '../data/services/oishi_api_service.dart';

/// Shared application state managing auth, menu, cart, orders, vouchers,
/// and real-time order updates synced with the Oishi NestJS backend.
class AppState extends ChangeNotifier {
  AppState({OishiApiService? api}) : _api = api ?? OishiApiService();

  static const int baseDeliveryFee = 3000;

  final OishiApiService _api;

  int _currentTabIndex = 0;
  String _userName = 'Nama Pengguna';
  String _userPhone = '081234567890';
  String _userEmail = 'customer@oishi.id';
  String _deliveryAddress = 'Jl. Khatib Sulaiman No. 123, Padang';
  String _addressDetail = 'Rumah • Nama penerima • 08xx xxxx xxxx';
  int _points = 120;
  VoucherItem? _appliedVoucher;

  List<MenuItem> _menuItems = List<MenuItem>.from(OishiMockData.menuItems);
  List<VoucherItem> _vouchers = List<VoucherItem>.from(OishiMockData.vouchers);
  List<CartItem> _cartItems = List<CartItem>.from(OishiMockData.initialCart);
  List<OrderRecord> _orders = List<OrderRecord>.from(OishiMockData.initialOrders);
  bool _isSyncing = false;

  OishiApiService get api => _api;
  bool get isAuthenticated => _api.isAuthenticated;
  bool get isSyncing => _isSyncing;
  int get currentTabIndex => _currentTabIndex;
  String get userName => _userName;
  String get userPhone => _userPhone;
  String get userEmail => _userEmail;
  String get deliveryAddress => _deliveryAddress;
  String get addressDetail => _addressDetail;
  int get points => _points;
  VoucherItem? get appliedVoucher => _appliedVoucher;
  List<MenuItem> get menuItems => List.unmodifiable(_menuItems);
  List<VoucherItem> get vouchers => List.unmodifiable(_vouchers);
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

  Future<void> loadPublicCatalog() async {
    try {
      final results = await Future.wait([
        _api.fetchMenu(),
        _api.fetchVouchers(),
      ]);
      _menuItems = results[0] as List<MenuItem>;
      _vouchers = results[1] as List<VoucherItem>;
      notifyListeners();
    } catch (_) {
      // Keep mock fallback when backend is unreachable
    }
  }

  Future<void> login({
    required String phone,
    required String password,
  }) async {
    final user = await _api.login(phone: phone, password: password);
    _applyUserJson(user);
    await syncAll();
    _connectOrderUpdates();
  }

  Future<void> register({
    required String name,
    required String phone,
    required String password,
  }) async {
    final user = await _api.register(
      name: name,
      phone: phone,
      password: password,
    );
    _applyUserJson(user);
    await syncAll();
    _connectOrderUpdates();
  }

  Future<void> logout() async {
    await _api.logout();
    _currentTabIndex = 0;
    _appliedVoucher = null;
    _cartItems = [];
    _orders = [];
    notifyListeners();
  }

  Future<void> syncAll() async {
    if (!_api.isAuthenticated) return;
    _isSyncing = true;
    notifyListeners();
    try {
      final results = await Future.wait([
        _api.getMe(),
        _api.fetchMenu(),
        _api.fetchCart(),
        _api.fetchVouchers(),
        _api.fetchMyOrders(),
      ]);

      _applyUserJson(results[0] as Map<String, dynamic>);
      _menuItems = results[1] as List<MenuItem>;
      _cartItems = results[2] as List<CartItem>;
      _vouchers = results[3] as List<VoucherItem>;
      _orders = results[4] as List<OrderRecord>;
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  void _applyUserJson(Map<String, dynamic> user) {
    _userName = (user['name'] as String?) ?? _userName;
    _userPhone = (user['phone'] as String?) ?? _userPhone;
    _userEmail = (user['email'] as String?) ?? _userEmail;
    _points = ((user['points'] as num?) ?? _points).toInt();

    final addresses = user['addresses'];
    if (addresses is List && addresses.isNotEmpty) {
      final first = addresses.first as Map<String, dynamic>;
      _deliveryAddress = (first['address'] as String?) ?? _deliveryAddress;
      _addressDetail = (first['detail'] as String?) ?? _addressDetail;
    }
    notifyListeners();
  }

  void _connectOrderUpdates() {
    _api.connectOrdersSocket(
      onOrderUpdated: (orderNumber, _) async {
        try {
          final updated = await _api.fetchOrderDetail(orderNumber);
          final idx = _orders.indexWhere((o) => o.orderNumber == orderNumber);
          if (idx >= 0) {
            _orders[idx] = updated;
          } else {
            _orders.insert(0, updated);
          }
          if (updated.status == OrderStatus.selesai) {
            final me = await _api.getMe();
            _applyUserJson(me);
          }
          notifyListeners();
        } catch (_) {}
      },
    );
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

  Future<void> updateAddress({
    required String address,
    required String detail,
  }) async {
    if (address.trim().isNotEmpty) _deliveryAddress = address.trim();
    if (detail.trim().isNotEmpty) _addressDetail = detail.trim();
    notifyListeners();

    if (_api.isAuthenticated) {
      try {
        await _api.saveAddress(
          recipientName: _userName,
          phone: _userPhone,
          address: _deliveryAddress,
          detail: _addressDetail,
        );
      } catch (_) {}
    }
  }

  Future<void> toggleFavorite(MenuItem item) async {
    if (_api.isAuthenticated) {
      final nextFav = await _api.toggleFavorite(item.id);
      _menuItems = _menuItems
          .map((m) => m.id == item.id ? m.copyWith(isFavorite: nextFav) : m)
          .toList();
      notifyListeners();
    } else {
      _menuItems = _menuItems
          .map((m) => m.id == item.id ? m.copyWith(isFavorite: !m.isFavorite) : m)
          .toList();
      notifyListeners();
    }
  }

  Future<void> addToCart(
    MenuItem item, {
    int quantity = 1,
    String note = '',
  }) async {
    if (_api.isAuthenticated) {
      _cartItems = await _api.addToCart(
        item.id,
        quantity: quantity,
        note: note,
      );
      notifyListeners();
      return;
    }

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

  Future<void> updateCartQuantity(String menuId, int delta) async {
    if (_api.isAuthenticated) {
      _cartItems = await _api.updateCartQuantity(menuId, delta);
      notifyListeners();
      return;
    }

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

  Future<void> applyVoucher(VoucherItem? voucher) async {
    if (voucher != null && _api.isAuthenticated && subtotal > 0) {
      await _api.validateVoucher(voucher.id, subtotal);
    }
    _appliedVoucher = voucher;
    notifyListeners();
  }

  Future<OrderRecord> placeOrder({
    required String paymentMethod,
    String note = '',
  }) async {
    if (_api.isAuthenticated) {
      final record = await _api.checkout(
        paymentMethodLabel: paymentMethod,
        address: _deliveryAddress,
        addressDetail: _addressDetail,
        voucherId: _appliedVoucher?.id,
        note: note,
      );
      _orders.insert(0, record);
      _cartItems.clear();
      _appliedVoucher = null;
      notifyListeners();
      return record;
    }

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

  @override
  void dispose() {
    _api.disconnectOrdersSocket();
    super.dispose();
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
