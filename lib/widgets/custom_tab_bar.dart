import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

enum CustomTabBarVariant {
  primary,
  secondary,
  underlined,
  pills,
}

class CustomTabBar extends StatefulWidget implements PreferredSizeWidget {
  final CustomTabBarVariant variant;
  final TabController? controller;
  final List<String> tabs;
  final List<String>? routes;
  final ValueChanged<int>? onTap;
  final Color? backgroundColor;
  final Color? selectedColor;
  final Color? unselectedColor;
  final Color? indicatorColor;
  final bool isScrollable;
  final EdgeInsetsGeometry? padding;
  final bool enableHapticFeedback;

  const CustomTabBar({
    super.key,
    this.variant = CustomTabBarVariant.primary,
    this.controller,
    required this.tabs,
    this.routes,
    this.onTap,
    this.backgroundColor,
    this.selectedColor,
    this.unselectedColor,
    this.indicatorColor,
    this.isScrollable = false,
    this.padding,
    this.enableHapticFeedback = true,
  });

  @override
  State<CustomTabBar> createState() => _CustomTabBarState();

  @override
  Size get preferredSize => const Size.fromHeight(48);
}

class _CustomTabBarState extends State<CustomTabBar> {
  late TabController _controller;
  bool _isControllerInternal = false;

  // Default routes for security application
  final List<String> _defaultRoutes = [
    '/security-dashboard',
    '/real-time-alerts',
    '/threat-analysis-dashboard',
    '/incident-response',
    '/ml-model-performance',
    '/biometric-authentication',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _controller = TabController(
        length: widget.tabs.length,
        vsync: Ticker.new,
      );
      _isControllerInternal = true;
    } else {
      _controller = widget.controller!;
    }
  }

  @override
  void dispose() {
    if (_isControllerInternal) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _onTabTapped(int index) {
    if (widget.enableHapticFeedback) {
      HapticFeedback.selectionClick();
    }

    // Navigate to route if available
    final routes = widget.routes ?? _defaultRoutes;
    if (index < routes.length) {
      Navigator.pushNamed(context, routes[index]);
    }

    widget.onTap?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    switch (widget.variant) {
      case CustomTabBarVariant.primary:
        return _buildPrimaryTabBar(theme);
      case CustomTabBarVariant.secondary:
        return _buildSecondaryTabBar(theme);
      case CustomTabBarVariant.underlined:
        return _buildUnderlinedTabBar(theme);
      case CustomTabBarVariant.pills:
        return _buildPillsTabBar(theme);
    }
  }

  Widget _buildPrimaryTabBar(ThemeData theme) {
    return Container(
      color: widget.backgroundColor ?? theme.colorScheme.primary,
      padding: widget.padding,
      child: TabBar(
        controller: _controller,
        onTap: _onTabTapped,
        isScrollable: widget.isScrollable,
        labelColor: widget.selectedColor ?? theme.colorScheme.onPrimary,
        unselectedLabelColor: widget.unselectedColor ??
            theme.colorScheme.onPrimary.withValues(alpha: 0.7),
        indicatorColor: widget.indicatorColor ?? theme.colorScheme.onPrimary,
        indicatorWeight: 3,
        labelStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
        unselectedLabelStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.1,
        ),
        tabs: widget.tabs.map((tab) => Tab(text: tab)).toList(),
      ),
    );
  }

  Widget _buildSecondaryTabBar(ThemeData theme) {
    return Container(
      color: widget.backgroundColor ?? theme.colorScheme.surface,
      padding: widget.padding,
      child: TabBar(
        controller: _controller,
        onTap: _onTabTapped,
        isScrollable: widget.isScrollable,
        labelColor: widget.selectedColor ?? theme.colorScheme.primary,
        unselectedLabelColor:
            widget.unselectedColor ?? theme.colorScheme.onSurfaceVariant,
        indicatorColor: widget.indicatorColor ?? theme.colorScheme.primary,
        indicatorWeight: 2,
        labelStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
        unselectedLabelStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.1,
        ),
        tabs: widget.tabs.map((tab) => Tab(text: tab)).toList(),
      ),
    );
  }

  Widget _buildUnderlinedTabBar(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? theme.colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      padding: widget.padding,
      child: TabBar(
        controller: _controller,
        onTap: _onTabTapped,
        isScrollable: widget.isScrollable,
        labelColor: widget.selectedColor ?? theme.colorScheme.primary,
        unselectedLabelColor:
            widget.unselectedColor ?? theme.colorScheme.onSurfaceVariant,
        indicatorColor: widget.indicatorColor ?? theme.colorScheme.primary,
        indicatorWeight: 2,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.1,
        ),
        unselectedLabelStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.1,
        ),
        tabs: widget.tabs.map((tab) => Tab(text: tab)).toList(),
      ),
    );
  }

  Widget _buildPillsTabBar(ThemeData theme) {
    return Container(
      color: widget.backgroundColor ?? theme.colorScheme.surface,
      padding: widget.padding ??
          const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: widget.tabs.asMap().entries.map((entry) {
            final index = entry.key;
            final tab = entry.value;
            final isSelected = index == _controller.index;

            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () {
                  _controller.animateTo(index);
                  _onTabTapped(index);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? (widget.selectedColor ?? theme.colorScheme.primary)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? (widget.selectedColor ?? theme.colorScheme.primary)
                          : theme.colorScheme.outline.withValues(alpha: 0.5),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    tab,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight:
                          isSelected ? FontWeight.w500 : FontWeight.w400,
                      color: isSelected
                          ? theme.colorScheme.onPrimary
                          : (widget.unselectedColor ??
                              theme.colorScheme.onSurfaceVariant),
                      letterSpacing: 0.1,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

// Custom ticker provider for internal TabController
class Ticker extends TickerProvider {
  Ticker.new();

  @override
  Ticker createTicker(TickerCallback onTick) => Ticker._(onTick);

  Ticker._(TickerCallback onTick) : _onTick = onTick;

  final TickerCallback _onTick;
  bool _active = false;

  void start() {
    if (!_active) {
      _active = true;
      WidgetsBinding.instance.scheduleFrameCallback(_tick);
    }
  }

  void stop() {
    _active = false;
  }

  void _tick(Duration elapsed) {
    if (_active) {
      _onTick(elapsed);
      WidgetsBinding.instance.scheduleFrameCallback(_tick);
    }
  }

  @override
  void dispose() {
    stop();
  }
}
