import 'package:flutter/material.dart';
import '../../services/product_service.dart';
import '../../services/user_service.dart';
import 'artisan_public_profile_screen.dart';

class BuyerProductDetailScreen extends StatelessWidget {
  final String productId;

  const BuyerProductDetailScreen({super.key, required this.productId});

  // --- Design Colors ---
  final Color _primaryColor = const Color(0xFFec6d13);
  final Color _backgroundColor = const Color(0xFFf8f7f6);
  final Color _textColor = const Color(0xFF181411);
  final Color _subTextColor = const Color(0xFF5E5955);
  final Color _stoneColor = const Color(0xFFd6d3d1);
  final Color _specBoxColor = const Color(0xFFF4F2F0);

  // --- Helpers ---
  Widget _buildTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: _primaryColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildSpecBox(String title, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _specBoxColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title.toUpperCase(),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: _subTextColor,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: _textColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStockIndicator(int stock) {
    Color stockColor;
    String stockText;
    IconData stockIcon;

    if (stock <= 0) {
      stockColor = Colors.red;
      stockText = "Out of Stock";
      stockIcon = Icons.cancel_outlined;
    } else if (stock < 5) {
      stockColor = Colors.orange;
      stockText = "Only $stock left!";
      stockIcon = Icons.warning_amber_rounded;
    } else {
      stockColor = Colors.green;
      stockText = "In Stock ($stock available)";
      stockIcon = Icons.check_circle_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: stockColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: stockColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(stockIcon, color: stockColor, size: 18),
          const SizedBox(width: 6),
          Text(
            stockText,
            style: TextStyle(
              color: stockColor,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: StreamBuilder<Map<String, dynamic>?>(
        stream: ProductService().streamProduct(productId),
        builder: (context, snapshot) {
          // Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: _primaryColor),
            );
          }

          // Error
          if (snapshot.hasError) {
            return Center(
              child: Text(
                "Something went wrong",
                style: TextStyle(color: _subTextColor),
              ),
            );
          }

          final product = snapshot.data;

          // Not Found / Deleted
          if (product == null || product['isActive'] == false) {
            return Scaffold(
              backgroundColor: _backgroundColor,
              appBar: AppBar(
                backgroundColor: _backgroundColor,
                elevation: 0,
                leading: IconButton(
                  icon: Icon(Icons.arrow_back, color: _textColor),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              body: const Center(
                child: Text(
                  "Product not available",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                ),
              ),
            );
          }

          // Data Extraction
          final imageUrl = product['imageUrl'] ?? '';
          final title = product['title'] ?? 'Untitled Product';
          final description =
              product['description'] ?? 'No description provided.';
          final price = product['price'] ?? 0.0;
          final category = product['category'] ?? 'Uncategorized';
          final stock = product['stockQuantity'] ?? 0;
          final artisanId = product['artisanId'] ?? '';

          // Specifications
          final material = product['material'] ?? 'Not specified';
          final care = product['careInstructions'] ?? 'Not specified';
          final weight = product['weight'] != null
              ? '${product['weight']} kg'
              : 'N/A';

          String dimensionsStr = 'N/A';
          if (product['dimensions'] != null) {
            final dims = product['dimensions'] as Map<String, dynamic>;
            final l = dims['length'] ?? 0;
            final w = dims['width'] ?? 0;
            final h = dims['height'] ?? 0;
            dimensionsStr = '$l x $w x $h cm';
          }

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- Hero Image Section ---
                      Stack(
                        children: [
                          Container(
                            width: double.infinity,
                            height: 400,
                            decoration: BoxDecoration(color: _stoneColor),
                            child: imageUrl.isNotEmpty
                                ? Image.network(imageUrl, fit: BoxFit.cover)
                                : const Center(
                                    child: Icon(
                                      Icons.image,
                                      size: 80,
                                      color: Colors.white54,
                                    ),
                                  ),
                          ),
                          // Top Gradient for icons
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            height: 120,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.black.withOpacity(0.4),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          ),
                          // Top App Bar - Back button and favorite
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
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    // Back Button
                                    CircleAvatar(
                                      backgroundColor: Colors.white.withOpacity(
                                        0.8,
                                      ),
                                      child: IconButton(
                                        icon: Icon(
                                          Icons.arrow_back,
                                          color: _textColor,
                                        ),
                                        onPressed: () => Navigator.pop(context),
                                      ),
                                    ),
                                    // Favorite Button
                                    CircleAvatar(
                                      backgroundColor: Colors.white.withOpacity(
                                        0.8,
                                      ),
                                      child: IconButton(
                                        icon: Icon(
                                          Icons.favorite_border,
                                          color: _textColor,
                                        ),
                                        onPressed: () {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                "Added to favorites!",
                                              ),
                                              duration: Duration(seconds: 1),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      // --- Overlapping Product Details Content ---
                      Container(
                        transform: Matrix4.translationValues(0.0, -32.0, 0.0),
                        decoration: BoxDecoration(
                          color: _backgroundColor,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(32),
                          ),
                        ),
                        padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Title
                            Text(
                              title,
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: _textColor,
                                height: 1.1,
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Price
                            Text(
                              "₹${price.toStringAsFixed(2)}",
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: _textColor,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Category Tag and Stock
                            Row(
                              children: [
                                _buildTag(category),
                                const SizedBox(width: 12),
                                _buildStockIndicator(stock),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // Description
                            Text(
                              "Description",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: _textColor,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              description,
                              style: TextStyle(
                                fontSize: 16,
                                color: _subTextColor,
                                height: 1.6,
                              ),
                            ),
                            const SizedBox(height: 32),

                            // Specifications Grid
                            Column(
                              children: [
                                Row(
                                  children: [
                                    _buildSpecBox("Material", material),
                                    const SizedBox(width: 16),
                                    _buildSpecBox("Dimensions", dimensionsStr),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    _buildSpecBox("Care", care),
                                    const SizedBox(width: 16),
                                    _buildSpecBox("Weight", weight),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 32),

                            // --- Uploaded By Section ---
                            if (artisanId.isNotEmpty)
                              StreamBuilder<Map<String, dynamic>?>(
                                stream: UserService().streamUserProfile(
                                  artisanId,
                                ),
                                builder: (context, artisanSnapshot) {
                                  if (!artisanSnapshot.hasData ||
                                      artisanSnapshot.data == null) {
                                    return const SizedBox.shrink();
                                  }

                                  final artisan = artisanSnapshot.data!;
                                  final artisanImageUrl =
                                      artisan['imageUrl'] ?? '';
                                  final businessName =
                                      artisan['businessName'] ??
                                      'Unknown Artisan';
                                  final artisanLocation =
                                      artisan['location'] ?? '';

                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Uploaded by",
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: _textColor,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      GestureDetector(
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  ArtisanPublicProfileScreen(
                                                    artisanId: artisanId,
                                                  ),
                                            ),
                                          );
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: _specBoxColor,
                                            borderRadius: BorderRadius.circular(
                                              16,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              CircleAvatar(
                                                radius: 24,
                                                backgroundColor:
                                                    Colors.grey.shade300,
                                                backgroundImage:
                                                    artisanImageUrl.isNotEmpty
                                                    ? NetworkImage(
                                                        artisanImageUrl,
                                                      )
                                                    : null,
                                                child: artisanImageUrl.isEmpty
                                                    ? Icon(
                                                        Icons.person,
                                                        color: Colors
                                                            .grey
                                                            .shade600,
                                                      )
                                                    : null,
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      businessName,
                                                      style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: _textColor,
                                                      ),
                                                    ),
                                                    if (artisanLocation
                                                        .isNotEmpty)
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets.only(
                                                              top: 4,
                                                            ),
                                                        child: Row(
                                                          children: [
                                                            Icon(
                                                              Icons.location_on,
                                                              size: 14,
                                                              color:
                                                                  _subTextColor,
                                                            ),
                                                            const SizedBox(
                                                              width: 4,
                                                            ),
                                                            Text(
                                                              artisanLocation,
                                                              style: TextStyle(
                                                                fontSize: 13,
                                                                color:
                                                                    _subTextColor,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ),
                                              Icon(
                                                Icons.chevron_right,
                                                color: _subTextColor,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 24),
                                    ],
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // --- Bottom Add to Cart Bar ---
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: stock > 0
                          ? () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Added to cart!"),
                                  duration: Duration(seconds: 1),
                                ),
                              );
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryColor,
                        disabledBackgroundColor: Colors.grey.shade300,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        stock > 0 ? "Add to Cart" : "Out of Stock",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: stock > 0
                              ? Colors.white
                              : Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
