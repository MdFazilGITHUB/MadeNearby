import 'package:flutter/material.dart';
import '../../services/product_service.dart';
import '../../services/user_service.dart';
import 'buyer_product_detail_screen.dart';

class ArtisanPublicProfileScreen extends StatelessWidget {
  final String artisanId;

  const ArtisanPublicProfileScreen({super.key, required this.artisanId});

  // --- Design Colors ---
  final Color _primaryColor = const Color(0xFFec6d13);
  final Color _backgroundColor = const Color(0xFFf8f7f6);
  final Color _textColor = const Color(0xFF181411);
  final Color _subTextColor = const Color(0xFF5E5955);
  final Color _cardColor = Colors.white;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: StreamBuilder<Map<String, dynamic>?>(
        stream: UserService().streamUserProfile(artisanId),
        builder: (context, userSnapshot) {
          // Loading
          if (userSnapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: _primaryColor),
            );
          }

          // Error or not found
          if (userSnapshot.hasError || userSnapshot.data == null) {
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
                  "Artisan not found",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                ),
              ),
            );
          }

          final artisan = userSnapshot.data!;
          final imageUrl = artisan['imageUrl'] ?? '';
          final businessName = artisan['businessName'] ?? 'Unknown Artisan';
          final bio = artisan['bio'] ?? '';
          final location = artisan['location'] ?? '';
          final categories =
              (artisan['categories'] as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toList() ??
              [];

          return CustomScrollView(
            slivers: [
              // --- App Bar with Profile Header ---
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                backgroundColor: _backgroundColor,
                leading: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: CircleAvatar(
                    backgroundColor: Colors.white.withOpacity(0.9),
                    child: IconButton(
                      icon: Icon(Icons.arrow_back, color: _textColor),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          _primaryColor.withOpacity(0.1),
                          _backgroundColor,
                        ],
                      ),
                    ),
                    child: SafeArea(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 40),
                          // Profile Image
                          CircleAvatar(
                            radius: 50,
                            backgroundColor: Colors.grey.shade300,
                            backgroundImage: imageUrl.isNotEmpty
                                ? NetworkImage(imageUrl)
                                : null,
                            child: imageUrl.isEmpty
                                ? Icon(
                                    Icons.person,
                                    size: 50,
                                    color: Colors.grey.shade600,
                                  )
                                : null,
                          ),
                          const SizedBox(height: 16),
                          // Business Name
                          Text(
                            businessName,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: _textColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Location
                          if (location.isNotEmpty)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.location_on,
                                  size: 16,
                                  color: _subTextColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  location,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: _subTextColor,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // --- Bio Section ---
              if (bio.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "About",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _textColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          bio,
                          style: TextStyle(
                            fontSize: 14,
                            color: _subTextColor,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // --- Categories Tags ---
              if (categories.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: categories.map((cat) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: _primaryColor.withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            cat,
                            style: TextStyle(
                              fontSize: 12,
                              color: _primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),

              // --- Products Section Header ---
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                  child: Text(
                    "Products",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _textColor,
                    ),
                  ),
                ),
              ),

              // --- Products Grid ---
              StreamBuilder<List<Map<String, dynamic>>>(
                stream: ProductService().streamArtisanProducts(artisanId),
                builder: (context, productSnapshot) {
                  if (productSnapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: CircularProgressIndicator(),
                        ),
                      ),
                    );
                  }

                  final products = productSnapshot.data ?? [];

                  if (products.isEmpty) {
                    return SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Text(
                            "No products yet",
                            style: TextStyle(
                              fontSize: 16,
                              color: _subTextColor,
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  return SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
                    sliver: SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 16,
                            childAspectRatio: 0.7,
                          ),
                      delegate: SliverChildBuilderDelegate((context, index) {
                        return _ProductCard(
                          product: products[index],
                          textColor: _textColor,
                          subTextColor: _subTextColor,
                          cardColor: _cardColor,
                          primaryColor: _primaryColor,
                        );
                      }, childCount: products.length),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Map<String, dynamic> product;
  final Color textColor;
  final Color subTextColor;
  final Color cardColor;
  final Color primaryColor;

  const _ProductCard({
    required this.product,
    required this.textColor,
    required this.subTextColor,
    required this.cardColor,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = product['imageUrl'] ?? '';
    final title = product['title'] ?? 'Untitled';
    final price = (product['price'] ?? 0).toDouble();
    final stock = product['stockQuantity'] ?? 0;

    final bool inStock = stock > 0;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BuyerProductDetailScreen(productId: product['id']),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(16),
                    image: imageUrl.isNotEmpty
                        ? DecorationImage(
                            image: NetworkImage(imageUrl),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                ),

                // STOCK BADGE
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: inStock
                          ? Colors.green.withOpacity(0.9)
                          : Colors.red.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      inStock ? "In Stock" : "Out of Stock",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
          const SizedBox(height: 4),

          Text(
            "₹${price.toStringAsFixed(2)}",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: subTextColor,
            ),
          ),
        ],
      ),
    );
  }
}
