import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

import 'package:project/data/models/user_model.dart';
import 'package:project/widgets/navbar.dart';

import 'package:project/cubits/profile/profile_cubit.dart';
import 'package:project/cubits/auth/auth_cubit.dart';

class EditProfilePage extends StatefulWidget {
  final User currentUser;

  const EditProfilePage({super.key, required this.currentUser});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late TextEditingController _usernameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _countryController;

  int? _selectedCityId;
  File? _profileImageFile;
  String? _profileImagePath;
  bool _photoChanged = false;
  bool _isSaving = false;

  final ImagePicker _picker = ImagePicker();

  final Map<int, String> cities = {
    01: 'Adrar',
    02: 'Chlef',
    03: 'Laghouat',
    04: 'Oum El Bouaghi',
    05: 'Batna',
    06: 'Béjaïa',
    07: 'Biskra',
    08: 'Béchar',
    09: 'Blida',
    10: 'Bouira',
    11: 'Tamanrasset',
    12: 'Tébessa',
    13: 'Tlemcen',
    14: 'Tiaret',
    15: 'Tizi Ouzou',
    16: 'Algiers',
    17: 'Djelfa',
    18: 'Jijel',
    19: 'Sétif',
    20: 'Saïda',
    21: 'Skikda',
    22: 'Sidi Bel Abbès',
    23: 'Annaba',
    24: 'Guelma',
    25: 'Constantine',
    26: 'Médéa',
    27: 'Mostaganem',
    28: "M'Sila",
    29: "Mascara",
    30: "Ouargla",
    31: "Oran",
    32: "El Bayadh",
    33: "Illizi",
    34: "Bordj Bou Arréridj",
    35: "Boumerdès",
    36: "El Tarf",
    37: "Tindouf",
    38: "Tissemsilt",
    39: "El Oued",
    40: "Khenchela",
    41: "Souk Ahras",
    42: "Tipaza",
    43: "Mila",
    44: "Aïn Defla",
    45: "Naâma",
    46: "Aïn Témouchent",
    47: "Ghardaïa",
    48: "Relizane",
    49: "El M'Ghair",
    50: "El Menia",
    51: "Ouled Djellal",
    52: "Bordj Badji Mokhtar",
    53: "Béni Abbès",
    54: "Timimoun",
    55: "Touggourt",
    56: "Djanet",
    57: "In Salah",
    58: "In Guezzam"
  };

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController(text: widget.currentUser.userName);
    _emailController = TextEditingController(text: widget.currentUser.userEmail);
    _phoneController = TextEditingController(text: widget.currentUser.userPhone ?? '');
    _countryController = TextEditingController(text: 'Algeria');
    _selectedCityId = widget.currentUser.cityId;
    _profileImagePath = widget.currentUser.profilePhoto;
  }

  Future<void> _pickProfileImage() async {
    final XFile? selectedImage = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (selectedImage != null) {
      setState(() {
        _profileImageFile = File(selectedImage.path);
        _profileImagePath = selectedImage.path;
        _photoChanged = true;
      });
    }
  }

  Future<void> _saveChanges() async {
    if (_isSaving) return;

    // Validation
    if (_usernameController.text.trim().isEmpty) {
      _showError('Please enter a username');
      return;
    }

    if (_emailController.text.trim().isEmpty) {
      _showError('Please enter an email address');
      return;
    }

    // ⭐ CRITICAL: Get token and set it in repository
    final authCubit = context.read<AuthCubit>();
    final token = authCubit.authToken;
    
    if (token == null || token.isEmpty) {
      _showError('Session expired. Please login again.');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final profileCubit = context.read<ProfileCubit>();
      
      // ⭐ Set the auth token in UserRepository
      profileCubit.userRepository.setAuthToken(token);
      debugPrint('🔑 Auth token set in repository');
      
      bool hasChanges = false;
      bool allSuccessful = true;

      debugPrint('🔄 Starting save process...');

      // Step 1: Update profile data FIRST (if any changes)
      final Map<String, dynamic> updateData = {};

      if (_usernameController.text.trim() != widget.currentUser.userName) {
        updateData['user_name'] = _usernameController.text.trim();
        debugPrint('📝 Username changed to: ${_usernameController.text.trim()}');
      }

      if (_phoneController.text.trim() != (widget.currentUser.userPhone ?? '')) {
        updateData['user_phone'] = _phoneController.text.trim().isNotEmpty 
            ? _phoneController.text.trim() 
            : null;
        debugPrint('📞 Phone changed to: ${_phoneController.text.trim()}');
      }

      if (_selectedCityId != widget.currentUser.cityId) {
        updateData['city_id'] = _selectedCityId;
        debugPrint('📍 City changed to: $_selectedCityId');
      }

      // Update profile data if there are changes
      if (updateData.isNotEmpty) {
        debugPrint('🔄 Updating profile data: $updateData');
        
        // Don't reload profile yet - just update the data
        final userRepository = profileCubit.userRepository;
        final updatedUser = await userRepository.updateUser(updateData);
        
        if (updatedUser != null) {
          hasChanges = true;
          debugPrint('✅ Profile data updated successfully');
        } else {
          allSuccessful = false;
          debugPrint('❌ Failed to update profile data');
          _showError('Failed to update profile information');
        }
      }

      // Step 2: Update profile photo LAST (if changed)
      if (_photoChanged && _profileImageFile != null && allSuccessful) {
        debugPrint('📸 Updating profile photo...');
        
        final userRepository = profileCubit.userRepository;
        final photoUrl = await userRepository.updateProfilePhoto(_profileImageFile!.path);
        
        if (photoUrl != null) {
          hasChanges = true;
          debugPrint('✅ Photo updated successfully');
        } else {
          allSuccessful = false;
          debugPrint('❌ Failed to update profile photo');
          _showError('Failed to update profile photo');
        }
      }

      // Step 3: Reload profile ONCE at the end if any changes were made
      if (hasChanges && allSuccessful) {
        debugPrint('🔄 Reloading profile...');
        await profileCubit.loadProfile(
          widget.currentUser.userId!, 
          widget.currentUser.userId
        );
        
        // Refresh auth user data
        await context.read<AuthCubit>().refreshUserData();
        
        debugPrint('✅ All changes saved successfully');
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile updated successfully!'),
              backgroundColor: Color(0xFFFDB913),
              duration: Duration(seconds: 2),
            ),
          );
          
          // Small delay to show the snackbar before popping
          await Future.delayed(const Duration(milliseconds: 500));
          if (mounted) {
            Navigator.pop(context, true); // Return true to indicate success
          }
        }
      } else if (!hasChanges) {
        debugPrint('ℹ️ No changes to save');
        _showError('No changes detected');
      }

      setState(() {
        _isSaving = false;
      });
      
    } catch (e, stackTrace) {
      debugPrint('❌ Error saving changes: $e');
      debugPrint('Stack trace: $stackTrace');
      
      setState(() {
        _isSaving = false;
      });
      
      _showError('Failed to save changes. Please try again.');
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  void _cancel() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: const Color(0xFFFDB913),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: _isSaving ? null : () => Navigator.pop(context),
        ),
        title: const Text(
          'Edit Profile',
          style: TextStyle(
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
                  // Profile Photo Section
                  Container(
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
                        Stack(
                          children: [
                            CircleAvatar(
                              radius: 50,
                              backgroundColor: Colors.grey[300],
                              backgroundImage: _profileImageFile != null
                                  ? FileImage(_profileImageFile!)
                                  : (_profileImagePath != null && _profileImagePath!.isNotEmpty
                                      ? (_profileImagePath!.startsWith('http')
                                          ? NetworkImage(_profileImagePath!)
                                          : FileImage(File(_profileImagePath!)))
                                      : null) as ImageProvider?,
                              child: (_profileImageFile == null &&
                                      (_profileImagePath == null || _profileImagePath!.isEmpty))
                                  ? Icon(Icons.person, size: 50, color: Colors.grey[600])
                                  : null,
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: GestureDetector(
                                onTap: _isSaving ? null : _pickProfileImage,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: _isSaving ? Colors.grey : const Color(0xFFFDB913),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          widget.currentUser.userName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.currentUser.userEmail,
                          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                        ),
                        const SizedBox(height: 16),
                        GestureDetector(
                          onTap: _isSaving ? null : _pickProfileImage,
                          child: Text(
                            'Change Profile Photo',
                            style: TextStyle(
                              color: _isSaving ? Colors.grey : const Color(0xFFFDB913),
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Edit Forms
                  _buildTextField(
                    Icons.person_outline,
                    'Username',
                    _usernameController,
                    'Enter username',
                  ),
                  const SizedBox(height: 20),
                  _buildTextField(
                    Icons.email_outlined,
                    'Email Address',
                    _emailController,
                    'Enter email',
                    isEmail: true,
                    enabled: false,
                  ),
                  const SizedBox(height: 20),
                  _buildTextField(
                    Icons.phone_outlined,
                    'Phone Number',
                    _phoneController,
                    'Enter phone',
                    isPhone: true,
                  ),
                  const SizedBox(height: 20),

                  // Location Section
                  Container(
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
                          children: const [
                            Icon(
                              Icons.location_on_outlined,
                              color: Color(0xFFFDB913),
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Location',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<int>(
                          value: _selectedCityId,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: Colors.grey[300]!),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                          ),
                          hint: Text(
                            'Select city',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                          items: cities.entries.map((entry) {
                            return DropdownMenuItem<int>(
                              value: entry.key,
                              child: Text(entry.value),
                            );
                          }).toList(),
                          onChanged: _isSaving ? null : (int? newValue) {
                            setState(() {
                              _selectedCityId = newValue;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _saveChanges,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFDB913),
                        disabledBackgroundColor: Colors.grey[400],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(27),
                        ),
                        elevation: 0,
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'Save Changes',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Cancel Button
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: OutlinedButton(
                      onPressed: _isSaving ? null : _cancel,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Colors.grey[300]!),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(27),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          color: _isSaving ? Colors.grey : Colors.grey[700],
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

          // Loading Overlay
          if (_isSaving)
            Container(
              color: Colors.black.withValues(alpha: 0.5),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    CircularProgressIndicator(color: Color(0xFFFDB913)),
                    SizedBox(height: 16),
                    Text(
                      'Saving changes...',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 4,
        context: context,
      ),
    );
  }

  Widget _buildTextField(
    IconData icon,
    String label,
    TextEditingController controller,
    String hint, {
    bool isEmail = false,
    bool isPhone = false,
    bool enabled = true,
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
            enabled: enabled && !_isSaving,
            keyboardType: isEmail
                ? TextInputType.emailAddress
                : (isPhone ? TextInputType.phone : TextInputType.text),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Colors.grey[400]),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              filled: !enabled,
              fillColor: !enabled ? Colors.grey[100] : null,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _countryController.dispose();
    super.dispose();
  }
}

