import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/wishlist_provider.dart';
import '../theme/app_theme.dart';
import '../utils/app_constants.dart';
import 'home_screen.dart';
import 'cart_screen.dart';
import 'wishlist_screen.dart';
import 'profile_screen.dart';
import 'bissi_list_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final wishlistProvider = Provider.of<WishlistProvider>(context);

    final screens = [
      const HomeScreen(),
      const WishlistScreen(),
      const BissiListScreen(),
      const CartScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: screens[_currentIndex],
      ),
      bottomNavigationBar: Container(
        height: 78,
        padding: const EdgeInsets.only(top: 6, bottom: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(13),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _navItem(
              index: 0,
              icon: Icons.home_outlined,
              activeIcon: Icons.home,
              label: 'Home',
            ),
            _navItem(
              index: 1,
              icon: Icons.favorite_border,
              activeIcon: Icons.favorite,
              label: 'Wishlist',
              badgeCount: wishlistProvider.itemCount,
              badgeColor: AppTheme.accentRed,
            ),
            _bhishiNavItem(),
            _navItem(
              index: 3,
              icon: Icons.shopping_cart_outlined,
              activeIcon: Icons.shopping_cart,
              label: 'Cart',
              badgeCount: cartProvider.itemCount,
              badgeColor: AppTheme.darkGold,
            ),
            _navItem(
              index: 4,
              icon: Icons.person_outline,
              activeIcon: Icons.person,
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  Widget _navItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    int badgeCount = 0,
    Color badgeColor = AppTheme.darkGold,
  }) {
    final selected = _currentIndex == index;
    final iconWidget = Icon(
      selected ? activeIcon : icon,
      color: selected ? AppTheme.darkGold : Colors.grey[400],
      size: 26,
    );

    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _currentIndex = index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            badgeCount > 0
                ? Badge(
                    isLabelVisible: true,
                    label: Text('$badgeCount'),
                    backgroundColor: badgeColor,
                    child: iconWidget,
                  )
                : iconWidget,
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: selected ? 12 : 11,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? AppTheme.darkGold : Colors.grey[400],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bhishiNavItem() {
    const index = 2;
    final selected = _currentIndex == index;

    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _currentIndex = index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Transform.translate(
              offset: const Offset(0, -16),
              child: Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: selected
                        ? [AppTheme.darkGold, AppTheme.primaryGold]
                        : [AppTheme.warmBrown, AppTheme.deepBrown],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.darkGold.withValues(alpha: selected ? 0.5 : 0.35),
                      blurRadius: selected ? 16 : 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: Icon(
                  selected ? Icons.savings : Icons.savings_outlined,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ),
            Text(
              AppConstants.bhishiLabel,
              style: TextStyle(
                fontSize: selected ? 12 : 11,
                fontWeight: FontWeight.w700,
                color: selected ? AppTheme.darkGold : AppTheme.warmBrown,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
