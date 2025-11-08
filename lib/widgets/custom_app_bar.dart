import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

enum CustomAppBarVariant {
  primary,
  secondary,
  transparent,
  critical,
}

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final CustomAppBarVariant variant;
  final List<Widget>? actions;
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final bool centerTitle;
  final double? elevation;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final PreferredSizeWidget? bottom;
  final bool showNotificationBadge;
  final int notificationCount;
  final VoidCallback? onNotificationTap;

  const CustomAppBar({
    super.key,
    required this.title,
    this.variant = CustomAppBarVariant.primary,
    this.actions,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.centerTitle = true,
    this.elevation,
    this.backgroundColor,
    this.foregroundColor,
    this.bottom,
    this.showNotificationBadge = false,
    this.notificationCount = 0,
    this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Determine colors based on variant
    Color? appBarBackgroundColor;
    Color? appBarForegroundColor;
    double appBarElevation;
    SystemUiOverlayStyle overlayStyle;

    switch (variant) {
      case CustomAppBarVariant.primary:
        appBarBackgroundColor = backgroundColor ?? theme.colorScheme.primary;
        appBarForegroundColor = foregroundColor ?? theme.colorScheme.onPrimary;
        appBarElevation = elevation ?? 2.0;
        overlayStyle = SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        );
        break;
      case CustomAppBarVariant.secondary:
        appBarBackgroundColor = backgroundColor ?? theme.colorScheme.surface;
        appBarForegroundColor = foregroundColor ?? theme.colorScheme.onSurface;
        appBarElevation = elevation ?? 1.0;
        overlayStyle = SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        );
        break;
      case CustomAppBarVariant.transparent:
        appBarBackgroundColor = backgroundColor ?? Colors.transparent;
        appBarForegroundColor = foregroundColor ?? theme.colorScheme.onSurface;
        appBarElevation = elevation ?? 0.0;
        overlayStyle = SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        );
        break;
      case CustomAppBarVariant.critical:
        appBarBackgroundColor = backgroundColor ?? theme.colorScheme.error;
        appBarForegroundColor = foregroundColor ?? theme.colorScheme.onError;
        appBarElevation = elevation ?? 4.0;
        overlayStyle = const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        );
        break;
    }

    return AppBar(
      systemOverlayStyle: overlayStyle,
      title: Text(
        title,
        style: GoogleFonts.inter(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: appBarForegroundColor,
          letterSpacing: 0.15,
        ),
      ),
      backgroundColor: appBarBackgroundColor,
      foregroundColor: appBarForegroundColor,
      elevation: appBarElevation,
      centerTitle: centerTitle,
      automaticallyImplyLeading: automaticallyImplyLeading,
      leading: leading,
      actions: _buildActions(context, appBarForegroundColor),
      bottom: bottom,
      shadowColor: theme.colorScheme.shadow,
    );
  }

  List<Widget>? _buildActions(BuildContext context, Color? foregroundColor) {
    final List<Widget> actionWidgets = [];

    // Add notification icon if enabled
    if (showNotificationBadge) {
      actionWidgets.add(
        Padding(
          padding: const EdgeInsets.only(right: 8.0),
          child: Stack(
            children: [
              IconButton(
                icon: Icon(
                  Icons.notifications_outlined,
                  color: foregroundColor,
                ),
                onPressed: onNotificationTap ??
                    () {
                      Navigator.pushNamed(context, '/real-time-alerts');
                    },
              ),
              if (notificationCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.error,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      notificationCount > 99
                          ? '99+'
                          : notificationCount.toString(),
                      style: GoogleFonts.inter(
                        color: Theme.of(context).colorScheme.onError,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    // Add menu icon for navigation
    actionWidgets.add(
      PopupMenuButton<String>(
        icon: Icon(
          Icons.more_vert,
          color: foregroundColor,
        ),
        onSelected: (String route) {
          Navigator.pushNamed(context, route);
        },
        itemBuilder: (BuildContext context) => [
          PopupMenuItem<String>(
            value: '/security-dashboard',
            child: Row(
              children: [
                const Icon(Icons.dashboard_outlined),
                const SizedBox(width: 12),
                Text(
                  'Dashboard',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuItem<String>(
            value: '/threat-analysis-dashboard',
            child: Row(
              children: [
                const Icon(Icons.analytics_outlined),
                const SizedBox(width: 12),
                Text(
                  'Threat Analysis',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuItem<String>(
            value: '/incident-response',
            child: Row(
              children: [
                const Icon(Icons.emergency_outlined),
                const SizedBox(width: 12),
                Text(
                  'Incident Response',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuItem<String>(
            value: '/ml-model-performance',
            child: Row(
              children: [
                const Icon(Icons.model_training_outlined),
                const SizedBox(width: 12),
                Text(
                  'ML Performance',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuItem<String>(
            value: '/biometric-authentication',
            child: Row(
              children: [
                const Icon(Icons.fingerprint_outlined),
                const SizedBox(width: 12),
                Text(
                  'Authentication',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    // Add custom actions if provided
    if (actions != null) {
      actionWidgets.addAll(actions!);
    }

    return actionWidgets;
  }

  @override
  Size get preferredSize => Size.fromHeight(
        kToolbarHeight + (bottom?.preferredSize.height ?? 0.0),
      );
}
