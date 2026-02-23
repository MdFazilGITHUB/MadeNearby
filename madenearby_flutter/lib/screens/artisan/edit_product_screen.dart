import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/product_service.dart';
import '../../services/cloudinary_service.dart';

class EditProductScreen extends StatefulWidget {
  final String productId;

  const EditProductScreen({super.key, required this.productId});

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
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
    'Ceramics',
    'Woodwork',
    'Textiles',
    'Jewelry',
    'Home',
    'Leather',
    'Candles',
  ];

  String? _selectedCategory;
  String? _existingImageUrl;
  File? _newImage;

  bool _isLoading = true;
  bool _isSaving = false;

  // --- Design Colors ---
  final Color _primaryColor = const Color(0xFFec6d13);
  final Color _backgroundColor = const Color(0xFFf8f7f6);
  final Color _textColor = const Color(0xFF181411);
  final Color _subTextColor = const Color(0xFF897261);
  final Color _borderColor = const Color(0xFFe6e0db);
  final Color _inputFillColor = Colors.white;

  @override
  void initState() {
    super.initState();
    _loadProduct();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    // Dispose New Controllers
    _materialController.dispose();
    _careController.dispose();
    _weightController.dispose();
    _lengthController.dispose();
    _widthController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  // ==========================================================
  // LOAD PRODUCT (Now fetching new properties)
  // ==========================================================
  Future<void> _loadProduct() async {
    final product = await ProductService().getProduct(widget.productId);

    if (product != null) {
      _titleController.text = product['title'] ?? '';
      _descriptionController.text = product['description'] ?? '';
      _priceController.text = (product['price'] ?? 0).toString();
      _stockController.text = (product['stockQuantity'] ?? 0).toString();
      _selectedCategory = product['category'];
      _existingImageUrl = product['imageUrl'];

      // Load New Properties
      _materialController.text = product['material'] ?? '';
      _careController.text = product['careInstructions'] ?? '';
      _weightController.text = (product['weight'] ?? '').toString();

      // Safely load nested dimensions
      if (product['dimensions'] != null) {
        final dims = product['dimensions'] as Map<String, dynamic>;
        _lengthController.text = (dims['length'] ?? '').toString();
        _widthController.text = (dims['width'] ?? '').toString();
        _heightController.text = (dims['height'] ?? '').toString();
      }
    }

    if (mounted) setState(() => _isLoading = false);
  }

  // ==========================================================
  // IMAGE PICKER
  // ==========================================================
  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        _newImage = File(picked.path);
      });
    }
  }

  // ==========================================================
  // UPDATE PRODUCT (Including New Specs)
  // ==========================================================
  Future<void> _updateProduct() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) return;

    if (_selectedCategory == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please select a category")));
      return;
    }

    setState(() => _isSaving = true);

    try {
      String imageUrl = _existingImageUrl ?? '';

      if (_newImage != null) {
        imageUrl = await CloudinaryService.uploadImage(
          _newImage!,
          uploadPreset: 'product_images',
        );
      }

      final double price = double.parse(_priceController.text.trim());
      final int stockQuantity = int.parse(_stockController.text.trim());

      await ProductService().updateProduct(
        productId: widget.productId,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        price: price,
        category: _selectedCategory!,
        imageUrl: imageUrl,
        stockQuantity: stockQuantity,
        // Update New Fields
        material: _materialController.text.trim(),
        careInstructions: _careController.text.trim(),
        weight: double.tryParse(_weightController.text.trim()) ?? 0.0,
        dimensions: {
          'length': double.tryParse(_lengthController.text.trim()) ?? 0.0,
          'width': double.tryParse(_widthController.text.trim()) ?? 0.0,
          'height': double.tryParse(_heightController.text.trim()) ?? 0.0,
        },
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Product updated successfully")),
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

  InputDecoration _buildInputDecoration(
    String hint, {
    Widget? prefixIcon,
    String? suffixText,
  }) {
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
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isSelected) ...[
                const Icon(Icons.check, size: 18, color: Colors.white),
                const SizedBox(width: 6),
              ],
              Text(category),
            ],
          ),
          selected: isSelected,
          onSelected: (bool selected) {
            if (selected) {
              setState(() {
                _selectedCategory = category;
              });
            }
          },
          backgroundColor: Colors.white,
          selectedColor: _primaryColor,
          labelStyle: TextStyle(
            color: isSelected ? Colors.white : _textColor,
            fontWeight: FontWeight.w600,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(50),
            side: BorderSide(color: isSelected ? _primaryColor : _borderColor),
          ),
        );
      }).toList(),
    );
  }

  // ==========================================================
  // UI
  // ==========================================================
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
      body: Column(
        children: [
          // Expanded Scrollable Area
          Expanded(
            child: CustomScrollView(
              slivers: [
                // Sticky App Bar
                SliverAppBar(
                  backgroundColor: _backgroundColor,
                  elevation: 0,
                  pinned: true,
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
                    "Edit Product",
                    style: TextStyle(
                      color: _textColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                // Main Form Content
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Image Uploader
                          GestureDetector(
                            onTap: _pickImage,
                            child: Container(
                              width: double.infinity,
                              height:
                                  300, // Reduced slightly to balance form length
                              decoration: BoxDecoration(
                                color: _inputFillColor,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: _borderColor,
                                  width: 2,
                                ),
                              ),
                              child: _newImage != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: Image.file(
                                        _newImage!,
                                        fit: BoxFit.cover,
                                      ),
                                    )
                                  : (_existingImageUrl != null &&
                                        _existingImageUrl!.isNotEmpty)
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: Image.network(
                                        _existingImageUrl!,
                                        fit: BoxFit.cover,
                                      ),
                                    )
                                  : Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(16),
                                          decoration: BoxDecoration(
                                            color: _backgroundColor,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            Icons.add_a_photo,
                                            size: 32,
                                            color: _primaryColor,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          "Change Photo",
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: _textColor,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                          const SizedBox(height: 32),

                          // Basic Details
                          TextFormField(
                            controller: _titleController,
                            decoration: _buildInputDecoration("Product Title"),
                            style: TextStyle(color: _textColor),
                            validator: (val) =>
                                val!.isEmpty ? "Title required" : null,
                          ),
                          const SizedBox(height: 20),

                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _priceController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  decoration: _buildInputDecoration(
                                    "Price",
                                    prefixIcon: Padding(
                                      padding: const EdgeInsets.only(
                                        left: 16,
                                        top: 14,
                                      ),
                                      child: Text(
                                        "₹",
                                        style: TextStyle(
                                          color: _textColor,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                  style: TextStyle(color: _textColor),
                                  validator: (val) {
                                    if (val == null || val.isEmpty)
                                      return "Required";
                                    if (double.tryParse(val) == null ||
                                        double.parse(val) <= 0)
                                      return "Invalid";
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: TextFormField(
                                  controller: _stockController,
                                  keyboardType: TextInputType.number,
                                  decoration: _buildInputDecoration("Stock"),
                                  style: TextStyle(color: _textColor),
                                  validator: (val) {
                                    if (val == null || val.isEmpty)
                                      return "Required";
                                    if (int.tryParse(val) == null ||
                                        int.parse(val) < 0)
                                      return "Invalid";
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          TextFormField(
                            controller: _descriptionController,
                            maxLines: 4,
                            decoration: _buildInputDecoration("Description"),
                            style: TextStyle(color: _textColor),
                            validator: (val) =>
                                val!.isEmpty ? "Description required" : null,
                          ),
                          const SizedBox(height: 24),

                          // Categories
                          Text(
                            "Category",
                            style: TextStyle(
                              color: _textColor,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: _buildCategoryChips(),
                          ),
                          const SizedBox(height: 32),

                          // NEW: Product Specifications Section
                          Text(
                            "Product Specifications",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: _textColor,
                            ),
                          ),
                          const SizedBox(height: 16),

                          TextFormField(
                            controller: _materialController,
                            decoration: _buildInputDecoration(
                              "Material (e.g. Oak Wood)",
                            ),
                            style: TextStyle(color: _textColor),
                            validator: (val) =>
                                val!.isEmpty ? "Required" : null,
                          ),
                          const SizedBox(height: 16),

                          TextFormField(
                            controller: _careController,
                            decoration: _buildInputDecoration(
                              "Care Instructions",
                            ),
                            style: TextStyle(color: _textColor),
                            validator: (val) =>
                                val!.isEmpty ? "Required" : null,
                          ),
                          const SizedBox(height: 16),

                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _weightController,
                                  keyboardType: TextInputType.number,
                                  decoration: _buildInputDecoration(
                                    "Weight",
                                    suffixText: "kg",
                                  ),
                                  style: TextStyle(color: _textColor),
                                  validator: (val) =>
                                      val!.isEmpty ? "Required" : null,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          Text(
                            "Dimensions (cm)",
                            style: TextStyle(
                              fontSize: 14,
                              color: _subTextColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _lengthController,
                                  keyboardType: TextInputType.number,
                                  decoration: _buildInputDecoration("L"),
                                  validator: (val) => val!.isEmpty ? "!" : null,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextFormField(
                                  controller: _widthController,
                                  keyboardType: TextInputType.number,
                                  decoration: _buildInputDecoration("W"),
                                  validator: (val) => val!.isEmpty ? "!" : null,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextFormField(
                                  controller: _heightController,
                                  keyboardType: TextInputType.number,
                                  decoration: _buildInputDecoration("H"),
                                  validator: (val) => val!.isEmpty ? "!" : null,
                                ),
                              ),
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

          // Fixed Bottom Button
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            decoration: BoxDecoration(
              color: _backgroundColor.withOpacity(0.95),
              border: Border(top: BorderSide(color: _borderColor)),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _updateProduct,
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
                        "Update Product",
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
