import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/product_service.dart';
import '../../services/cloudinary_service.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();

  // Existing Controllers
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();

  // New Property Controllers
  final _materialController = TextEditingController();
  final _careController = TextEditingController();
  final _weightController = TextEditingController();
  final _lengthController = TextEditingController();
  final _widthController = TextEditingController();
  final _heightController = TextEditingController();

  final List<String> _categories = [
    'Ceramics', 'Woodwork', 'Textiles', 'Jewelry', 'Home', 'Leather', 'Candles',
  ];

  String _selectedCategory = 'Ceramics';
  File? _selectedImage;
  bool _inStock = true;
  bool _isSaving = false;

  // --- Design Colors ---
  final Color _primaryColor = const Color(0xFFec6d13);
  final Color _backgroundColor = const Color(0xFFf8f7f6);
  final Color _textColor = const Color(0xFF181411);
  final Color _subTextColor = const Color(0xFF897261);
  final Color _borderColor = const Color(0xFFe6e0db);
  final Color _inputFillColor = Colors.white;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _materialController.dispose();
    _careController.dispose();
    _weightController.dispose();
    _lengthController.dispose();
    _widthController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _selectedImage = File(picked.path));
    }
  }

  Future<void> _saveProduct() async {
    if (_isSaving) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    if (!_formKey.currentState!.validate()) return;

    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Product image is required")),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final imageUrl = await CloudinaryService.uploadImage(
        _selectedImage!,
        uploadPreset: 'product_images',
      );

      await ProductService().createProduct(
        artisanId: user.uid,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        price: double.parse(_priceController.text.trim()),
        category: _selectedCategory,
        imageUrl: imageUrl,
        stockQuantity: int.parse(_stockController.text.trim()),
        // New Fields
        material: _materialController.text.trim(),
        careInstructions: _careController.text.trim(),
        weight: double.parse(_weightController.text.trim()),
        dimensions: {
          'length': double.parse(_lengthController.text.trim()),
          'width': double.parse(_widthController.text.trim()),
          'height': double.parse(_heightController.text.trim()),
        },
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Product added successfully")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  InputDecoration _buildInputDecoration(String hint, {Widget? prefixIcon, String? suffixText}) {
    return InputDecoration(
      labelText: hint,
      labelStyle: TextStyle(color: _subTextColor),
      filled: true,
      fillColor: _inputFillColor,
      contentPadding: const EdgeInsets.all(16),
      prefixIcon: prefixIcon,
      suffixText: suffixText,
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
      spacing: 8.0,
      runSpacing: 10.0,
      children: _categories.map((category) {
        final isSelected = _selectedCategory == category;
        return ChoiceChip(
          label: Text(category),
          selected: isSelected,
          onSelected: (bool selected) {
            if (selected) setState(() => _selectedCategory = category);
          },
          backgroundColor: Colors.white,
          selectedColor: _primaryColor,
          labelStyle: TextStyle(
            color: isSelected ? Colors.white : _textColor,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(50),
            side: BorderSide(color: isSelected ? _primaryColor : _borderColor),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  backgroundColor: _backgroundColor,
                  elevation: 0,
                  pinned: true,
                  title: Text("Add Product", style: TextStyle(color: _textColor, fontWeight: FontWeight.bold)),
                  centerTitle: true,
                  leading: IconButton(
                    icon: Icon(Icons.arrow_back, color: _textColor),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 10),
                          // Image Uploader
                          GestureDetector(
                            onTap: _pickImage,
                            child: Container(
                              width: double.infinity,
                              height: 200,
                              decoration: BoxDecoration(
                                color: _inputFillColor,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: _borderColor, width: 2),
                              ),
                              child: _selectedImage != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: Image.file(_selectedImage!, fit: BoxFit.cover),
                                    )
                                  : Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.add_a_photo, size: 32, color: _primaryColor),
                                        const SizedBox(height: 8),
                                        Text("Upload Product Photo", style: TextStyle(fontWeight: FontWeight.w600, color: _textColor)),
                                      ],
                                    ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Basic Info Section
                          TextFormField(
                            controller: _titleController,
                            decoration: _buildInputDecoration("Product Title"),
                            validator: (val) => val!.isEmpty ? "Required" : null,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _priceController,
                                  keyboardType: TextInputType.number,
                                  decoration: _buildInputDecoration("Price", prefixIcon: const Icon(Icons.currency_rupee, size: 20)),
                                  validator: (val) => val!.isEmpty ? "Required" : null,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: TextFormField(
                                  controller: _stockController,
                                  keyboardType: TextInputType.number,
                                  decoration: _buildInputDecoration("Stock"),
                                  validator: (val) => val!.isEmpty ? "Required" : null,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _descriptionController,
                            maxLines: 3,
                            decoration: _buildInputDecoration("Description"),
                            validator: (val) => val!.isEmpty ? "Required" : null,
                          ),
                          
                          const SizedBox(height: 24),
                          Text("Category", style: TextStyle(fontWeight: FontWeight.bold, color: _textColor)),
                          const SizedBox(height: 8),
                          _buildCategoryChips(),

                          const SizedBox(height: 32),
                          // SPECIFICATIONS SECTION
                          Text("Product Specifications", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _textColor)),
                          const SizedBox(height: 16),
                          
                          TextFormField(
                            controller: _materialController,
                            decoration: _buildInputDecoration("Material (e.g. Oak Wood, 100% Cotton)"),
                            validator: (val) => val!.isEmpty ? "Required" : null,
                          ),
                          const SizedBox(height: 16),
                          
                          TextFormField(
                            controller: _careController,
                            decoration: _buildInputDecoration("Care Instructions (e.g. Hand wash only)"),
                            validator: (val) => val!.isEmpty ? "Required" : null,
                          ),
                          const SizedBox(height: 16),

                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _weightController,
                                  keyboardType: TextInputType.number,
                                  decoration: _buildInputDecoration("Weight", suffixText: "kg"),
                                  validator: (val) => val!.isEmpty ? "Required" : null,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Dimensions Sub-heading
                          Text("Dimensions (cm)", style: TextStyle(fontSize: 14, color: _subTextColor, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(child: TextFormField(
                                controller: _lengthController, 
                                keyboardType: TextInputType.number, 
                                decoration: _buildInputDecoration("L"),
                                validator: (val) => val!.isEmpty ? "!" : null,
                              )),
                              const SizedBox(width: 8),
                              Expanded(child: TextFormField(
                                controller: _widthController, 
                                keyboardType: TextInputType.number, 
                                decoration: _buildInputDecoration("W"),
                                validator: (val) => val!.isEmpty ? "!" : null,
                              )),
                              const SizedBox(width: 8),
                              Expanded(child: TextFormField(
                                controller: _heightController, 
                                keyboardType: TextInputType.number, 
                                decoration: _buildInputDecoration("H"),
                                validator: (val) => val!.isEmpty ? "!" : null,
                              )),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom Button
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            decoration: BoxDecoration(
              color: _backgroundColor,
              border: Border(top: BorderSide(color: _borderColor)),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveProduct,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isSaving 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Publish Product", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}