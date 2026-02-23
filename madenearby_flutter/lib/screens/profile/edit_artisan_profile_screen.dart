import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/user_service.dart';
import '../../services/cloudinary_service.dart';

class EditArtisanProfileScreen extends StatefulWidget {
  const EditArtisanProfileScreen({super.key});

  @override
  State<EditArtisanProfileScreen> createState() =>
      _EditArtisanProfileScreenState();
}

class _EditArtisanProfileScreenState extends State<EditArtisanProfileScreen> {
  final _businessNameController = TextEditingController();
  final _bioController = TextEditingController();
  final _locationController = TextEditingController();

  final List<String> _categoriesOptions = [
    'Pottery',
    'Woodworking',
    'Jewelry',
    'Textiles',
    'Leather',
    'Candles',
  ];

  final List<String> _selectedCategories = [];

  File? _newImage;
  String? _existingImageUrl;

  bool _isLoading = true;
  bool _isSaving = false;

  // --- Design Colors ---
  final Color _primaryColor = const Color(0xFFec6d13);
  final Color _backgroundColor = const Color(0xFFf8f7f6);
  final Color _textColor = const Color(0xFF181411);
  final Color _borderColor = const Color(0xFFe6e0db);
  final Color _inputFillColor = Colors.white;
  final Color _placeholderColor = const Color(0xFF897261);

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final data = await UserService().getUserProfile(user.uid);

    if (data != null) {
      _businessNameController.text = data['businessName'] ?? '';
      _bioController.text = data['bio'] ?? '';
      _locationController.text = data['location'] ?? '';

      _selectedCategories.clear();
      _selectedCategories.addAll(List<String>.from(data['categories'] ?? []));

      _existingImageUrl = data['imageUrl'];
    }

    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() => _newImage = File(picked.path));
    }
  }

  Future<void> _save() async {
    if (_isSaving) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    if (_businessNameController.text.trim().isEmpty ||
        _bioController.text.trim().isEmpty ||
        _locationController.text.trim().isEmpty ||
        _selectedCategories.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("All fields required")));
      return;
    }

    setState(() => _isSaving = true);

    try {
      String imageUrl = _existingImageUrl ?? '';

      if (_newImage != null) {
        imageUrl = await CloudinaryService.uploadImage(
          _newImage!,
          uploadPreset: 'profile_images',
        );
      }

      await UserService().updateArtisanProfile(
        uid: user.uid,
        businessName: _businessNameController.text.trim(),
        bio: _bioController.text.trim(),
        location: _locationController.text.trim(),
        categories: _selectedCategories,
        imageUrl: imageUrl,
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Profile updated successfully")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // --- UI Helpers ---

  InputDecoration _buildInputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: _placeholderColor),
      filled: true,
      fillColor: _inputFillColor,
      contentPadding: const EdgeInsets.all(16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _primaryColor.withOpacity(0.5), width: 2),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _borderColor),
      ),
    );
  }

  Widget _buildCategoryChips() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: _categoriesOptions.map((category) {
        final isSelected = _selectedCategories.contains(category);

        return InkWell(
          onTap: () {
            setState(() {
              isSelected
                  ? _selectedCategories.remove(category)
                  : _selectedCategories.add(category);
            });
          },
          borderRadius: BorderRadius.circular(50),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? _primaryColor : _inputFillColor,
              borderRadius: BorderRadius.circular(50),
              border: Border.all(
                color: isSelected ? _primaryColor : _borderColor,
              ),
              boxShadow: [
                if (isSelected)
                  BoxShadow(
                    color: _primaryColor.withOpacity(0.3),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
              ],
            ),
            child: Text(
              category,
              style: TextStyle(
                color: isSelected ? Colors.white : _textColor,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: _backgroundColor,
        body: Center(child: CircularProgressIndicator(color: _primaryColor)),
      );
    }

    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        backgroundColor: _backgroundColor,
        elevation: 0,
        title: Text(
          "Edit Profile",
          style: TextStyle(
            color: _textColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: Colors.transparent,
            child: IconButton(
              icon: Icon(Icons.close, color: _textColor),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Profile Image Picker
                  Center(
                    child: Stack(
                      children: [
                        GestureDetector(
                          onTap: _pickImage,
                          child: Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              color: _inputFillColor,
                              shape: BoxShape.circle,
                              border: Border.all(color: _borderColor, width: 2),
                              image: _newImage != null
                                  ? DecorationImage(
                                      image: FileImage(_newImage!),
                                      fit: BoxFit.cover,
                                    )
                                  : (_existingImageUrl != null &&
                                        _existingImageUrl!.isNotEmpty)
                                  ? DecorationImage(
                                      image: NetworkImage(_existingImageUrl!),
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                            ),
                            child:
                                (_newImage == null &&
                                    (_existingImageUrl == null ||
                                        _existingImageUrl!.isEmpty))
                                ? Icon(
                                    Icons.store,
                                    size: 40,
                                    color: _placeholderColor,
                                  )
                                : null,
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: _primaryColor,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _backgroundColor,
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Fields
                  TextField(
                    controller: _businessNameController,
                    decoration: _buildInputDecoration("Business Name"),
                    style: TextStyle(color: _textColor),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    "Categories",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: _textColor,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildCategoryChips(),
                  const SizedBox(height: 24),

                  TextField(
                    controller: _bioController,
                    maxLines: 4,
                    decoration: _buildInputDecoration("Bio"),
                    style: TextStyle(color: _textColor),
                  ),
                  const SizedBox(height: 24),

                  TextField(
                    controller: _locationController,
                    decoration: _buildInputDecoration("Location"),
                    style: TextStyle(color: _textColor),
                  ),

                  // Extra spacing at bottom so content isn't hidden behind the fixed button
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),

          // Fixed Bottom Button
          Container(
            padding: const EdgeInsets.only(
              left: 20,
              right: 20,
              top: 16,
              bottom: 32,
            ),
            decoration: BoxDecoration(
              color: _backgroundColor.withOpacity(0.95),
              border: Border(top: BorderSide(color: _borderColor)),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                  shadowColor: _primaryColor.withOpacity(0.25),
                ),
                child: _isSaving
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        "Update Profile",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
