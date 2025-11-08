import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class MLPerformanceMetricsWidget extends StatefulWidget {
  final bool isExpanded;
  final VoidCallback? onToggleExpanded;

  const MLPerformanceMetricsWidget({
    super.key,
    required this.isExpanded,
    this.onToggleExpanded,
  });

  @override
  State<MLPerformanceMetricsWidget> createState() =>
      _MLPerformanceMetricsWidgetState();
}

class _MLPerformanceMetricsWidgetState extends State<MLPerformanceMetricsWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _expandAnimation;

  // Mock ML performance data
  final List<Map<String, dynamic>> mlModels = [
    {
      "name": "Fraud Detection Model",
      "accuracy": 94.2,
      "precision": 91.8,
      "recall": 89.5,
      "f1Score": 90.6,
      "falsePositiveRate": 5.8,
      "confidenceScore": 0.92,
      "status": "active",
    },
    {
      "name": "API Abuse Detection",
      "accuracy": 87.9,
      "precision": 85.3,
      "recall": 88.1,
      "f1Score": 86.7,
      "falsePositiveRate": 12.1,
      "confidenceScore": 0.88,
      "status": "active",
    },
    {
      "name": "Lateral Movement Detector",
      "accuracy": 91.5,
      "precision": 89.2,
      "recall": 92.8,
      "f1Score": 91.0,
      "falsePositiveRate": 8.5,
      "confidenceScore": 0.91,
      "status": "training",
    },
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _expandAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );

    if (widget.isExpanded) {
      _animationController.forward();
    }
  }

  @override
  void didUpdateWidget(MLPerformanceMetricsWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isExpanded != oldWidget.isExpanded) {
      if (widget.isExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'active':
        return const Color(0xFF10B981);
      case 'training':
        return const Color(0xFFF59E0B);
      case 'inactive':
        return const Color(0xFFEF4444);
      default:
        return Colors.grey;
    }
  }

  Color _getPerformanceColor(double value) {
    if (value >= 90) return const Color(0xFF10B981);
    if (value >= 80) return const Color(0xFFF59E0B);
    return const Color(0xFFEF4444);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: widget.onToggleExpanded,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'ML Model Performance',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 2.w, vertical: 0.5.h),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${mlModels.where((m) => m["status"] == "active").length} Active',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: const Color(0xFF10B981),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    SizedBox(width: 2.w),
                    AnimatedRotation(
                      turns: widget.isExpanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 300),
                      child: CustomIconWidget(
                        iconName: 'keyboard_arrow_down',
                        size: 6.w,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 2.h),
          // Summary metrics (always visible)
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  'Avg Accuracy',
                  '${(mlModels.map((m) => m["accuracy"] as double).reduce((a, b) => a + b) / mlModels.length).toStringAsFixed(1)}%',
                  const Color(0xFF10B981),
                  theme,
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: _buildMetricCard(
                  'Avg Confidence',
                  '${(mlModels.map((m) => m["confidenceScore"] as double).reduce((a, b) => a + b) / mlModels.length).toStringAsFixed(2)}',
                  const Color(0xFF3B82F6),
                  theme,
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: _buildMetricCard(
                  'False Positive',
                  '${(mlModels.map((m) => m["falsePositiveRate"] as double).reduce((a, b) => a + b) / mlModels.length).toStringAsFixed(1)}%',
                  const Color(0xFFF59E0B),
                  theme,
                ),
              ),
            ],
          ),
          // Expanded content
          SizeTransition(
            sizeFactor: _expandAnimation,
            child: Column(
              children: [
                SizedBox(height: 3.h),
                // Individual model performance
                ...mlModels
                    .map((model) => _buildModelCard(model, theme))
                    .toList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(
      String title, String value, Color color, ThemeData theme) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 0.5.h),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModelCard(Map<String, dynamic> model, ThemeData theme) {
    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  model["name"] as String,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: _getStatusColor(model["status"] as String),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  model["status"] as String,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          // Performance metrics
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMetricRow(
                        'Accuracy', model["accuracy"] as double, theme),
                    _buildMetricRow(
                        'Precision', model["precision"] as double, theme),
                    _buildMetricRow('Recall', model["recall"] as double, theme),
                  ],
                ),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMetricRow(
                        'F1 Score', model["f1Score"] as double, theme),
                    _buildMetricRow('False Positive',
                        model["falsePositiveRate"] as double, theme),
                    _buildConfidenceRow('Confidence',
                        model["confidenceScore"] as double, theme),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricRow(String label, double value, ThemeData theme) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 0.5.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            '${value.toStringAsFixed(1)}%',
            style: theme.textTheme.labelSmall?.copyWith(
              color: _getPerformanceColor(value),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfidenceRow(String label, double value, ThemeData theme) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 0.5.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            value.toStringAsFixed(2),
            style: theme.textTheme.labelSmall?.copyWith(
              color: _getPerformanceColor(value * 100),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
