import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tabler_icons/tabler_icons.dart';
import 'package:project/data/models/product_model.dart';
import 'package:project/data/repositories/product_repository.dart';
import 'package:get_it/get_it.dart';

class EditProductPage extends StatefulWidget {
  final Product product;

  const EditProductPage({super.key, required this.product});

  @override
  State<EditProductPage> createState() => _EditProductPageState();
}

class _EditProductPageState extends State<EditProductPage> {
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _descController;

  // Image Logic
  final ImagePicker _picker = ImagePicker();
  File? _newImageFile;
  String? _currentImagePath;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product.name);
    _priceController = TextEditingController(
      text: widget.product.price.toString(),
    );
    _descController = TextEditingController(text: widget.product.description);

    // Load existing image if available
    if (widget.product.images.isNotEmpty) {
      _currentImagePath = widget.product.images.first;
    }
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _newImageFile = File(image.path);
      });
    }
  }

  void _submitEdit() async {
    if (_nameController.text.isEmpty || _priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Name and Price are required")),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final updatedProduct = Product(
        id: widget.product.id,
        ownerId: widget.product.ownerId,
        categoryId: widget.product.categoryId,
        name: _nameController.text,
        price: double.parse(_priceController.text),
        description: _descController.text,
        images: widget.product.images,
        createdAt: widget.product.createdAt,
        updatedAt: DateTime.now(),
        condition: widget.product.condition,
        status: widget.product.status,
        quantity: widget.product.quantity,
      );

      // Get ProductRepository from service locator
      final productRepository = GetIt.I<ProductRepository>();

      debugPrint('🔄 Updating product with ID: ${widget.product.id}');

      // Call API to update product
      final result = await productRepository.updateProduct(
        widget.product.id,
        updatedProduct,
        newImageFile: _newImageFile,
      );

      debugPrint('✅ Update result: ${result != null ? "Success" : "Failed"}');

      if (result != null && mounted) {
        debugPrint('✅ Update result: ${result.id}, updated_at: ${result.updatedAt}');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Product Updated Successfully"),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
        // Wait a moment for the UI to show the message, then pop
        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted) {
          Navigator.pop(context, true);
        }
      } else if (mounted) {
        debugPrint('❌ Update returned null');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Failed to update product"),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      debugPrint('❌ Edit product error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error: ${e.toString().replaceAll('Exception: ', '')}"),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Edit Product",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFFFFC107),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- IMAGE SECTION ---
            Center(
              child: GestureDetector(
                onTap: _isLoading ? null : _pickImage,
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: _displayImage(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Center(
              child: Text(
                "Tap image to change",
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ),

            const SizedBox(height: 20),

            // --- FORM FIELDS ---
            _buildTextField(
              label: "Product Name",
              controller: _nameController,
            ),
            const SizedBox(height: 15),
            _buildTextField(
              label: "Price (DZD)",
              controller: _priceController,
              isNumber: true,
            ),
            const SizedBox(height: 15),
            _buildTextField(
              label: "Description",
              controller: _descController,
              maxLines: 4,
            ),

            const SizedBox(height: 30),

            // --- SAVE BUTTON ---
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitEdit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFC107),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Save Changes",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper to decide which image to show
  Widget _displayImage() {
    if (_newImageFile != null) {
      return Image.file(_newImageFile!, fit: BoxFit.cover);
    } else if (_currentImagePath != null && _currentImagePath!.isNotEmpty) {
      if (_currentImagePath!.startsWith('lib/assets')) {
        return Image.asset(_currentImagePath!, fit: BoxFit.cover);
      } else if (_currentImagePath!.startsWith('http')) {
        return Image.network(_currentImagePath!, fit: BoxFit.cover);
      } else {
        return Image.file(File(_currentImagePath!), fit: BoxFit.cover);
      }
    } else {
      return const Icon(TablerIcons.photo, size: 50, color: Colors.grey);
    }
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    bool isNumber = false,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
          maxLines: maxLines,
          enabled: !_isLoading,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descController.dispose();
    super.dispose();
  }
}