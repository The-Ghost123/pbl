enum MenuCategory {
  semua('Semua', '🍽️'),
  lontong('Lontong', '🍲'),
  nasi('Nasi', '🍛'),
  mie('Mie', '🍜'),
  minuman('Minuman', '🥤');

  const MenuCategory(this.label, this.emoji);
  final String label;
  final String emoji;

  String get apiValue => name.toUpperCase();

  static MenuCategory fromApi(String? value) {
    final normalized = (value ?? '').toUpperCase();
    return MenuCategory.values.firstWhere(
      (c) => c.name.toUpperCase() == normalized,
      orElse: () => MenuCategory.semua,
    );
  }
}

class MenuItem {
  const MenuItem({
    required this.id,
    required this.name,
    required this.price,
    required this.emoji,
    required this.category,
    required this.description,
    required this.rating,
    required this.soldLabel,
    this.isFavorite = false,
  });

  final String id;
  final String name;
  final int price;
  final String emoji;
  final MenuCategory category;
  final String description;
  final double rating;
  final String soldLabel;
  final bool isFavorite;

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id'] as String,
      name: json['name'] as String,
      price: (json['price'] as num).toInt(),
      emoji: (json['emoji'] as String?) ?? '🍽️',
      category: MenuCategory.fromApi(json['category'] as String?),
      description: (json['description'] as String?) ?? '',
      rating: ((json['rating'] as num?) ?? 5.0).toDouble(),
      soldLabel: (json['soldLabel'] as String?) ?? '0 terjual',
      isFavorite: (json['isFavorite'] as bool?) ?? false,
    );
  }

  MenuItem copyWith({bool? isFavorite}) {
    return MenuItem(
      id: id,
      name: name,
      price: price,
      emoji: emoji,
      category: category,
      description: description,
      rating: rating,
      soldLabel: soldLabel,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}

class CartItem {
  const CartItem({
    required this.menuItem,
    required this.quantity,
    this.note = '',
  });

  final MenuItem menuItem;
  final int quantity;
  final String note;

  int get subtotal => menuItem.price * quantity;

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final menuJson = json['menuItem'] as Map<String, dynamic>?;
    final menuItem = menuJson != null
        ? MenuItem.fromJson(menuJson)
        : MenuItem(
            id: (json['menuItemId'] as String?) ?? '',
            name: (json['nameSnapshot'] as String?) ?? 'Menu',
            price: ((json['priceSnapshot'] as num?) ?? 0).toInt(),
            emoji: (json['emojiSnapshot'] as String?) ?? '🍽️',
            category: MenuCategory.semua,
            description: '',
            rating: 5.0,
            soldLabel: '',
          );

    return CartItem(
      menuItem: menuItem,
      quantity: ((json['quantity'] as num?) ?? 1).toInt(),
      note: (json['note'] as String?) ?? '',
    );
  }

  CartItem copyWith({
    MenuItem? menuItem,
    int? quantity,
    String? note,
  }) {
    return CartItem(
      menuItem: menuItem ?? this.menuItem,
      quantity: quantity ?? this.quantity,
      note: note ?? this.note,
    );
  }
}

