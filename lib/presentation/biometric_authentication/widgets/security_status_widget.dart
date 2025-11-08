import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

enum SecurityStatus {
  secure,
  warning,
  compromised,
  connecting,
}

class SecurityStatusWidget extends StatefulWidget {
  final SecurityStatus status;
  final String? customMessage;

  const SecurityStatusWidget({
    super.key,
    this.status = SecurityStatus.secure,
    this.customMessage,
  });

  @override
  State<SecurityStatusWidget> createState() => _SecurityStatusWidgetState();
}

class _SecurityStatusWidgetState extends State<SecurityStatusWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    if (widget.status == SecurityStatus.connecting) {
      _animationController.repeat(reverse: true);
    } else {
      _animationController.forward();
    }
  }

  @override
  void didUpdateWidget(SecurityStatusWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.status != oldWidget.status) {
      if (widget.status == SecurityStatus.connecting) {
        _animationController.repeat(reverse: true);
      } else {
        _animationController.stop();
        _animationController.forward();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Color _getStatusColor(bool isDark) {
    switch (widget.status) {
      case SecurityStatus.secure:
        return isDark ? AppTheme.successDark : AppTheme.successLight;
      case SecurityStatus.warning:
        return isDark ? AppTheme.warningDark : AppTheme.warningLight;
      case SecurityStatus.compromised:
        return isDark ? AppTheme.errorDark : AppTheme.errorLight;
      case SecurityStatus.connecting:
        return isDark ? AppTheme.primaryDark : AppTheme.primaryLight;
    }
  }

  IconData _getStatusIcon() {
    switch (widget.status) {
      case SecurityStatus.secure:
        return Icons.verified_user;
      case SecurityStatus.warning:
        return Icons.warning;
      case SecurityStatus.compromised:
        return Icons.security;
      case SecurityStatus.connecting:
        return Icons.sync;
    }
  }

  String _getStatusMessage() {
    if (widget.customMessage != null) {
      return widget.customMessage!;
    }

    switch (widget.status) {
      case SecurityStatus.secure:
        return 'Secure Connection Established';
      case SecurityStatus.warning:
        return 'Security Warning Detected';
      case SecurityStatus.compromised:
        return 'Security Compromised - Contact IT';
      case SecurityStatus.connecting:
        return 'Establishing Secure Connection...';
    }
  }

  String _getStatusSubtitle() {
    switch (widget.status) {
      case SecurityStatus.secure:
        return 'SSL/TLS encryption active • VPN connected';
      case SecurityStatus.warning:
        return 'Review security settings';
      case SecurityStatus.compromised:
        return 'Immediate action required';
      case SecurityStatus.connecting:
        return 'Validating certificates...';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final statusColor = _getStatusColor(isDark);

    return AnimatedBuilder(
      animation: _fadeAnimation,
      builder: (context, child) {
        return Opacity(
          opacity: _fadeAnimation.value,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(4.w),
            margin: EdgeInsets.symmetric(horizontal: 4.w),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: statusColor.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                // Status Icon
                Container(
                  width: 12.w,
                  height: 12.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: statusColor.withValues(alpha: 0.2),
                  ),
                  child: widget.status == SecurityStatus.connecting
                      ? Center(
                          child: SizedBox(
                            width: 6.w,
                            height: 6.w,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(statusColor),
                            ),
                          ),
                        )
                      : Center(
                          child: CustomIconWidget(
                            iconName: _getStatusIcon().codePoint.toString(),
                            size: 6.w,
                            color: statusColor,
                          ),
                        ),
                ),

                SizedBox(width: 3.w),

                // Status Text
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _getStatusMessage(),
                        style: GoogleFonts.inter(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 0.5.h),
                      Text(
                        _getStatusSubtitle(),
                        style: GoogleFonts.inter(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w400,
                          color: (isDark
                              ? AppTheme.textSecondaryDark
                              : AppTheme.textSecondaryLight),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),

                // Status Indicator
                Container(
                  width: 3.w,
                  height: 3.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: statusColor,
                    boxShadow: [
                      BoxShadow(
                        color: statusColor.withValues(alpha: 0.4),
                        blurRadius: 4,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
