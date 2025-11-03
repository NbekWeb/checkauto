import 'api.dart';
import 'profile/profile_service.dart';

class AuthService {
  static Future<Map<String, dynamic>> loginApi(
    String identifier,
    String role,
  ) async {
    try {
      final requestData = {'identifier': identifier, 'role': role};

      final response = await ApiService.request(
        url: 'auth/login/',
        method: 'POST',
        data: requestData,
        open: true,
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'SMS код успешно отправлен',
          'data': response.data,
        };
      } else {
        return {
          'success': false,
          'message': 'Не удалось отправить SMS код',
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

  // Verify SMS code
  static Future<Map<String, dynamic>> verifyCode(
    String identifier,
    String code,
    String role,
  ) async {
    try {
      final requestData = {
        'identifier': identifier,
        'sms_code': code,
        'role': role,
      };

      final response = await ApiService.request(
        url: 'auth/check-sms-code/',
        method: 'POST',
        data: requestData,
        open: true, // This endpoint doesn't require authentication
      );

      if (response.statusCode == 200) {
        String? accessToken;
        if (response.data != null) {
          if (response.data['tokens'] != null &&
              response.data['tokens']['access'] != null) {
            accessToken = response.data['tokens']['access'];
          } else if (response.data['access_token'] != null) {
            accessToken = response.data['access_token'];
          }

          if (accessToken != null) {
            // Save token to both memory and storage
            await ApiService.saveToken(accessToken);
            // Save role to storage
            await ApiService.saveRole(role);
          }
        }

        return {
          'success': true,
          'message': response.data['message'] ?? 'Код успешно подтвержден',
          'data': response.data,
        };
      } else {
        return {
          'success': false,
          'message': 'Неверный код подтверждения',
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

  // Logout
  static Future<Map<String, dynamic>> logout() async {
    // Always clear local data first, regardless of API response
    await ApiService.saveToken(null);
    await ApiService.saveRole(null);
    await ProfileService.clearUserData();

    try {
      final response = await ApiService.request(
        url: 'auth/logout/',
        method: 'POST',
      );

      return {
        'success': true,
        'message': 'Выход выполнен успешно',
        'data': response.data,
      };
    } catch (e) {
      // Even if API fails, logout is successful locally
      return {
        'success': true,
        'message': 'Выход выполнен успешно',
        'error': e.toString(),
      };
    }
  }
}
