import 'dart:ui';

class AppConstants {
  // App Info
  static const String appName = 'AgriSmart';
  static const String tagline = 'Connecting Farmers with AI';
  
  // Colors
  static const primaryGreen = Color(0xFF2E7D32);
  static const accentYellow = Color(0xFFFFD54F);
  static const lightGreen = Color(0xFFF1F8E9);
  static const lightYellow = Color(0xFFFFF9C4);
  
  // API Endpoints (Replace with your actual endpoints)
  static const String baseUrl = 'https://AIzaSyCUNfBWU1e-tMV_mcobkrRcVgL9SKAx4ko/api';
  static const String cropDiagnosisEndpoint = '/crop/diagnose';
  static const String marketPricesEndpoint = '/market/prices';
  static const String schemesEndpoint = '/schemes';
  static const String chatEndpoint = '/chat';
  
  // Storage Keys
  static const String keyLanguage = 'selected_language';
  static const String keyUserId = 'user_id';
  static const String keyUserToken = 'user_token';
  static const String keyUserData = 'user_data';
}