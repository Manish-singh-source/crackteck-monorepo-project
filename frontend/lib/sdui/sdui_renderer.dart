import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:file_picker/file_picker.dart';
import 'package:dio/dio.dart';
import 'package:provider/provider.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
// import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import 'dart:async';
import '../core/colors.dart';
import '../services/api_service.dart';
import '../providers/auth_provider.dart';
import 'widgets/task_card.dart';
import 'widgets/donut_chart.dart';
import 'widgets/bottom_nav.dart';
import 'widgets/app_bar.dart';

/// Custom SDUI Renderer - Phase 1 Implementation
class SduiRenderer {
  static final SduiRenderer _instance = SduiRenderer._internal();
  factory SduiRenderer() => _instance;
  SduiRenderer._internal();

  // Form state management
  final Map<String, dynamic> _formData = {};
  final ApiService _apiService = ApiService();
  VoidCallback? _onFormDataChanged;
  VoidCallback? _setStateCallback;

  /// Initialize the SDUI renderer
  void initialize() {
    // Phase 1: Simple initialization
    debugPrint('SDUI Renderer initialized');
  }

  /// Clear form data
  void clearFormData() {
    _formData.clear();
  }

  /// Set callback for form data changes
  void setFormDataChangeCallback(VoidCallback? callback) {
    _onFormDataChanged = callback;
    debugPrint(
      'setFormDataChangeCallback: callback is ${callback != null ? "set" : "null"}',
    );
  }

  /// Set setState callback directly
  void setSetStateCallback(VoidCallback? callback) {
    _setStateCallback = callback;
    debugPrint(
      'setSetStateCallback: callback is ${callback != null ? "set" : "null"}',
    );
  }

  /// Update form field value
  void updateFormField(String fieldName, dynamic value) {
    _formData[fieldName] = value;
    debugPrint(
      'updateFormField: $fieldName = $value, setState callback is ${_setStateCallback != null ? "set" : "null"}',
    );

    // Use the direct setState callback
    if (_setStateCallback != null) {
      debugPrint('updateFormField: calling setState callback');
      _setStateCallback!();
      debugPrint('updateFormField: setState callback called successfully');
    } else {
      debugPrint('updateFormField: No setState callback available');
      // Fallback to old callback system
      _onFormDataChanged?.call();
    }
  }

  /// Get current form data
  Map<String, dynamic> getFormData() {
    return Map<String, dynamic>.from(_formData);
  }

  /// Build widget from SDUI data
  Widget buildWidget(BuildContext context, Map<String, dynamic> data) {
    try {
      return _buildWidgetFromData(context, data);
    } catch (e) {
      debugPrint('Error building SDUI widget: $e');
      return _buildErrorWidget(e.toString());
    }
  }

  /// Build widget from SDUI data with a setState callback
  Widget buildWidgetWithSetState(
    BuildContext context,
    Map<String, dynamic> data,
    VoidCallback setStateCallback,
  ) {
    // Store the setState callback for use by form widgets
    _setStateCallback = setStateCallback;
    debugPrint('SDUI Renderer: setState callback stored');
    try {
      return _buildWidgetFromData(context, data);
    } catch (e) {
      debugPrint('Error building SDUI widget: $e');
      return _buildErrorWidget(e.toString());
    }
  }

  /// Build widget from data recursively
  Widget _buildWidgetFromData(BuildContext context, Map<String, dynamic> data) {
    final String type = data['type'] ?? 'Container';

    switch (type) {
      case 'Column':
        return _buildColumn(context, data);
      case 'Row':
        return _buildRow(context, data);
      case 'Text':
        return _buildText(context, data);
      case 'Button':
        return _buildCustomButton(context, data);
      case 'Input':
        return _buildCustomInput(context, data);
      case 'Link':
        return _buildCustomLink(context, data);
      case 'Container':
        return _buildContainer(context, data);
      case 'OtpInput':
        return _buildOtpInput(context, data);
      case 'FileUpload':
        return _buildFileUpload(context, data);
      case 'Checkbox':
        return _buildCheckbox(context, data);
      case 'Dialog':
        return _buildDialog(context, data);
      case 'Timer':
        return _buildTimer(context, data);
      case 'ScrollView':
        return _buildScrollView(context, data);
      // case 'MapView':
      //   return _buildMapView(context, data);
      case 'task_card':
        return _buildTaskCard(context, data);
      case 'donut_chart':
        return _buildDonutChart(context, data);
      case 'bottom_nav':
        return _buildBottomNav(context, data);
      case 'app_bar':
        return _buildAppBar(context, data);
      case 'section_header':
        return _buildSectionHeader(context, data);
      case 'hlist':
        return _buildHList(context, data);
      case 'button':
        return _buildPrimaryButton(context, data);
      default:
        return _buildErrorWidget('Unsupported widget type: $type');
    }
  }

