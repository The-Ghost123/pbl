import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../state/app_state.dart';
import '../widgets/oishi_bottom_nav.dart';
import 'cart/cart_screen.dart';
import 'home/home_screen.dart';
import 'orders/orders_screen.dart';
import 'profile/profile_screen.dart';

/// Main authenticated application shell hosting the 4 bottom-navigation tabs.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  static const List<Widget> _tabs = [
    HomeScreen(),
    OrdersScreen(),
    CartScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      body: IndexedStack(
        index: appState.currentTabIndex,
        children: _tabs,
      ),
      bottomNavigationBar: OishiBottomNav(
        currentIndex: appState.currentTabIndex,
        onTap: appState.setTabIndex,
        cartBadgeCount: appState.totalCartCount,
      ),
    );
  }
}
