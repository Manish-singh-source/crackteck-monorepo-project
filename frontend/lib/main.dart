import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import 'core/colors.dart';
import 'core/constants.dart';
import 'providers/auth_provider.dart';
import 'providers/sdui_provider.dart';
import 'services/api_service.dart';
import 'sdui/sdui_renderer.dart';
import 'screens/splash_screen.dart';
import 'screens/sdui_screen.dart';
import 'screens/coming_soon_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize services
  ApiService().initialize();
  SduiRenderer().initialize();

  runApp(const CrackTechApp());
}

class CrackTechApp extends StatelessWidget {
  const CrackTechApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..initialize()),
        ChangeNotifierProvider(create: (_) => SduiProvider()),
      ],
      child: MaterialApp.router(
        title: AppConstants.appName,
        theme: AppTheme.lightTheme,
        routerConfig: _router,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

// Router configuration
final GoRouter _router = GoRouter(
  initialLocation: AppConstants.splashRoute,
  routes: [
    // Splash Screen
    GoRoute(
      path: AppConstants.splashRoute,
      builder: (context, state) => const SplashScreen(),
    ),

    // Role Selection Screen (SDUI)
    GoRoute(
      path: AppConstants.roleSelectRoute,
      builder: (context, state) => const SduiScreen(
        pageName: AppConstants.roleSelectionPage,
        title: 'Select Role',
      ),
    ),

    // Executive Login Screen (SDUI)
    GoRoute(
      path: AppConstants.loginExecRoute,
      builder: (context, state) => const SduiScreen(
        pageName: AppConstants.loginExecPage,
        title: 'Executive Login',
      ),
    ),

    // Delivery Login Screen (SDUI)
    GoRoute(
      path: AppConstants.loginDeliveryRoute,
      builder: (context, state) => const SduiScreen(
        pageName: AppConstants.loginDeliveryPage,
        title: 'Delivery Login',
      ),
    ),

    // Sales Login Screen (SDUI)
    GoRoute(
      path: AppConstants.loginSalesRoute,
      builder: (context, state) => const SduiScreen(
        pageName: AppConstants.loginSalesPage,
        title: 'Sales Login',
      ),
    ),

    // OTP Screen (SDUI)
    GoRoute(
      path: AppConstants.otpRoute,
      builder: (context, state) {
        // Pass role arguments to screen
        final extra = state.extra as Map<String, dynamic>?;
        return SduiScreen(
          pageName: AppConstants.otpPage,
          title: 'Verify OTP',
          key: ValueKey(
            'otp_${extra?['role']}_${DateTime.now().millisecondsSinceEpoch}',
          ),
        );
      },
    ),

    // Signup Screen (SDUI)
    GoRoute(
      path: AppConstants.signupRoute,
      builder: (context, state) {
        // Pass role arguments to screen
        final extra = state.extra as Map<String, dynamic>?;
        return SduiScreen(
          pageName: AppConstants.signupPage,
          title: 'Sign Up',
          key: ValueKey(
            'signup_${extra?['role']}_${DateTime.now().millisecondsSinceEpoch}',
          ),
        );
      },
    ),

    // Location Screen (SDUI)
    GoRoute(
      path: AppConstants.locationRoute,
      builder: (context, state) {
        // Pass role arguments to screen
        final extra = state.extra as Map<String, dynamic>?;
        return SduiScreen(
          key: ValueKey(
            'location_${extra?['role']}_${DateTime.now().millisecondsSinceEpoch}',
          ),
          pageName: AppConstants.locationPage,
          title: 'Select Location',
        );
      },
    ),

    // Sales Dashboard Screen (SDUI)
    GoRoute(
      path: AppConstants.dashboardRoute,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return SduiScreen(
          key: ValueKey(
            'sales_dashboard_${extra?['role']}_${DateTime.now().millisecondsSinceEpoch}',
          ),
          pageName: 'sales/dashboard',
          title: 'Sales Dashboard',
        );
      },
    ),

    // Sales Routes
    GoRoute(
      path: '/sales/tasks',
      builder: (context, state) => const ComingSoonScreen(title: 'Tasks'),
    ),
    GoRoute(
      path: '/sales/details',
      builder: (context, state) =>
          const ComingSoonScreen(title: 'Sales Details'),
    ),
    GoRoute(
      path: '/notifications',
      builder: (context, state) =>
          const ComingSoonScreen(title: 'Notifications'),
    ),
  ],
);