  /// Build Column widget
  Widget _buildColumn(BuildContext context, Map<String, dynamic> data) {
    final List<dynamic> children = data['children'] ?? [];
    final Map<String, dynamic>? padding = data['padding'];

    return Padding(
      padding: _parsePadding(padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children
            .map(
              (child) =>
                  _buildWidgetFromData(context, child as Map<String, dynamic>),
            )
            .toList(),
      ),
    );
  }

  /// Build Row widget
  Widget _buildRow(BuildContext context, Map<String, dynamic> data) {
    final List<dynamic> children = data['children'] ?? [];
    final Map<String, dynamic>? padding = data['padding'];
    final String? alignment = data['alignment'];

    return Padding(
      padding: _parsePadding(padding),
      child: Row(
        mainAxisAlignment: alignment == 'center'
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        children: children
            .map(
              (child) =>
                  _buildWidgetFromData(context, child as Map<String, dynamic>),
            )
            .toList(),
      ),
    );
  }

  /// Build Text widget
  Widget _buildText(BuildContext context, Map<String, dynamic> data) {
    final String value = data['value'] ?? '';
    final Map<String, dynamic>? style = data['style'];
    final Map<String, dynamic>? padding = data['padding'];

    return Padding(
      padding: _parsePadding(padding),
      child: Text(value, style: _parseTextStyle(style)),
    );
  }

  /// Build Container widget
  Widget _buildContainer(BuildContext context, Map<String, dynamic> data) {
    final List<dynamic> children = data['children'] ?? [];
    final Map<String, dynamic>? padding = data['padding'];

    Widget child = const SizedBox.shrink();
    if (children.isNotEmpty) {
      child = _buildWidgetFromData(
        context,
        children.first as Map<String, dynamic>,
      );
    }

    return Padding(
      padding: _parsePadding(padding),
      child: Container(child: child),
    );
  }

