import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../../components/dashboard/profile/profile_header.dart';
import '../../components/dashboard/profile/settings_section.dart';
import '../../components/dashboard/profile/help_section.dart';
import '../../components/dashboard/profile/theme_section.dart';
import '../../components/dashboard/profile/account_actions.dart';
import '../../components/dashboard/profile/legal_links.dart';
import '../../services/auth_service.dart';
import '../../services/profile/profile_service.dart';
import '../../constants/navigator_key.dart';
import '../profile/edit_profile_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _notificationsEnabled = true;
  bool _isDarkMode = true; // This will be synced with actual theme
  Map<String, dynamic>? _userData;
  String? _userCity; // User's current location from geolocation

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadUserLocation();
  }

  Future<void> _loadUserData() async {
    if (!mounted) return;

    final userData = await ProfileService.getUserOrFetch();
    
    if (mounted) {
      setState(() {
        _userData = userData;
      });
    }
  }

  Future<void> _loadUserLocation() async {
    try {
      // Check location permissions
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Get address from coordinates (reverse geocoding)
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final placemark = placemarks[0];
        // Format address: city, locality, or administrativeArea
        String address = placemark.locality ?? 
                        placemark.subAdministrativeArea ?? 
                        placemark.administrativeArea ?? 
                        'Неизвестно';
        
        if (mounted) {
          setState(() {
            _userCity = address;
          });
        }
      }
    } catch (e) {
      // Error getting location, keep default value
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    _isDarkMode = isDark;

    return Scaffold(
      backgroundColor: const Color(0xFF343F47),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Header Card
              Padding(
                padding: const EdgeInsets.only(top: 20, left: 16, right: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    ProfileHeader(
                      userName: _userData?['first_name'] != null && _userData?['last_name'] != null
                          ? '${_userData!['first_name']} ${_userData!['last_name']}'
                          : (_userData?['first_name'] ?? 'Ваше имя'),
                      userCity: _userCity ?? 'Ваш город',
                      userId: _userData?['id']?.toString() ?? '511245',
                      avatarUrl: _userData?['avatar'],
                      showEditButton: _hasUserData(),
                      onEditPressed: _handleFillData,
                    ),
                    // Fill Data Button - faqat first_name va last_name null/bo'sh bo'lsa ko'rsatiladi
                    if (!_hasUserData()) ...[
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.only(
                          left: 96,
                        ), // Avatar (80) + gap (16) = 96
                        child: ProfileHeader.buildFillDataButton(
                          context,
                          onPressed: _handleFillData,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // Settings, Help, Theme, Account Actions - Bitta wrapper (to'liq ekran)
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFF1E272F),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                child: Column(
                  children: [
                    SettingsSection(
                      vehicleCount: 1,
                      notificationsEnabled: _notificationsEnabled,
                      onGarageTap: _handleGarageTap,
                      onHistoryTap: _handleHistoryTap,
                      onNotificationsChanged: (value) {
                        setState(() {
                          _notificationsEnabled = value;
                        });
                      },
                    ),
                    HelpSection(
                      onFaqTap: _handleFaqTap,
                      onSupportTap: _handleSupportTap,
                    ),
                    ThemeSection(
                      isDarkMode: _isDarkMode,
                      onThemeChanged: (isDark) {
                        // TODO: Implement theme switching
                        // For now, just update local state
                        setState(() {
                          _isDarkMode = isDark;
                        });
                      },
                    ),
                    AccountActions(
                      onLogoutTap: _handleLogout,
                      onDeleteAccountTap: _handleDeleteAccount,
                    ),
                    LegalLinks(
                      onPrivacyPolicyTap: _handlePrivacyPolicy,
                      onTermsOfUseTap: _handleTermsOfUse,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Check if user has filled first_name and last_name
  bool _hasUserData() {
    final firstName = _userData?['first_name']?.toString().trim();
    final lastName = _userData?['last_name']?.toString().trim();
    
    // Return true if both first_name and last_name are not null and not empty
    return firstName != null && 
           firstName.isNotEmpty && 
           lastName != null && 
           lastName.isNotEmpty;
  }

  void _handleFillData() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfilePage(
          initialUserData: _userData,
        ),
      ),
    );
    
    // Reload user data if profile was updated
    if (result == true) {
      _loadUserData();
    }
  }

  void _handleGarageTap() {
    // TODO: Navigate to garage page
  }

  void _handleHistoryTap() {
    // TODO: Navigate to history page
  }

  void _handleFaqTap() {
    // TODO: Navigate to FAQ page
  }

  void _handleSupportTap() {
    // TODO: Navigate to support page
  }

  void _handleLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) {
        final screenWidth = MediaQuery.of(context).size.width;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        
        return AlertDialog(
          backgroundColor: const Color(0xFF252F37),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          content: SizedBox(
            width: screenWidth * 0.9,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Выйти из аккаунта?',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Вы сможете зайти в аккаунт в любое время по номеру телефона',
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white70 : Colors.black87,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text(
                        'Остаться',
                        style: TextStyle(
                          fontSize: 16,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: Text(
                        'Выйти',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (shouldLogout == true) {
      await AuthService.logout();
      if (context.mounted && navigatorKey.currentState != null) {
        navigatorKey.currentState!.pushNamedAndRemoveUntil(
          '/steps',
          (route) => false,
        );
      }
    }
  }

  void _handleDeleteAccount() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить аккаунт'),
        content: const Text(
          'Вы уверены, что хотите удалить аккаунт? Это действие нельзя отменить.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      // TODO: Implement account deletion
    }
  }

  void _handlePrivacyPolicy() {
    // TODO: Show privacy policy
  }

  void _handleTermsOfUse() {
    // TODO: Show terms of use
  }
}
