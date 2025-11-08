import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/analysis_tools_bottom_sheet_widget.dart';
import './widgets/attack_vector_chart_widget.dart';
import './widgets/geographic_heat_map_widget.dart';
import './widgets/ml_performance_metrics_widget.dart';
import './widgets/threat_trend_chart_widget.dart';
import './widgets/time_range_selector_widget.dart';

class ThreatAnalysisDashboard extends StatefulWidget {
  const ThreatAnalysisDashboard({super.key});

  @override
  State<ThreatAnalysisDashboard> createState() =>
      _ThreatAnalysisDashboardState();
}

class _ThreatAnalysisDashboardState extends State<ThreatAnalysisDashboard>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _fabAnimationController;
  late Animation<double> _fabAnimation;

  String _selectedTimeRange = '24h';
  bool _isMLMetricsExpanded = false;
  DateTime? _lastUpdated;
  bool _isRefreshing = false;
  int _currentViewIndex = 0;

  final List<String> _analysisViews = [
    'Network Topology',
    'Fraud Patterns',
    'API Abuse Trends'
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _analysisViews.length, vsync: this);
    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fabAnimation = CurvedAnimation(
      parent: _fabAnimationController,
      curve: Curves.easeInOut,
    );
    _lastUpdated = DateTime.now().subtract(const Duration(minutes: 2));
    _fabAnimationController.forward();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _fabAnimationController.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    if (_isRefreshing) return;

    setState(() {
      _isRefreshing = true;
    });

    HapticFeedback.lightImpact();

    // Simulate data refresh
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isRefreshing = false;
      _lastUpdated = DateTime.now();
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Threat analysis data updated'),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      );
    }
  }

  void _showAnalysisTools() {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        builder: (context, scrollController) => AnalysisToolsBottomSheetWidget(
          onCustomQuery: _handleCustomQuery,
          onDataExport: _handleDataExport,
          onModelComparison: _handleModelComparison,
        ),
      ),
    );
  }

  void _handleCustomQuery() {
    // Navigate to custom query builder
    Navigator.pushNamed(context, '/threat-analysis-dashboard');
  }

  void _handleDataExport() {
    // Handle data export functionality
    HapticFeedback.lightImpact();
  }

  void _handleModelComparison() {
    // Navigate to ML model performance screen
    Navigator.pushNamed(context, '/ml-model-performance');
  }

  void _showCustomDatePicker() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(
        start: DateTime.now().subtract(const Duration(days: 7)),
        end: DateTime.now(),
      ),
    );

    if (picked != null) {
      setState(() {
        _selectedTimeRange = 'custom';
      });
      _refreshData();
    }
  }

  void _onDataPointTap() {
    HapticFeedback.selectionClick();
    // Show detailed threat information
  }

  void _onSectionTap() {
    HapticFeedback.selectionClick();
    // Show attack vector details
  }

  void _onMapTap() {
    HapticFeedback.lightImpact();
    // Show geographic threat details
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Threat Analysis',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        ),
        actions: [
          IconButton(
            onPressed: () => Navigator.pushNamed(context, '/real-time-alerts'),
            icon: Stack(
              children: [
                CustomIconWidget(
                  iconName: 'notifications_outlined',
                  size: 6.w,
                  color: theme.colorScheme.onSurface,
                ),
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    width: 2.w,
                    height: 2.w,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE63946),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (route) => Navigator.pushNamed(context, route),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: '/security-dashboard',
                child: Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'dashboard_outlined',
                      size: 5.w,
                      color: theme.colorScheme.onSurface,
                    ),
                    SizedBox(width: 3.w),
                    const Text('Dashboard'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: '/incident-response',
                child: Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'emergency_outlined',
                      size: 5.w,
                      color: theme.colorScheme.onSurface,
                    ),
                    SizedBox(width: 3.w),
                    const Text('Incident Response'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: '/ml-model-performance',
                child: Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'model_training_outlined',
                      size: 5.w,
                      color: theme.colorScheme.onSurface,
                    ),
                    SizedBox(width: 3.w),
                    const Text('ML Performance'),
                  ],
                ),
              ),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          onTap: (index) {
            setState(() {
              _currentViewIndex = index;
            });
            HapticFeedback.selectionClick();
          },
          labelColor: theme.colorScheme.primary,
          unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
          indicatorColor: theme.colorScheme.primary,
          indicatorWeight: 2,
          labelStyle: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w400,
          ),
          tabs: _analysisViews.map((view) => Tab(text: view)).toList(),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshData,
          color: theme.colorScheme.primary,
          child: TabBarView(
            controller: _tabController,
            children:
                _analysisViews.map((view) => _buildAnalysisView()).toList(),
          ),
        ),
      ),
      floatingActionButton: ScaleTransition(
        scale: _fabAnimation,
        child: FloatingActionButton.extended(
          onPressed: _showAnalysisTools,
          backgroundColor: theme.colorScheme.primary,
          foregroundColor: theme.colorScheme.onPrimary,
          elevation: 4,
          icon: CustomIconWidget(
            iconName: 'analytics',
            size: 5.w,
            color: theme.colorScheme.onPrimary,
          ),
          label: Text(
            'Analysis Tools',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnalysisView() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Time Range Selector
          TimeRangeSelectorWidget(
            selectedRange: _selectedTimeRange,
            lastUpdated: _lastUpdated,
            onRangeChanged: (range) {
              setState(() {
                _selectedTimeRange = range;
              });
              _refreshData();
            },
            onCustomDatePicker: _showCustomDatePicker,
            onRefresh: _refreshData,
          ),
          SizedBox(height: 4.w),

          // Threat Trend Chart
          ThreatTrendChartWidget(
            timeRange: _selectedTimeRange,
            onDataPointTap: _onDataPointTap,
          ),
          SizedBox(height: 4.w),

          // Attack Vector Distribution
          AttackVectorChartWidget(
            onSectionTap: _onSectionTap,
          ),
          SizedBox(height: 4.w),

          // Geographic Heat Map
          GeographicHeatMapWidget(
            onMapTap: _onMapTap,
          ),
          SizedBox(height: 4.w),

          // ML Performance Metrics (Expandable)
          MLPerformanceMetricsWidget(
            isExpanded: _isMLMetricsExpanded,
            onToggleExpanded: () {
              setState(() {
                _isMLMetricsExpanded = !_isMLMetricsExpanded;
              });
              HapticFeedback.lightImpact();
            },
          ),
          SizedBox(height: 8.w), // Extra space for FAB
        ],
      ),
    );
  }
}
