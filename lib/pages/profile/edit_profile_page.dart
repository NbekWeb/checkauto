import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../components/toast_service.dart';
import '../../services/profile/profile_service.dart';
import '../../colors.dart';

class EditProfilePage extends StatefulWidget {
  final Map<String, dynamic>? initialUserData;

  const EditProfilePage({
    super.key,
    this.initialUserData,
  });

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  
  Uint8List? _avatarBytes;
  String? _avatarUrl;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  void _loadInitialData() {
    if (widget.initialUserData != null) {
      _firstNameController.text = widget.initialUserData!['first_name'] ?? '';
      _lastNameController.text = widget.initialUserData!['last_name'] ?? '';
      
      // Format phone number for display
      String phone = widget.initialUserData!['phone_number'] ?? '';
      if (phone.isNotEmpty) {
        String digits = phone.replaceAll(RegExp(r'[^\d]'), '');
        if (digits.startsWith('8')) {
          digits = '7' + digits.substring(1);
        }
        if (digits.length == 11 && digits.startsWith('7')) {
          _phoneController.text = '+7 ${digits.substring(1, 4)} ${digits.substring(4, 7)} ${digits.substring(7, 9)} ${digits.substring(9)}';
        } else if (digits.length == 10) {
          _phoneController.text = '+7 ${digits.substring(0, 3)} ${digits.substring(3, 6)} ${digits.substring(6, 8)} ${digits.substring(8)}';
        } else {
          _phoneController.text = phone;
        }
      }
      
      _avatarUrl = widget.initialUserData!['avatar'];
    }
  }

  // Russian phone number formatter
  static final TextInputFormatter _phoneFormatter = TextInputFormatter.withFunction(
    (oldValue, newValue) {
      String text = newValue.text;
      
      // Remove all non-digits
      String digits = text.replaceAll(RegExp(r'[^\d]'), '');
      
      // Handle 8 at the start (convert to 7)
      if (digits.isNotEmpty && digits[0] == '8') {
        digits = '7' + digits.substring(1);
      }
      
      // Format: +7 XXX XXX XX XX
      if (digits.isEmpty) {
        return TextEditingValue(text: '');
      } else if (digits.length == 1) {
        // If first digit is 7 or 8
        if (digits[0] == '7' || digits[0] == '8') {
          return TextEditingValue(
            text: '+7',
            selection: TextSelection.collapsed(offset: 2),
          );
        } else {
          // If other digit, add +7 prefix
          return TextEditingValue(
            text: '+7 $digits',
            selection: TextSelection.collapsed(offset: 4),
          );
        }
      } else {
        // Limit to 11 digits (7 + 10) - maximum for Russian phone number
        if (digits.length > 11) {
          digits = digits.substring(0, 11);
        }
        
        // Ensure starts with 7
        if (digits[0] != '7') {
          digits = '7' + digits;
          // If adding 7 makes it longer than 11, truncate again
          if (digits.length > 11) {
            digits = digits.substring(0, 11);
          }
        }
        
        String formatted = '+7';
        if (digits.length > 1) {
          formatted += ' ${digits.substring(1, digits.length > 4 ? 4 : digits.length)}';
        }
        if (digits.length > 4) {
          formatted += ' ${digits.substring(4, digits.length > 7 ? 7 : digits.length)}';
        }
        if (digits.length > 7) {
          formatted += ' ${digits.substring(7, digits.length > 9 ? 9 : digits.length)}';
        }
        if (digits.length > 9) {
          formatted += ' ${digits.substring(9)}';
        }
        
        return TextEditingValue(
          text: formatted,
          selection: TextSelection.collapsed(offset: formatted.length),
        );
      }
    },
  );

