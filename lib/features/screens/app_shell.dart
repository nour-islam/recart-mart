import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../services/cart_service.dart';
import 'account_screen.dart';
import 'cart_screen.dart';
import 'categories_screen.dart';
import 'home_screen.dart';
import 'notifications_screen.dart';
import 'search_screen.dart';
import 'sell_screen.dart';
import 'wishlist_screen.dart';

/// Persistent app shell for every signed-in page of ReCart Mart.
///
/// The top header (logo + search + notifications + cart with a live
/// badge) and the bottom navigation bar (Home, Categories, Sell,
/// Wishlist, Account) stay fixed on all app pages — including pushed
/// pages such as Product Details, Checkout, Search and Notifications —
/// so they never disappear while navigating.
///
/// Splash / Login / Register deliberately do not use this shell: auth
/// screens stay clean without a bottom navigation bar.
///
/// Browsing stays condition (New / Used / Refurbished / Recycled) x
/// category; the Categories tab opens that condition-first flow.
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.body,
    this.title,
    this.currentIndex = -1,
    this.actions = const <Widget>[],
    this.bottomActionBar,
    this.showBack,
    this.navigationEnabled = true,
    this.showSearchAndNotifications = true,
  });

  final Widget body;

  /// Page title shown under the fixed brand header, e.g. 'My Cart'.
  final String? title;

  /// Selected bottom-tab index: 0 Home, 1 Categories, 2 Sell,
  /// 3 Wishlist, 4 Account. -1 means a pushed page (Product Details,
  /// Cart, Checkout, Search...): it inherits the tab the user came
  /// from, so exactly one tab is always clearly selected and Home
  /// never looks selected while browsing Categories.
  final int currentIndex;

  /// Extra header actions (e.g. favourite/share on Product Details).
  final List<Widget> actions;

  /// Optional action bar pinned above the bottom navigation bar
  /// (e.g. Add to Cart / Buy Now on Product Details).
  final Widget? bottomActionBar;

  /// Whether to show the back button. Defaults to "the route can pop".
  final bool? showBack;

  /// When false (e.g. while a card payment is processing) header and
  /// tab taps are disabled so the user cannot leave mid-payment.
  final bool navigationEnabled;

  final bool showSearchAndNotifications;

  static const Color deepNavy = Color(0xFF0B1F44);
  static const Color energyOrange = Color(0xFFF57C00);
  static const Color ecoGreen = Color(0xFF22C55E);
  static const Color background = Color(0xFFF8F9FC);

  /// Last tab the user was on; pushed pages inherit it.
  static int lastTabIndex = 0;

  static const Color unselectedColor = Color(0xFF64748B);

  static const List<({IconData icon, IconData selectedIcon, String label})>
  _tabs = [
    (icon: Icons.home_outlined, selectedIcon: Icons.home, label: 'Home'),
    (
      icon: Icons.grid_view_outlined,
      selectedIcon: Icons.grid_view,
      label: 'Categories',
    ),
    (
      icon: Icons.add_circle_outline,
      selectedIcon: Icons.add_circle,
      label: 'Sell',
    ),
    (
      icon: Icons.favorite_border,
      selectedIcon: Icons.favorite,
      label: 'Wishlist',
    ),
    (icon: Icons.person_outline, selectedIcon: Icons.person, label: 'Account'),
  ];

  static Widget _tabScreen(int index) {
    switch (index) {
      case 1:
        return const CategoriesScreen();
      case 2:
        return const SellScreen();
      case 3:
        return const WishlistScreen();
      case 4:
        return const AccountScreen();
      default:
        return const HomeScreen();
    }
  }

  /// Jump straight to a bottom tab from anywhere, clearing the pushed
  /// stack so the tab page becomes the new root.
  static void goToTab(BuildContext context, int index) {
    lastTabIndex = index;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => _tabScreen(index)),
      (route) => false,
    );
  }

  void _openCart(BuildContext context) {
    if (title == 'My Cart') return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CartScreen()),
    );
  }

  int get effectiveIndex => currentIndex >= 0 ? currentIndex : lastTabIndex;

  @override
  Widget build(BuildContext context) {
    if (currentIndex >= 0) lastTabIndex = currentIndex;
    final canPop = Navigator.of(context).canPop();
    final backVisible = showBack ?? canPop;

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(context, backVisible: backVisible),
            Expanded(child: body),
          ],
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (bottomActionBar != null) bottomActionBar!,
          _buildBottomBar(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, {required bool backVisible}) {
    return Container(
      key: const ValueKey('app-shell-header'),
      color: background,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 2),
                child: Row(
                  children: [
                    if (backVisible)
                      IconButton(
                        key: const ValueKey('app-shell-back'),
                        tooltip: 'Back',
                        onPressed:
                            navigationEnabled
                                ? () => Navigator.of(context).maybePop()
                                : null,
                        icon: const Icon(Icons.arrow_back, color: deepNavy),
                      )
                    else
                      const SizedBox(width: 8),
                    Flexible(
                      child: InkWell(
                        key: const ValueKey('app-shell-logo'),
                        borderRadius: BorderRadius.circular(12),
                        onTap:
                            navigationEnabled
                                ? () {
                                  if (effectiveIndex != 0) {
                                    goToTab(context, 0);
                                  }
                                }
                                : null,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 4,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                'lib/assets/images/logo.png',
                                width: 38,
                                height: 38,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(width: 7),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: RichText(
                                    text: const TextSpan(
                                      style: TextStyle(
                                        fontSize: 21,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: 'Recart ',
                                          style: TextStyle(color: deepNavy),
                                        ),
                                        TextSpan(
                                          text: 'mart',
                                          style: TextStyle(color: energyOrange),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    ...actions,
                    if (showSearchAndNotifications) ...[
                      IconButton(
                        key: const ValueKey('app-shell-search'),
                        tooltip: 'Search',
                        onPressed:
                            navigationEnabled
                                ? () {
                                  if (title == 'Search') return;
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const SearchScreen(),
                                    ),
                                  );
                                }
                                : null,
                        icon: const Icon(Icons.search, color: deepNavy),
                      ),
                      IconButton(
                        key: const ValueKey('app-shell-notifications'),
                        tooltip: 'Notifications',
                        onPressed:
                            navigationEnabled
                                ? () {
                                  if (title == 'Notifications') return;
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (_) => const NotificationsScreen(),
                                    ),
                                  );
                                }
                                : null,
                        icon: const Icon(
                          Icons.notifications_none,
                          color: deepNavy,
                        ),
                      ),
                    ],
                    ValueListenableBuilder<Map<String, int>>(
                      valueListenable: CartService.items,
                      builder: (context, items, _) {
                        final count = CartService.totalItems;
                        return Stack(
                          children: [
                            IconButton(
                              key: const ValueKey('app-shell-cart'),
                              tooltip: 'Cart',
                              onPressed:
                                  navigationEnabled
                                      ? () => _openCart(context)
                                      : null,
                              icon: const Icon(
                                Icons.shopping_cart_outlined,
                                color: deepNavy,
                              ),
                            ),
                            if (count > 0)
                              Positioned(
                                right: 4,
                                top: 4,
                                child: Container(
                                  key: const ValueKey('cart-badge'),
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: energyOrange,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '$count',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
              if (title != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      title!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: deepNavy,
                      ),
                    ),
                  ),
                ),
              const Divider(height: 1, thickness: 1, color: Color(0xFFE6EAF2)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    return ValueListenableBuilder<UserRole>(
      valueListenable: AuthService.roleNotifier,
      builder: (context, role, _) => _buildBottomBarForRole(context, role),
    );
  }

  Widget _buildBottomBarForRole(BuildContext context, UserRole role) {
    return Container(
      key: const ValueKey('app-shell-bottom-nav'),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE6EAF2))),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: SizedBox(
              height: 68,
              child: Row(
                children: [
                  for (var i = 0; i < _tabs.length; i++)
                    Expanded(child: _buildTab(context, i)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTab(BuildContext context, int index) {
    final baseTab = _tabs[index];
    // Sellers get a Dashboard tab; customers get Sell (Become a Seller).
    final tab =
        index == 2 && AuthService.isSeller
            ? (
              icon: Icons.storefront_outlined,
              selectedIcon: Icons.storefront,
              label: 'Dashboard',
            )
            : baseTab;
    final selected = index == effectiveIndex;
    // Selected: filled orange icon + bold orange label on a soft
    // orange pill. Unselected: outline icon + slate label. Home is
    // never filled/blue while another section is active.
    final color = selected ? energyOrange : unselectedColor;
    return InkWell(
      key: ValueKey('app-shell-tab-$index'),
      onTap:
          navigationEnabled
              ? () {
                // Tapping the current tab root does nothing; from any
                // pushed page (or another tab) jump to that tab.
                if (selected && !Navigator.of(context).canPop()) return;
                goToTab(context, index);
              }
              : null,
      child: Center(
        child: Container(
          key:
              selected
                  ? ValueKey('app-shell-tab-selected-$index')
                  : ValueKey('app-shell-tab-unselected-$index'),
          margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color:
                selected
                    ? energyOrange.withValues(alpha: 0.14)
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                selected ? tab.selectedIcon : tab.icon,
                size: index == 2 ? 28 : 23,
                color: color,
              ),
              const SizedBox(height: 1),
              Text(
                tab.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
