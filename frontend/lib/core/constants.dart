/// Core constants for the CrackTech SDUI app
class AppConstants {
  // App Information
  static const String appName = 'CrackTech';
  static const String appVersion = '1.0.0';

  // API Configuration
  static const String baseUrl =
      'http://10.0.2.2:8000/api/v1/'; // Android emulator host
  static const String sduiEndpoint = '/sdui';
  static const String authEndpoint = '/auth';

  // Route Names
  static const String splashRoute = '/';
  static const String roleSelectRoute = '/role-select';
  static const String loginExecRoute = '/login-exec';
  static const String loginDeliveryRoute = '/login-delivery';
  static const String loginSalesRoute = '/login-sales';
  static const String otpRoute = '/otp';
  static const String signupRoute = '/signup';
  static const String locationRoute = '/location';
  static const String dashboardRoute = '/dashboard';

  // SDUI Page Names
  static const String roleSelectionPage = 'role-selection';
  static const String loginExecPage = 'login-exec';
  static const String loginDeliveryPage = 'login-delivery';
  static const String loginSalesPage = 'login-sales';
  static const String otpPage = 'otp';
  static const String signupPage = 'signup';
  static const String locationPage = 'location';

  // User Roles
  static const String roleExecutive = 'executive';
  static const String roleDelivery = 'delivery';
  static const String roleSales = 'sales';

  // Storage Keys
  static const String selectedRoleKey = 'selected_role';
  static const String userTokenKey = 'user_token';
  static const String isLoggedInKey = 'is_logged_in';

  // Timeouts
  static const int splashDuration = 3; // seconds
  static const int apiTimeout = 30; // seconds

  // Asset Paths
  static const String logoPath = 'assets/images/logo.png';
  static const String iconsPath = 'assets/icons/';
  static const String sduiPath = 'assets/sdui/';
}
