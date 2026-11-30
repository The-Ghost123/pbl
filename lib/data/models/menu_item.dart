enum MenuCategory {
  semua('Semua', '🍽️'),
  lontong('Lontong', '🍛'),
  nasi('Nasi', '🍚'),
  mie('Mie', '🍜'),
  minuman('Minuman', '🧋');

  const MenuCategory(this.label, this.emoji);
  final String label;
  final String emoji;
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
    this.flatDiscount = 0,
    this.freeDelivery = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final String expiryText;
  final String emoji;
  final int minSubtotal;
  final int discountPercent;
  final int flatDiscount;
  final bool freeDelivery;

  int computeDiscount({required int subtotal, required int deliveryFee}) {
    if (subtotal < minSubtotal) return 0;
    if (freeDelivery) return deliveryFee;
    if (discountPercent > 0) return (subtotal * discountPercent) ~/ 100;
    return flatDiscount.clamp(0, subtotal);
  }
}

enum OrderStatus {
  diterima('Diterima'),
  diproses('Diproses'),
  dikirim('Dikirim'),
  selesai('Selesai');

  const OrderStatus(this.label);
  final String label;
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
  });

  final String orderNumber;
  final String dateLabel;
  final List<CartItem> items;
  final int totalAmount;
  final String paymentMethod;
  final String address;
  final OrderStatus status;
  final String note;
}
