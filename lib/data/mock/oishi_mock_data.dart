import '../models/menu_item.dart';

abstract final class OishiMockData {
  static const List<MenuItem> menuItems = [
    MenuItem(
      id: 'lontong-gulai-cubadak',
      name: 'Lontong Gulai Cubadak',
      price: 5000,
      emoji: '🍲',
      category: MenuCategory.lontong,
      description:
          'Lontong dengan gulai cubadak khas Minang yang gurih dan lezat.',
      rating: 4.9,
      soldLabel: '120+ terjual',
      isFavorite: true,
    ),
    MenuItem(
      id: 'lontong-tauco',
      name: 'Lontong Tauco',
      price: 7000,
      emoji: '🥣',
      category: MenuCategory.lontong,
      description:
          'Lontong hangat dengan kuah tauco gurih manis, tahu, dan kerupuk.',
      rating: 4.8,
      soldLabel: '95+ terjual',
    ),
    MenuItem(
      id: 'lontong-madura',
      name: 'Lontong Madura',
      price: 8000,
      emoji: '🍛',
      category: MenuCategory.lontong,
      description:
          'Lontong dengan bumbu kacang khas Madura, telur pindang, dan bawang goreng.',
      rating: 4.8,
      soldLabel: '80+ terjual',
    ),
    MenuItem(
      id: 'lontong-sup',
      name: 'Lontong Sup',
      price: 7000,
      emoji: '🥘',
      category: MenuCategory.lontong,
      description:
          'Lontong kuah sup kaldu segar dengan suwiran ayam dan sayuran.',
      rating: 4.7,
      soldLabel: '70+ terjual',
    ),
    MenuItem(
      id: 'lontong-pical',
      name: 'Lontong Pical',
      price: 7000,
      emoji: '🥗',
      category: MenuCategory.lontong,
      description:
          'Lontong dengan sayuran segar dan siraman kuah kacang pical khas Padang.',
      rating: 4.9,
      soldLabel: '110+ terjual',
    ),
    MenuItem(
      id: 'nasi-goreng',
      name: 'Nasi Goreng',
      price: 10000,
      emoji: '🍛',
      category: MenuCategory.nasi,
      description:
          'Nasi goreng spesial dengan telur mata sapi, acar segar, dan kerupuk renyah.',
      rating: 4.9,
      soldLabel: '200+ terjual',
      isFavorite: true,
    ),
    MenuItem(
      id: 'mie-goreng-level',
      name: 'Mie Goreng Level',
      price: 10000,
      emoji: '🍜',
      category: MenuCategory.mie,
      description:
          'Mie goreng kenyal dengan pilihan level pedas, sawi hijau, dan bakso.',
      rating: 4.8,
      soldLabel: '150+ terjual',
      isFavorite: true,
    ),
    MenuItem(
      id: 'ayam-penyet',
      name: 'Ayam Penyet',
      price: 20000,
      emoji: '🍗',
      category: MenuCategory.nasi,
      description:
          'Paket komplit ayam goreng empuk penyet dengan sambal terasi segar dan lalapan.',
      rating: 4.9,
      soldLabel: '250+ terjual',
      isFavorite: true,
    ),
    MenuItem(
      id: 'es-teh-manis',
      name: 'Es Teh Manis',
      price: 4000,
      emoji: '🧋',
      category: MenuCategory.minuman,
      description:
          'Teh melati segar dengan es batu dan gula asli, cocok menemani makan.',
      rating: 4.8,
      soldLabel: '300+ terjual',
    ),
  ];

  static const List<VoucherItem> vouchers = [
    VoucherItem(
      id: 'diskon-20',
      title: 'Diskon 20%',
      subtitle: 'Min. belanja Rp30.000',
      expiryText: 'Berlaku sampai 30 Nov 2026',
      emoji: '🎟️',
      minSubtotal: 30000,
      discountPercent: 20,
    ),
    VoucherItem(
      id: 'gratis-ongkir',
      title: 'Gratis Ongkir',
      subtitle: 'Untuk semua pesanan hari ini',
      expiryText: 'Berlaku sampai 30 Nov 2026',
      emoji: '🛵',
      minSubtotal: 0,
      freeDelivery: true,
    ),
    VoucherItem(
      id: 'potongan-5000',
      title: 'Potongan Rp5.000',
      subtitle: 'Min. belanja Rp20.000',
      expiryText: 'Berlaku sampai 30 Nov 2026',
      emoji: '💸',
      minSubtotal: 20000,
      flatDiscount: 5000,
    ),
  ];

  static final List<CartItem> initialCart = [
    CartItem(menuItem: menuItems[0], quantity: 1),
    CartItem(menuItem: menuItems[5], quantity: 1),
  ];

  static final List<OrderRecord> initialOrders = [
    OrderRecord(
      orderNumber: '#OS123456',
      dateLabel: '12 Nov 2026, 14:30',
      items: [CartItem(menuItem: menuItems[0], quantity: 1)],
      totalAmount: 8000,
      paymentMethod: 'Bayar di Tempat (COD)',
      address: 'Jl. Khatib Sulaiman No. 123, Padang',
      status: OrderStatus.dikirim,
    ),
  ];
}
