import 'package:flutter/material.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_storage.dart';
import '../../../core/constants/api_endpoints.dart';

class AuthProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  bool _isLoading = false;
  String? _error;
  Map<String, dynamic>? _currentUser;

  bool get isLoading => _isLoading;
  String? get error => _error;
  Map<String, dynamic>? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    String? address,
  }) async {
    _setLoading(true);
    try {
      final response = await _apiClient.post(
        ApiEndpoints.register,
        data: {
          'full_name': fullName,
          'email': email,
          'password': password,
          if (address != null && address.isNotEmpty) 'address': address,
        },
      );

      if (response.data['success']) {
        final tokens = response.data['data']['tokens'];
        final user = response.data['data']['user'];

        await SecureStorage.saveAccessToken(tokens['accessToken']);
        await SecureStorage.saveRefreshToken(tokens['refreshToken']);
        await SecureStorage.saveUserData(user);

        _currentUser = user;
        _setLoading(false);
        return true;
      }

      _setLoading(false);
      return false;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    try {
      final response = await _apiClient.post(
        ApiEndpoints.login,
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.data['success']) {
        final tokens = response.data['data']['tokens'];
        final user = response.data['data']['user'];

        await SecureStorage.saveAccessToken(tokens['accessToken']);
        await SecureStorage.saveRefreshToken(tokens['refreshToken']);
        await SecureStorage.saveUserData(user);

        _currentUser = user;
        _setLoading(false);
        return true;
      }

      _setLoading(false);
      return false;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _apiClient.post(ApiEndpoints.logout);
    } catch (e) {
      // Continue with logout even if API call fails
    }

    await SecureStorage.clearAll();
    _currentUser = null;
    notifyListeners();
  }

  Future<bool> checkAuth() async {
    final token = await SecureStorage.getAccessToken();
    final userData = SecureStorage.getUserData();

    if (token != null && userData != null) {
      _currentUser = userData;
      notifyListeners();
      return true;
    }

    return false;
  }

  void _setLoading(bool value) {
    _isLoading = value;
    _error = null;
    notifyListeners();
  }

  void _setError(String message) {
    _error = message;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}