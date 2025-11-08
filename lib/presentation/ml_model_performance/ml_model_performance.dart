import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/model_actions_bottom_sheet.dart';
import './widgets/model_comparison_widget.dart';
import './widgets/performance_chart_widget.dart';
import './widgets/performance_summary_card.dart';

class MlModelPerformance extends StatefulWidget {
  const MlModelPerformance({super.key});

  @override
  State<MlModelPerformance> createState() => _MlModelPerformanceState();
}

class _MlModelPerformanceState extends State<MlModelPerformance>
    with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  bool _isRefreshing = false;
  String _selectedModel = 'Fraud Detection Model v2.1';

  // Mock data for ML model performance
  final List<Map<String, dynamic>> _performanceSummary = [
    {
      "title": "Model Accuracy",
      "value": "97.3%",
      "subtitle": "Last 24 hours",
      "trend": "+2.1%",
      "isPositiveTrend": true,
      "icon": Icons.help_outline,
      "statusColor": Color(0xFF2D5016),
    },
    {
      "title": "Avg Latency",
      "value": "45ms",
      "subtitle": "Response time",
      "trend": "-8ms",
      "isPositiveTrend": true,
      "icon": Icons.speed,
      "statusColor": Color(0xFF4A90A4),
    },
    {
      "title": "Throughput",
      "value": "1,247/s",
      "subtitle": "Predictions/sec",
      "trend": "+156/s",
      "isPositiveTrend": true,
      "icon": Icons.trending_up,
      "statusColor": Color(0xFF2D5016),
    },
    {
      "title": "False Positives",
      "value": "2.7%",
      "subtitle": "Error rate",
      "trend": "-0.4%",
      "isPositiveTrend": true,
      "icon": Icons.error_outline,
      "statusColor": Color(0xFFE63946),
    },
  ];

  final List<Map<String, dynamic>> _accuracyData = [
    {"time": "00:00", "value": 0.965},
    {"time": "04:00", "value": 0.971},
    {"time": "08:00", "value": 0.968},
    {"time": "12:00", "value": 0.973},
    {"time": "16:00", "value": 0.969},
    {"time": "20:00", "value": 0.975},
    {"time": "24:00", "value": 0.973},
  ];

  final List<Map<String, dynamic>> _latencyData = [
    {"time": "00:00", "value": 52},
    {"time": "04:00", "value": 48},
    {"time": "08:00", "value": 65},
    {"time": "12:00", "value": 71},
    {"time": "16:00", "value": 58},
    {"time": "20:00", "value": 43},
    {"time": "24:00", "value": 45},
  ];

  final List<Map<String, dynamic>> _confidenceData = [
    {"time": "00:00", "value": 0.89},
    {"time": "04:00", "value": 0.92},
    {"time": "08:00", "value": 0.87},
    {"time": "12:00", "value": 0.94},
    {"time": "16:00", "value": 0.91},
    {"time": "20:00", "value": 0.96},
    {"time": "24:00", "value": 0.93},
  ];

  final List<Map<String, dynamic>> _modelComparison = [
    {
      "name": "Fraud Detection v2.1",
      "accuracy": 0.973,
      "latency": 45,
      "throughput": 1247,
      "falsePositives": 0.027,
      "version": "2.1.0",
      "type": "Random Forest",
      "lastUpdated": "2025-10-08",
      "trainingData": "2.3M transactions",
    },
    {
      "name": "Lateral Movement v1.8",
      "accuracy": 0.941,
      "latency": 62,
      "throughput": 892,
      "falsePositives": 0.059,
      "version": "1.8.2",
      "type": "Neural Network",
      "lastUpdated": "2025-10-07",
      "trainingData": "1.8M network logs",
    },
    {
      "name": "API Abuse v3.0",
      "accuracy": 0.987,
      "latency": 38,
      "throughput": 1456,
      "falsePositives": 0.013,
      "version": "3.0.1",
      "type": "Gradient Boosting",
      "lastUpdated": "2025-10-09",
      "trainingData": "4.1M API calls",
    },
  ];

  final List<Map<String, dynamic>> _recentPredictions = [
    {
      "timestamp": "2025-10-09 08:58:42",
      "type": "Fraud Detection",
      "confidence": 0.94,
      "result": "Suspicious",
      "details": "Unusual transaction pattern detected",
    },
    {
      "timestamp": "2025-10-09 08:57:15",
      "type": "API Abuse",
      "confidence": 0.87,
      "result": "Normal",
      "details": "Standard API usage pattern",
    },
    {
      "timestamp": "2025-10-09 08:56:33",
      "type": "Lateral Movement",
      "confidence": 0.92,
      "result": "Alert",
      "details": "Potential privilege escalation",
    },
    {
      "timestamp": "2025-10-09 08:55:21",
      "type": "Fraud Detection",
      "confidence": 0.89,
      "result": "Normal",
      "details": "Transaction within normal parameters",
    },
  ];

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    setState(() {
      _isRefreshing = true;
    });

    // Simulate data refresh
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isRefreshing = false;
    });

    Fluttertoast.showToast(
      msg: "Performance data updated",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
    );
  }

  void _showModelActions() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ModelActionsBottomSheet(
        modelName: _selectedModel,
        onRetrain: () {
          // Handle model retraining
        },
        onExport: () {
          // Handle report export
        },
        onScheduleMaintenance: () {
          // Handle maintenance scheduling
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'ML Model Performance',
          style: theme.appBarTheme.titleTextStyle,
        ),
        backgroundColor: theme.appBarTheme.backgroundColor,
        foregroundColor: theme.appBarTheme.foregroundColor,
        elevation: theme.appBarTheme.elevation,
        actions: [
          IconButton(
            onPressed: () =>
                Navigator.pushNamed(context, '/threat-analysis-dashboard'),
            icon: CustomIconWidget(
              iconName: 'analytics',
              color: theme.appBarTheme.foregroundColor ??
                  theme.colorScheme.onPrimary,
              size: 6.w,
            ),
          ),
          PopupMenuButton<String>(
            icon: CustomIconWidget(
              iconName: 'more_vert',
              color: theme.appBarTheme.foregroundColor ??
                  theme.colorScheme.onPrimary,
              size: 6.w,
            ),
            onSelected: (String route) {
              Navigator.pushNamed(context, route);
            },
            itemBuilder: (BuildContext context) => [
              PopupMenuItem<String>(
                value: '/security-dashboard',
                child: Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'dashboard',
                      color: theme.colorScheme.onSurface,
                      size: 5.w,
                    ),
                    SizedBox(width: 3.w),
                    Text('Dashboard'),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: '/real-time-alerts',
                child: Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'notifications',
                      color: theme.colorScheme.onSurface,
                      size: 5.w,
                    ),
                    SizedBox(width: 3.w),
                    Text('Alerts'),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: '/incident-response',
                child: Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'emergency',
                      color: theme.colorScheme.onSurface,
                      size: 5.w,
                    ),
                    SizedBox(width: 3.w),
                    Text('Incident Response'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            // Performance Summary Cards
            SliverToBoxAdapter(
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 2.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Performance Overview',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 16.sp,
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 3.w, vertical: 1.h),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 2.w,
                                  height: 2.w,
                                  decoration: BoxDecoration(
                                    color: AppTheme
                                        .lightTheme.colorScheme.tertiary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                SizedBox(width: 2.w),
                                Text(
                                  'Active',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 10.sp,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 2.h),
                    SizedBox(
                      height: 18.h,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(horizontal: 2.w),
                        itemCount: _performanceSummary.length,
                        itemBuilder: (context, index) {
                          final item = _performanceSummary[index];
                          return PerformanceSummaryCard(
                            title: item['title'] as String,
                            value: item['value'] as String,
                            subtitle: item['subtitle'] as String,
                            statusColor: item['statusColor'] as Color,
                            icon: item['icon'] as IconData,
                            trend: item['trend'] as String,
                            isPositiveTrend: item['isPositiveTrend'] as bool,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Performance Charts
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                    child: Text(
                      'Performance Metrics',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 16.sp,
                      ),
                    ),
                  ),
                  PerformanceChartWidget(
                    chartType: ChartType.accuracy,
                    data: _accuracyData,
                    title: 'Model Accuracy Over Time',
                    yAxisLabel: 'Accuracy Percentage',
                  ),
                  PerformanceChartWidget(
                    chartType: ChartType.latency,
                    data: _latencyData,
                    title: 'Inference Latency Distribution',
                    yAxisLabel: 'Response Time (ms)',
                  ),
                  PerformanceChartWidget(
                    chartType: ChartType.confidence,
                    data: _confidenceData,
                    title: 'Prediction Confidence Scores',
                    yAxisLabel: 'Confidence Level',
                  ),
                ],
              ),
            ),

            // Model Comparison
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                    child: Text(
                      'Model Comparison',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 16.sp,
                      ),
                    ),
                  ),
                  ModelComparisonWidget(models: _modelComparison),
                ],
              ),
            ),

            // Recent Predictions
            SliverToBoxAdapter(
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: theme.colorScheme.outline.withValues(alpha: 0.2),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: theme.colorScheme.shadow.withValues(alpha: 0.1),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.all(4.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Recent Predictions',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 14.sp,
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 3.w, vertical: 1.h),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Live',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w500,
                                fontSize: 10.sp,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      itemCount: _recentPredictions.length,
                      separatorBuilder: (context, index) => Divider(
                        color: theme.colorScheme.outline.withValues(alpha: 0.2),
                        height: 1,
                      ),
                      itemBuilder: (context, index) {
                        final prediction = _recentPredictions[index];
                        final isAlert = prediction['result'] == 'Alert' ||
                            prediction['result'] == 'Suspicious';

                        return Container(
                          padding: EdgeInsets.symmetric(vertical: 2.h),
                          child: Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(2.w),
                                decoration: BoxDecoration(
                                  color: isAlert
                                      ? theme.colorScheme.error
                                          .withValues(alpha: 0.1)
                                      : AppTheme.lightTheme.colorScheme.tertiary
                                          .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: CustomIconWidget(
                                  iconName:
                                      isAlert ? 'warning' : 'check_circle',
                                  color: isAlert
                                      ? theme.colorScheme.error
                                      : AppTheme
                                          .lightTheme.colorScheme.tertiary,
                                  size: 5.w,
                                ),
                              ),
                              SizedBox(width: 3.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          prediction['type'] as String,
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 12.sp,
                                          ),
                                        ),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 2.w, vertical: 0.5.h),
                                          decoration: BoxDecoration(
                                            color: isAlert
                                                ? theme.colorScheme.error
                                                    .withValues(alpha: 0.1)
                                                : AppTheme.lightTheme
                                                    .colorScheme.tertiary
                                                    .withValues(alpha: 0.1),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            prediction['result'] as String,
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                              color: isAlert
                                                  ? theme.colorScheme.error
                                                  : AppTheme.lightTheme
                                                      .colorScheme.tertiary,
                                              fontWeight: FontWeight.w500,
                                              fontSize: 9.sp,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 0.5.h),
                                    Text(
                                      prediction['details'] as String,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                        fontSize: 10.sp,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    SizedBox(height: 0.5.h),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          prediction['timestamp'] as String,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: theme
                                                .colorScheme.onSurfaceVariant
                                                .withValues(alpha: 0.7),
                                            fontSize: 9.sp,
                                          ),
                                        ),
                                        Text(
                                          'Confidence: ${((prediction['confidence'] as num) * 100).toStringAsFixed(0)}%',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: theme.colorScheme.primary,
                                            fontWeight: FontWeight.w500,
                                            fontSize: 9.sp,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    SizedBox(height: 2.h),
                  ],
                ),
              ),
            ),

            // Bottom spacing
            SliverToBoxAdapter(
              child: SizedBox(height: 10.h),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showModelActions,
        backgroundColor: theme.floatingActionButtonTheme.backgroundColor,
        foregroundColor: theme.floatingActionButtonTheme.foregroundColor,
        icon: CustomIconWidget(
          iconName: 'settings',
          color: theme.floatingActionButtonTheme.foregroundColor ??
              theme.colorScheme.onError,
          size: 5.w,
        ),
        label: Text(
          'Model Actions',
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