class VoucherItem {
  const VoucherItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.expiryText,
    required this.emoji,
    required this.minSubtotal,
    this.discountPercent = 0,
    this.maxDiscount,
    this.flatDiscount = 0,
    this.freeDelivery = false,
    this.pointCost = 0,
  });

  final String id;
  final String title;
  final String subtitle;
  final String expiryText;
  final String emoji;
  final int minSubtotal;
  final int discountPercent;
  final int? maxDiscount;
  final int flatDiscount;
  final bool freeDelivery;
  final int pointCost;

  factory VoucherItem.fromJson(Map<String, dynamic> json) {
    return VoucherItem(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: (json['subtitle'] as String?) ?? '',
      expiryText: (json['expiryText'] as String?) ?? '',
      emoji: (json['emoji'] as String?) ?? '🎟️',
      minSubtotal: ((json['minSubtotal'] as num?) ?? 0).toInt(),
      discountPercent: ((json['discountPercent'] as num?) ?? 0).toInt(),
      maxDiscount: (json['maxDiscount'] as num?)?.toInt(),
      flatDiscount: ((json['flatDiscount'] as num?) ?? 0).toInt(),
      freeDelivery: (json['freeDelivery'] as bool?) ?? false,
      pointCost: ((json['pointCost'] as num?) ?? 0).toInt(),
    );
  }

  int computeDiscount({required int subtotal, required int deliveryFee}) {
    if (subtotal < minSubtotal) return 0;
    if (freeDelivery) return deliveryFee;
    if (discountPercent > 0) {
      final raw = (subtotal * discountPercent) ~/ 100;
      if (maxDiscount != null && maxDiscount! > 0) {
        return raw > maxDiscount! ? maxDiscount! : raw;
      }
      return raw;
    }
    return flatDiscount.clamp(0, subtotal);
  }
}

enum OrderStatus {
  diterima('Diterima'),
  diproses('Diproses'),
  dikirim('Dikirim'),
  selesai('Selesai'),
  dibatalkan('Dibatalkan');

  const OrderStatus(this.label);
  final String label;

  static OrderStatus fromApi(String? value) {
    switch ((value ?? '').toUpperCase()) {
      case 'DIPROSES':
        return OrderStatus.diproses;
      case 'DIKIRIM':
        return OrderStatus.dikirim;
      case 'SELESAI':
        return OrderStatus.selesai;
      case 'DIBATALKAN':
        return OrderStatus.dibatalkan;
      case 'DITERIMA':
      default:
        return OrderStatus.diterima;
    }
  }
}

class OrderRecord {
  const OrderRecord({
    required this.orderNumber,
    required this.dateLabel,
    required this.items,
    required this.totalAmount,
    required this.paymentMethod,
    required this.address,
    required this.status,
    this.note = '',
    this.paymentStatus = 'PENDING',
  });

  final String orderNumber;
  final String dateLabel;
  final List<CartItem> items;
  final int totalAmount;
  final String paymentMethod;
  final String address;
  final OrderStatus status;
  final String note;
  final String paymentStatus;

  factory OrderRecord.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List<dynamic>?) ?? const [];
    final createdAtStr = json['createdAt'] as String?;
    String formattedDate = 'Baru saja';
    if (createdAtStr != null) {
      final dt = DateTime.tryParse(createdAtStr)?.toLocal();
      if (dt != null) {
        const months = [
          'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
          'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
        ];
        final hh = dt.hour.toString().padLeft(2, '0');
        final mm = dt.minute.toString().padLeft(2, '0');
        formattedDate = '${dt.day} ${months[dt.month - 1]} ${dt.year}, $hh:$mm';
      }
    }

    return OrderRecord(
      orderNumber: json['orderNumber'] as String,
      dateLabel: formattedDate,
      items: rawItems
          .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalAmount: ((json['totalAmount'] as num?) ?? 0).toInt(),
      paymentMethod: _mapPaymentLabel(json['paymentMethod'] as String?),
      address: (json['address'] as String?) ?? '',
      status: OrderStatus.fromApi(json['status'] as String?),
      note: (json['note'] as String?) ?? '',
      paymentStatus: (json['paymentStatus'] as String?) ?? 'PENDING',
    );
  }

  static String _mapPaymentLabel(String? method) {
    switch ((method ?? '').toUpperCase()) {
      case 'COD':
        return 'Bayar di Tempat (COD)';
      case 'VIRTUAL_ACCOUNT':
        return 'Transfer Bank';
      case 'EWALLET':
        return 'E-Wallet (GoPay, OVO, DANA)';
      case 'QRIS':
        return 'QRIS';
      default:
        return method ?? 'COD';
    }
  }
}
