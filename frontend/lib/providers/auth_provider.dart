import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants.dart';
import '../services/api_service.dart';

/// Authentication state management
class AuthProvider extends ChangeNotifier {
  String? _selectedRole;
  String? _userToken;
  bool _isLoggedIn = false;
  bool _isLoading = false;
  String? _phoneNumber;
  String? _userName;

  // Getters
  String? get selectedRole => _selectedRole;
  String? get userToken => _userToken;
  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  String? get phoneNumber => _phoneNumber;
  String? get userName => _userName;

  final ApiService _apiService = ApiService();

  /// Initialize auth state from storage
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    
    _selectedRole = prefs.getString(AppConstants.selectedRoleKey);
    _userToken = prefs.getString(AppConstants.userTokenKey);
    _isLoggedIn = prefs.getBool(AppConstants.isLoggedInKey) ?? false;
    
    if (_userToken != null) {
      _apiService.setAuthToken(_userToken!);
    }
    
    notifyListeners();
  }

  /// Set selected role
  Future<void> setSelectedRole(String role) async {
    _selectedRole = role;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.selectedRoleKey, role);
    
    notifyListeners();
  }

  /// Login with phone number
  Future<bool> login(String phoneNumber) async {
    if (_selectedRole == null) {
      debugPrint('No role selected for login');
      return false;
    }

    _isLoading = true;
    _phoneNumber = phoneNumber;
    notifyListeners();

    try {
      final result = await _apiService.login(
        phoneNumber: phoneNumber,
        role: _selectedRole!,
      );

      _isLoading = false;
      notifyListeners();

      if (result != null) {
        // For Phase 1, we just return success for dummy implementation
        return result['requireOtp'] == true;
      }
      
      return false;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      debugPrint('Login error: $e');
      return false;
    }
  }

  /// Verify OTP
  Future<bool> verifyOtp(String otp) async {
    if (_selectedRole == null || _phoneNumber == null) {
      debugPrint('Missing role or phone number for OTP verification');
      return false;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final result = await _apiService.verifyOtp(
        phoneNumber: _phoneNumber!,
        otp: otp,
        role: _selectedRole!,
      );

      if (result != null && result['success'] == true) {
        _userToken = result['token'];
        _userName = result['user']?['name'];
        _isLoggedIn = true;

        // Save to storage
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.userTokenKey, _userToken!);
        await prefs.setBool(AppConstants.isLoggedInKey, true);

        // Set API token
        _apiService.setAuthToken(_userToken!);

        _isLoading = false;
        notifyListeners();
        return true;
      }

      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      debugPrint('OTP verification error: $e');
      return false;
    }
  }

  /// Sign up new user
  Future<bool> signUp({
    required String phoneNumber,
    required String name,
  }) async {
    if (_selectedRole == null) {
      debugPrint('No role selected for signup');
      return false;
    }

    _isLoading = true;
    _phoneNumber = phoneNumber;
    _userName = name;
    notifyListeners();

    try {
      final result = await _apiService.signUp(
        phoneNumber: phoneNumber,
        name: name,
        role: _selectedRole!,
      );

      _isLoading = false;
      notifyListeners();

      if (result != null) {
        return result['requireOtp'] == true;
      }
      
      return false;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      debugPrint('Signup error: $e');
      return false;
    }
  }

  /// Logout user
  Future<void> logout() async {
    _userToken = null;
    _isLoggedIn = false;
    _phoneNumber = null;
    _userName = null;
    _selectedRole = null;

    // Clear storage
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.userTokenKey);
    await prefs.remove(AppConstants.isLoggedInKey);
    await prefs.remove(AppConstants.selectedRoleKey);

    // Clear API token
    _apiService.clearAuthToken();

    notifyListeners();
  }

  /// Get role display name
  String getRoleDisplayName() {
    switch (_selectedRole) {
      case AppConstants.roleExecutive:
        return 'Field Executive';
      case AppConstants.roleDelivery:
        return 'Delivery Man';
      case AppConstants.roleSales:
        return 'Sales Person';
      default:
        return 'User';
    }
  }
}
