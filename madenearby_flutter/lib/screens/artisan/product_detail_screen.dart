import 'package:flutter/material.dart';
import '../../services/product_service.dart';
import 'edit_product_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  final String productId;

  const ProductDetailScreen({super.key, required this.productId});

  // --- Design Colors ---
  final Color _primaryColor = const Color(0xFFec6d13);
  final Color _backgroundColor = const Color(0xFFf8f7f6);
  final Color _textColor = const Color(0xFF181411);
  final Color _subTextColor = const Color(0xFF5E5955);
  final Color _stoneColor = const Color(0xFFd6d3d1);
  final Color _borderColor = const Color(0xFFe6e0db);
  final Color _tagColor = const Color(
    0xFFE8E6E4,
  ); // Kept for reference if needed elsewhere
  final Color _specBoxColor = const Color(0xFFF4F2F0);

  // ==========================================================
  // DELETE CONFIRMATION
  // ==========================================================
  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          "Delete Product",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text("Are you sure you want to delete this product?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("Cancel", style: TextStyle(color: _subTextColor)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              "Delete",
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ProductService().deleteProduct(productId);

      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Product deleted")));
      }
    }
  }

  void _navigateToEdit(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditProductScreen(productId: productId),
      ),
    );
  }

  // --- Helpers ---
  Widget _buildTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: _primaryColor, // Changed to orange background
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white, // Changed to white text
          fontSize: 13,
          fontWeight:
              FontWeight.w600, // Made slightly bolder for better contrast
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

  // ==========================================================
  // UI
  // ==========================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: StreamBuilder<Map<String, dynamic>?>(
        stream: ProductService().streamProduct(productId),
        builder: (context, snapshot) {
          // 🔹 Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: _primaryColor),
            );
          }

          // 🔹 Error
          if (snapshot.hasError) {
            return Center(
              child: Text(
                "Something went wrong",
                style: TextStyle(color: _subTextColor),
              ),
            );
          }

          final product = snapshot.data;

          // 🔹 Not Found / Deleted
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

          // 🔹 Data Extraction
          final imageUrl = product['imageUrl'] ?? '';
          final title = product['title'] ?? 'Untitled Product';
          final description =
              product['description'] ?? 'No description provided.';
          final price = product['price'] ?? 0.0;
          final category = product['category'] ?? 'Uncategorized';

          // New Properties Extraction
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
            dimensionsStr = '${l} x ${w} x ${h} cm';
          }

          // Only using SingleChildScrollView now since the bottom bar is removed
          return SingleChildScrollView(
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
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Back Button
                              CircleAvatar(
                                backgroundColor: Colors.white.withOpacity(0.8),
                                child: IconButton(
                                  icon: Icon(
                                    Icons.arrow_back,
                                    color: _textColor,
                                  ),
                                  onPressed: () => Navigator.pop(context),
                                ),
                              ),
                              // 3-Dots Menu
                              CircleAvatar(
                                backgroundColor: Colors.white.withOpacity(0.8),
                                child: PopupMenuButton<String>(
                                  icon: Icon(
                                    Icons.more_vert,
                                    color: _textColor,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  offset: const Offset(0, 45),
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      _navigateToEdit(context);
                                    } else if (value == 'delete') {
                                      _confirmDelete(context);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    PopupMenuItem(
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
                                            'Edit Product',
                                            style: TextStyle(
                                              color: _textColor,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Row(
                                        children: const [
                                          Icon(
                                            Icons.delete_outline,
                                            color: Colors.red,
                                            size: 20,
                                          ),
                                          SizedBox(width: 12),
                                          Text(
                                            'Delete',
                                            style: TextStyle(
                                              color: Colors.red,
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
                  // Adjusted bottom padding since fixed bar is gone
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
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

                      // Category Tag
                      _buildTag(category),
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
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
