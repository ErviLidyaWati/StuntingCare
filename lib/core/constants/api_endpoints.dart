class ApiEndpoints {
  // Auth
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String refreshToken = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String forgotPassword = '/auth/forgot-password';
  static const String verifyOtp = '/auth/verify-otp';
  static const String resetPassword = '/auth/reset-password';

  // Users
  static const String userProfile = '/users/profile';

  // Children
  static const String children = '/children';
  static String childDetail(String id) => '/children/$id';

  // Growth
  static const String growth = '/growth';
  static String growthHistory(String childId) => '/growth/history/$childId';
  static String growthChart(String childId) => '/growth/chart/$childId';
  static String growthDetail(String id) => '/growth/$id';

  // Education
  static const String educationCategories = '/education/categories';
  static String educationCategory(String id) => '/education/categories/$id';
  static String categoryArticles(String categoryId) => '/education/categories/$categoryId/articles';
  static const String educationArticles = '/education/articles';
  static String articleDetail(String id) => '/education/articles/$id';
  static const String searchArticles = '/education/search';
  static const String bookmarks = '/education/bookmarks';

  // Chat
  static const String chatSessions = '/chat/sessions';
  static String chatSession(String id) => '/chat/sessions/$id';
  static String chatMessages(String id) => '/chat/sessions/$id/messages';
  static const String sendMessage = '/chat/messages';
}