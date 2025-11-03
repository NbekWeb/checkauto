import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../api.dart';

class ProfileService {
  static final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static const String _userDataKey = 'user_data';

  // Get user data from API
  static Future<Map<String, dynamic>?> getUser() async {
    try {
      final response = await ApiService.request(
        url: 'auth/user/',
        method: 'GET',
        open: false, // Requires authentication
      );

      if (response.statusCode == 200 && response.data != null) {
        final userData = response.data is Map<String, dynamic>
            ? response.data as Map<String, dynamic>
            : {'data': response.data};

        // Save user data to storage
        await saveUserData(userData);

        return userData;
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  // Save user data to storage
  static Future<void> saveUserData(Map<String, dynamic> userData) async {
    try {
      final jsonString = jsonEncode(userData);
      await _storage.write(key: _userDataKey, value: jsonString);
    } catch (e) {
      // Error saving user data
    }
  }

  // Get user data from storage
  static Future<Map<String, dynamic>?> getUserDataFromStorage() async {
    try {
      final jsonString = await _storage.read(key: _userDataKey);
      if (jsonString != null) {
        return jsonDecode(jsonString) as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Clear user data from storage
  static Future<void> clearUserData() async {
    try {
      await _storage.delete(key: _userDataKey);
    } catch (e) {
      // Error clearing user data
    }
  }

  // Get user and fetch if not in storage
  static Future<Map<String, dynamic>?> getUserOrFetch() async {
    // First try to get from storage
    final storedData = await getUserDataFromStorage();
    if (storedData != null) {
      return storedData;
    }

    // If not in storage, fetch from API
    return await getUser();
  }

  // Update user profile
  static Future<Map<String, dynamic>> updateUser({
    String? firstName,
    String? lastName,
    String? phoneNumber,
    Uint8List? avatarBytes,
  }) async {
    try {
      Map<String, dynamic> requestData = {};
      
      if (firstName != null) {
        requestData['first_name'] = firstName;
      }
      if (lastName != null) {
        requestData['last_name'] = lastName;
      }
      if (phoneNumber != null) {
        requestData['phone_number'] = phoneNumber;
      }
      if (avatarBytes != null) {
        requestData['avatar'] = avatarBytes;
      }

      final response = await ApiService.uploadFile(
        url: 'auth/user/',
        method: 'PATCH',
        data: requestData,
        open: false, // Requires authentication
      );

      if (response.statusCode == 200) {
        final userData = response.data is Map<String, dynamic>
            ? response.data as Map<String, dynamic>
            : {'data': response.data};

        // Save updated user data to storage
        await saveUserData(userData);

        return {
          'success': true,
          'message': 'Профиль успешно обновлен',
          'data': userData,
        };
      } else {
        return {
          'success': false,
          'message': 'Не удалось обновить профиль',
          'error': response.data,
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Ошибка сети. Попробуйте позже.',
        'error': e.toString(),
      };
    }
  }
}

