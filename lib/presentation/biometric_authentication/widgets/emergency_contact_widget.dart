import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class EmergencyContactWidget extends StatelessWidget {
  final VoidCallback? onContactSupport;
  final bool isEnabled;

  const EmergencyContactWidget({
    super.key,
    this.onContactSupport,
    this.isEnabled = true,
  });

  void _showContactOptions(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(6.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 12.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: (isDark
                        ? AppTheme.textSecondaryDark
                        : AppTheme.textSecondaryLight)
                    .withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            SizedBox(height: 3.h),

            // Title
            Text(
              'IT Support Contact',
              style: GoogleFonts.inter(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppTheme.textPrimaryDark
                    : AppTheme.textPrimaryLight,
              ),
            ),

            SizedBox(height: 1.h),

            Text(
              'Choose how to contact IT support for assistance',
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
                color: isDark
                    ? AppTheme.textSecondaryDark
                    : AppTheme.textSecondaryLight,
              ),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 4.h),

            // Contact Options
            _buildContactOption(
              context,
              icon: Icons.phone,
              title: 'Call IT Helpdesk',
              subtitle: '+1 (555) 123-4567',
              onTap: () {
                Navigator.pop(context);
                HapticFeedback.lightImpact();
                // In a real app, this would launch the phone dialer
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Calling IT Helpdesk...'),
                    backgroundColor:
                        isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                  ),
                );
              },
            ),

            SizedBox(height: 2.h),

            _buildContactOption(
              context,
              icon: Icons.email,
              title: 'Email Support',
              subtitle: 'security@finsecure.com',
              onTap: () {
                Navigator.pop(context);
                HapticFeedback.lightImpact();
                // In a real app, this would launch the email client
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Opening email client...'),
                    backgroundColor:
                        isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                  ),
                );
              },
            ),

            SizedBox(height: 2.h),

            _buildContactOption(
              context,
              icon: Icons.chat,
              title: 'Live Chat',
              subtitle: 'Available 24/7',
              onTap: () {
                Navigator.pop(context);
                HapticFeedback.lightImpact();
                // In a real app, this would open a chat interface
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Connecting to live chat...'),
                    backgroundColor:
                        isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                  ),
                );
              },
            ),

            SizedBox(height: 4.h),

            // Cancel Button
            SizedBox(
              width: double.infinity,
              height: 6.h,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Cancel',
                  style: GoogleFonts.inter(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                    color: isDark
                        ? AppTheme.textSecondaryDark
                        : AppTheme.textSecondaryLight,
                  ),
                ),
              ),
            ),

            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  Widget _buildContactOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          border: Border.all(
            color: (isDark ? AppTheme.borderDark : AppTheme.borderLight)
                .withValues(alpha: 0.5),
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 12.w,
              height: 12.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (isDark ? AppTheme.primaryDark : AppTheme.primaryLight)
                    .withValues(alpha: 0.1),
              ),
              child: Center(
                child: CustomIconWidget(
                  iconName: icon.codePoint.toString(),
                  size: 6.w,
                  color: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                ),
              ),
            ),
            SizedBox(width: 4.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                      color: isDark
                          ? AppTheme.textPrimaryDark
                          : AppTheme.textPrimaryLight,
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    subtitle,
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
            ),
            CustomIconWidget(
              iconName: 'arrow_forward_ios',
              size: 4.w,
              color: isDark
                  ? AppTheme.textSecondaryDark
                  : AppTheme.textSecondaryLight,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      decoration: BoxDecoration(
        color: (isDark ? AppTheme.errorDark : AppTheme.errorLight)
            .withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: (isDark ? AppTheme.errorDark : AppTheme.errorLight)
              .withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: 'support_agent',
                size: 6.w,
                color: isDark ? AppTheme.errorDark : AppTheme.errorLight,
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Need Help?',
                      style: GoogleFonts.inter(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color:
                            isDark ? AppTheme.errorDark : AppTheme.errorLight,
                      ),
                    ),
                    Text(
                      'Contact IT support for account assistance',
                      style: GoogleFonts.inter(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w400,
                        color: isDark
                            ? AppTheme.textSecondaryDark
                            : AppTheme.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          SizedBox(
            width: double.infinity,
            height: 5.h,
            child: OutlinedButton(
              onPressed: isEnabled
                  ? () {
                      HapticFeedback.lightImpact();
                      if (onContactSupport != null) {
                        onContactSupport!();
                      } else {
                        _showContactOptions(context);
                      }
                    }
                  : null,
              style: OutlinedButton.styleFrom(
                foregroundColor:
                    isDark ? AppTheme.errorDark : AppTheme.errorLight,
                side: BorderSide(
                  color: isDark ? AppTheme.errorDark : AppTheme.errorLight,
                  width: 1,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Contact IT Support',
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
