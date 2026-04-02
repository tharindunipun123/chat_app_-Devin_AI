class AppConfig {
  // Change this to your backend server URL
  static const String baseUrl = 'http://10.0.2.2:5000'; // Android emulator
  // static const String baseUrl = 'http://localhost:5000'; // iOS simulator / web
  // static const String baseUrl = 'http://YOUR_IP:5000'; // Physical device

  static const String apiUrl = baseUrl;
  static const String socketUrl = baseUrl;
  static const String uploadsUrl = '$baseUrl/uploads';

  // API Endpoints
  static const String registerEndpoint = '/auth/register';
  static const String loginEndpoint = '/auth/login';
  static const String profileEndpoint = '/auth/profile';
  static const String usersEndpoint = '/users';
  static const String messagesEndpoint = '/messages';
  static const String conversationsEndpoint = '/messages/conversations';
}
