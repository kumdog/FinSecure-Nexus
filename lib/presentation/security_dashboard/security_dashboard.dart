import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/critical_alert_card.dart';
import './widgets/metric_card.dart';
import './widgets/quick_actions_panel.dart';
import './widgets/status_header.dart';

class SecurityDashboard extends StatefulWidget {
  const SecurityDashboard({super.key});

  @override
  State<SecurityDashboard> createState() => _SecurityDashboardState();
}

class _SecurityDashboardState extends State<SecurityDashboard>
    with TickerProviderStateMixin {
  bool _isRefreshing = false;
  int _selectedBottomNavIndex = 0;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Mock data for security dashboard
  final Map<String, dynamic> _dashboardData = {
    "securityStatus": {
      "threatLevel": "High",
      "activeIncidents": 7,
      "isSecureConnection": true,
      "currentShift": "Night Shift",
      "lastUpdated": "2025-10-09T08:58:15.366982Z"
    },
    "metrics": [
      {
        "id": 1,
        "title": "API Abuse Attempts",
        "value": "142",
        "subtitle": "Last 24 hours",
        "icon": "api",
        "iconColor": "#E63946",
        "trendData": [
          45.0,
          52.0,
          48.0,
          61.0,
          58.0,
          67.0,
          72.0,
          68.0,
          75.0,
          82.0,
          78.0,
          85.0
        ],
        "isIncreasing": true,
        "changePercent": "+23%"
      },
      {
        "id": 2,
        "title": "Fraud Detection Hits",
        "value": "89",
        "subtitle": "Suspicious transactions",
        "icon": "security",
        "iconColor": "#B7410E",
        "trendData": [
          32.0,
          28.0,
          35.0,
          31.0,
          29.0,
          33.0,
          36.0,
          34.0,
          38.0,
          41.0,
          39.0,
          42.0
        ],
        "isIncreasing": true,
        "changePercent": "+15%"
      },
      {
        "id": 3,
        "title": "Lateral Movement Alerts",
        "value": "23",
        "subtitle": "Network anomalies",
        "icon": "network_check",
        "iconColor": "#4A90A4",
        "trendData": [
          15.0,
          18.0,
          16.0,
          14.0,
          12.0,
          10.0,
          8.0,
          11.0,
          9.0,
          7.0,
          6.0,
          5.0
        ],
        "isIncreasing": false,
        "changePercent": "-8%"
      },
      {
        "id": 4,
        "title": "Impossible Travel",
        "value": "12",
        "subtitle": "Geographic anomalies",
        "icon": "travel_explore",
        "iconColor": "#2D5016",
        "trendData": [
          8.0,
          9.0,
          11.0,
          7.0,
          6.0,
          8.0,
          10.0,
          12.0,
          9.0,
          11.0,
          8.0,
          6.0
        ],
        "isIncreasing": false,
        "changePercent": "-12%"
      }
    ],
    "recentAlerts": [
      {
        "id": 1,
        "type": "Critical",
        "message":
            "Multiple failed authentication attempts detected from IP 192.168.1.100",
        "timestamp": "2025-10-09T08:45:00Z",
        "severity": "high"
      },
      {
        "id": 2,
        "type": "Warning",
        "message":
            "Unusual API call pattern detected for user account: admin@finbank.com",
        "timestamp": "2025-10-09T08:30:00Z",
        "severity": "medium"
      }
    ]
  };

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    if (_isRefreshing) return;

    setState(() {
      _isRefreshing = true;
    });

    // Provide haptic feedback
    HapticFeedback.lightImpact();

    // Simulate data refresh
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        _isRefreshing = false;
      });
    }
  }

  void _onBottomNavTap(int index) {
    setState(() {
      _selectedBottomNavIndex = index;
    });

    // Navigate to different screens based on index
    switch (index) {
      case 0:
        // Already on dashboard
        break;
      case 1:
        Navigator.pushNamed(context, '/real-time-alerts');
        break;
      case 2:
        Navigator.pushNamed(context, '/threat-analysis-dashboard');
        break;
      case 3:
        Navigator.pushNamed(context, '/incident-response');
        break;
      case 4:
        Navigator.pushNamed(context, '/ml-model-performance');
        break;
    }
  }

  Color _getThreatLevelColor(String threatLevel) {
    switch (threatLevel.toLowerCase()) {
      case 'critical':
        return const Color(0xFFE63946);
      case 'high':
        return const Color(0xFFB7410E);
      case 'medium':
        return const Color(0xFF4A90A4);
      case 'low':
        return const Color(0xFF2D5016);
      default:
        return const Color(0xFF6B7280);
    }
  }

  Color _getMetricIconColor(String colorHex) {
    return Color(int.parse(colorHex.replaceFirst('#', '0xFF')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final securityStatus =
        _dashboardData["securityStatus"] as Map<String, dynamic>;
    final metrics = _dashboardData["metrics"] as List<dynamic>;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: RefreshIndicator(
          onRefresh: _handleRefresh,
          color: theme.colorScheme.primary,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: StatusHeader(
                  isSecureConnection:
                      securityStatus["isSecureConnection"] as bool,
                  currentShift: securityStatus["currentShift"] as String,
                  onRefresh: _handleRefresh,
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(height: 2.h),
              ),
              SliverToBoxAdapter(
                child: CriticalAlertCard(
                  threatLevel: securityStatus["threatLevel"] as String,
                  activeIncidents: securityStatus["activeIncidents"] as int,
                  threatColor: _getThreatLevelColor(
                      securityStatus["threatLevel"] as String),
                  onTap: () {
                    Navigator.pushNamed(context, '/real-time-alerts');
                  },
                ),
              ),
              SliverToBoxAdapter(
                child: QuickActionsPanel(
                  onViewDetails: () {
                    Navigator.pushNamed(context, '/threat-analysis-dashboard');
                  },
                  onCreateIncident: () {
                    Navigator.pushNamed(context, '/incident-response');
                  },
                  onAcknowledgeAlert: () {
                    HapticFeedback.selectionClick();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Alert acknowledged successfully',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onInverseSurface,
                          ),
                        ),
                        backgroundColor: theme.colorScheme.inverseSurface,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    );
                  },
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final metric = metrics[index] as Map<String, dynamic>;
                    final trendData = (metric["trendData"] as List<dynamic>)
                        .map((e) => (e as num).toDouble())
                        .toList();

                    return MetricCard(
                      title: metric["title"] as String,
                      value: metric["value"] as String,
                      subtitle: metric["subtitle"] as String,
                      icon: _getIconFromString(metric["icon"] as String),
                      iconColor:
                          _getMetricIconColor(metric["iconColor"] as String),
                      trendData: trendData,
                      isIncreasing: metric["isIncreasing"] as bool,
                      onTap: () {
                        Navigator.pushNamed(
                            context, '/threat-analysis-dashboard');
                      },
                      onViewDetails: () {
                        Navigator.pushNamed(
                            context, '/threat-analysis-dashboard');
                      },
                      onCreateIncident: () {
                        Navigator.pushNamed(context, '/incident-response');
                      },
                      onAcknowledge: () {
                        HapticFeedback.selectionClick();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Metric acknowledged',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onInverseSurface,
                              ),
                            ),
                            backgroundColor: theme.colorScheme.inverseSurface,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        );
                      },
                    );
                  },
                  childCount: metrics.length,
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(height: 10.h),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, '/threat-analysis-dashboard');
        },
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        icon: CustomIconWidget(
          iconName: 'search',
          color: theme.colorScheme.onPrimary,
          size: 24,
        ),
        label: Text(
          'New Search',
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedBottomNavIndex,
        onTap: _onBottomNavTap,
        backgroundColor: theme.colorScheme.surface,
        selectedItemColor: theme.colorScheme.primary,
        unselectedItemColor: theme.colorScheme.onSurfaceVariant,
        elevation: 8.0,
        selectedLabelStyle: theme.textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w500,
        ),
        unselectedLabelStyle: theme.textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w400,
        ),
        items: [
          BottomNavigationBarItem(
            icon: CustomIconWidget(
              iconName: 'dashboard',
              color: _selectedBottomNavIndex == 0
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
              size: 24,
            ),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Stack(
              children: [
                CustomIconWidget(
                  iconName: 'notifications',
                  color: _selectedBottomNavIndex == 1
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                  size: 24,
                ),
                if (securityStatus["activeIncidents"] as int > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.error,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        (securityStatus["activeIncidents"] as int).toString(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onError,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            label: 'Alerts',
          ),
          BottomNavigationBarItem(
            icon: CustomIconWidget(
              iconName: 'analytics',
              color: _selectedBottomNavIndex == 2
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
              size: 24,
            ),
            label: 'Analysis',
          ),
          BottomNavigationBarItem(
            icon: CustomIconWidget(
              iconName: 'emergency',
              color: _selectedBottomNavIndex == 3
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
              size: 24,
            ),
            label: 'Incidents',
          ),
          BottomNavigationBarItem(
            icon: CustomIconWidget(
              iconName: 'assessment',
              color: _selectedBottomNavIndex == 4
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
              size: 24,
            ),
            label: 'Reports',
          ),
        ],
      ),
    );
  }

  IconData _getIconFromString(String iconName) {
    switch (iconName) {
      case 'api':
        return Icons.api;
      case 'security':
        return Icons.security;
      case 'network_check':
        return Icons.network_check;
      case 'travel_explore':
        return Icons.travel_explore;
      default:
        return Icons.security;
    }
  }
}
