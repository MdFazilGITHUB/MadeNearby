import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../services/user_service.dart';
import '../../profile/edit_artisan_profile_screen.dart';

class ArtisanProfileTab extends StatelessWidget {
  const ArtisanProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Center(child: Text("User not authenticated"));
    }

    return StreamBuilder<Map<String, dynamic>?>(
      stream: UserService().streamUserProfile(user.uid),
      builder: (context, snapshot) {
        // 🔹 Loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        // 🔹 Error
        if (snapshot.hasError) {
          return const Center(child: Text("Something went wrong"));
        }

        final data = snapshot.data;

        if (data == null) {
          return const Center(child: Text("Profile not found"));
        }

        return _ProfileContent(
          businessName: data['businessName'],
          bio: data['bio'],
          location: data['location'],
          categories: List<String>.from(data['categories'] ?? []),
          imageUrl: data['imageUrl'],
        );
      },
    );
  }
}

class _ProfileContent extends StatelessWidget {
  final String? businessName;
  final String? bio;
  final String? location;
  final List<String> categories;
  final String? imageUrl;

  // --- Design Colors ---
  final Color _primaryColor = const Color(0xFFec6d13);
  final Color _backgroundColor = const Color(0xFFf8f7f6);
  final Color _stoneColor = const Color(0xFFd6d3d1); // Stone-300
  final Color _textColor = const Color(0xFF1c1917); // Stone-900
  final Color _subTextColor = const Color(0xFF57534e); // Stone-600

  const _ProfileContent({
    required this.businessName,
    required this.bio,
    required this.location,
    required this.categories,
    required this.imageUrl,
  });

  void _navigateToEditProfile(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EditArtisanProfileScreen()),
    );
  }

  Future<void> _handleLogout(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();
      // The StreamBuilder in your main app (auth wrapper) should automatically
      // handle the redirection to the login screen upon sign out.
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error signing out: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Hero & Avatar Section ---
            Stack(
              clipBehavior: Clip.none,
              children: [
                // Hero Banner (Background)
                Container(
                  width: double.infinity,
                  height: 200,
                  decoration: BoxDecoration(
                    color: _stoneColor,
                    image: const DecorationImage(
                      image: NetworkImage(
                        "https://images.unsplash.com/photo-1493106641515-6b5631de4bb9?q=80&w=2838&auto=format&fit=crop",
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withOpacity(0.4),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),

                // Top App Bar Icons
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          // 3-Dots Menu with Dropdown
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.9),
                              shape: BoxShape.circle,
                            ),
                            child: PopupMenuButton<String>(
                              icon: Icon(Icons.more_vert, color: _textColor),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              offset: const Offset(0, 40),
                              color: Colors.white,
                              elevation: 4,
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _navigateToEditProfile(context);
                                } else if (value == 'logout') {
                                  _handleLogout(context);
                                }
                              },
                              itemBuilder: (BuildContext context) =>
                                  <PopupMenuEntry<String>>[
                                    // Option 1: Edit Profile
                                    PopupMenuItem<String>(
                                      value: 'edit',
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.edit_outlined,
                                            color: _subTextColor,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 12),
                                          Text(
                                            'Edit Profile',
                                            style: TextStyle(
                                              color: _textColor,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Option 2: Logout
                                    PopupMenuItem<String>(
                                      value: 'logout',
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.logout,
                                            color: _subTextColor,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 12),
                                          Text(
                                            'Log Out',
                                            style: TextStyle(
                                              color: _textColor,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Overlapping Avatar
                Positioned(
                  bottom: -50,
                  left: 20,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: _backgroundColor, width: 4),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 64,
                      backgroundColor: _stoneColor,
                      backgroundImage: imageUrl != null && imageUrl!.isNotEmpty
                          ? NetworkImage(imageUrl!)
                          : null,
                      child: imageUrl == null || imageUrl!.isEmpty
                          ? Icon(Icons.store, size: 50, color: _subTextColor)
                          : null,
                    ),
                  ),
                ),
              ],
            ),

            // --- Padding for overlapping avatar ---
            const SizedBox(height: 60),

            // --- Profile Info ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Business Name & Verified Badge
                  Row(
                    children: [
                      Text(
                        businessName ?? "Business Name",
                        style: TextStyle(
                          color: _textColor,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.verified, color: _primaryColor, size: 24),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Location
                  Row(
                    children: [
                      Icon(Icons.location_on, color: _primaryColor, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        location ?? "Location not set",
                        style: TextStyle(
                          color: _primaryColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Bio
                  Text(
                    bio ?? "No bio available.",
                    style: TextStyle(
                      color: _subTextColor,
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Categories (Specialties)
                  if (categories.isNotEmpty) ...[
                    Text(
                      "Specialties",
                      style: TextStyle(
                        color: _textColor,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: categories.map((category) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFFe6e0db)),
                          ),
                          child: Text(
                            category,
                            style: TextStyle(
                              color: _subTextColor,
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                  ],

                  const SizedBox(height: 40), // Bottom padding
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
