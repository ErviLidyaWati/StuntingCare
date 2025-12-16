class AppConfig {
  static const String appName = 'StuntingCare';
 //  static const String apiBaseUrl = 'http://10.0.2.2:3000/api'; // Android emulator
  static const String apiBaseUrl = 'http://10.176.173.73:3000/api'; // HP fisik

  // static const String apiBaseUrl = 'http://localhost:3000/api'; // iOS simulator
  // static const String apiBaseUrl = 'https://your-api.com/api'; // Production

  static const int connectTimeout = 30000;
  static const int receiveTimeout = 30000;

  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userDataKey = 'user_data';
  static const String isOnboardedKey = 'is_onboarded';
}