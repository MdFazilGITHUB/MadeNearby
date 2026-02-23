import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:ui' as ui;

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  static const int _totalPages = 4;
  bool _hasNavigated = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _totalPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _completeOnboarding() async {
    if (_hasNavigated) return;
    _hasNavigated = true;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasSeenOnboarding', true);

    if (!mounted) return;

    Navigator.of(context).pushReplacementNamed('/login');
  }

  void _skipOnboarding() {
    _completeOnboarding();
  }

  void _getStarted() {
    _completeOnboarding();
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
            // Skip Button (hidden on last page)
            if (_currentPage < _totalPages - 1)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 16.0,
                ),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _skipOnboarding,
                    child: Text(
                      'Skip',
                      style: GoogleFonts.lexend(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: _currentPage == 0
                            ? (isDarkMode
                                  ? const Color(0xFFE6E0DB).withOpacity(0.6)
                                  : const Color(0xFF181411).withOpacity(0.6))
                            : const Color(0xFFEC6D13).withOpacity(0.8),
                      ),
                    ),
                  ),
                ),
              )
            else
              // MadeNearby header on last page
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Text(
                  'MadeNearby',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : const Color(0xFF181311),
                    letterSpacing: -0.015,
                  ),
                ),
              ),

            // PageView
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                children: const [
                  OnboardingPageOne(),
                  OnboardingPageTwo(),
                  OnboardingPageThree(),
                  OnboardingPageFour(),
                ],
              ),
            ),

            // Page Indicators and Button
            Padding(
              padding: const EdgeInsets.fromLTRB(24.0, 16.0, 24.0, 40.0),
              child: Column(
                children: [
                  // Page Indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _totalPages,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4.0),
                        width: _currentPage == index ? 32 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          color: _currentPage == index
                              ? const Color(0xFFEC6D13)
                              : isDarkMode
                              ? const Color(0xFF3D2E24)
                              : const Color(0xFFE6E0DB),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Action Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _currentPage == _totalPages - 1
                          ? _getStarted
                          : _nextPage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEC6D13),
                        foregroundColor: Colors.white,
                        elevation: 8,
                        shadowColor: const Color(0xFFEC6D13).withOpacity(0.3),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            _currentPage == _totalPages - 1 ? 9999 : 9999,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _currentPage == _totalPages - 1
                                ? 'Get Started'
                                : 'Next',
                            style: GoogleFonts.lexend(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                          if (_currentPage == 2) ...[
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward, size: 20),
                          ],
                        ],
                      ),
                    ),
                  ),

                  // Login link on last page
                  if (_currentPage == _totalPages - 1) ...[
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () {
                        Navigator.pushReplacementNamed(context, '/login');
                      },
                      child: Text(
                        'Already have an account? Log in',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDarkMode
                              ? Colors.white.withOpacity(0.5)
                              : const Color(0xFF181311).withOpacity(0.6),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Page 1: Discover Nearby Creators
class OnboardingPageOne extends StatelessWidget {
  const OnboardingPageOne({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          children: [
            // Image Container
            Container(
              width: double.infinity,
              height: MediaQuery.of(context).size.height * 0.5,
              margin: const EdgeInsets.only(bottom: 32.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24.0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24.0),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      'https://lh3.googleusercontent.com/aida-public/AB6AXuBCVQWF_UQMG_5dcNkol3gNQYhxtUoEUNmTRvTbHSctEi4v8Dw5avLlYeq8Bgu5SwxE-VhsJtus7B4HIOq-D342crV7v_gv6g870tZ17cFkH6hQFZj-JOaPU30NUExqT1N19sJQYUeOCGAEyacXWLmUy8hDWSGpGMpFQac3WdSQ4mn010aVXKY51huIzKf4FfDgi_-fqpnX2atxTI2T9CBaZ-9TqiQI9SN1gy3fCaJBVInAfEflNGaXdW3P9D1Qeb1FqgpqqiqUXtkr',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: isDarkMode
                              ? const Color(0xFF4A3E36)
                              : const Color(0xFFE6E0DB),
                          child: Icon(
                            Icons.image_outlined,
                            size: 64,
                            color: Colors.grey,
                          ),
                        );
                      },
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.2),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Text Content
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                children: [
                  Text(
                    'Discover Nearby Creators',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.lexend(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                      letterSpacing: -0.5,
                      color: isDarkMode
                          ? const Color(0xFFE6E0DB)
                          : const Color(0xFF181411),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Text(
                      'Find unique handmade goods and support the artisans who make them right in your community.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.lexend(
                        fontSize: 16,
                        fontWeight: FontWeight.normal,
                        height: 1.5,
                        color: isDarkMode
                            ? const Color(0xFFE6E0DB).withOpacity(0.8)
                            : const Color(0xFF181411).withOpacity(0.8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Page 2: Seamless Experience with Order Tracking UI
class OnboardingPageTwo extends StatelessWidget {
  const OnboardingPageTwo({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          children: [
            // Order Tracking UI Card
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxHeight: 500),
              margin: const EdgeInsets.only(bottom: 32.0, top: 20),
              child: Stack(
                children: [
                  // Background blob
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFFEC6D13).withOpacity(0.1),
                            const Color(0xFFEC6D13).withOpacity(0.05),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Main Card
                  Center(
                    child: Container(
                      width: 320,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: isDarkMode
                            ? const Color(0xFF2C221B)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: isDarkMode
                              ? const Color(0xFF3D2E24)
                              : const Color(0xFFE6E0DB),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(
                              isDarkMode ? 0.2 : 0.04,
                            ),
                            blurRadius: 30,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Mock Map Header
                          Container(
                            height: 96,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: isDarkMode
                                  ? const Color(0xFF3D2E24)
                                  : const Color(0xFFF0EEE9),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Stack(
                              children: [
                                // Dashed path
                                CustomPaint(
                                  size: const Size(double.infinity, 96),
                                  painter: DashedPathPainter(),
                                ),
                                // En Route badge
                                Positioned(
                                  bottom: 8,
                                  right: 8,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDarkMode
                                          ? const Color(0xFF221810)
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(4),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.1),
                                          blurRadius: 4,
                                        ),
                                      ],
                                    ),
                                    child: Text(
                                      'En Route',
                                      style: GoogleFonts.lexend(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFFEC6D13),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Timeline
                          OrderTimelineWidget(isDarkMode: isDarkMode),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Text Content
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                children: [
                  Text(
                    'Seamless Experience',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.lexend(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                      letterSpacing: -0.5,
                      color: isDarkMode
                          ? Colors.white
                          : const Color(0xFF181411),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Text(
                      "Browse unique local goods and track your orders directly from the artisan's workshop to your doorstep.",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.lexend(
                        fontSize: 16,
                        fontWeight: FontWeight.normal,
                        height: 1.5,
                        color: isDarkMode
                            ? const Color(0xFFA89C94)
                            : const Color(0xFF6B5D52),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Page 3: Empower Your Community
class OnboardingPageThree extends StatelessWidget {
  const OnboardingPageThree({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          children: [
            const SizedBox(height: 16),

            // Image with rotated background effect
            Stack(
              children: [
                Transform.rotate(
                  angle: 0.05,
                  child: Container(
                    width: double.infinity,
                    height: MediaQuery.of(context).size.height * 0.45,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEC6D13).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(32),
                    ),
                  ),
                ),
                Container(
                  width: double.infinity,
                  height: MediaQuery.of(context).size.height * 0.45,
                  margin: const EdgeInsets.only(bottom: 40.0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32.0),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(32.0),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          'https://lh3.googleusercontent.com/aida-public/AB6AXuAznsI0kOc8b_8LrMtfE2Cwo8lST_ybzMoTV9lAJB3yXJx1YWJge51fFqWQjM5SLSNZCrcduGuEVlB9qOlgGlQUtil319d6n4wHH3EsGb_u6MxDavVBnfp6MHxy7Yi55dxKWYff_3Cj80S20OfrQfU197-OjXzu-_JbBa8xWIPadfsJGYB3AbdcUnI9qx3-Npu8-vRmdrvh9GOX1bAFlLwDIc4uA9GyH120c_OVpGa7s2l64lYl4yW-TiUqf2PrIJxXTH6DOJ_6XxbW',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(color: Colors.grey[300]);
                          },
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                const Color(0xFF221810).withOpacity(0.4),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Text Content
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                children: [
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                        letterSpacing: -0.5,
                        color: isDarkMode
                            ? Colors.white
                            : const Color(0xFF221810),
                      ),
                      children: const [
                        TextSpan(text: 'Empower Your '),
                        TextSpan(
                          text: 'Community',
                          style: TextStyle(color: Color(0xFFEC6D13)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Every purchase directly supports local artisans and helps reduce environmental impact with sustainable, nearby shipping.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      height: 1.5,
                      color: isDarkMode
                          ? const Color(0xFFF8F7F6).withOpacity(0.7)
                          : const Color(0xFF221810).withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Page 4: Start Supporting Local with Map
class OnboardingPageFour extends StatelessWidget {
  const OnboardingPageFour({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 20),

            // Map with Heart Overlay
            SizedBox(
              width: 320,
              height: 320,
              child: Stack(
                children: [
                  // Map background
                  ClipRRect(
                    borderRadius: BorderRadius.circular(160),
                    child: ColorFiltered(
                      colorFilter: ColorFilter.mode(
                        Colors.grey.withOpacity(0.3),
                        BlendMode.saturation,
                      ),
                      child: Image.network(
                        'https://lh3.googleusercontent.com/aida-public/AB6AXuAl7IleMXAjA0Acwzlh1kZ_SES-PnOZo6VXzWXsm4gKG-o51x-Oh5p30ax52F3wGhD6rSshUCGbybLgsNI_7sgKEyEpTwp0ahUHwzq1OuHJeZUDHW-z63Pcj87UgR_RVOOfmlAW9gY9YzOmr7RFwitZzaXbA61OeQ4Bfdmp9TuHKLhHSBmPz3eOka9jMRMCdkHkZZ9GVxUfUDb__-RAakG88tq-CM5QPTq2EriZNxomxUGtpE-iQh_KXvblNFp24HZUOTXYKFTcHtdG',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(color: Colors.grey[300]);
                        },
                      ),
                    ),
                  ),

                  // Center heart marker
                  Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEC6D13).withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                        ),
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: isDarkMode
                                ? const Color(0xFF221510)
                                : Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.15),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.favorite,
                            color: Color(0xFFEC6D13),
                            size: 32,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Artisan avatars
                  Positioned(
                    top: 48,
                    left: 32,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDarkMode
                              ? const Color(0xFF221510)
                              : Colors.white,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.network(
                          'https://lh3.googleusercontent.com/aida-public/AB6AXuDiig6FeBSPKU8ve6vulZ4Aq2wqOucJmLd5NDHL5ZMiFK_ZSyyeU5a4iosLILHTMjNa3DfNr0xZqXXirtLwR2VXkgTbbvqFJ2P7Sixg1nlbIqk5E7bgl0mIgUGn_xwcZwiCc0vtVZFj9Al6B-Pd-lFGNfa_8MfMwWluNkkI45aw5ai8rN8_1_zI-rxRvUQUpLOBUNEd1tAyOeIETYF4bvrjB7eTXx9YmKE97c93cs8pWi68G7sDlZ1DghrfOmCO8QyfSBqXtUmBXjHK',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(color: Colors.grey);
                          },
                        ),
                      ),
                    ),
                  ),

                  Positioned(
                    bottom: 64,
                    right: 16,
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDarkMode
                              ? const Color(0xFF221510)
                              : Colors.white,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Image.network(
                          'https://lh3.googleusercontent.com/aida-public/AB6AXuC8PIIV6N_hQXpQxOeGH75r9Y4YH4Vh4jiIrsVhqvPyosvf8svIpc2_qS7W4KJcDCjJJAl8uy3SN2O2qTzdly25QUGJ9tCZL5vqGrduv5k-f_MFSpATRcgfp-yQLkIK5aghIViuZgKG0AxbgUpAjX06nTKxxyKZ7wGyiR9xcfv0Qzc_Pl6vJx-s8vuTq2aEFtDPhK7n4RQ2k4rZJ_wpIxnbAPVL9kbdhXRZcwWmnZIOXyPc8736ONGPjQ28z1x7WqtpiVErtfHaZ5go',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(color: Colors.grey);
                          },
                        ),
                      ),
                    ),
                  ),

                  Positioned(
                    top: 80,
                    right: 48,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEC6D13),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDarkMode
                              ? const Color(0xFF221510)
                              : Colors.white,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.storefront,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Text Content
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Column(
                children: [
                  Text(
                    'Start Supporting Local',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                      letterSpacing: -0.5,
                      color: isDarkMode
                          ? Colors.white
                          : const Color(0xFF181311),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Join a community that values craftsmanship and sustainability. Connect with artisans right in your neighborhood.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.normal,
                      height: 1.5,
                      color: isDarkMode
                          ? Colors.white.withOpacity(0.7)
                          : const Color(0xFF181311).withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Order Timeline Widget for Page 2
class OrderTimelineWidget extends StatelessWidget {
  final bool isDarkMode;

  const OrderTimelineWidget({super.key, required this.isDarkMode});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TimelineItem(
          icon: Icons.check,
          title: 'Order Placed',
          subtitle: '9:41 AM · Artisan Accepted',
          isCompleted: true,
          isActive: false,
          isDarkMode: isDarkMode,
          isLast: false,
        ),
        TimelineItem(
          icon: Icons.recycling,
          title: 'In Production',
          subtitle: 'Hand-crafting in progress...',
          isCompleted: false,
          isActive: true,
          isDarkMode: isDarkMode,
          isLast: false,
        ),
        TimelineItem(
          icon: Icons.local_shipping,
          title: 'Shipped',
          subtitle: '',
          isCompleted: false,
          isActive: false,
          isDarkMode: isDarkMode,
          isLast: false,
        ),
        TimelineItem(
          icon: Icons.home,
          title: 'Delivered',
          subtitle: '',
          isCompleted: false,
          isActive: false,
          isDarkMode: isDarkMode,
          isLast: true,
        ),
      ],
    );
  }
}

class TimelineItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isCompleted;
  final bool isActive;
  final bool isDarkMode;
  final bool isLast;

  const TimelineItem({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isCompleted,
    required this.isActive,
    required this.isDarkMode,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: isCompleted
                      ? const Color(0xFFEC6D13)
                      : isActive
                      ? (isDarkMode ? const Color(0xFF2C221B) : Colors.white)
                      : (isDarkMode
                            ? const Color(0xFF3D2E24)
                            : const Color(0xFFF0EEE9)),
                  shape: BoxShape.circle,
                  border: isActive
                      ? Border.all(color: const Color(0xFFEC6D13), width: 2)
                      : null,
                  boxShadow: [
                    if (isCompleted || isActive)
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                      ),
                  ],
                ),
                child: Center(
                  child: isCompleted
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : isActive
                      ? Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: Color(0xFFEC6D13),
                            shape: BoxShape.circle,
                          ),
                        )
                      : Icon(
                          icon,
                          size: 14,
                          color: Colors.grey.withOpacity(0.4),
                        ),
                ),
              ),
              if (!isLast)
                Container(
                  width: 2,
                  height: 48,
                  color: isDarkMode
                      ? const Color(0xFF4A3B32)
                      : const Color(0xFFE6E0DB),
                ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4.0, bottom: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.lexend(
                      fontSize: isActive ? 14 : 12,
                      fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
                      color: isActive
                          ? const Color(0xFFEC6D13)
                          : isCompleted
                          ? (isDarkMode
                                ? const Color(0xFFF8F7F6)
                                : const Color(0xFF181411))
                          : Colors.grey,
                    ),
                  ),
                  if (subtitle.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        subtitle,
                        style: GoogleFonts.lexend(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Custom painter for dashed path on map
class DashedPathPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFEC6D13)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path();
    path.moveTo(size.width * 0.2, size.height * 0.5);
    path.quadraticBezierTo(
      size.width * 0.5,
      size.height * 0.2,
      size.width * 0.8,
      size.height * 0.6,
    );

    // Draw dashed path
    const dashWidth = 4.0;
    const dashSpace = 4.0;
    double distance = 0.0;

    for (ui.PathMetric pathMetric in path.computeMetrics()) {
      while (distance < pathMetric.length) {
        final extractPath = pathMetric.extractPath(
          distance,
          distance + dashWidth,
        );
        canvas.drawPath(extractPath, paint);
        distance += dashWidth + dashSpace;
      }
    }

    // Draw start and end points
    paint.style = PaintingStyle.fill;
    canvas.drawCircle(Offset(size.width * 0.2, size.height * 0.5), 3, paint);
    canvas.drawCircle(Offset(size.width * 0.8, size.height * 0.6), 3, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
