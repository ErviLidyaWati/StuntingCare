import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../config/app_config.dart';

class SecureStorage {
  static late FlutterSecureStorage _secureStorage;
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _secureStorage = const FlutterSecureStorage();
    _prefs = await SharedPreferences.getInstance();
  }

  // Secure storage for tokens
  static Future<void> saveAccessToken(String token) async {
    await _secureStorage.write(key: AppConfig.accessTokenKey, value: token);
  }

  static Future<String?> getAccessToken() async {
    return await _secureStorage.read(key: AppConfig.accessTokenKey);
  }

  static Future<void> saveRefreshToken(String token) async {
    await _secureStorage.write(key: AppConfig.refreshTokenKey, value: token);
  }

  static Future<String?> getRefreshToken() async {
    return await _secureStorage.read(key: AppConfig.refreshTokenKey);
  }

  static Future<void> clearTokens() async {
    await _secureStorage.delete(key: AppConfig.accessTokenKey);
    await _secureStorage.delete(key: AppConfig.refreshTokenKey);
  }

  // Shared preferences for user data
  static Future<void> saveUserData(Map<String, dynamic> userData) async {
    await _prefs.setString(AppConfig.userDataKey, json.encode(userData));
  }

  static Map<String, dynamic>? getUserData() {
    final data = _prefs.getString(AppConfig.userDataKey);
    if (data != null) {
      return json.decode(data) as Map<String, dynamic>;
    }
    return null;
  }

  static Future<void> clearUserData() async {
    await _prefs.remove(AppConfig.userDataKey);
  }

  // Onboarding status
  static Future<void> setOnboarded(bool value) async {
    await _prefs.setBool(AppConfig.isOnboardedKey, value);
  }

  static bool isOnboarded() {
    return _prefs.getBool(AppConfig.isOnboardedKey) ?? false;
  }

  // Clear all data
  static Future<void> clearAll() async {
    await clearTokens();
    await clearUserData();
  }
}