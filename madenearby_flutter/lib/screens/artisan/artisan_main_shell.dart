import 'package:flutter/material.dart';
import '../artisan/tabs/artisan_dashboard_tab.dart';
import '../artisan/tabs/artisan_products_tab.dart';
import '../artisan/tabs/artisan_orders_tab.dart';
import '../artisan/tabs/artisan_profile_tab.dart';

class ArtisanMainShell extends StatefulWidget {
  const ArtisanMainShell({super.key});

  @override
  State<ArtisanMainShell> createState() => _ArtisanMainShellState();
}

class _ArtisanMainShellState extends State<ArtisanMainShell> {
  int _currentIndex = 0;

  final List<Widget> _tabs = const [
    ArtisanDashboardTab(),
    ArtisanProductsTab(),
    ArtisanOrdersTab(),
    ArtisanProfileTab(), // Used for the "Settings" tab in the UI
  ];

  // --- Design Colors (From HTML) ---
  final Color _activeColor = const Color(0xFFec6d13); // primary
  final Color _inactiveColor = const Color(0xFF897261); // stone-clay
  final Color _backgroundColor = const Color(0xFFffffff).withOpacity(0.95);
  final Color _borderColor = const Color(0xFFe6e0db);

  Widget _buildNavItem(
    int index,
    IconData icon,
    IconData activeIcon,
    String label,
  ) {
    final bool isSelected = _currentIndex == index;

    return InkWell(
      onTap: () => setState(() => _currentIndex = index),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        // HTML has p-2 (8px) padding around items
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              color: isSelected ? _activeColor : _inactiveColor,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label, // Uppercase provided in call
              style: TextStyle(
                color: isSelected ? _activeColor : _inactiveColor,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5, // Matches 'tracking-widest'
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Extend body behind nav bar if you want transparency effect,
      // otherwise use standard body structure.
      extendBody: true,
      body: IndexedStack(index: _currentIndex, children: _tabs),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: _backgroundColor,
          border: Border(top: BorderSide(color: _borderColor, width: 1)),
          // Optional: Add subtle blur if supported or shadow
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 5,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        // HTML: pb-8 pt-2 px-2
        padding: const EdgeInsets.only(
          top: 8,
          bottom: 32, // Matches 'pb-8' (32px)
          left: 8,
          right: 8,
        ),
        child: Row(
          mainAxisAlignment:
              MainAxisAlignment.spaceAround, // Matches 'justify-around'
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _buildNavItem(
              0,
              Icons.grid_view_outlined,
              Icons.grid_view_rounded,
              "DASHBOARD",
            ),
            _buildNavItem(
              1,
              Icons.inventory_2_outlined,
              Icons.inventory_2_rounded,
              "PRODUCTS",
            ),
            _buildNavItem(
              2,
              Icons.shopping_bag_outlined,
              Icons.shopping_bag,
              "ORDERS",
            ),
            _buildNavItem(3, Icons.person_outline, Icons.person, "PROFILE"),
          ],
        ),
      ),
    );
  }
}
