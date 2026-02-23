import 'package:flutter/material.dart';
import '../../services/auth_service.dart'; // Import your AuthService

class BuyerHome extends StatelessWidget {
  const BuyerHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buyer Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              // 1. Perform the logout
              await AuthService().signOut();

              // 2. Check if widget is still mounted before navigating
              if (!context.mounted) return;

              // 3. Clear navigation stack and go to Login
              // (route) => false : This predicate removes all previous routes
              Navigator.of(
                context,
              ).pushNamedAndRemoveUntil('/login', (route) => false);
            },
          ),
        ],
      ),
      body: const Center(child: Text('Welcome Buyer')),
    );
  }
}
