
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/app_theme.dart';
import '../../providers/cart_provider.dart';

import '../home/home_screen.dart';
import '../catalog/catalog_screen.dart';
import '../search/search_screen.dart';
import '../cart/cart_screen.dart';
import '../wishlist/wishlist_screen.dart';
import '../profile/profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState
    extends State<MainNavigationScreen> {
  int selectedIndex = 0;

  final List<Widget> screens = [
    HomeScreen(),
    CatalogScreen(),
    SearchScreen(),
    CartScreen(),
    WishlistScreen(),
    ProfileScreen(),
  ];

  final List<IconData> icons = [
    Icons.home_rounded,
    Icons.grid_view_rounded,
    Icons.search_rounded,
    Icons.shopping_bag_rounded,
    Icons.favorite_rounded,
    Icons.person_rounded,
  ];

  final List<String> labels = [
    'Home',
    'Shop',
    'Search',
    'Cart',
    'Wishlist',
    'Profile',
  ];

  @override
  Widget build(BuildContext context) {
    final cartCount = context.watch<CartProvider>().itemCount;

    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(22),
            topRight: Radius.circular(22),
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.warmBrown.withValues(alpha: 0.08),
              blurRadius: 15,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(22),
            topRight: Radius.circular(22),
          ),
          child: BottomNavigationBar(
            currentIndex: selectedIndex,
            onTap: (index) {
              setState(() {
                selectedIndex = index;
              });
            },
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            selectedItemColor: AppTheme.primaryPink,
            unselectedItemColor: AppTheme.softText,
            selectedFontSize: 12,
            unselectedFontSize: 10,
            showUnselectedLabels: true,
            elevation: 0,
            items: List.generate(
              icons.length,
                  (index) => BottomNavigationBarItem(
                icon: index == 3
                    ? Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(icons[index]),
                    if (cartCount > 0)
                      Positioned(
                        right: -9,
                        top: -7,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.redAccent,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 17,
                            minHeight: 17,
                          ),
                          child: Text(
                            cartCount > 99
                                ? '99+'
                                : '$cartCount',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                )
                    : Icon(icons[index]),
                label: labels[index],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
