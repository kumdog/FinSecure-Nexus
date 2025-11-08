import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/biometric_prompt_widget.dart';
import './widgets/emergency_contact_widget.dart';
import './widgets/security_shield_widget.dart';
import './widgets/security_status_widget.dart';

class BiometricAuthentication extends StatefulWidget {
  const BiometricAuthentication({super.key});

  @override
  State<BiometricAuthentication> createState() =>
      _BiometricAuthenticationState();
}

class _BiometricAuthenticationState extends State<BiometricAuthentication>
    with TickerProviderStateMixin {
  bool _isScanning = false;
  bool _isLoading = false;
  bool _showPasscodeOption = false;
  String? _errorMessage;
  SecurityStatus _securityStatus = SecurityStatus.connecting;
  BiometricType _biometricType = BiometricType.fingerprint;
  int _failedAttempts = 0;
  final int _maxAttempts = 3;

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Mock enterprise credentials for demonstration
  final Map<String, dynamic> _mockCredentials = {
    "admin": {
      "username": "admin@finsecure.com",
      "biometric_id": "admin_biometric_hash",
      "role": "Security Administrator"
    },
    "analyst": {
      "username": "analyst@finsecure.com",
      "biometric_id": "analyst_biometric_hash",
      "role": "Security Analyst"
    },
    "manager": {
      "username": "manager@finsecure.com",
      "biometric_id": "manager_biometric_hash",
      "role": "Security Manager"
    }
  };

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializeBiometricAuth();
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    _fadeController.forward();
    _slideController.forward();
  }

  Future<void> _initializeBiometricAuth() async {
    setState(() {
      _securityStatus = SecurityStatus.connecting;
    });

    // Simulate security connection establishment
    await Future.delayed(const Duration(seconds: 2));

    // Detect biometric type (mock detection)
    _detectBiometricType();

    setState(() {
      _securityStatus = SecurityStatus.secure;
      _isScanning = true;
    });

    // Auto-trigger biometric prompt
    _triggerBiometricPrompt();
  }

  void _detectBiometricType() {
    // Mock biometric type detection based on platform
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      _biometricType = BiometricType.faceId; // or TouchID
    } else {
      _biometricType = BiometricType.fingerprint;
    }
  }

  Future<void> _triggerBiometricPrompt() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Simulate biometric authentication process
      await Future.delayed(const Duration(seconds: 1));

      // Mock authentication result (80% success rate for demo)
      final isSuccess = DateTime.now().millisecond % 10 < 8;

      if (isSuccess) {
        await _handleAuthenticationSuccess();
      } else {
        await _handleAuthenticationFailure();
      }
    } catch (e) {
      await _handleAuthenticationError(e.toString());
    }
  }

  Future<void> _handleAuthenticationSuccess() async {
    setState(() {
      _isLoading = false;
      _isScanning = false;
      _errorMessage = null;
      _failedAttempts = 0;
    });

    // Haptic feedback for success
    HapticFeedback.heavyImpact();

    // Show success message briefly
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Authentication successful',
          style: GoogleFonts.inter(fontWeight: FontWeight.w500),
        ),
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? AppTheme.successDark
            : AppTheme.successLight,
        duration: const Duration(seconds: 1),
      ),
    );

    // Navigate to security dashboard after brief delay
    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/security-dashboard');
    }
  }

  Future<void> _handleAuthenticationFailure() async {
    setState(() {
      _isLoading = false;
      _failedAttempts++;
    });

    // Haptic feedback for failure
    HapticFeedback.lightImpact();

    if (_failedAttempts >= _maxAttempts) {
      setState(() {
        _errorMessage = 'Too many failed attempts. Account temporarily locked.';
        _showPasscodeOption = false;
        _securityStatus = SecurityStatus.compromised;
      });
    } else {
      setState(() {
        _errorMessage =
            'Biometric not recognized. Try again ($_failedAttempts/$_maxAttempts attempts)';
        _showPasscodeOption = _failedAttempts >= 2;
      });
    }
  }

  Future<void> _handleAuthenticationError(String error) async {
    setState(() {
      _isLoading = false;
      _errorMessage = 'Authentication error. Please try again.';
      _showPasscodeOption = true;
    });

    HapticFeedback.lightImpact();
  }

  void _handlePasscodeAuthentication() {
    // In a real app, this would show a passcode input dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Passcode Authentication',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Passcode authentication would be implemented here with enterprise security policies.',
          style: GoogleFonts.inter(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _handleAuthenticationSuccess();
            },
            child: Text('Authenticate'),
          ),
        ],
      ),
    );
  }

  void _retryAuthentication() {
    setState(() {
      _errorMessage = null;
      _isScanning = true;
      _showPasscodeOption = false;
    });
    _triggerBiometricPrompt();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppTheme.backgroundDark : AppTheme.backgroundLight,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _fadeAnimation,
          builder: (context, child) {
            return Opacity(
              opacity: _fadeAnimation.value,
              child: SlideTransition(
                position: _slideAnimation,
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                  child: Column(
                    children: [
                      SizedBox(height: 4.h),

                      // App Logo/Title
                      Column(
                        children: [
                          Text(
                            'FinSecure IDS',
                            style: GoogleFonts.inter(
                              fontSize: 28.sp,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? AppTheme.primaryDark
                                  : AppTheme.primaryLight,
                            ),
                          ),
                          SizedBox(height: 1.h),
                          Text(
                            'Enterprise Security Monitoring',
                            style: GoogleFonts.inter(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w400,
                              color: isDark
                                  ? AppTheme.textSecondaryDark
                                  : AppTheme.textSecondaryLight,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 6.h),

                      // Security Shield with Animation
                      SecurityShieldWidget(
                        isScanning: _isScanning,
                        onTap: _failedAttempts < _maxAttempts
                            ? _retryAuthentication
                            : null,
                      ),

                      SizedBox(height: 4.h),

                      // Main Title
                      Text(
                        'Secure Access Required',
                        style: GoogleFonts.inter(
                          fontSize: 24.sp,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppTheme.textPrimaryDark
                              : AppTheme.textPrimaryLight,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      SizedBox(height: 2.h),

                      // Subtitle
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8.w),
                        child: Text(
                          'Biometric authentication is required to access financial security data and monitoring systems.',
                          style: GoogleFonts.inter(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w400,
                            color: isDark
                                ? AppTheme.textSecondaryDark
                                : AppTheme.textSecondaryLight,
                            height: 1.4,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),

                      SizedBox(height: 4.h),

                      // Security Status
                      SecurityStatusWidget(
                        status: _securityStatus,
                      ),

                      SizedBox(height: 4.h),

                      // Biometric Prompt
                      if (_failedAttempts < _maxAttempts)
                        BiometricPromptWidget(
                          biometricType: _biometricType,
                          isLoading: _isLoading,
                          errorMessage: _errorMessage,
                          showPasscodeOption: _showPasscodeOption,
                          onBiometricTap: _triggerBiometricPrompt,
                          onPasscodeTap: _handlePasscodeAuthentication,
                        ),

                      SizedBox(height: 4.h),

                      // Emergency Contact (shown when locked out or on error)
                      if (_failedAttempts >= _maxAttempts ||
                          _securityStatus == SecurityStatus.compromised)
                        EmergencyContactWidget(
                          isEnabled: true,
                        ),

                      SizedBox(height: 6.h),

                      // Security Compliance Footer
                      Container(
                        padding: EdgeInsets.all(4.w),
                        decoration: BoxDecoration(
                          color: (isDark
                                  ? AppTheme.surfaceDark
                                  : AppTheme.surfaceLight)
                              .withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: (isDark
                                    ? AppTheme.borderDark
                                    : AppTheme.borderLight)
                                .withValues(alpha: 0.3),
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CustomIconWidget(
                                  iconName: 'verified',
                                  size: 4.w,
                                  color: isDark
                                      ? AppTheme.successDark
                                      : AppTheme.successLight,
                                ),
                                SizedBox(width: 2.w),
                                Text(
                                  'SOC 2 Compliant',
                                  style: GoogleFonts.inter(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: isDark
                                        ? AppTheme.successDark
                                        : AppTheme.successLight,
                                  ),
                                ),
                                SizedBox(width: 4.w),
                                CustomIconWidget(
                                  iconName: 'security',
                                  size: 4.w,
                                  color: isDark
                                      ? AppTheme.successDark
                                      : AppTheme.successLight,
                                ),
                                SizedBox(width: 2.w),
                                Text(
                                  'ISO 27001',
                                  style: GoogleFonts.inter(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: isDark
                                        ? AppTheme.successDark
                                        : AppTheme.successLight,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 1.h),
                            Text(
                              'Enterprise-grade security for financial institutions',
                              style: GoogleFonts.inter(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w400,
                                color: isDark
                                    ? AppTheme.textSecondaryDark
                                    : AppTheme.textSecondaryLight,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 2.h),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}