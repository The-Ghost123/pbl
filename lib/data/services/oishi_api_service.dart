import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:socket_io_client/socket_io_client.dart' as io;

import '../../core/config/api_config.dart';
import '../models/menu_item.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class OishiApiService {
  OishiApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  String? accessToken;
  String? refreshToken;
  io.Socket? _socket;

  bool get isAuthenticated => accessToken != null && accessToken!.isNotEmpty;

  Map<String, String> _headers({bool auth = true}) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (auth && accessToken != null) 'Authorization': 'Bearer $accessToken',
    };
  }

  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool auth = true,
    bool allowRefresh = true,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');
    final encodedBody = body != null ? jsonEncode(body) : null;
    final headers = _headers(auth: auth);

    http.Response res;
    switch (method) {
      case 'GET':
        res = await _client.get(uri, headers: headers);
        break;
      case 'POST':
        res = await _client.post(uri, headers: headers, body: encodedBody);
        break;
      case 'PATCH':
        res = await _client.patch(uri, headers: headers, body: encodedBody);
        break;
      case 'DELETE':
        res = await _client.delete(uri, headers: headers, body: encodedBody);
        break;
      default:
        throw ApiException('Unsupported HTTP method: $method');
    }

    if (res.statusCode == 401 && auth && allowRefresh && refreshToken != null) {
      final refreshed = await _tryRefresh();
      if (refreshed) {
        return _request(
          method,
          path,
          body: body,
          auth: auth,
          allowRefresh: false,
        );
      }
    }

    Map<String, dynamic> json;
    try {
      json = jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      throw ApiException(
        'Respons server tidak valid (${res.statusCode})',
        statusCode: res.statusCode,
      );
    }

    if (res.statusCode >= 400 || json['success'] == false) {
      final errors = json['errors'];
      String message = (json['message'] as String?) ?? 'Permintaan gagal';
      if (errors is List && errors.isNotEmpty) {
        message = errors.first.toString();
      }
      throw ApiException(message, statusCode: res.statusCode);
    }

    return json['data'];
  }

  Future<bool> _tryRefresh() async {
    if (refreshToken == null) return false;
    try {
      final data = await _request(
        'POST',
        '/auth/refresh',
        body: {'refreshToken': refreshToken},
        auth: false,
        allowRefresh: false,
      ) as Map<String, dynamic>;
      accessToken = data['accessToken'] as String?;
      refreshToken = data['refreshToken'] as String?;
      return accessToken != null;
    } catch (_) {
      accessToken = null;
      refreshToken = null;
      return false;
    }
  }

  Future<Map<String, dynamic>> login({
    required String phone,
    required String password,
  }) async {
    final data = await _request(
      'POST',
      '/auth/login',
      body: {'phone': phone, 'password': password},
      auth: false,
    ) as Map<String, dynamic>;

    accessToken = data['accessToken'] as String?;
    refreshToken = data['refreshToken'] as String?;
    return data['user'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String phone,
    required String password,
  }) async {
    final data = await _request(
      'POST',
      '/auth/register',
      body: {'name': name, 'phone': phone, 'password': password},
      auth: false,
    ) as Map<String, dynamic>;

    accessToken = data['accessToken'] as String?;
    refreshToken = data['refreshToken'] as String?;
    return data['user'] as Map<String, dynamic>;
  }

  Future<void> logout() async {
    try {
      if (isAuthenticated) {
        await _request('POST', '/auth/logout');
      }
    } finally {
      accessToken = null;
      refreshToken = null;
      disconnectOrdersSocket();
    }
  }

  Future<Map<String, dynamic>> getMe() async {
    return await _request('GET', '/auth/me') as Map<String, dynamic>;
  }

  Future<void> saveAddress({
    required String recipientName,
    required String phone,
    required String address,
    required String detail,
  }) async {
    await _request(
      'POST',
      '/users/addresses',
      body: {
        'label': 'Alamat Utama',
        'recipientName': recipientName,
        'phone': phone,
        'address': address,
        'detail': detail,
        'isDefault': true,
      },
    );
  }

  Future<List<MenuItem>> fetchMenu({
    MenuCategory? category,
    String? search,
  }) async {
    final params = <String, String>{'limit': '50'};
    if (category != null && category != MenuCategory.semua) {
      params['category'] = category.apiValue;
    }
    if (search != null && search.trim().isNotEmpty) {
      params['search'] = search.trim();
    }
    final query = Uri(queryParameters: params).query;
    final data = await _request('GET', '/menu?$query') as Map<String, dynamic>;
    final items = (data['items'] as List<dynamic>?) ?? const [];
    return items
        .map((e) => MenuItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<bool> toggleFavorite(String menuItemId) async {
    final data = await _request('POST', '/menu/$menuItemId/favorite')
        as Map<String, dynamic>;
    return (data['isFavorite'] as bool?) ?? false;
  }

  Future<List<CartItem>> fetchCart() async {
    final data = await _request('GET', '/cart') as Map<String, dynamic>;
    final items = (data['items'] as List<dynamic>?) ?? const [];
    return items
        .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<CartItem>> addToCart(
    String menuItemId, {
    int quantity = 1,
    String note = '',
  }) async {
    final data = await _request(
      'POST',
      '/cart/items',
      body: {
        'menuItemId': menuItemId,
        'quantity': quantity,
        'note': note,
      },
    ) as Map<String, dynamic>;
    final items = (data['items'] as List<dynamic>?) ?? const [];
    return items
        .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<CartItem>> updateCartQuantity(String menuItemId, int delta) async {
    final data = await _request(
      'PATCH',
      '/cart/items/$menuItemId',
      body: {'delta': delta},
    ) as Map<String, dynamic>;
    final items = (data['items'] as List<dynamic>?) ?? const [];
    return items
        .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<VoucherItem>> fetchVouchers() async {
    final data = await _request('GET', '/vouchers') as List<dynamic>;
    return data
        .map((e) => VoucherItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> validateVoucher(
    String voucherId,
    int subtotal,
  ) async {
    return await _request(
      'POST',
      '/vouchers/validate',
      body: {'voucherId': voucherId, 'subtotal': subtotal},
    ) as Map<String, dynamic>;
  }

  Future<OrderRecord> checkout({
    required String paymentMethodLabel,
    required String address,
    required String addressDetail,
    String? voucherId,
    String note = '',
  }) async {
    final apiPayment = _mapPaymentMethod(paymentMethodLabel);
    final data = await _request(
      'POST',
      '/orders/checkout',
      body: {
        'paymentMethod': apiPayment,
        'address': address,
        'addressDetail': addressDetail,
        'voucherId': ?voucherId,
        if (note.isNotEmpty) 'note': note,
      },
    ) as Map<String, dynamic>;
    return OrderRecord.fromJson(data);
  }

  Future<List<OrderRecord>> fetchMyOrders() async {
    final data = await _request('GET', '/orders/my') as List<dynamic>;
    return data
        .map((e) => OrderRecord.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<OrderRecord> fetchOrderDetail(String orderNumber) async {
    final encoded = Uri.encodeComponent(orderNumber);
    final data =
        await _request('GET', '/orders/$encoded') as Map<String, dynamic>;
    return OrderRecord.fromJson(data);
  }

  void connectOrdersSocket({
    required void Function(String orderNumber, String status) onOrderUpdated,
  }) {
    if (_socket != null) return;
    final socket = io.io(
      '${ApiConfig.baseUrl}/orders',
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .build(),
    );

    socket.on('global_order_feed', (payload) {
      if (payload is Map) {
        final orderNo = payload['orderNumber']?.toString();
        final status =
            (payload['toStatus'] ?? payload['status'])?.toString();
        if (orderNo != null && status != null) {
          onOrderUpdated(orderNo, status);
        }
      }
    });

    socket.connect();
    _socket = socket;
  }

  void disconnectOrdersSocket() {
    _socket?.dispose();
    _socket = null;
  }

  static String _mapPaymentMethod(String label) {
    final lower = label.toLowerCase();
    if (lower.contains('cod')) return 'COD';
    if (lower.contains('transfer') || lower.contains('bank')) {
      return 'VIRTUAL_ACCOUNT';
    }
    if (lower.contains('wallet') || lower.contains('gopay')) return 'EWALLET';
    if (lower.contains('qris')) return 'QRIS';
    return 'COD';
  }
}
