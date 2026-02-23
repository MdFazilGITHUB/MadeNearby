import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth_service.dart';
import '../../services/user_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // 1. State Variables & Services
  final _authService = AuthService();
  final _userService = UserService();
  bool _isLoading = false;
  String selectedRole = 'buyer';
  bool _isPasswordVisible = false;

  // 2. Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // 3. Register Logic
  Future<void> _register() async {
    if (_isLoading) return;

    if (_nameController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty ||
        _passwordController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all fields'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() => _isLoading = true);

    try {
      final user = await _authService.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // ✅ NULL SAFETY GUARD
      if (user == null) {
        throw Exception('User creation failed');
      }

      await _userService.createUserProfile(
        uid: user.uid, // ✅ SAFE NOW
        fullName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        role: selectedRole,
      );

      debugPrint('REGISTER + FIRESTORE SUCCESS');

      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil('/wrapper', (route) => false);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode
          ? const Color(0xFF221810)
          : const Color(0xFFF8F7F6),
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar (without back button)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 16.0,
              ),
              decoration: BoxDecoration(
                color: isDarkMode
                    ? const Color(0xFF221810).withOpacity(0.95)
                    : const Color(0xFFF8F7F6).withOpacity(0.95),
              ),
              child: Center(
                child: Text(
                  'Join MadeNearby',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.lexend(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.015,
                    color: isDarkMode ? Colors.white : const Color(0xFF181411),
                  ),
                ),
              ),
            ),

            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Role Selection Headline
                    Text(
                      'Choose your role',
                      style: GoogleFonts.lexend(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                        color: isDarkMode
                            ? Colors.white
                            : const Color(0xFF181411),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Role Selection Cards
                    Row(
                      children: [
                        // Buyer Card
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedRole = 'buyer';
                              });
                            },
                            child: Container(
                              height: 150,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isDarkMode
                                    ? const Color(0xFF2F221A)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: selectedRole == 'buyer'
                                      ? const Color(0xFFEC6D13)
                                      : const Color(
                                          0xFFEC6D13,
                                        ).withOpacity(0.1),
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Stack(
                                children: [
                                  Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          width: 56,
                                          height: 56,
                                          decoration: BoxDecoration(
                                            color: selectedRole == 'buyer'
                                                ? const Color(0xFFEC6D13)
                                                : const Color(
                                                    0xFFEC6D13,
                                                  ).withOpacity(0.1),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Center(
                                            child: Icon(
                                              Icons.shopping_bag,
                                              size: 28,
                                              color: selectedRole == 'buyer'
                                                  ? Colors.white
                                                  : const Color(0xFFEC6D13),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                          'I am a Buyer',
                                          textAlign: TextAlign.center,
                                          style: GoogleFonts.lexend(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: isDarkMode
                                                ? Colors.white
                                                : const Color(0xFF181411),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (selectedRole == 'buyer')
                                    Positioned(
                                      top: 0,
                                      right: 0,
                                      child: Container(
                                        width: 24,
                                        height: 24,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFEC6D13),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.check,
                                          color: Colors.white,
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 16),

                        // Artisan Card
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedRole = 'artisan';
                              });
                            },
                            child: Container(
                              height: 150,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isDarkMode
                                    ? const Color(0xFF2F221A)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: selectedRole == 'artisan'
                                      ? const Color(0xFFEC6D13)
                                      : Colors.transparent,
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Stack(
                                children: [
                                  Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          width: 56,
                                          height: 56,
                                          decoration: BoxDecoration(
                                            color: selectedRole == 'artisan'
                                                ? const Color(0xFFEC6D13)
                                                : isDarkMode
                                                ? Colors.white.withOpacity(0.1)
                                                : const Color(0xFFF4F2F0),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Center(
                                            child: Icon(
                                              Icons.storefront,
                                              size: 28,
                                              color: selectedRole == 'artisan'
                                                  ? Colors.white
                                                  : isDarkMode
                                                  ? const Color(0xFFA8907D)
                                                  : const Color(0xFF897261),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                          'I am an Artisan',
                                          textAlign: TextAlign.center,
                                          style: GoogleFonts.lexend(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: selectedRole == 'artisan'
                                                ? (isDarkMode
                                                      ? Colors.white
                                                      : const Color(0xFF181411))
                                                : isDarkMode
                                                ? const Color(0xFFA8907D)
                                                : const Color(0xFF897261),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (selectedRole == 'artisan')
                                    Positioned(
                                      top: 0,
                                      right: 0,
                                      child: Container(
                                        width: 24,
                                        height: 24,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFEC6D13),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.check,
                                          color: Colors.white,
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // Form Headline
                    Text(
                      'Create Account',
                      style: GoogleFonts.lexend(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                        color: isDarkMode
                            ? Colors.white
                            : const Color(0xFF181411),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Full Name Field
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(
                            left: 4.0,
                            bottom: 8.0,
                          ),
                          child: Text(
                            'Full Name',
                            style: GoogleFonts.lexend(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: isDarkMode
                                  ? const Color(0xFFE6E0DB)
                                  : const Color(0xFF181411),
                            ),
                          ),
                        ),
                        TextField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            hintText: 'e.g. Jane Doe',
                            hintStyle: GoogleFonts.lexend(
                              color: isDarkMode
                                  ? const Color(0xFF6B584A)
                                  : const Color(0xFF897261),
                            ),
                            suffixIcon: Padding(
                              padding: const EdgeInsets.only(right: 16.0),
                              child: Icon(
                                Icons.person_outline,
                                size: 20,
                                color: isDarkMode
                                    ? const Color(0xFF6B584A)
                                    : const Color(0xFF897261),
                              ),
                            ),
                            suffixIconConstraints: const BoxConstraints(
                              minWidth: 20,
                              minHeight: 20,
                            ),
                            filled: true,
                            fillColor: isDarkMode
                                ? const Color(0xFF2F221A)
                                : Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFEC6D13),
                                width: 2,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          style: GoogleFonts.lexend(
                            color: isDarkMode
                                ? Colors.white
                                : const Color(0xFF181411),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Email Field
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(
                            left: 4.0,
                            bottom: 8.0,
                          ),
                          child: Text(
                            'Email Address',
                            style: GoogleFonts.lexend(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: isDarkMode
                                  ? const Color(0xFFE6E0DB)
                                  : const Color(0xFF181411),
                            ),
                          ),
                        ),
                        TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            hintText: 'name@example.com',
                            hintStyle: GoogleFonts.lexend(
                              color: isDarkMode
                                  ? const Color(0xFF6B584A)
                                  : const Color(0xFF897261),
                            ),
                            suffixIcon: Padding(
                              padding: const EdgeInsets.only(right: 16.0),
                              child: Icon(
                                Icons.mail_outline,
                                size: 20,
                                color: isDarkMode
                                    ? const Color(0xFF6B584A)
                                    : const Color(0xFF897261),
                              ),
                            ),
                            suffixIconConstraints: const BoxConstraints(
                              minWidth: 20,
                              minHeight: 20,
                            ),
                            filled: true,
                            fillColor: isDarkMode
                                ? const Color(0xFF2F221A)
                                : Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFEC6D13),
                                width: 2,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          style: GoogleFonts.lexend(
                            color: isDarkMode
                                ? Colors.white
                                : const Color(0xFF181411),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Password Field
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(
                            left: 4.0,
                            bottom: 8.0,
                          ),
                          child: Text(
                            'Password',
                            style: GoogleFonts.lexend(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: isDarkMode
                                  ? const Color(0xFFE6E0DB)
                                  : const Color(0xFF181411),
                            ),
                          ),
                        ),
                        TextField(
                          controller: _passwordController,
                          obscureText: !_isPasswordVisible,
                          decoration: InputDecoration(
                            hintText: 'Create a password',
                            hintStyle: GoogleFonts.lexend(
                              color: isDarkMode
                                  ? const Color(0xFF6B584A)
                                  : const Color(0xFF897261),
                            ),
                            suffixIcon: Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: IconButton(
                                icon: Icon(
                                  _isPasswordVisible
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  size: 20,
                                  color: isDarkMode
                                      ? const Color(0xFF6B584A)
                                      : const Color(0xFF897261),
                                ),
                                onPressed: () {
                                  setState(() {
                                    _isPasswordVisible = !_isPasswordVisible;
                                  });
                                },
                              ),
                            ),
                            suffixIconConstraints: const BoxConstraints(
                              minWidth: 20,
                              minHeight: 20,
                            ),
                            filled: true,
                            fillColor: isDarkMode
                                ? const Color(0xFF2F221A)
                                : Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFEC6D13),
                                width: 2,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          style: GoogleFonts.lexend(
                            color: isDarkMode
                                ? Colors.white
                                : const Color(0xFF181411),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // Create Account Button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _register,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEC6D13),
                          foregroundColor: Colors.white,
                          elevation: 4,
                          shadowColor: const Color(0xFFEC6D13).withOpacity(0.3),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          disabledBackgroundColor: const Color(
                            0xFFEC6D13,
                          ).withOpacity(0.6),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                'Create Account',
                                style: GoogleFonts.lexend(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.015,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Login Link
                    Center(
                      child: RichText(
                        text: TextSpan(
                          style: GoogleFonts.lexend(
                            fontSize: 14,
                            color: isDarkMode
                                ? const Color(0xFF6B584A)
                                : const Color(0xFF6B584A),
                          ),
                          children: [
                            const TextSpan(text: "Already have an account? "),
                            WidgetSpan(
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.pushNamed(context, '/login');
                                },
                                child: Text(
                                  'Log in',
                                  style: GoogleFonts.lexend(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: isDarkMode
                                        ? Colors.white
                                        : const Color(0xFF111813),
                                    decoration: TextDecoration.underline,
                                    decorationColor: const Color(
                                      0xFFEC6D13,
                                    ).withOpacity(0.3),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
