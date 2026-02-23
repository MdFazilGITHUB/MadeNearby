import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/user_service.dart';
import '../../services/cloudinary_service.dart';

class ArtisanProfileSetup extends StatefulWidget {
  const ArtisanProfileSetup({super.key});

  @override
  State<ArtisanProfileSetup> createState() => _ArtisanProfileSetupState();
}

class _ArtisanProfileSetupState extends State<ArtisanProfileSetup> {
  // --- Logic & State (Unchanged) ---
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

  File? _profileImage;
  bool _isLoading = false;

  // --- Design Colors (From HTML/Tailwind) ---
  final Color _primaryColor = const Color(0xFFec6d13);
  final Color _backgroundColor = const Color(0xFFf8f7f6);
  final Color _textColor = const Color(0xFF181411);
  final Color _borderColor = const Color(0xFFe6e0db);
  final Color _inputFillColor = Colors.white;
  final Color _placeholderColor = const Color(0xFF897261);

  @override
  void dispose() {
    _businessNameController.dispose();
    _bioController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );

    if (picked != null) {
      setState(() => _profileImage = File(picked.path));
    }
  }

  Future<void> _saveProfile() async {
    if (_isLoading) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    if (_businessNameController.text.trim().isEmpty ||
        _bioController.text.trim().isEmpty ||
        _locationController.text.trim().isEmpty ||
        _selectedCategories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all fields')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      String? imageUrl;

      if (_profileImage != null) {
        imageUrl = await CloudinaryService.uploadImage(
          _profileImage!,
          uploadPreset: 'profile_images',
        );
      }

      await UserService().completeProfile(
        uid: user.uid,
        data: {
          'businessName': _businessNameController.text.trim(),
          'bio': _bioController.text.trim(),
          'location': _locationController.text.trim(),
          'categories': _selectedCategories,
          'imageUrl': imageUrl,
          'userType': 'artisan',
        },
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // --- UI Helpers ---

  InputDecoration _buildInputDecoration(String hint, {Widget? prefixIcon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: _placeholderColor, fontSize: 16),
      filled: true,
      fillColor: _inputFillColor,
      contentPadding: const EdgeInsets.all(16),
      prefixIcon: prefixIcon,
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

  Widget _buildChips() {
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
                  )
                else
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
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
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        backgroundColor: _backgroundColor,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: Colors.transparent,
            child: IconButton(
              icon: Icon(Icons.arrow_back, color: _textColor),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ),
        centerTitle: true,
        title: Text(
          'Create Profile',
          style: TextStyle(
            color: _textColor,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Progress Indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 32,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _primaryColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _borderColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _borderColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Headline
                  Text(
                    'Tell us about your craft',
                    style: TextStyle(
                      color: _textColor,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Photo Upload
                  Center(
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: _pickImage,
                          child: Stack(
                            children: [
                              Container(
                                width: 128,
                                height: 128,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFe6e0db),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.grey.shade400,
                                    width: 2,
                                  ),
                                  image: _profileImage != null
                                      ? DecorationImage(
                                          image: FileImage(_profileImage!),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                ),
                                child: _profileImage == null
                                    ? Icon(
                                        Icons.add_a_photo_outlined,
                                        size: 40,
                                        color: _placeholderColor,
                                      )
                                    : null,
                              ),
                              Positioned(
                                bottom: 4,
                                right: 4,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: _primaryColor,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: _backgroundColor,
                                      width: 3,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.edit,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        GestureDetector(
                          onTap: _pickImage,
                          child: Text(
                            'Upload profile photo',
                            style: TextStyle(
                              color: _primaryColor,
                              fontWeight: FontWeight.w500,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Business Name Input
                  Text(
                    'Business Name',
                    style: TextStyle(
                      color: _textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _businessNameController,
                    decoration: _buildInputDecoration('e.g., The Pottery Shed'),
                    style: TextStyle(color: _textColor),
                  ),
                  const SizedBox(height: 24),

                  // Categories
                  Text(
                    'Select your categories',
                    style: TextStyle(
                      color: _textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildChips(),
                  const SizedBox(height: 24),

                  // Bio Input
                  Text(
                    'Bio',
                    style: TextStyle(
                      color: _textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _bioController,
                    maxLines: 4,
                    decoration: _buildInputDecoration(
                      'Tell us a little about yourself and your process...',
                    ),
                    style: TextStyle(color: _textColor),
                  ),
                  const SizedBox(height: 24),

                  // Location Input
                  Text(
                    'Location',
                    style: TextStyle(
                      color: _textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _locationController,
                    decoration: _buildInputDecoration(
                      'City, State or Zip Code',
                      prefixIcon: Icon(
                        Icons.location_on_outlined,
                        color: _placeholderColor,
                      ),
                    ),
                    style: TextStyle(color: _textColor),
                  ),
                  const SizedBox(height: 100), // Spacing for bottom button
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.only(
          left: 20,
          right: 20,
          top: 16,
          bottom: 24,
        ),
        decoration: BoxDecoration(
          color: _backgroundColor.withOpacity(0.95),
          border: Border(top: BorderSide(color: _borderColor)),
        ),
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _saveProfile,
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 4,
              shadowColor: _primaryColor.withOpacity(0.25),
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Save & Continue',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward, color: Colors.white),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
