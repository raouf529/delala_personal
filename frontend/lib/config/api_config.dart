class ApiConfig {
  // Change this to your Laravel API URL
  static const String baseUrl = 'https://dellala-app.up.railway.app/api';
  
  // Auth Endpoints
  static const String register = '$baseUrl/auth/register';
  static const String login = '$baseUrl/auth/login';
  static const String logout = '$baseUrl/auth/logout';
  static const String user = '$baseUrl/auth/user';
  static const String updateProfile = '$baseUrl/auth/profile';
  static const String verifyEmail = '$baseUrl/auth/verify-email';
  
  // Password Reset Endpoints
  static const String forgotPassword = '$baseUrl/auth/password/forgot';
  static const String verifyToken = '$baseUrl/auth/password/verify-token';
  static const String resetPassword = '$baseUrl/auth/password/reset';
  static const String changePassword = '$baseUrl/auth/password/change';
  
  // Chat Endpoints
  static const String chats = '$baseUrl/chats';
  static String chatMessages(String chatId) => '$baseUrl/chats/$chatId/messages';
  static String markMessageRead(String chatId, String messageId) => '$baseUrl/chats/$chatId/messages/$messageId/read';
  static String markAllMessagesRead(String chatId) => '$baseUrl/chats/$chatId/messages/mark-all-read';
  
  // Headers
  static Map<String, String> headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  
  static Map<String, String> authHeaders(String token) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }
}