import 'package:cloud_firestore/cloud_firestore.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _usersRef => _firestore.collection('users');

  // ==========================================================
  // CREATE USER PROFILE (BASE)
  // ==========================================================
  Future<void> createUserProfile({
    required String uid,
    required String fullName,
    required String email,
    required String role,
  }) async {
    if (role != 'buyer' && role != 'artisan') {
      throw Exception('Invalid role selected');
    }

    await _usersRef.doc(uid).set({
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'role': role,
      'profileComplete': false,
      'imageUrl': '',
      'isFeatured': false, // 🔥 Important for artisan queries
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // ==========================================================
  // COMPLETE PROFILE (GENERIC)
  // ==========================================================
  Future<void> completeProfile({
    required String uid,
    required Map<String, dynamic> data,
  }) async {
    await _usersRef.doc(uid).update({
      ...data,
      'profileComplete': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ==========================================================
  // BUYER PROFILE UPDATE
  // ==========================================================
  Future<void> updateBuyerProfile({
    required String uid,
    required String fullName,
    required String bio,
    required String location,
    required List<String> interests,
    required String imageUrl,
  }) async {
    await _usersRef.doc(uid).update({
      'fullName': fullName,
      'bio': bio,
      'location': location,
      'interests': interests,
      'imageUrl': imageUrl,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ==========================================================
  // ARTISAN PROFILE UPDATE
  // ==========================================================
  Future<void> updateArtisanProfile({
    required String uid,
    required String businessName,
    required String bio,
    required String location,
    required List<String> categories,
    required String imageUrl,
  }) async {
    await _usersRef.doc(uid).update({
      'businessName': businessName,
      'bio': bio,
      'location': location,
      'categories': categories,
      'imageUrl': imageUrl,
      'isFeatured': false, // ensure field exists
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ==========================================================
  // 🔥 STREAM FEATURED ARTISANS
  // ==========================================================
  Stream<List<Map<String, dynamic>>> streamFeaturedArtisans() {
    return _usersRef
        .where('role', isEqualTo: 'artisan')
        .where('isFeatured', isEqualTo: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList());
  }

  // ==========================================================
  // STREAM ALL ARTISANS
  // ==========================================================
  Stream<List<Map<String, dynamic>>> streamAllArtisans() {
    return _usersRef
        .where('role', isEqualTo: 'artisan')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList());
  }

  // ==========================================================
  // TOGGLE FEATURED STATUS (ADMIN)
  // ==========================================================
  Future<void> toggleFeaturedArtisan({
    required String uid,
    required bool isFeatured,
  }) async {
    await _usersRef.doc(uid).update({
      'isFeatured': isFeatured,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ==========================================================
  // UPDATE ONLY IMAGE
  // ==========================================================
  Future<void> updateProfileImage({
    required String uid,
    required String imageUrl,
  }) async {
    await _usersRef.doc(uid).update({
      'imageUrl': imageUrl,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ==========================================================
  // REAL-TIME PROFILE STREAM
  // ==========================================================
  Stream<Map<String, dynamic>?> streamUserProfile(String uid) {
    return _usersRef
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? doc.data() as Map<String, dynamic> : null);
  }

  Stream<Map<String, dynamic>?> getUserProfileStream(String uid) {
    return streamUserProfile(uid);
  }

  // ==========================================================
  // GET USER ONCE
  // ==========================================================
  Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    final doc = await _usersRef.doc(uid).get();
    return doc.exists ? doc.data() as Map<String, dynamic> : null;
  }

  // ==========================================================
  // CHECK PROFILE COMPLETION
  // ==========================================================
  Future<bool> isProfileComplete(String uid) async {
    final doc = await _usersRef.doc(uid).get();
    if (!doc.exists) return false;

    final data = doc.data() as Map<String, dynamic>;
    return data['profileComplete'] == true;
  }

  // ==========================================================
  // DELETE PROFILE
  // ==========================================================
  Future<void> deleteUserProfile(String uid) async {
    await _usersRef.doc(uid).delete();
  }
}