  /// Build custom button widget
  Widget _buildCustomButton(BuildContext context, Map<String, dynamic> data) {
    final String label = data['label'] ?? 'Button';
    final String? icon = data['icon'];
    final Map<String, dynamic>? action = data['action'];
    final Map<String, dynamic>? style = data['style'];
    final Map<String, dynamic>? padding = data['padding'];
    final String? enabledCondition = data['enabledCondition'];
    final String? enabledIf = data['enabledIf'];

    // Check if button should be enabled based on condition
    bool isEnabled = true;
    if (enabledIf != null) {
      // Parse enabledIf condition (e.g., "location_consent == true")
      if (enabledIf.contains(' == true')) {
        final fieldName = enabledIf.split(' == true')[0].trim();
        isEnabled = _formData[fieldName] == true;
        debugPrint(
          'Button enabledIf: $enabledIf, fieldName: $fieldName, formData value: ${_formData[fieldName]}, isEnabled: $isEnabled',
        );
      }
    } else if (enabledCondition != null) {
      // Backward compatibility with enabledCondition
      isEnabled = _formData[enabledCondition] == true;
      debugPrint(
        'Button enabledCondition: $enabledCondition, formData value: ${_formData[enabledCondition]}, isEnabled: $isEnabled',
      );
    }

    // Re-evaluate enabled state on every rebuild
    bool currentIsEnabled = true;
    if (enabledIf != null) {
      // Parse enabledIf condition (e.g., "location_consent == true")
      if (enabledIf.contains(' == true')) {
        final fieldName = enabledIf.split(' == true')[0].trim();
        currentIsEnabled = _formData[fieldName] == true;
        debugPrint(
          'Button rebuild: enabledIf=$enabledIf, fieldName=$fieldName, formData value=${_formData[fieldName]}, isEnabled=$currentIsEnabled',
        );
      }
    } else if (enabledCondition != null) {
      // Backward compatibility with enabledCondition
      currentIsEnabled = _formData[enabledCondition] == true;
      debugPrint(
        'Button rebuild: enabledCondition=$enabledCondition, formData value=${_formData[enabledCondition]}, isEnabled=$currentIsEnabled',
      );
    }

    return Padding(
      padding: _parsePadding(padding),
      child: SizedBox(
        height: 50,
        width: double.infinity,
        child: ElevatedButton(
          onPressed: (action != null && currentIsEnabled)
              ? () {
                  debugPrint(
                    'Button clicked: isEnabled=$currentIsEnabled, action=$action',
                  );
                  _handleAction(context, action);
                }
              : null, // Disabled button should have null onPressed
          style: ElevatedButton.styleFrom(
            backgroundColor: currentIsEnabled
                ? (_parseColor(style?['backgroundColor']) ??
                      const Color(0xFF007C2F))
                : (_parseColor(style?['disabledBackgroundColor']) ??
                      const Color(0xFFE0E0E0)), // Light gray when disabled
            foregroundColor: currentIsEnabled
                ? (_parseColor(style?['textColor']) ??
                      _parseColor(style?['color']) ??
                      Colors.white)
                : (_parseColor(style?['disabledTextColor']) ??
                      const Color(0xFF9E9E9E)), // Gray text when disabled
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                (style?['borderRadius'] ?? 12).toDouble(),
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(_parseIcon(icon)),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: (style?['fontSize'] ?? 16).toDouble(),
                  fontWeight: FontWeight.w600,
                  color: currentIsEnabled
                      ? (_parseColor(style?['textColor']) ??
                            _parseColor(style?['color']) ??
                            Colors.white)
                      : (_parseColor(style?['disabledTextColor']) ??
                            const Color(0xFF9E9E9E)),
                ),
              ),
              if (icon != null) ...[
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_ios, size: 16),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Build custom input widget
  Widget _buildCustomInput(BuildContext context, Map<String, dynamic> data) {
    final String label = data['label'] ?? '';
    final String? keyboardType = data['keyboardType'];
    final String? validator = data['validator'];
    final Map<String, dynamic>? padding = data['padding'];
    final String fieldName =
        data['fieldName'] ?? label.toLowerCase().replaceAll(' ', '_');

    return Padding(
      padding: _parsePadding(padding),
      child: TextFormField(
        keyboardType: _parseKeyboardType(keyboardType),
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        validator: validator == 'required'
            ? (value) =>
                  value?.isEmpty == true ? 'This field is required' : null
            : null,
        onChanged: (value) {
          // Update form data when input changes
          updateFormField(fieldName, value);
        },
      ),
    );
  }

  /// Build custom link widget
  Widget _buildCustomLink(BuildContext context, Map<String, dynamic> data) {
    final String label = data['label'] ?? 'Link';
    final Map<String, dynamic>? action = data['action'];
    final Map<String, dynamic>? style = data['style'];

    return GestureDetector(
      onTap: action != null ? () => _handleAction(context, action) : null,
      child: Text(
        label,
        style: TextStyle(
          color: _parseColor(style?['color']) ?? AppColors.primary,
          fontWeight:
              _parseFontWeight(style?['fontWeight']) ?? FontWeight.normal,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }

  /// Build OTP input widget (6-digit separated boxes)
  Widget _buildOtpInput(BuildContext context, Map<String, dynamic> data) {
    final Map<String, dynamic>? padding = data['padding'];
    final String fieldName = data['fieldName'] ?? 'otp';

    return Padding(
      padding: _parsePadding(padding),
      child: PinCodeTextField(
        appContext: context,
        length: 6,
        keyboardType: TextInputType.number,
        animationType: AnimationType.fade,
        pinTheme: PinTheme(
          shape: PinCodeFieldShape.box,
          borderRadius: BorderRadius.circular(8),
          fieldHeight: 56,
          fieldWidth: 48,
          activeFillColor: AppColors.surface,
          inactiveFillColor: AppColors.surface,
          selectedFillColor: AppColors.surface,
          activeColor: AppColors.primary,
          inactiveColor: AppColors.border,
          selectedColor: AppColors.primary,
        ),
        animationDuration: const Duration(milliseconds: 300),
        backgroundColor: Colors.transparent,
        enableActiveFill: true,
        onCompleted: (value) {
          // Update form data when OTP is completed
          updateFormField(fieldName, value);
          debugPrint('OTP completed: $value');
        },
        onChanged: (value) {
          // Update form data as user types
          updateFormField(fieldName, value);
          // Handle OTP input change if needed
        },
      ),
    );
  }

  /// Build file upload widget
  Widget _buildFileUpload(BuildContext context, Map<String, dynamic> data) {
    final String label = data['label'] ?? 'Upload Document';
    final String fieldName = data['fieldName'] ?? '';
    final Map<String, dynamic>? padding = data['padding'];
    final Map<String, dynamic>? action = data['action'];
    final List<String> allowedTypes = List<String>.from(
      data['allowedTypes'] ?? ['jpg', 'png', 'pdf'],
    );

    return Padding(
      padding: _parsePadding(padding),
      child: Container(
        height: 100,
        width: double.infinity,
        decoration: BoxDecoration(
          border: Border.all(
            color: AppColors.border,
            style: BorderStyle.solid,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: InkWell(
          onTap: () =>
              _handleFileUpload(context, action, allowedTypes, fieldName),
          borderRadius: BorderRadius.circular(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.cloud_upload_outlined,
                size: 32,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Tap to upload (${allowedTypes.join(', ').toUpperCase()})',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build checkbox widget
  Widget _buildCheckbox(BuildContext context, Map<String, dynamic> data) {
    final String label = data['label'] ?? '';
    final String id =
        data['id'] ?? data['fieldName'] ?? ''; // Support both id and fieldName
    final Map<String, dynamic>? padding = data['padding'];
    final Map<String, dynamic>? style = data['style'];

    // Single source of truth - always read from _formData
    final bool isConsentGiven = _formData[id] ?? false;

    return Padding(
      padding: _parsePadding(padding),
      child: CheckboxListTile(
        title: Text(
          label,
          style: TextStyle(
            fontSize: (style?['fontSize'] ?? 12).toDouble(),
            color: _parseColor(style?['color']) ?? Colors.grey[700],
          ),
        ),
        value: isConsentGiven, // Always read from single source of truth
        activeColor: const Color(0xFF007C2F), // Green tick color
        onChanged: (bool? newValue) {
          final bool checked = newValue ?? false;
          debugPrint('Checkbox toggled: $id = $checked');

          // Update single source of truth using the shared method
          updateFormField(id, checked);
        },
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: EdgeInsets.zero,
      ),
    );
  }

  /// Build dialog widget (for animated prompts)
  Widget _buildDialog(BuildContext context, Map<String, dynamic> data) {
    final String title = data['title'] ?? '';
    final String message = data['message'] ?? '';
    final List<dynamic> buttons = data['buttons'] ?? [];

    return AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: buttons.map((buttonData) {
        final String label = buttonData['label'] ?? 'OK';
        final Map<String, dynamic>? action = buttonData['action'];

        return TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            if (action != null) {
              _handleAction(context, action);
            }
          },
          child: Text(label),
        );
      }).toList(),
    );
  }

  /// Build timer widget (for OTP countdown)
  Widget _buildTimer(BuildContext context, Map<String, dynamic> data) {
    final int initialSeconds = data['seconds'] ?? 120;
    final String prefix = data['prefix'] ?? 'Resend code (';
    final String suffix = data['suffix'] ?? 's left)';
    final Map<String, dynamic>? padding = data['padding'];
    final Map<String, dynamic>? action = data['action'];

    return Padding(
      padding: _parsePadding(padding),
      child: _CountdownTimer(
        initialSeconds: initialSeconds,
        prefix: prefix,
        suffix: suffix,
        onResend: action != null ? () => _handleAction(context, action) : null,
      ),
    );
  }

  /// Build scroll view widget
  Widget _buildScrollView(BuildContext context, Map<String, dynamic> data) {
    final List<dynamic> children = data['children'] ?? [];
    final Map<String, dynamic>? padding = data['padding'];

    return SingleChildScrollView(
      padding: _parsePadding(padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children
            .map((child) => _buildWidgetFromData(context, child))
            .toList(),
      ),
    );
  }

  /// Build map view widget (temporarily disabled)
  /*
  Widget _buildMapView(BuildContext context, Map<String, dynamic> data) {
    final double height = (data['height'] ?? 220).toDouble();
    final double borderRadius = (data['borderRadius'] ?? 16).toDouble();
    final bool showCurrentLocation = data['showCurrentLocation'] ?? true;
    final bool centerMarker = data['centerMarker'] ?? true;
    final String markerColor = data['markerColor'] ?? '#007C2F';
    final Map<String, dynamic>? padding = data['padding'];

    return Padding(
      padding: _parsePadding(padding),
      child: Container(
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: _MapWidget(
            showCurrentLocation: showCurrentLocation,
            centerMarker: centerMarker,
            markerColor: markerColor,
          ),
        ),
      ),
    );
  }
  */

  /// Handle actions
  void _handleAction(BuildContext context, Map<String, dynamic> action) {
    final String type = action['type'] ?? '';

    switch (type) {
      case 'navigate':
        _handleNavigateAction(context, action);
        break;
      case 'api_call':
        _handleApiCallAction(context, action);
        break;
      case 'show_snackbar':
        _handleSnackbarAction(context, action);
        break;
      case 'show_dialog':
        _handleShowDialogAction(context, action);
        break;
      case 'verify_otp':
        _handleVerifyOtpAction(context, action);
        break;
      case 'submit_form':
        _handleSubmitFormAction(context, action);
        break;
      // toggle_checkbox is now handled directly in the checkbox widget
      case 'get_location':
        _handleGetLocationAction(context, action);
        break;
      case 'dismiss_dialog':
        Navigator.of(context).pop();
        break;
      default:
        debugPrint('Unknown action type: $type');
    }
  }

  /// Handle file upload
  void _handleFileUpload(
    BuildContext context,
    Map<String, dynamic>? action,
    List<String> allowedTypes,
    String fieldName,
  ) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: allowedTypes,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final fileName = result.files.single.name;
        final fileSize = result.files.single.size;

        // Check file size (2MB limit)
        if (fileSize > 2 * 1024 * 1024) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('File size must be less than 2MB'),
                backgroundColor: AppColors.error,
              ),
            );
          }
          return;
        }

        debugPrint('File selected: $fileName ($fileSize bytes)');

        // Store file in form data
        if (fieldName.isNotEmpty) {
          _formData[fieldName] = {
            'file_path': file.path,
            'file_name': fileName,
            'file_size': fileSize,
          };
        }

        if (action != null && context.mounted) {
          final actionWithFile = Map<String, dynamic>.from(action);
          actionWithFile['file_path'] = file.path;
          actionWithFile['file_name'] = fileName;
          actionWithFile['file_size'] = fileSize;
          actionWithFile['fieldName'] = fieldName;
          _handleAction(context, actionWithFile);
        }

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('File uploaded: $fileName'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('File upload error: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to upload file'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  /// Handle navigation action
  void _handleNavigateAction(
    BuildContext context,
    Map<String, dynamic> action,
  ) {
    final String? route = action['route'];
    final Map<String, dynamic>? params = action['params'];

    if (route != null) {
      debugPrint('SDUI Renderer: Navigation action to route: $route');

      // Get current role from AuthProvider
      String? currentRole;
      try {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        currentRole = authProvider.selectedRole;
        debugPrint(
          'SDUI Renderer: Current role from AuthProvider: $currentRole',
        );
      } catch (e) {
        debugPrint('SDUI Renderer: Could not get role from AuthProvider: $e');
      }

      // Add parameters to form data if provided
      if (params != null) {
        params.forEach((key, value) {
          updateFormField(key, value);
        });
      }

      // Handle query parameters in route
      if (route.contains('?')) {
        final uri = Uri.parse(route);
        uri.queryParameters.forEach((key, value) {
          updateFormField(key, value);
        });
      }

      // Prepare navigation arguments with role
      Map<String, dynamic>? navigationArgs;
      if (currentRole != null) {
        navigationArgs = {'role': currentRole};
        debugPrint(
          'SDUI Renderer: Passing role in navigation arguments: $currentRole',
        );
      }

      // Navigate with role arguments
      if (navigationArgs != null) {
        // For GoRouter, we need to use extra parameter to pass arguments
        context.go(route, extra: navigationArgs);
      } else {
        context.go(route);
      }

      debugPrint('SDUI Renderer: Navigation completed to: $route');
    }
  }

  /// Handle API call action
  void _handleApiCallAction(
    BuildContext context,
    Map<String, dynamic> action,
  ) async {
    // Get AuthProvider at the beginning to avoid async gap issues
    AuthProvider? authProvider;
    try {
      authProvider = Provider.of<AuthProvider>(context, listen: false);
    } catch (e) {
      debugPrint('API Call: Could not access AuthProvider: $e');
    }

    final String endpoint = action['endpoint'] ?? '';
    final String method = action['method'] ?? 'GET';
    final Map<String, dynamic>? actionData = action['data'];
    final Map<String, dynamic>? payload = action['payload'];
    final Map<String, dynamic>? onSuccess = action['onSuccess'];
    // final Map<String, dynamic>? onError = action['onError']; // TODO: Implement error handling

    debugPrint('API call action: $action');

    // Prepare request data by combining action data with form data
    final Map<String, dynamic> requestData = {};

    // Add form data
    requestData.addAll(getFormData());

    // Add action-specific data (backward compatibility)
    if (actionData != null) {
      requestData.addAll(actionData);
    }

    // Add payload data (new structure)
    if (payload != null) {
      for (final entry in payload.entries) {
        String value = entry.value.toString();

        // Handle template variables
        if (value.contains('{{device.latitude}}') ||
            value.contains('{{device.longitude}}')) {
          // Get current location
          try {
            debugPrint('Getting current location...');
            final position = await Geolocator.getCurrentPosition(
              locationSettings: const LocationSettings(
                accuracy: LocationAccuracy.high,
              ),
            );
            debugPrint(
              'Location obtained: ${position.latitude}, ${position.longitude}',
            );

            if (value.contains('{{device.latitude}}')) {
              value = position.latitude.toString();
            } else if (value.contains('{{device.longitude}}')) {
              value = position.longitude.toString();
            }
          } catch (e) {
            debugPrint('Error getting location: $e');
            // Use default values or handle error
            if (value.contains('{{device.latitude}}')) {
              value = '0.0';
            } else if (value.contains('{{device.longitude}}')) {
              value = '0.0';
            }
          }
        } else if (value.contains('{{user.phone}}')) {
          // Get phone from form data
          value = requestData['phone']?.toString() ?? '';
        }

        requestData[entry.key] = value;
      }
    }

    // Enhanced role tracking and validation (using authProvider from beginning of method)

    // If this is a login action with role, set it in AuthProvider
    if (actionData != null &&
        actionData.containsKey('role') &&
        authProvider != null) {
      try {
        authProvider.setSelectedRole(actionData['role']);
        debugPrint('API Call: Set role in AuthProvider: ${actionData['role']}');
      } catch (e) {
        debugPrint('API Call: Could not set role in AuthProvider: $e');
      }
    }

    try {
      // Add role from AuthProvider if available and not already present
      if (authProvider != null) {
        debugPrint(
          'API Call: AuthProvider selectedRole: ${authProvider.selectedRole}',
        );

        if (authProvider.selectedRole != null &&
            !requestData.containsKey('role')) {
          requestData['role'] = authProvider.selectedRole;
          debugPrint(
            'API Call: Added role from AuthProvider: ${authProvider.selectedRole}',
          );
        } else {
          debugPrint(
            'API Call: Role not added - selectedRole: ${authProvider.selectedRole}, already has role: ${requestData.containsKey('role')}',
          );
        }
      }

      // Final role validation before API call
      final finalRole = requestData['role'];
      debugPrint('API Call: $endpoint, role = $finalRole');

      if (finalRole == null) {
        debugPrint(
          'API Call: WARNING - No role found for API call to $endpoint',
        );
        debugPrint('API Call: Request data: $requestData');
      } else {
        debugPrint(
          'API Call: Role validation passed for $endpoint with role: $finalRole',
        );
      }

      debugPrint('Request data: $requestData');

      // Make API call
      Map<String, dynamic>? response;

      if (method.toUpperCase() == 'POST') {
        response = await _apiService.post(endpoint, requestData);
      } else {
        response = await _apiService.get(endpoint);
      }

      debugPrint('API response: $response');

      // Handle success response
      if (response != null && context.mounted) {
        if (onSuccess != null) {
          _handleAction(context, onSuccess);
        }
      }
    } on DioException catch (e) {
      debugPrint('API call DioException: $e');

      if (context.mounted) {
        // Check if this is an expected error response (like 404 for unregistered user)
        if (e.response != null && e.response!.data != null) {
          final responseData = e.response!.data;
          debugPrint('Error response data: $responseData');

          // Check if response contains error information
          if (responseData is Map<String, dynamic> &&
              responseData.containsKey('error')) {
            final String errorCode = responseData['error'] ?? '';

            // Handle specific error cases
            if (errorCode == 'NOT_REGISTERED' && action['onError'] != null) {
              // This is an expected case - user not registered
              debugPrint('User not registered - triggering onError action');
              _handleAction(context, action['onError']);
              return;
            }
          }
        }

        // Handle other error responses
        final Map<String, dynamic>? onError = action['onError'];
        if (onError != null) {
          _handleAction(context, onError);
        } else {
          // Show default error message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Request failed: ${e.message ?? e.toString()}'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('API call error: $e');

      if (context.mounted) {
        // Handle other errors
        final Map<String, dynamic>? onError = action['onError'];
        if (onError != null) {
          _handleAction(context, onError);
        } else {
          // Show default error message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Request failed: ${e.toString()}'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  /// Handle snackbar action
  void _handleSnackbarAction(
    BuildContext context,
    Map<String, dynamic> action,
  ) {
    final String message = action['message'] ?? 'Action completed';
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  /// Handle show dialog action
  void _handleShowDialogAction(
    BuildContext context,
    Map<String, dynamic> action,
  ) {
    final String title = action['title'] ?? 'Alert';
    final String message = action['message'] ?? '';
    final List<dynamic> buttons =
        action['buttons'] ??
        [
          {
            'label': 'OK',
            'action': {'type': 'dismiss'},
          },
        ];

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: buttons.map((buttonData) {
            final String label = buttonData['label'] ?? 'OK';
            final Map<String, dynamic>? buttonAction = buttonData['action'];

            return TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                if (buttonAction != null && buttonAction['type'] != 'dismiss') {
                  _handleAction(context, buttonAction);
                }
              },
              child: Text(label),
            );
          }).toList(),
        );
      },
    );
  }

  /// Handle verify OTP action
  void _handleVerifyOtpAction(
    BuildContext context,
    Map<String, dynamic> action,
  ) {
    final String otp = action['otp'] ?? '';
    final String phone = action['phone'] ?? '';
    final String role = action['role'] ?? '';

    debugPrint('Verifying OTP: $otp for $phone ($role)');

    // In production, this would make an API call to verify OTP
    // For now, simulate verification
    if (otp.length == 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('OTP verified successfully!'),
          backgroundColor: AppColors.success,
        ),
      );

      // Navigate to next screen
      context.go('/location'); // Future implementation
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid OTP. Please try again.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  /// Handle submit form action
  void _handleSubmitFormAction(
    BuildContext context,
    Map<String, dynamic> action,
  ) {
    final Map<String, dynamic> formData = action['formData'] ?? {};

    debugPrint('Submitting form: $formData');

    // In production, this would validate and submit form data
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Form submitted successfully!'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  // Toggle checkbox action is now handled directly in the checkbox widget

  /// Handle get location action
  void _handleGetLocationAction(
    BuildContext context,
    Map<String, dynamic> action,
  ) async {
    try {
      final Map<String, dynamic>? onSuccess = action['onSuccess'];
      final Map<String, dynamic>? onError = action['onError'];

      debugPrint('Getting current location...');

      // Check location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          debugPrint('Location permissions are denied');
          if (onError != null && context.mounted) {
            _handleAction(context, onError);
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        debugPrint('Location permissions are permanently denied');
        if (onError != null && context.mounted) {
          _handleAction(context, onError);
        }
        return;
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      debugPrint(
        'Location obtained: ${position.latitude}, ${position.longitude}',
      );

      // Add location to form data
      _formData['latitude'] = position.latitude;
      _formData['longitude'] = position.longitude;

      // Handle success action
      if (onSuccess != null && context.mounted) {
        _handleAction(context, onSuccess);
      }
    } catch (e) {
      debugPrint('Error getting location: $e');
      final Map<String, dynamic>? onError = action['onError'];
      if (onError != null && context.mounted) {
        _handleAction(context, onError);
      }
    }
  }

  /// Parse padding from data
  EdgeInsets _parsePadding(Map<String, dynamic>? padding) {
    if (padding == null) return const EdgeInsets.symmetric(vertical: 8);

    return EdgeInsets.only(
      top: (padding['top'] ?? 8).toDouble(),
      bottom: (padding['bottom'] ?? 8).toDouble(),
      left: (padding['left'] ?? 0).toDouble(),
      right: (padding['right'] ?? 0).toDouble(),
    );
  }

  /// Parse text style from data
  TextStyle _parseTextStyle(Map<String, dynamic>? style) {
    if (style == null) return const TextStyle();

    return TextStyle(
      fontSize: (style['fontSize'] ?? 14).toDouble(),
      fontWeight: _parseFontWeight(style['fontWeight']),
      color: _parseColor(style['color']) ?? AppColors.textPrimary,
    );
  }

  /// Parse color from string
  Color? _parseColor(dynamic colorValue) {
    if (colorValue is String) {
      if (colorValue.startsWith('#')) {
        return Color(
          int.parse(colorValue.substring(1), radix: 16) + 0xFF000000,
        );
      }
    }
    return null;
  }

  /// Parse icon from string
  IconData _parseIcon(String iconName) {
    switch (iconName) {
      case 'engineering':
        return Icons.engineering;
      case 'delivery_dining':
        return Icons.delivery_dining;
      case 'person':
        return Icons.person;
      default:
        return Icons.help_outline;
    }
  }

  /// Parse keyboard type
  TextInputType _parseKeyboardType(String? type) {
    switch (type) {
      case 'phone':
        return TextInputType.phone;
      case 'email':
        return TextInputType.emailAddress;
      case 'number':
        return TextInputType.number;
      default:
        return TextInputType.text;
    }
  }

  /// Parse font weight
  FontWeight? _parseFontWeight(String? weight) {
    switch (weight) {
      case 'bold':
        return FontWeight.bold;
      case 'normal':
        return FontWeight.normal;
      default:
        return null;
    }
  }

  /// Build error widget
  Widget _buildErrorWidget(String error) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.1),
        border: Border.all(color: AppColors.error),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error, color: AppColors.error),
          const SizedBox(height: 8),
          const Text(
            'SDUI Error',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.error,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            error,
            style: const TextStyle(color: AppColors.error),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// Build task card widget
  Widget _buildTaskCard(BuildContext context, Map<String, dynamic> data) {
    final props = data['props'] ?? {};
    return TaskCard(
      kind: props['kind'] ?? 'Meeting',
      leadId: props['lead_id'] ?? '',
      meetingId: props['meeting_id'] ?? '',
      name: props['name'] ?? '',
      email: props['email'] ?? '',
      date: props['date'] ?? '',
      time: props['time'] ?? '',
      status: props['status'] ?? '',
      notes: props['notes'] ?? '',
      onView: () {
        final onView = props['on_view'];
        if (onView != null) {
          _handleTaskDetailAction(context, onView);
        }
      },
    );
  }

  /// Build donut chart widget
  Widget _buildDonutChart(BuildContext context, Map<String, dynamic> data) {
    final props = data['props'] ?? {};
    return DonutChart(
      target: (props['target'] ?? 0).toDouble(),
      achieved: (props['achieved'] ?? 0).toDouble(),
      date: props['date'] ?? '',
    );
  }

  /// Build bottom navigation widget
  Widget _buildBottomNav(BuildContext context, Map<String, dynamic> data) {
    final props = data['props'] ?? {};
    final items = (props['items'] as List<dynamic>? ?? [])
        .map((item) => BottomNavItem.fromJson(item))
        .toList();
    final moreItems = (props['more_items'] as List<dynamic>? ?? [])
        .map((item) => BottomNavItem.fromJson(item))
        .toList();

    return BottomNav(
      items: items,
      moreItems: moreItems,
      currentRoute: GoRouterState.of(context).uri.toString(),
    );
  }

  /// Build app bar widget
  Widget _buildAppBar(BuildContext context, Map<String, dynamic> data) {
    final props = data['props'] ?? {};
    return CustomAppBar(
      logo: props['logo'],
      showBadge: props['show_badge'] ?? false,
      badgeCount: props['badge_count'] ?? 0,
    );
  }

  /// Build section header widget
  Widget _buildSectionHeader(BuildContext context, Map<String, dynamic> data) {
    final props = data['props'] ?? {};
    final cta = props['cta'] as Map<String, dynamic>?;

    return SectionHeader(
      title: props['title'] ?? '',
      ctaLabel: cta?['label'],
      ctaRoute: cta?['route'],
    );
  }

  /// Build horizontal list widget
  Widget _buildHList(BuildContext context, Map<String, dynamic> data) {
    final props = data['props'] ?? {};
    final children = data['children'] as List<dynamic>? ?? [];

    return HList(
      spacing: (props['spacing'] ?? 12).toDouble(),
      children: children
          .map((child) => _buildWidgetFromData(context, child))
          .toList(),
    );
  }

  /// Build primary button widget
  Widget _buildPrimaryButton(BuildContext context, Map<String, dynamic> data) {
    final props = data['props'] ?? {};
    return PrimaryButton(label: props['label'] ?? '', route: props['route']);
  }

  /// Handle task detail action
  void _handleTaskDetailAction(
    BuildContext context,
    Map<String, dynamic> action,
  ) {
    if (action['action'] == 'open_task_detail') {
      final taskId = action['task_id'];
      _showTaskDetailSheet(context, taskId);
    }
  }

  /// Show task detail bottom sheet
  void _showTaskDetailSheet(BuildContext context, int taskId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (context, scrollController) => const TaskDetailSheet(
          leadId: 'L-001',
          meetingId: 'M-001',
          name: 'Khushi Yadav',
          title: 'example@x.com',
          date: '02/04/2025',
          time: '11:00 AM',
          status: 'Pending',
          type: 'Interested in Mac',
          location: 'Interested in Mac',
          agenda: 'Interested in Mac',
          followUpTask: 'Interested in Mac',
          attachments: '',
        ),
      ),
    );
  }
}

/// Map Widget for location display (temporarily disabled)
/*
class _MapWidget extends StatefulWidget {
  final bool showCurrentLocation;
  final bool centerMarker;
  final String markerColor;

  const _MapWidget({
    required this.showCurrentLocation,
    required this.centerMarker,
    required this.markerColor,
  });

  @override
  State<_MapWidget> createState() => _MapWidgetState();
}*/

/*
class _MapWidgetState extends State<_MapWidget> {
  GoogleMapController? _controller;
  static const LatLng _defaultLocation = LatLng(19.0760, 72.8777); // Mumbai
  LatLng _currentLocation = _defaultLocation;
  Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  void _initializeMap() {
    // Add center marker if required
    if (widget.centerMarker) {
      _markers.add(
        Marker(
          markerId: const MarkerId('center'),
          position: _currentLocation,
          icon: BitmapDescriptor.defaultMarkerWithHue(
            widget.markerColor == '#007C2F'
                ? BitmapDescriptor.hueGreen
                : BitmapDescriptor.hueRed,
          ),
        ),
      );
    }

    // Get current location if enabled
    if (widget.showCurrentLocation) {
      _getCurrentLocation();
    }
  }

  void _getCurrentLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission != LocationPermission.denied &&
          permission != LocationPermission.deniedForever) {
        Position position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
          ),
        );

        if (mounted) {
          setState(() {
            _currentLocation = LatLng(position.latitude, position.longitude);
            _markers.clear();
            _markers.add(
              Marker(
                markerId: const MarkerId('current'),
                position: _currentLocation,
                icon: BitmapDescriptor.defaultMarkerWithHue(
                  widget.markerColor == '#007C2F'
                      ? BitmapDescriptor.hueGreen
                      : BitmapDescriptor.hueRed,
                ),
              ),
            );
          });

          // Move camera to current location
          _controller?.animateCamera(CameraUpdate.newLatLng(_currentLocation));
        }
      }
    } catch (e) {
      debugPrint('Error getting location for map: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GoogleMap(
      onMapCreated: (GoogleMapController controller) {
        _controller = controller;
      },
      initialCameraPosition: CameraPosition(
        target: _currentLocation,
        zoom: 14.0,
      ),
      markers: _markers,
      myLocationEnabled: widget.showCurrentLocation,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      mapToolbarEnabled: false,
    );
  }
}
*/

/// Countdown Timer Widget for OTP resend functionality
class _CountdownTimer extends StatefulWidget {
  final int initialSeconds;
  final String prefix;
  final String suffix;
  final VoidCallback? onResend;

  const _CountdownTimer({
    required this.initialSeconds,
    required this.prefix,
    required this.suffix,
    this.onResend,
  });

  @override
  State<_CountdownTimer> createState() => _CountdownTimerState();
}

class _CountdownTimerState extends State<_CountdownTimer> {
  late int _remainingSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.initialSeconds;
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  void _handleResend() {
    if (widget.onResend != null) {
      widget.onResend!();
      setState(() {
        _remainingSeconds = widget.initialSeconds;
      });
      _startTimer();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_remainingSeconds > 0) {
      // Show countdown
      return Text(
        '${widget.prefix}$_remainingSeconds${widget.suffix}',
        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        textAlign: TextAlign.center,
      );
    } else {
      // Show clickable resend link
      return GestureDetector(
        onTap: _handleResend,
        child: const Text(
          'Resend Code',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
            decoration: TextDecoration.underline,
          ),
          textAlign: TextAlign.center,
        ),
      );
    }
  }
}
