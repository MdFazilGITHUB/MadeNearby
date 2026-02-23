import 'package:flutter/material.dart';
import '../buyer/tabs/buyer_home_tab.dart';
import '../buyer/tabs/buyer_explore_tab.dart';
import '../buyer/tabs/buyer_orders_tab.dart';
import '../buyer/tabs/buyer_profile_tab.dart';

class BuyerMainShell extends StatefulWidget {
  const BuyerMainShell({super.key});

  @override
  State<BuyerMainShell> createState() => _BuyerMainShellState();
}

class _BuyerMainShellState extends State<BuyerMainShell> {
  int _currentIndex = 0;

  final List<Widget> _tabs = const [
    BuyerHomeTab(),
    BuyerExploreTab(),
    BuyerOrdersTab(),
    BuyerProfileTab(),
  ];

  // --- Design Colors ---
  final Color _primaryColor = const Color(0xFFec6d13);
  final Color _backgroundColor = const Color(0xFFf8f7f6);
  final Color _inactiveColor = const Color(0xFF78716c); // Stone-500 equivalent
  final Color _borderColor = const Color(0xFFe7e5e4); // Stone-200 equivalent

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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              color: isSelected ? _primaryColor : _inactiveColor,
              size: 26,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? _primaryColor : _inactiveColor,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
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
      backgroundColor: _backgroundColor,
      body: IndexedStack(index: _currentIndex, children: _tabs),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: _backgroundColor,
          border: Border(top: BorderSide(color: _borderColor, width: 1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        // Matches HTML: pb-6 pt-2 px-6
        padding: const EdgeInsets.only(
          top: 8,
          bottom: 24, // Extra padding for safe area/aesthetic
          left: 24,
          right: 24,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildNavItem(0, Icons.home_outlined, Icons.home, "Home"),
            _buildNavItem(
              1,
              Icons.search,
              Icons.search_rounded,
              "Search",
            ), // Search usually stays similar, maybe bolder
            _buildNavItem(
              2,
              Icons.shopping_bag_outlined,
              Icons.shopping_bag,
              "Orders",
            ),
            _buildNavItem(3, Icons.person_outline, Icons.person, "Profile"),
          ],
        ),
      ),
    );
  }
}
