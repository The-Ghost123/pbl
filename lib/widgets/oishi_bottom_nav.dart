import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

/// Floating glass capsule bottom navigation bar
/// with a sliding pill indicator.
class OishiBottomNav extends StatefulWidget {
  const OishiBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.cartBadgeCount = 0,
    this.showProfileDot = false,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final int cartBadgeCount;
  final bool showProfileDot;

  // Glass appearance
  static const Color _barBackground = Color(0x99FFFFFF);
  static const Color _pillColor = Color(0x26C74E00);

  // Icon colors
  static const Color _iconColor = Color(0xFFC74E00);
  static const Color _inactiveIconColor = Color(0xFF85786B);

  static const Color _badgeRed = Color(0xFFFF3040);

  static const double _barHeight = 62;
  static const double _barPadding = 6;

  static const Duration _slideDuration =
      Duration(milliseconds: 340);

  static const _items = [
    (
      label: 'Beranda',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    (
      label: 'Pesanan',
      icon: Icons.receipt_long_outlined,
      activeIcon: Icons.receipt_long_rounded,
    ),
    (
      label: 'Keranjang',
      icon: Icons.shopping_cart_outlined,
      activeIcon: Icons.shopping_cart_rounded,
    ),
    (
      label: 'Profil',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
    ),
  ];

  @override
  State<OishiBottomNav> createState() => _OishiBottomNavState();
}

class _OishiBottomNavState extends State<OishiBottomNav>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _positionAnimation;

  double _currentPosition = 0;

  @override
  void initState() {
    super.initState();
    _currentPosition = widget.currentIndex.toDouble();
    _controller = AnimationController(
      vsync: this,
      duration: OishiBottomNav._slideDuration,
    );
    _positionAnimation = AlwaysStoppedAnimation<double>(_currentPosition);
    _controller.addListener(_handleTick);
  }

  void _handleTick() {
    setState(() {
      _currentPosition = _positionAnimation.value;
    });
  }

  @override
  void didUpdateWidget(covariant OishiBottomNav oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      final begin = _currentPosition;
      final end = widget.currentIndex.toDouble();
      _positionAnimation = Tween<double>(
        begin: begin,
        end: end,
      ).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Curves.easeOutCubic,
        ),
      );
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTick);
    _controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final itemCount = OishiBottomNav._items.length;

    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        18,
        0,
        18,
        bottomInset > 0 ? bottomInset + 6 : 14,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
          OishiBottomNav._barHeight / 2,
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 22,
            sigmaY: 22,
          ),
          child: Container(
            height: OishiBottomNav._barHeight,
            padding: const EdgeInsets.all(
              OishiBottomNav._barPadding,
            ),
            decoration: BoxDecoration(
              color: OishiBottomNav._barBackground,
              borderRadius: BorderRadius.circular(
                OishiBottomNav._barHeight / 2,
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.85),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF8C5B35)
                      .withValues(alpha: 0.13),
                  blurRadius: 24,
                  spreadRadius: 1,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final trackWidth = constraints.maxWidth;

                final slotWidth = trackWidth / itemCount;

                final pillHeight =
                    OishiBottomNav._barHeight -
                    (OishiBottomNav._barPadding * 2);

                // Elastic animation
                final progress = _controller.isAnimating
                    ? _controller.value
                    : 0.0;

                final stretch = math.sin(progress * math.pi) * 10.0;

                final pillWidth =
                    (slotWidth + stretch).clamp(
                  slotWidth,
                  trackWidth,
                );

                final rawLeft =
                    (_currentPosition * slotWidth) -
                    (pillWidth - slotWidth) / 2;

                final pillLeft = rawLeft.clamp(
                  0.0,
                  trackWidth - pillWidth,
                );

                return Stack(
                  children: [
                    // Active sliding indicator
                    Positioned(
                      left: pillLeft,
                      top: 0,
                      width: pillWidth,
                      height: pillHeight,
                      child: DecoratedBox(
                        key: const ValueKey(
                          'sliding_pill_indicator',
                        ),
                        decoration: BoxDecoration(
                          color: OishiBottomNav._pillColor,
                          borderRadius: BorderRadius.circular(
                            pillHeight / 2,
                          ),
                          border: Border.all(
                            color: const Color(0xFFC74E00)
                                .withValues(alpha: 0.20),
                            width: 0.8,
                          ),
                        ),
                      ),
                    ),

                    // Navigation items
                    Row(
                      children: List.generate(
                        itemCount,
                        (index) {
                          final item =
                              OishiBottomNav._items[index];

                          final isActive =
                              index == widget.currentIndex;

                          return Expanded(
                            child: Tooltip(
                              message: item.label,
                              child: Semantics(
                                button: true,
                                selected: isActive,
                                label: item.label,
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => widget.onTap(index),
                                  child: SizedBox(
                                    height: pillHeight,
                                    child: Center(
                                      child: AnimatedScale(
                                        scale: isActive ? 1.06 : 1.0,
                                        duration: const Duration(
                                          milliseconds: 220,
                                        ),
                                        curve: Curves.easeOutCubic,
                                        child: _NavIcon(
                                          index: index,
                                          isActive: isActive,
                                          icon: isActive
                                              ? item.activeIcon
                                              : item.icon,
                                          cartBadgeCount:
                                              widget.cartBadgeCount,
                                          showProfileDot:
                                              widget.showProfileDot,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

// =====================================================
// NAVIGATION ICON
// =====================================================

class _NavIcon extends StatelessWidget {
  const _NavIcon({
    required this.index,
    required this.isActive,
    required this.icon,
    required this.cartBadgeCount,
    required this.showProfileDot,
  });

  final int index;
  final bool isActive;
  final IconData icon;
  final int cartBadgeCount;
  final bool showProfileDot;

  @override
  Widget build(BuildContext context) {
    // Profile icon
    if (index == 3) {
      return _ProfileAvatarIcon(
        isActive: isActive,
        showDot: showProfileDot,
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(
          icon,
          size: 24,
          color: isActive
              ? OishiBottomNav._iconColor
              : OishiBottomNav._inactiveIconColor,
        ),

        // Cart badge
        if (index == 2 && cartBadgeCount > 0)
          Positioned(
            right: -7,
            bottom: -3,
            child: Container(
              constraints: const BoxConstraints(minWidth: 15, minHeight: 15),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: OishiBottomNav._badgeRed,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isActive
                      ? OishiBottomNav._pillColor
                      : OishiBottomNav._barBackground,
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                cartBadgeCount > 99 ? '99+' : '$cartBadgeCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 8.5,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// =====================================================
// PROFILE AVATAR ICON
// =====================================================

class _ProfileAvatarIcon extends StatelessWidget {
  const _ProfileAvatarIcon({
    required this.isActive,
    required this.showDot,
  });

  final bool isActive;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: const Color(0xFFE5E7EB),
            shape: BoxShape.circle,
            border: Border.all(
              color: isActive ? const Color(0xFFC74E00) : Colors.transparent,
              width: 1.6,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: const Icon(
            Icons.person_rounded,
            size: 22,
            color: Color(0xFF7B818A),
          ),
        ),

        // Profile notification dot
        if (showDot)
          Positioned(
            right: -1,
            bottom: -1,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: OishiBottomNav._badgeRed,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: 1.3,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