  Future<void> _pickImage() async {
    try {
      // Check and request permission for photos/gallery
      PermissionStatus status;
      
      // For Android 13+ (API 33+), use photos permission
      // For iOS, use photos permission
      if (await Permission.photos.isGranted) {
        status = PermissionStatus.granted;
      } else {
        status = await Permission.photos.request();
      }
      
      // Fallback to storage permission for older Android versions
      if (status.isDenied || status.isPermanentlyDenied) {
        if (await Permission.storage.isGranted) {
          status = PermissionStatus.granted;
        } else {
          status = await Permission.storage.request();
        }
      }

      if (status.isGranted) {
        final XFile? image = await _imagePicker.pickImage(
          source: ImageSource.gallery,
          imageQuality: 80,
        );

        if (image != null) {
          final bytes = await image.readAsBytes();
          if (mounted) {
            setState(() {
              _avatarBytes = bytes;
              _avatarUrl = null; // Clear URL when new image is selected
            });
          }
        }
      } else if (status.isPermanentlyDenied) {
        if (mounted) {
          ToastService.showError(
            context,
            message: 'Для выбора изображения необходимо разрешить доступ к галерее в настройках приложения',
          );
          // Optionally open app settings
          await openAppSettings();
        }
      } else {
        if (mounted) {
          ToastService.showError(
            context,
            message: 'Необходимо разрешение для доступа к галерее',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ToastService.showError(context, message: 'Ошибка выбора изображения');
      }
    }
  }

  Future<void> _saveProfile() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Get phone number without formatting (remove spaces and +)
      String phoneNumber = _phoneController.text.replaceAll(RegExp(r'[^\d]'), '');
      // Ensure starts with 7 (Russian country code)
      if (phoneNumber.isNotEmpty) {
        if (phoneNumber.startsWith('8')) {
          phoneNumber = '7' + phoneNumber.substring(1);
        } else if (!phoneNumber.startsWith('7')) {
          phoneNumber = '7' + phoneNumber;
        }
      }

      final result = await ProfileService.updateUser(
        firstName: _firstNameController.text.trim().isNotEmpty
            ? _firstNameController.text.trim()
            : null,
        lastName: _lastNameController.text.trim().isNotEmpty
            ? _lastNameController.text.trim()
            : null,
        phoneNumber: phoneNumber.isNotEmpty ? phoneNumber : null,
        avatarBytes: _avatarBytes,
      );

      if (result['success'] == true) {
        ToastService.showSuccess(context, message: result['message']?.toString() ?? 'Профиль обновлен');
        if (mounted) {
          Navigator.pop(context, true); // Return true to indicate success
        }
      } else {
        ToastService.showError(
          context,
          message: result['message']?.toString() ?? 'Ошибка обновления профиля',
        );
      }
    } catch (e) {
      ToastService.showError(context, message: 'Ошибка сети. Попробуйте позже.');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: const Color(0xFF252F37),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Редактирование профиля',
          style: TextStyle(
            color: isDark ? AppColors.darkText : AppColors.lightText,
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              const SizedBox(height: 24),
              
              // Avatar Section
              GestureDetector(
                onTap: _pickImage,
                child: Stack(
                  children: [
                    ClipOval(
                      child: _avatarBytes != null
                          ? Image.memory(
                              _avatarBytes!,
                              width: 120,
                              height: 120,
                              fit: BoxFit.cover,
                            )
                          : (_avatarUrl != null && _avatarUrl!.isNotEmpty
                              ? Image.network(
                                  _avatarUrl!,
                                  width: 120,
                                  height: 120,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return _buildDefaultAvatar(isDark);
                                  },
                                )
                              : Image.asset(
                                  'assets/images/avatar.png',
                                  width: 120,
                                  height: 120,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return _buildDefaultAvatar(isDark);
                                  },
                                )),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF67824),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDark ? const Color(0xFF252F37) : Colors.white,
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Имя Input
              _buildInputField(
                label: 'Имя',
                controller: _firstNameController,
                placeholder: 'Укажите имя',
                isDark: isDark,
              ),
              
              const SizedBox(height: 16),
              
              // Фамилия Input
              _buildInputField(
                label: 'Фамилия',
                controller: _lastNameController,
                placeholder: 'Укажите фамилию',
                isDark: isDark,
              ),
              
              const SizedBox(height: 16),
              
              // Номер телефона Input
              _buildPhoneField(
                label: 'Номер телефона',
                controller: _phoneController,
                placeholder: '+7 999 999 99 99',
                isDark: isDark,
              ),
              
              const SizedBox(height: 32),
              
              // Сохранить Button
              Container(
                width: double.infinity,
                height: 48,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment(-0.9, -0.5),
                    end: Alignment(0.9, 0.5),
                    colors: [Color(0xFFF67824), Color(0xFFF6A523)],
                    stops: [-0.1034, 1.0747],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFF68324).withOpacity(0.3),
                      offset: const Offset(0, 4),
                      blurRadius: 12,
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _isLoading ? null : _saveProfile,
                    child: Center(
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text(
                              'Сохранить',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    required String placeholder,
    required bool isDark,
    TextInputType? keyboardType,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: isDark ? AppColors.darkText : AppColors.lightText,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF343F47) : const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            onChanged: onChanged,
            style: TextStyle(
              fontSize: 16,
              color: isDark ? AppColors.darkText : AppColors.lightText,
            ),
            decoration: InputDecoration(
              hintText: placeholder,
              hintStyle: TextStyle(
                fontSize: 16,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPhoneField({
    required String label,
    required TextEditingController controller,
    required String placeholder,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: isDark ? AppColors.darkText : AppColors.lightText,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF343F47) : const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.phone,
            inputFormatters: [_phoneFormatter],
            maxLength: 16, // +7 XXX XXX XX XX = 16 characters
            buildCounter: (context, {required currentLength, required isFocused, maxLength}) => null, // Hide counter
            style: TextStyle(
              fontSize: 16,
              color: isDark ? AppColors.darkText : AppColors.lightText,
            ),
            decoration: InputDecoration(
              hintText: placeholder,
              hintStyle: TextStyle(
                fontSize: 16,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
        ),
      ],
    );
  }


  Widget _buildDefaultAvatar(bool isDark) {
    return Container(
      width: 120,
      height: 120,
      color: isDark ? const Color(0xFF343F47) : const Color(0xFFF5F5F5),
      child: Icon(
        Icons.person,
        size: 60,
        color: isDark ? AppColors.darkGrey500 : AppColors.lightTextSecondary,
      ),
    );
  }
}

