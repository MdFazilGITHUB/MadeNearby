import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/user_service.dart';
import '../auth/login_screen.dart';
import '../buyer/buyer_main_shell.dart';
import '../artisan/artisan_main_shell.dart';
import '../profile/buyer_profile_setup.dart';
import '../profile/artisan_profile_setup.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        // 🔹 Wait for auth state
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFFF8F7F6),
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFFEC6D13)),
            ),
          );
        }

        final user = authSnapshot.data;

        // 🔹 Not logged in
        if (user == null) {
          return const LoginScreen();
        }

        // 🔥 Logged in → Listen to Firestore profile in real time
        return StreamBuilder<Map<String, dynamic>?>(
          stream: UserService().getUserProfileStream(user.uid),
          builder: (context, profileSnapshot) {
            if (profileSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                backgroundColor: Color(0xFFF8F7F6),
                body: Center(
                  child: CircularProgressIndicator(color: Color(0xFFEC6D13)),
                ),
              );
            }

            if (profileSnapshot.hasError) {
              debugPrint('FIRESTORE ERROR: ${profileSnapshot.error}');
              return const Scaffold(
                body: Center(child: Text('Error loading profile')),
              );
            }

            if (!profileSnapshot.hasData || profileSnapshot.data == null) {
              return const Scaffold(
                body: Center(child: Text('Profile not found')),
              );
            }

            final data = profileSnapshot.data!;
            final role = data['role'];
            final profileComplete = data['profileComplete'] ?? false;

            if (role is! String) {
              return const Scaffold(
                body: Center(child: Text('Invalid role format')),
              );
            }

            debugPrint('USER ROLE: $role');
            debugPrint('PROFILE COMPLETE: $profileComplete');

            // 🔥 If profile incomplete → Setup screen
            if (!profileComplete) {
              if (role == 'buyer') {
                return const BuyerProfileSetup();
              } else if (role == 'artisan') {
                return const ArtisanProfileSetup();
              } else {
                return const Scaffold(
                  body: Center(child: Text('Unknown role')),
                );
              }
            }

            // ✅ Profile complete → Home
            if (role == 'buyer') {
              return const BuyerMainShell();
            } else if (role == 'artisan') {
              return const ArtisanMainShell();
            } else {
              return const Scaffold(body: Center(child: Text('Unknown role')));
            }
          },
        );
      },
    );
  }
}
