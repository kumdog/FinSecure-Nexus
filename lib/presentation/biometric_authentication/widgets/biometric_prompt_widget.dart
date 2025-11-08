import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

enum BiometricType {
  faceId,
  touchId,
  fingerprint,
  faceUnlock,
  none,
}

class BiometricPromptWidget extends StatefulWidget {
  final BiometricType biometricType;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onBiometricTap;
  final VoidCallback? onPasscodeTap;
  final bool showPasscodeOption;

  const BiometricPromptWidget({
    super.key,
    this.biometricType = BiometricType.fingerprint,
    this.isLoading = false,
    this.errorMessage,
    this.onBiometricTap,
    this.onPasscodeTap,
    this.showPasscodeOption = false,
  });

  @override
  State<BiometricPromptWidget> createState() => _BiometricPromptWidgetState();
}

class _BiometricPromptWidgetState extends State<BiometricPromptWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _shakeAnimation = Tween<double>(
      begin: 0,
      end: 10,
    ).animate(CurvedAnimation(
      parent: _shakeController,
      curve: Curves.elasticIn,
    ));
  }

  @override
  void didUpdateWidget(BiometricPromptWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.errorMessage != null &&
        widget.errorMessage != oldWidget.errorMessage) {
      _triggerShakeAnimation();
    }
  }

  void _triggerShakeAnimation() {
    _shakeController.forward().then((_) {
      _shakeController.reverse();
    });
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  String _getBiometricTitle() {
    switch (widget.biometricType) {
      case BiometricType.faceId:
        return 'Face ID Authentication';
      case BiometricType.touchId:
        return 'Touch ID Authentication';
      case BiometricType.fingerprint:
        return 'Fingerprint Authentication';
      case BiometricType.faceUnlock:
        return 'Face Unlock Authentication';
      case BiometricType.none:
        return 'Biometric Authentication';
    }
  }

  String _getBiometricInstruction() {
    switch (widget.biometricType) {
      case BiometricType.faceId:
        return 'Look at your device to authenticate';
      case BiometricType.touchId:
        return 'Place your finger on the Touch ID sensor';
      case BiometricType.fingerprint:
        return 'Place your finger on the fingerprint sensor';
      case BiometricType.faceUnlock:
        return 'Look at your device to unlock';
      case BiometricType.none:
        return 'Use your device biometric to authenticate';
    }
  }

  IconData _getBiometricIcon() {
    switch (widget.biometricType) {
      case BiometricType.faceId:
      case BiometricType.faceUnlock:
        return Icons.face;
      case BiometricType.touchId:
      case BiometricType.fingerprint:
        return Icons.fingerprint;
      case BiometricType.none:
        return Icons.security;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_shakeAnimation.value, 0),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(6.w),
            margin: EdgeInsets.symmetric(horizontal: 4.w),
            decoration: BoxDecoration(
              color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: widget.errorMessage != null
                    ? (isDark ? AppTheme.errorDark : AppTheme.errorLight)
                    : (isDark ? AppTheme.borderDark : AppTheme.borderLight),
                width: widget.errorMessage != null ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: (isDark ? AppTheme.shadowDark : AppTheme.shadowLight)
                      .withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Biometric Icon
                Container(
                  width: 20.w,
                  height: 20.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.errorMessage != null
                        ? (isDark ? AppTheme.errorDark : AppTheme.errorLight)
                            .withValues(alpha: 0.1)
                        : (isDark
                                ? AppTheme.primaryDark
                                : AppTheme.primaryLight)
                            .withValues(alpha: 0.1),
                  ),
                  child: widget.isLoading
                      ? Center(
                          child: SizedBox(
                            width: 8.w,
                            height: 8.w,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                isDark
                                    ? AppTheme.primaryDark
                                    : AppTheme.primaryLight,
                              ),
                            ),
                          ),
                        )
                      : Center(
                          child: CustomIconWidget(
                            iconName: _getBiometricIcon().codePoint.toString(),
                            size: 10.w,
                            color: widget.errorMessage != null
                                ? (isDark
                                    ? AppTheme.errorDark
                                    : AppTheme.errorLight)
                                : (isDark
                                    ? AppTheme.primaryDark
                                    : AppTheme.primaryLight),
                          ),
                        ),
                ),

                SizedBox(height: 3.h),

                // Title
                Text(
                  _getBiometricTitle(),
                  style: GoogleFonts.inter(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppTheme.textPrimaryDark
                        : AppTheme.textPrimaryLight,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 1.h),

                // Instruction or Error
                Text(
                  widget.errorMessage ?? _getBiometricInstruction(),
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                    color: widget.errorMessage != null
                        ? (isDark ? AppTheme.errorDark : AppTheme.errorLight)
                        : (isDark
                            ? AppTheme.textSecondaryDark
                            : AppTheme.textSecondaryLight),
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 4.h),

                // Biometric Button
                SizedBox(
                  width: double.infinity,
                  height: 6.h,
                  child: ElevatedButton(
                    onPressed: widget.isLoading
                        ? null
                        : () {
                            HapticFeedback.lightImpact();
                            widget.onBiometricTap?.call();
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                      foregroundColor: isDark
                          ? AppTheme.onPrimaryDark
                          : AppTheme.onPrimaryLight,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 2,
                    ),
                    child: widget.isLoading
                        ? SizedBox(
                            width: 5.w,
                            height: 5.w,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                isDark
                                    ? AppTheme.onPrimaryDark
                                    : AppTheme.onPrimaryLight,
                              ),
                            ),
                          )
                        : Text(
                            'Authenticate',
                            style: GoogleFonts.inter(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),

                // Passcode Option
                if (widget.showPasscodeOption) ...[
                  SizedBox(height: 2.h),
                  TextButton(
                    onPressed: widget.onPasscodeTap,
                    child: Text(
                      'Use Passcode',
                      style: GoogleFonts.inter(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: isDark
                            ? AppTheme.primaryDark
                            : AppTheme.primaryLight,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
