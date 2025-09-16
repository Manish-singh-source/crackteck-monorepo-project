import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../core/colors.dart';
import '../providers/auth_provider.dart';
import '../providers/sdui_provider.dart';
import '../sdui/sdui_renderer.dart';

/// Generic SDUI Screen that renders server-driven UI
class SduiScreen extends StatefulWidget {
  final String pageName;
  final String? title;

  const SduiScreen({super.key, required this.pageName, this.title});

  @override
  State<SduiScreen> createState() => _SduiScreenState();
}

class _SduiScreenState extends State<SduiScreen> {
  final SduiRenderer _renderer = SduiRenderer();
  Map<String, dynamic>? _pageData;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    debugPrint('SDUI Screen: initState called for page: ${widget.pageName}');

    // Check role safety before proceeding
    _checkRoleSafety();

    // Set callback for form data changes
    _renderer.setFormDataChangeCallback(() {
      debugPrint('SDUI Screen: Form data changed callback triggered');
      if (mounted) {
        debugPrint('SDUI Screen: Calling setState to rebuild screen');
        setState(() {});
        debugPrint('SDUI Screen: setState called');
      } else {
        debugPrint('SDUI Screen: Widget not mounted, skipping setState');
      }
    });

    // Also set the direct setState callback
    _renderer.setSetStateCallback(() {
      debugPrint('SDUI Screen: Direct setState callback triggered');
      if (mounted) {
        debugPrint('SDUI Screen: Calling setState to rebuild screen (direct)');
        setState(() {});
        debugPrint('SDUI Screen: setState called (direct)');
      } else {
        debugPrint(
          'SDUI Screen: Widget not mounted, skipping setState (direct)',
        );
      }
    });
    // Use post-frame callback to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPageData();
    });

    debugPrint('SDUI Screen: Callbacks set for page: ${widget.pageName}');
  }

  @override
  void dispose() {
    // Clear the callbacks to prevent memory leaks
    _renderer.setFormDataChangeCallback(null);
    _renderer.setSetStateCallback(null);
    super.dispose();
  }

  /// Check role safety and handle missing role scenarios
  void _checkRoleSafety() {
    try {
      // Get role from GoRouter extra parameter first
      String? routeRole;
      try {
        final routerState = GoRouterState.of(context);
        final extra = routerState.extra as Map<String, dynamic>?;
        routeRole = extra?['role'];
      } catch (e) {
        debugPrint('SDUI Screen: Could not get GoRouter extra: $e');
        // Fallback to ModalRoute arguments
        final args = ModalRoute.of(context)?.settings.arguments as Map?;
        routeRole = args?['role'];
      }

      debugPrint('SDUI Screen: Role Safety Check for page: ${widget.pageName}');
      debugPrint('SDUI Screen: Route arguments role: $routeRole');

      // Get role from AuthProvider
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final providerRole = authProvider.selectedRole;

      debugPrint('SDUI Screen: AuthProvider role: $providerRole');

      // Determine which role to use
      String? finalRole = routeRole ?? providerRole;

      debugPrint('SDUI Screen: Final role determined: $finalRole');

      // Check if role is missing for screens that require it
      if (_requiresRole() && finalRole == null) {
        debugPrint(
          'SDUI Screen: ERROR - Role is required but missing for page: ${widget.pageName}',
        );
        _handleMissingRole();
        return;
      }

      // If we have a role from route arguments, update AuthProvider
      if (routeRole != null && routeRole != providerRole) {
        debugPrint(
          'SDUI Screen: Updating AuthProvider with route role: $routeRole',
        );
        authProvider.setSelectedRole(routeRole);
      }

      debugPrint(
        'SDUI Screen: Role safety check passed for page: ${widget.pageName}, role: $finalRole',
      );
    } catch (e) {
      debugPrint('SDUI Screen: Error during role safety check: $e');
      if (_requiresRole()) {
        _handleMissingRole();
      }
    }
  }

  /// Check if current page requires a role
  bool _requiresRole() {
    // Pages that don't require role
    const noRolePages = ['role-selection', 'splash'];

    return !noRolePages.contains(widget.pageName);
  }

  /// Handle missing role scenario
  void _handleMissingRole() {
    debugPrint(
      'SDUI Screen: Handling missing role - redirecting to role selection',
    );

    // Show error dialog and redirect to role selection
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: const Text('Role Required'),
            content: const Text(
              'Role not found. Please reselect your role to continue.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  context.go('/role-select');
                },
                child: const Text('Select Role'),
              ),
            ],
          ),
        );
      }
    });
  }

  Future<void> _loadPageData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final sduiProvider = Provider.of<SduiProvider>(context, listen: false);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final role = authProvider.selectedRole;

      debugPrint(
        'SDUI Screen: Loading page data for ${widget.pageName} with role: $role',
      );

      final data = await sduiProvider.getPage(widget.pageName, role: role);

      setState(() {
        _pageData = data;
        _isLoading = false;
        _error = data == null ? 'Failed to load page data' : null;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = 'Error loading page: $e';
      });
    }
  }

  Future<void> _refreshPage() async {
    final sduiProvider = Provider.of<SduiProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final role = authProvider.selectedRole;

    final data = await sduiProvider.refreshPage(widget.pageName, role: role);

    setState(() {
      _pageData = data;
      _error = data == null ? 'Failed to refresh page data' : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('SDUI Screen: build called for page: ${widget.pageName}');
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: widget.title != null
          ? AppBar(
              title: Text(widget.title!),
              backgroundColor: AppColors.background,
              elevation: 0,
              centerTitle: true,
            )
          : null,
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return _buildLoadingWidget();
    }

    if (_error != null) {
      return _buildErrorWidget();
    }

    if (_pageData == null) {
      return _buildEmptyWidget();
    }

    return _buildContent();
  }

  Widget _buildLoadingWidget() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
          SizedBox(height: 16),
          Text(
            'Loading...',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: AppColors.error),
            const SizedBox(height: 16),
            const Text(
              'Oops! Something went wrong',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              _error ?? 'Unknown error occurred',
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _refreshPage,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textOnPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyWidget() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, size: 64, color: AppColors.textSecondary),
          SizedBox(height: 16),
          Text(
            'No content available',
            style: TextStyle(fontSize: 18, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: _renderer.buildWidgetWithSetState(context, _pageData!, () {
          debugPrint('SDUI Screen: Direct setState called from renderer');
          if (mounted) {
            setState(() {});
          }
        }),
      ),
    );
  }
}
