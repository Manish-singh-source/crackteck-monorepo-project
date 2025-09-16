import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../core/constants.dart';
import '../services/api_service.dart';

/// SDUI state management and data provider
class SduiProvider extends ChangeNotifier {
  final Map<String, Map<String, dynamic>> _cachedPages = {};
  bool _isLoading = false;
  String? _error;

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;

  final ApiService _apiService = ApiService();

  /// Get SDUI page data
  Future<Map<String, dynamic>?> getPage(String pageName, {String? role}) async {
    // Check cache first
    if (_cachedPages.containsKey(pageName)) {
      return _cachedPages[pageName];
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Try to fetch from API first
      Map<String, dynamic>? pageData = await _apiService.getSduiPage(
        pageName,
        role: role,
      );

      // If API fails, try to load from local assets as fallback
      pageData ??= await _loadFromAssets(pageName);

      if (pageData != null) {
        // Validate the page data
        if (_validatePageData(pageData)) {
          _cachedPages[pageName] = pageData;
          _isLoading = false;
          notifyListeners();
          return pageData;
        } else {
          _error = 'Invalid page data structure for $pageName';
        }
      } else {
        _error = 'Failed to load page: $pageName';
      }

      _isLoading = false;
      notifyListeners();
      return null;
    } catch (e) {
      _error = 'Error loading page $pageName: $e';
      _isLoading = false;
      notifyListeners();
      debugPrint(_error);
      return null;
    }
  }

  /// Load SDUI page from local assets
  Future<Map<String, dynamic>?> _loadFromAssets(String pageName) async {
    try {
      final String jsonString = await rootBundle.loadString(
        '${AppConstants.sduiPath}$pageName.json',
      );
      return json.decode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('Failed to load $pageName from assets: $e');
      return null;
    }
  }

  /// Validate SDUI page data structure
  bool _validatePageData(Map<String, dynamic> data) {
    // Basic validation - check if it has required fields
    if (!data.containsKey('type')) {
      debugPrint('SDUI validation failed: missing "type" field');
      return false;
    }

    // Validate supported widget types
    final supportedTypes = [
      'Column',
      'Row',
      'Container',
      'Text',
      'Button',
      'Input',
      'Image',
      'Card',
      'List',
      'Link',
      'OtpInput',
      'FileUpload',
      'Checkbox',
      'Dialog',
      'Timer',
      'ScrollView',
      // 'MapView', // Temporarily disabled for testing
    ];

    final type = data['type'] as String;
    if (!supportedTypes.contains(type)) {
      debugPrint('SDUI validation failed: unsupported type "$type"');
      return false;
    }

    // Recursive validation for children
    if (data.containsKey('children') && data['children'] is List) {
      final children = data['children'] as List;
      for (final child in children) {
        if (child is Map<String, dynamic>) {
          if (!_validatePageData(child)) {
            return false;
          }
        }
      }
    }

    return true;
  }

  /// Clear cache for a specific page
  void clearPageCache(String pageName) {
    _cachedPages.remove(pageName);
    notifyListeners();
  }

  /// Clear all cached pages
  void clearAllCache() {
    _cachedPages.clear();
    notifyListeners();
  }

  /// Refresh a page (clear cache and reload)
  Future<Map<String, dynamic>?> refreshPage(
    String pageName, {
    String? role,
  }) async {
    clearPageCache(pageName);
    return await getPage(pageName, role: role);
  }

  /// Preload multiple pages
  Future<void> preloadPages(List<String> pageNames) async {
    for (final pageName in pageNames) {
      if (!_cachedPages.containsKey(pageName)) {
        await getPage(pageName);
      }
    }
  }

  /// Get cached page count
  int get cachedPageCount => _cachedPages.length;

  /// Get list of cached page names
  List<String> get cachedPageNames => _cachedPages.keys.toList();

  /// Check if page is cached
  bool isPageCached(String pageName) => _cachedPages.containsKey(pageName);
}
