import 'package:flutter/material.dart';
import 'package:flutter_application_2/screens/favorite_screen.dart' show FavoritesScreen;
import '../widgets/cart_badge.dart';
import 'home_screen.dart';
import 'cart_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({Key? key}) : super(key: key);

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const ProductsListScreen(),
    const CartScreen(),
    const FavoritesScreen(),
  ];

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      extendBody: true, // This allows the body to extend behind the floating nav bar
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        switchInCurve: Curves.easeIn,
        switchOutCurve: Curves.easeOut,
        child: _screens[_currentIndex],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          decoration: BoxDecoration(
            color: isDark ? theme.colorScheme.surface : theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: isDark ? Colors.black.withOpacity(0.3) : Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: _onTabTapped,
              elevation: 0,
              backgroundColor: Colors.transparent,
              selectedItemColor: theme.colorScheme.primary,
              unselectedItemColor: theme.colorScheme.onSurface.withOpacity(0.4),
              showSelectedLabels: false,
              showUnselectedLabels: false,
              items: [
                BottomNavigationBarItem(
                  icon: const Icon(Icons.home_outlined, size: 28),
                  activeIcon: const Icon(Icons.home, size: 30),
                  label: 'الرئيسية',
                ),
                BottomNavigationBarItem(
                  icon: CartBadge(child: const Icon(Icons.shopping_bag_outlined, size: 28)),
                  activeIcon: CartBadge(child: const Icon(Icons.shopping_bag, size: 30)),
                  label: 'السلة',
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.favorite_outline, size: 28),
                  activeIcon: const Icon(Icons.favorite, size: 30),
                  label: 'المفضلة',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
