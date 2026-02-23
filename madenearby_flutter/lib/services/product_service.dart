// services/product_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class ProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _productsRef => _firestore.collection('products');
  CollectionReference get _usersRef => _firestore.collection('users');

  // Cache for artisan names to avoid repeated fetches
  final Map<String, String> _artisanNameCache = {};

  // ==========================================================
  // HELPER: GET ARTISAN NAME
  // ==========================================================
  Future<String> _getArtisanName(String artisanId) async {
    // Return from cache if available
    if (_artisanNameCache.containsKey(artisanId)) {
      return _artisanNameCache[artisanId]!;
    }

    try {
      final doc = await _usersRef.doc(artisanId).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        final name = data['businessName'] ?? data['fullName'] ?? 'Artisan';
        _artisanNameCache[artisanId] = name;
        return name;
      }
    } catch (e) {
      // Ignore errors, return default
    }
    return 'Artisan';
  }

  // ==========================================================
  // HELPER: ENRICH PRODUCTS WITH ARTISAN NAMES
  // ==========================================================
  Future<List<Map<String, dynamic>>> _enrichProductsWithArtisanNames(
    List<Map<String, dynamic>> products,
  ) async {
    final enrichedProducts = <Map<String, dynamic>>[];

    for (final product in products) {
      final artisanId = product['artisanId'] as String?;
      if (artisanId != null) {
        final artisanName = await _getArtisanName(artisanId);
        enrichedProducts.add({...product, 'artisanName': artisanName});
      } else {
        enrichedProducts.add({...product, 'artisanName': 'Artisan'});
      }
    }

    return enrichedProducts;
  }

  // ==========================================================
  // CREATE PRODUCT
  // ==========================================================
  Future<void> createProduct({
    required String artisanId,
    required String title,
    required String description,
    required double price,
    required String category,
    required String imageUrl,
    required int stockQuantity,
    required String material,
    required String careInstructions,
    required double weight,
    required Map<String, double> dimensions,
  }) async {
    final docRef = _productsRef.doc();

    await docRef.set({
      'id': docRef.id,
      'artisanId': artisanId,
      'title': title,
      'titleLowercase': title
          .toLowerCase(), // 🔥 Added for backend prefix search
      'description': description,
      'price': price,
      'category': category,
      'imageUrl': imageUrl,
      'stockQuantity': stockQuantity,
      'material': material,
      'careInstructions': careInstructions,
      'weight': weight,
      'dimensions': dimensions,
      'isActive': true,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ==========================================================
  // UPDATE PRODUCT
  // ==========================================================
  Future<void> updateProduct({
    required String productId,
    required String title,
    required String description,
    required double price,
    required String category,
    required String imageUrl,
    required int stockQuantity,
    String? material,
    String? careInstructions,
    double? weight,
    Map<String, double>? dimensions,
  }) async {
    await _productsRef.doc(productId).update({
      'title': title,
      'titleLowercase': title.toLowerCase(), // 🔥 Updated for backend search
      'description': description,
      'price': price,
      'category': category,
      'imageUrl': imageUrl,
      'stockQuantity': stockQuantity,
      'material': material,
      'careInstructions': careInstructions,
      'weight': weight,
      'dimensions': dimensions,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ==========================================================
  // UPDATE STOCK
  // ==========================================================
  Future<void> updateStock({
    required String productId,
    required int stockQuantity,
  }) async {
    await _productsRef.doc(productId).update({
      'stockQuantity': stockQuantity,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ==========================================================
  // TRANSACTION SAFE STOCK DECREMENT
  // ==========================================================
  Future<void> decrementStock({
    required String productId,
    required int quantity,
  }) async {
    await _firestore.runTransaction((transaction) async {
      final docRef = _productsRef.doc(productId);
      final snapshot = await transaction.get(docRef);

      if (!snapshot.exists) {
        throw Exception("Product not found");
      }

      final currentStock = snapshot['stockQuantity'] ?? 0;

      if (currentStock < quantity) {
        throw Exception("Insufficient stock");
      }

      transaction.update(docRef, {
        'stockQuantity': currentStock - quantity,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  // ==========================================================
  // SOFT DELETE
  // ==========================================================
  Future<void> deleteProduct(String productId) async {
    await _productsRef.doc(productId).update({
      'isActive': false,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ==========================================================
  // PERMANENT DELETE
  // ==========================================================
  Future<void> permanentlyDeleteProduct(String productId) async {
    await _productsRef.doc(productId).delete();
  }

  // ==========================================================
  // ARTISAN PRODUCTS (REAL-TIME)
  // ==========================================================
  Stream<List<Map<String, dynamic>>> streamArtisanProducts(String artisanId) {
    return _productsRef
        .where('artisanId', isEqualTo: artisanId)
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => doc.data() as Map<String, dynamic>)
              .toList(),
        );
  }

  // ==========================================================
  // STREAM ALL ACTIVE PRODUCTS
  // ==========================================================
  Stream<List<Map<String, dynamic>>> streamAllActiveProducts() {
    return _productsRef
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .asyncMap((snapshot) async {
          final products = snapshot.docs
              .map((doc) => doc.data() as Map<String, dynamic>)
              .where((product) => (product['stockQuantity'] ?? 0) > 0)
              .toList();
          return _enrichProductsWithArtisanNames(products);
        });
  }

  // ==========================================================
  // FILTER BY SINGLE CATEGORY
  // ==========================================================
  Stream<List<Map<String, dynamic>>> streamProductsByCategory(String category) {
    return _productsRef
        .where('isActive', isEqualTo: true)
        .where('category', isEqualTo: category)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .asyncMap((snapshot) async {
          final products = snapshot.docs
              .map((doc) => doc.data() as Map<String, dynamic>)
              .where((product) => (product['stockQuantity'] ?? 0) > 0)
              .toList();
          return _enrichProductsWithArtisanNames(products);
        });
  }

  // ==========================================================
  // FILTER MULTIPLE CATEGORIES
  // ==========================================================
  Stream<List<Map<String, dynamic>>> streamProductsByCategories(
    List<String> categories,
  ) {
    return _productsRef
        .where('isActive', isEqualTo: true)
        .where('category', whereIn: categories)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .asyncMap((snapshot) async {
          final products = snapshot.docs
              .map((doc) => doc.data() as Map<String, dynamic>)
              .where((product) => (product['stockQuantity'] ?? 0) > 0)
              .toList();
          return _enrichProductsWithArtisanNames(products);
        });
  }

  // ==========================================================
  // STREAM SINGLE PRODUCT
  // ==========================================================
  Stream<Map<String, dynamic>?> streamProduct(String productId) {
    return _productsRef.doc(productId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return doc.data() as Map<String, dynamic>;
    });
  }

  // ==========================================================
  // GET PRODUCT ONCE
  // ==========================================================
  Future<Map<String, dynamic>?> getProduct(String productId) async {
    final doc = await _productsRef.doc(productId).get();
    if (!doc.exists) return null;
    return doc.data() as Map<String, dynamic>;
  }

  // ==========================================================
  // TOGGLE ACTIVE STATUS
  // ==========================================================
  Future<void> toggleProductStatus({
    required String productId,
    required bool isActive,
  }) async {
    await _productsRef.doc(productId).update({
      'isActive': isActive,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ==========================================================
  // RECENT PRODUCTS (LIMITED)
  // ==========================================================
  Stream<List<Map<String, dynamic>>> streamRecentProductsLimited(int limit) {
    return _productsRef
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .asyncMap((snapshot) async {
          final products = snapshot.docs
              .map((doc) => doc.data() as Map<String, dynamic>)
              .where((product) => (product['stockQuantity'] ?? 0) > 0)
              .toList();
          return _enrichProductsWithArtisanNames(products);
        });
  }
}
