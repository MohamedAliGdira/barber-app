import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxBool isAdmin = false.obs;
  final RxString authToken = ''.obs;
  final RxString refreshToken = ''.obs;
  final RxString userId = ''.obs;
  final RxString username = ''.obs;

  final String baseUrl = 'http://10.0.2.2:3000'; // Replace with your API URL

  @override
  void onInit() {
    super.onInit();
    checkLoginStatus();
  }

  Future<void> checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('authToken');
    final String? refresh = prefs.getString('refreshToken');
    final bool? admin = prefs.getBool('isAdmin');
    final String? id = prefs.getString('userId');

    if (token != null && refresh != null) {
      authToken.value = token;
      refreshToken.value = refresh;
      isAdmin.value = admin ?? false;
      userId.value = id ?? '';
    }
  }

  Future<bool> login(String identifier, String password, {bool adminLogin = false}) async {
    try {
      isLoading(true);

      final String endpoint = adminLogin ? '/admin/login' : '/users/login';
      final response = await http.post(
        Uri.parse('$baseUrl$endpoint'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'identifier': identifier,
          'password': password,
        }),
      );

      print('Response status: ${response.statusCode}');
      print('Response headers: ${response.headers}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        // Extract tokens from headers
        final accessToken = response.headers['x-access-token'];
        final refreshToken = response.headers['x-refresh-token'];

        if (accessToken != null && refreshToken != null) {
          authToken.value = accessToken;
          this.refreshToken.value = refreshToken;
          isAdmin.value = adminLogin;

          // Extract user info from the access token
          final userInfo = _decodeJwtToken(accessToken);
          if (userInfo != null) {
            userId.value = userInfo['id'] ?? '';
            username.value = userInfo['username'] ?? '';
          }

          // Save tokens and user info to shared preferences
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('authToken', accessToken);
          await prefs.setString('refreshToken', refreshToken);
          await prefs.setBool('isAdmin', adminLogin);
          await prefs.setString('userId', userId.value);
          await prefs.setString('username', username.value);

          Get.snackbar('Success', 'Connexion réussie');
          return true;
        } else {
          Get.snackbar('Error', 'Tokens not received from server');
          return false;
        }
      } else {
        // Handle error responses
        final responseData = json.decode(response.body);
        Get.snackbar('Error', responseData['message'] ?? 'Login failed');
        return false;
      }
    } catch (e) {
      print('Login error: $e');
      Get.snackbar('Error', 'An error occurred during login: $e');
      return false;
    } finally {
      isLoading(false);
    }
  }

  // Decode JWT token to extract user information
  Map<String, dynamic>? _decodeJwtToken(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) {
        return null;
      }

      final payload = _decodeBase64(parts[1]);
      final payloadMap = json.decode(payload);

      print('Decoded JWT payload: $payloadMap');

      return {
        'id': payloadMap['id']?.toString() ?? '',
        'username': payloadMap['username']?.toString() ?? '',
        'role': payloadMap['role']?.toString() ?? '',
      };
    } catch (e) {
      print('Error decoding JWT: $e');
      return null;
    }
  }

  String _decodeBase64(String str) {
    String output = str.replaceAll('-', '+').replaceAll('_', '/');

    switch (output.length % 4) {
      case 0:
        break;
      case 2:
        output += '==';
        break;
      case 3:
        output += '=';
        break;
    }

    return utf8.decode(base64Url.decode(output));
  }

  Future<bool> signup(String email, String username, String password, String phone, {String fullName = ''}) async {
    try {
      isLoading(true);

      final response = await http.post(
        Uri.parse('$baseUrl/users/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'username': username,
          'password': password,
          'phone': phone,
          'fullName': fullName,
        }),
      );

      if (response.statusCode == 200) {
        // Extract tokens from headers for auto-login after signup
        final accessToken = response.headers['x-access-token'];
        final refreshToken = response.headers['x-refresh-token'];

        // Extract user ID from response body
        final responseData = json.decode(response.body);
        final String? id = responseData['user']?['id'] ?? responseData['id'];

        if (accessToken != null && refreshToken != null && id != null) {
          authToken.value = accessToken;
          this.refreshToken.value = refreshToken;
          isAdmin.value = false;
          userId.value = id;

          // Save tokens and user ID to shared preferences
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('authToken', accessToken);
          await prefs.setString('refreshToken', refreshToken);
          await prefs.setBool('isAdmin', false);
          await prefs.setString('userId', id);

          return true;
        }
      }

      // Handle error responses
      final responseData = json.decode(response.body);
      Get.snackbar('Error', responseData['message'] ?? 'Signup failed');
      return false;
    } catch (e) {
      print(e);
      Get.snackbar('Error', 'An error occurred during signup: $e');
      return false;
    } finally {
      isLoading(false);
    }
  }

  Future<bool> googleSignIn(String providerName, String providerUserId, String email,
      String name, {String imageUrl = ''}) async {
    try {
      isLoading(true);

      final response = await http.post(
        Uri.parse('$baseUrl/user/login/google'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'providerName': providerName,
          'providerUserId': providerUserId,
          'email': email,
          'fullName': name,
          'imageUrl': imageUrl,
          'isNewUser': true,
        }),
      );

      if (response.statusCode == 200) {
        // Extract tokens from headers
        final accessToken = response.headers['x-access-token'];
        final refreshToken = response.headers['x-refresh-token'];

        // Extract user ID from response body
        final responseData = json.decode(response.body);
        final String? id = responseData['user']?['id'] ?? responseData['id'];

        if (accessToken != null && refreshToken != null && id != null) {
          authToken.value = accessToken;
          this.refreshToken.value = refreshToken;
          isAdmin.value = false;
          userId.value = id;

          // Save tokens and user ID to shared preferences
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('authToken', accessToken);
          await prefs.setString('refreshToken', refreshToken);
          await prefs.setBool('isAdmin', false);
          await prefs.setString('userId', id);

          return true;
        }
      }

      // Handle error responses
      final responseData = json.decode(response.body);
      Get.snackbar('Error', responseData['message'] ?? 'Google sign-in failed');
      return false;
    } catch (e) {
      Get.snackbar('Error', 'An error occurred during Google sign-in: $e');
      return false;
    } finally {
      isLoading(false);
    }
  }

  Future<bool> forgotPassword(String email) async {
    try {
      isLoading(true);

      final response = await http.post(
        Uri.parse('$baseUrl/user/forgot-password'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email}),
      );

      if (response.statusCode == 201) {
        Get.snackbar('Success', 'Password reset link sent to your email');
        return true;
      }

      // Handle error responses
      final responseData = json.decode(response.body);
      Get.snackbar('Error', responseData['message'] ?? 'Password reset failed');
      return false;
    } catch (e) {
      Get.snackbar('Error', 'An error occurred during password reset: $e');
      return false;
    } finally {
      isLoading(false);
    }
  }

  Future<bool> resetPassword(String token, String newPassword) async {
    try {
      isLoading(true);

      final response = await http.post(
        Uri.parse('$baseUrl/user/reset-password/$token'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'password': newPassword}),
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Password reset successfully');
        return true;
      }

      // Handle error responses
      final responseData = json.decode(response.body);
      Get.snackbar('Error', responseData['message'] ?? 'Password reset failed');
      return false;
    } catch (e) {
      Get.snackbar('Error', 'An error occurred during password reset: $e');
      return false;
    } finally {
      isLoading(false);
    }
  }

  Future<void> logout() async {
    authToken.value = '';
    refreshToken.value = '';
    isAdmin.value = false;
    userId.value = '';

    // Remove tokens from shared preferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('authToken');
    await prefs.remove('refreshToken');
    await prefs.remove('isAdmin');
    await prefs.remove('userId');

    Get.offAllNamed('/login');
  }

  Future<String?> refreshAuthToken() async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/user/refresh_token'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'refreshToken': refreshToken.value}),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['success'] == true) {
          final newToken = responseData['accessToken'];
          authToken.value = newToken;

          // Save new token to shared preferences
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('authToken', newToken);

          return newToken;
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}