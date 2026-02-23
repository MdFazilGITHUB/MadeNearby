// screens/buyer/tabs/buyer_explore_tab.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fuzzywuzzy/fuzzywuzzy.dart'; // 🔥 Import fuzzy search
import '../../../services/product_service.dart';
import '../buyer_product_detail_screen.dart';

class BuyerExploreTab extends StatefulWidget {
  const BuyerExploreTab({super.key});

  @override
  State<BuyerExploreTab> createState() => _BuyerExploreTabState();
}

class _BuyerExploreTabState extends State<BuyerExploreTab> {
  final ProductService _productService = ProductService();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  Timer? _debounce;

  // Theme colors
  final Color _primaryColor = const Color(0xFFEC6D13);
  final Color _bgColor = const Color(0xFFF8F7F6);

  String _selectedCategory = "All";
  String _searchQuery = "";
  bool _showSuggestions = false;

  // Filter values
  double _minPrice = 0;
  double _maxPrice = 100000;
  bool _filtersApplied = false;

  // Categories with icons
  final List<Map<String, dynamic>> _categories = [
    {"name": "All", "icon": Icons.auto_awesome},
    {"name": "Pottery", "icon": Icons.filter_vintage},
    {"name": "Jewelry", "icon": Icons.diamond},
    {"name": "Textiles", "icon": Icons.texture},
    {"name": "Wood", "icon": Icons.carpenter},
    {"name": "Home", "icon": Icons.chair},
  ];

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 200), () {
      setState(() {
        _searchQuery = value.trim();
        _showSuggestions = value.isNotEmpty;
      });
    });
  }

  // ==========================================================
  // 🔥 FUZZY SEARCH LOGIC
  // ==========================================================
  List<Map<String, dynamic>> _getFuzzyMatches({
    required List<Map<String, dynamic>> products,
    required String query,
    required int limit,
  }) {
    if (query.isEmpty) return products;

    // 1. Extract just the titles to feed into the algorithm
    final titles = products.map((p) => p['title'].toString()).toList();

    // 2. Run the fuzzy match (cutoff = 50 means it needs at least a 50% match)
    final results = extractTop(
      query: query,
      choices: titles,
      limit: limit,
      cutoff: 50,
    );

    // 3. Extract the winning strings from the result objects
    final matchedTitles = results.map((r) => r.choice).toSet();

    // 4. Return the original product maps that correspond to those winning titles
    // We sort them to ensure the highest-scoring matches appear first
    final matchedProducts = products
        .where((p) => matchedTitles.contains(p['title']))
        .toList();

    matchedProducts.sort((a, b) {
      final scoreA = results.firstWhere((r) => r.choice == a['title']).score;
      final scoreB = results.firstWhere((r) => r.choice == b['title']).score;
      return scoreB.compareTo(scoreA); // Highest score first
    });

    return matchedProducts;
  }

  void _openFilterModal() {
    double tempMinPrice = _minPrice;
    double tempMaxPrice = _maxPrice;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _bgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Filters",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF181411),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.close,
                            color: Color(0xFF897261),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    "Price Range",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF181411),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "₹${tempMinPrice.toInt()} - ₹${tempMaxPrice.toInt()}",
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF897261),
                    ),
                  ),
                  const SizedBox(height: 8),
                  RangeSlider(
                    values: RangeValues(tempMinPrice, tempMaxPrice),
                    min: 0,
                    max: 100000,
                    divisions: 100,
                    activeColor: _primaryColor,
                    inactiveColor: _primaryColor.withOpacity(0.2),
                    onChanged: (values) {
                      setModalState(() {
                        tempMinPrice = values.start;
                        tempMaxPrice = values.end;
                      });
                    },
                  ),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setModalState(() {
                              tempMinPrice = 0;
                              tempMaxPrice = 100000;
                            });
                            setState(() {
                              _minPrice = 0;
                              _maxPrice = 100000;
                              _filtersApplied = false;
                            });
                            Navigator.pop(context);
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: BorderSide(color: _primaryColor),
                            foregroundColor: _primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: const Text(
                            "Clear All",
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _minPrice = tempMinPrice;
                              _maxPrice = tempMaxPrice;
                              _filtersApplied =
                                  tempMinPrice > 0 || tempMaxPrice < 100000;
                            });
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryColor,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            shadowColor: _primaryColor.withOpacity(0.3),
                          ),
                          child: const Text(
                            "Apply",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // SEARCH BAR AND FILTER BUTTON
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.search, color: _primaryColor),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              focusNode: _searchFocusNode,
                              textInputAction: TextInputAction.search,
                              style: const TextStyle(
                                color: Color(0xFF181411),
                                fontSize: 15,
                              ),
                              decoration: const InputDecoration(
                                hintText: "Search local goods...",
                                hintStyle: TextStyle(
                                  color: Color(0xFF897261),
                                  fontSize: 15,
                                ),
                                border: InputBorder.none,
                              ),
                              onTap: () {
                                if (_searchQuery.isNotEmpty) {
                                  setState(() => _showSuggestions = true);
                                }
                              },
                              onChanged: _onSearchChanged,
                              onSubmitted: (_) {
                                // Hide suggestions list, show grid view of results
                                setState(() => _showSuggestions = false);
                                _searchFocusNode.unfocus();
                              },
                            ),
                          ),
                          if (_searchQuery.isNotEmpty)
                            GestureDetector(
                              onTap: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = "";
                                  _showSuggestions = false;
                                });
                                _searchFocusNode.unfocus();
                              },
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFF897261,
                                  ).withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close,
                                  size: 16,
                                  color: Color(0xFF897261),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (!_showSuggestions) ...[
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: _openFilterModal,
                      child: Container(
                        height: 50,
                        width: 50,
                        decoration: BoxDecoration(
                          color: _filtersApplied ? _primaryColor : Colors.white,
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [
                            BoxShadow(
                              color: _filtersApplied
                                  ? _primaryColor.withOpacity(0.3)
                                  : Colors.black.withOpacity(0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.tune,
                          color: _filtersApplied ? Colors.white : _primaryColor,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // MAIN CONTENT STREAM
            Expanded(
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: _selectedCategory == "All"
                    ? _productService.streamAllActiveProducts()
                    : _productService.streamProductsByCategory(
                        _selectedCategory,
                      ),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final allProducts = snapshot.data!;

                  // ----------------------------------------------------
                  // STATE 1: SHOW SUGGESTIONS LIST (User is typing)
                  // ----------------------------------------------------
                  if (_showSuggestions && _searchQuery.isNotEmpty) {
                    final suggestions = _getFuzzyMatches(
                      products: allProducts,
                      query: _searchQuery,
                      limit: 6, // Show top 6 matches in the dropdown
                    );

                    if (suggestions.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 64,
                              color: const Color(0xFF897261).withOpacity(0.5),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              "No matches found",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF181411),
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              "Try checking your spelling",
                              style: TextStyle(
                                fontSize: 14,
                                color: Color(0xFF897261),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      itemCount: suggestions.length,
                      itemBuilder: (context, index) {
                        final product = suggestions[index];
                        return Container(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.03),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                product['imageUrl'],
                                width: 56,
                                height: 56,
                                fit: BoxFit.cover,
                              ),
                            ),
                            title: Text(
                              product['title'],
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF181411),
                                fontSize: 15,
                              ),
                            ),
                            subtitle: Text(
                              "₹${product['price']}",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: _primaryColor,
                                fontSize: 14,
                              ),
                            ),
                            trailing: Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: const Color(0xFF897261),
                            ),
                            onTap: () {
                              // Unfocus keyboard and navigate
                              _searchFocusNode.unfocus();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => BuyerProductDetailScreen(
                                    productId: product['id'],
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    );
                  }

                  // ----------------------------------------------------
                  // STATE 2: SHOW PRODUCT GRID (Browsing or Pressed Enter)
                  // ----------------------------------------------------

                  // 1. First, apply the fuzzy search to the grid (if there is a query)
                  List<Map<String, dynamic>> gridProducts = _getFuzzyMatches(
                    products: allProducts,
                    query: _searchQuery,
                    limit: 50,
                  );

                  // 2. Then apply the local price filters
                  gridProducts = gridProducts.where((product) {
                    final price = (product['price'] ?? 0).toDouble();
                    return price >= _minPrice && price <= _maxPrice;
                  }).toList();

                  return Column(
                    children: [
                      // Category Chips
                      if (_searchQuery.isEmpty)
                        SizedBox(
                          height: 40,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: _categories.length,
                            itemBuilder: (context, index) {
                              final category = _categories[index]['name'];
                              final icon = _categories[index]['icon'];
                              final isSelected = _selectedCategory == category;

                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedCategory = category;
                                  });
                                },
                                child: Container(
                                  margin: const EdgeInsets.only(right: 12),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? _primaryColor
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: isSelected
                                        ? [
                                            BoxShadow(
                                              color: _primaryColor.withOpacity(
                                                0.3,
                                              ),
                                              blurRadius: 8,
                                              offset: const Offset(0, 4),
                                            ),
                                          ]
                                        : [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(
                                                0.03,
                                              ),
                                              blurRadius: 4,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        icon,
                                        size: 18,
                                        color: isSelected
                                            ? Colors.white
                                            : _primaryColor,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        category,
                                        style: TextStyle(
                                          color: isSelected
                                              ? Colors.white
                                              : const Color(0xFF181411),
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      if (_searchQuery.isEmpty) const SizedBox(height: 16),

                      // Grid
                      Expanded(
                        child: gridProducts.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.search_off,
                                      size: 64,
                                      color: const Color(
                                        0xFF897261,
                                      ).withOpacity(0.5),
                                    ),
                                    const SizedBox(height: 16),
                                    const Text(
                                      "No products found",
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF181411),
                                      ),
                                    ),
                                    if (_filtersApplied ||
                                        _searchQuery.isNotEmpty)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 12),
                                        child: TextButton(
                                          onPressed: () {
                                            _searchController.clear();
                                            setState(() {
                                              _searchQuery = "";
                                              _minPrice = 0;
                                              _maxPrice = 100000;
                                              _filtersApplied = false;
                                            });
                                          },
                                          style: TextButton.styleFrom(
                                            foregroundColor: _primaryColor,
                                          ),
                                          child: const Text(
                                            "Clear filters",
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              )
                            : GridView.builder(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                itemCount: gridProducts.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      mainAxisSpacing: 20,
                                      crossAxisSpacing: 16,
                                      childAspectRatio: 0.65,
                                    ),
                                itemBuilder: (context, index) {
                                  final product = gridProducts[index];
                                  final artisanName =
                                      product['artisanName'] ??
                                      'Unknown Artisan';

                                  return GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              BuyerProductDetailScreen(
                                                productId: product['id'],
                                              ),
                                        ),
                                      );
                                    },
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Image Container with floating widgets
                                        Expanded(
                                          child: Stack(
                                            children: [
                                              Container(
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(16),
                                                  image: DecorationImage(
                                                    image: NetworkImage(
                                                      product['imageUrl'],
                                                    ),
                                                    fit: BoxFit.cover,
                                                  ),
                                                ),
                                              ),
                                              // Floating Heart Button
                                              Positioned(
                                                top: 10,
                                                right: 10,
                                                child: Container(
                                                  padding: const EdgeInsets.all(
                                                    6,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: Colors.white
                                                        .withOpacity(0.8),
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: const Icon(
                                                    Icons.favorite,
                                                    size: 18,
                                                    color: Colors.black87,
                                                  ),
                                                ),
                                              ),
                                              // Floating Price Tag
                                              Positioned(
                                                bottom: 10,
                                                left: 10,
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 4,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: Colors.white
                                                        .withOpacity(0.9),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    "₹${product['price']}",
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 12,
                                                      color: Colors.black,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          product['title'],
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                            color: Color(0xFF181411),
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            const Text(
                                              "by ",
                                              style: TextStyle(
                                                color: Color(0xFF897261),
                                                fontSize: 12,
                                              ),
                                            ),
                                            Expanded(
                                              child: Text(
                                                artisanName,
                                                style: TextStyle(
                                                  color: _primaryColor,
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 12,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
