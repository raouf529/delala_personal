import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

import '../src/generated/l10n/app_localizations.dart';
import 'package:project/data/models/product_model.dart';
import 'package:project/data/models/category_model.dart';
import 'package:project/data/models/location_model.dart';
import 'package:project/cubits/publications/publication_cubit.dart';
import 'package:project/cubits/publications/publication_state.dart';
import 'package:project/cubits/auth/auth_cubit.dart';
import 'package:project/cubits/home_cubit.dart';

import 'package:project/widgets/navbar.dart';

class PublishItemPage extends StatefulWidget {
  const PublishItemPage({super.key});

  @override
  State<PublishItemPage> createState() => _PublishItemPageState();
}

class _PublishItemPageState extends State<PublishItemPage> {
  // Form controllers
  final TextEditingController _itemNameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  // Real Data Lists
  List<Category> _categories = [];
  List<Location> _locations = [];

  // Changed to String to match Firestore/Product Model
  String? _selectedCategoryId;
  String? _selectedLocationId;
  String _selectedCondition = 'New';

  // Support multiple images
  final List<File> _selectedImages = [];
  final ImagePicker _picker = ImagePicker();

  final List<String> _conditions = ['New', 'Like New', 'Good', 'Fair', 'Poor'];

  @override
  void initState() {
    super.initState();
    context.read<PublishCubit>().loadResources();
  }

  // Pick multiple images from gallery
  Future<void> _pickImages() async {
    final List<XFile> images = await _picker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() {
        _selectedImages.addAll(images.map((x) => File(x.path)));
      });
    }
  }

  void _removeImageAt(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  void _publishItem() {
    final loc = AppLocalizations.of(context)!;

    if (_itemNameController.text.isEmpty) {
      _showError(loc.itemNameRequired);
      return;
    }
    if (_selectedCategoryId == null) {
      _showError(loc.categoryRequired);
      return;
    }
    if (_priceController.text.isEmpty) {
      _showError(loc.priceRequired);
      return;
    }
    // Note: Ensure your Product Model has locationId if you want to save this
    if (_selectedLocationId == null) {
      _showError(loc.locationRequired);
      return;
    }
    if (_selectedImages.isEmpty) {
      _showError(loc.uploadImages);
      return;
    }

    final userId = context.read<AuthCubit>().currentUserId;
    if (userId == null) {
      _showError('You must be logged in to publish.');
      return;
    }

    // Create Product Object (New Structure)
    final product = Product(
      id: '', // Backend handles ID generation
      ownerId: userId.toString(),
      name: _itemNameController.text,
      description: _descriptionController.text,
      price: double.parse(_priceController.text),
      categoryId: _selectedCategoryId!,
      condition: _selectedCondition,
      images: const [], // Backend will fill with uploaded URLs
      // locationId: _selectedLocationId, // Add this to Product Model if needed
      quantity: 1,
    );

    // Call Cubit with Product AND File
    context.read<PublishCubit>().publishProduct(
      product: product,
      imageFiles: _selectedImages,
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return BlocConsumer<PublishCubit, PublishState>(
      listener: (context, state) {
        if (state is PublishFormReady) {
          setState(() {
            _categories = state.categories;
            _locations = state.locations;
          });
        } else if (state is PublishSuccess) {
          // Refresh home data
          if (context.mounted) {
            final userId = context.read<AuthCubit>().currentUserId;
            context.read<HomeCubit>().load(userId, null);
          }
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(loc.publishSuccess),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        } else if (state is PublishError) {
          _showError(state.message);
        }
      },
      builder: (context, state) {
        final bool isLoading = state is PublishLoading;

        return Scaffold(
          backgroundColor: Colors.grey[50],
          appBar: AppBar(
            backgroundColor: const Color(0xFFFDB913),
            elevation: 0,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios,
                color: Colors.white,
                size: 20,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              loc.publishItem,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          body: Stack(
            children: [
              SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      // 1. Image Upload Section
                      _buildImageSection(),

                      const SizedBox(height: 20),

                      // 2. Name
                      _buildTextFieldSection(
                        icon: Icons.label_outline,
                        label: loc.itemName,
                        controller: _itemNameController,
                        hint: loc.enterItemName,
                      ),

                      const SizedBox(height: 20),

                      // 3. Category Dropdown
                      _buildCategoryDropdown(),

                      const SizedBox(height: 20),

                      // 4. Description
                      _buildTextFieldSection(
                        icon: Icons.description_outlined,
                        label: loc.description,
                        controller: _descriptionController,
                        hint: loc.describeItem,
                        maxLines: 6,
                      ),

                      const SizedBox(height: 20),

                      // 5. Price
                      _buildTextFieldSection(
                        icon: null,
                        label: loc.price,
                        controller: _priceController,
                        hint: loc.enterPrice,
                        isNumber: true,
                        prefixText: loc.currency + ' ',
                      ),

                      const SizedBox(height: 20),

                      // 6. Condition Dropdown
                      _buildConditionDropdown(),

                      const SizedBox(height: 20),

                      // 7. Location Dropdown
                      _buildLocationDropdown(),

                      const SizedBox(height: 30),

                      // 8. Submit Button
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : _publishItem,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFDB913),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(27),
                            ),
                            elevation: 0,
                          ),
                          child: isLoading
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : Text(
                                  loc.publishItem,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              if (isLoading)
                Container(
                  color: Colors.black.withValues(alpha: 0.3),
                  child: const Center(child: CircularProgressIndicator()),
                ),
            ],
          ),
          bottomNavigationBar: CustomBottomNavBar(
            currentIndex: 2,
            context: context,
          ),
        );
      },
    );
  }

  // Image Section supporting multiple selections
  Widget _buildImageSection() {
    final loc = AppLocalizations.of(context)!;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              loc.uploadImages,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              // Existing images
              for (int i = 0; i < _selectedImages.length; i++)
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(
                        _selectedImages[i],
                        width: 110,
                        height: 110,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => _removeImageAt(i),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.6),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              // Add button tile
              GestureDetector(
                onTap: _pickImages,
                child: Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!, width: 2),
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey[50],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(
                        Icons.add_a_photo_outlined,
                        size: 32,
                        color: Color(0xFFFDB913),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Add',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTextFieldSection({
    IconData? icon,
    required String label,
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    bool isNumber = false,
    String? prefixText,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (prefixText != null)
                Text(
                  prefixText,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFFDB913),
                  ),
                ),
              if (icon != null)
                Icon(icon, color: const Color(0xFFFDB913), size: 20),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            maxLines: maxLines,
            keyboardType: isNumber ? TextInputType.number : TextInputType.text,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Colors.grey[400]),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFFDB913)),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Updated to use String IDs
  Widget _buildCategoryDropdown() {
    final loc = AppLocalizations.of(context)!;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.category_outlined,
                color: Color(0xFFFDB913),
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                loc.category,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _selectedCategoryId,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFFDB913)),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
            hint: Text(
              loc.selectCategory,
              style: TextStyle(color: Colors.grey[600]),
            ),
            items: _categories.map((Category category) {
              return DropdownMenuItem<String>(
                // Convert ID to String if it is not already
                value: category.categoryId.toString(),
                child: Text(category.categoryName),
              );
            }).toList(),
            onChanged: (String? newValue) {
              setState(() => _selectedCategoryId = newValue);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildConditionDropdown() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.star_outline,
                color: Color(0xFFFDB913),
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'Condition',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _selectedCondition,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFFDB913)),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
            items: _conditions.map((String condition) {
              return DropdownMenuItem<String>(
                value: condition,
                child: Text(condition),
              );
            }).toList(),
            onChanged: (String? newValue) {
              if (newValue != null)
                setState(() => _selectedCondition = newValue);
            },
          ),
        ],
      ),
    );
  }

  // Updated to use String IDs
  Widget _buildLocationDropdown() {
    final loc = AppLocalizations.of(context)!;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: Color(0xFFFDB913),
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                loc.location,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _selectedLocationId,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFFDB913)),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
            hint: Text(
              loc.selectCity,
              style: TextStyle(color: Colors.grey[600]),
            ),
            items: _locations.map((Location location) {
              return DropdownMenuItem<String>(
                // Convert ID to String if it is not already
                value: location.locationId.toString(),
                child: Text(location.wilaya),
              );
            }).toList(),
            onChanged: (String? newValue) {
              setState(() => _selectedLocationId = newValue);
            },
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _itemNameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }
}

