import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ModelComparisonWidget extends StatefulWidget {
  final List<Map<String, dynamic>> models;

  const ModelComparisonWidget({
    super.key,
    required this.models,
  });

  @override
  State<ModelComparisonWidget> createState() => _ModelComparisonWidgetState();
}

class _ModelComparisonWidgetState extends State<ModelComparisonWidget> {
  int _selectedModelIndex = 0;
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      height: 45.h,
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
        children: [
          Padding(
            padding: EdgeInsets.all(4.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Model Comparison',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                    fontSize: 14.sp,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${widget.models.length} Models',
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
          // Model selector tabs
          Container(
            height: 6.h,
            margin: EdgeInsets.symmetric(horizontal: 4.w),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: widget.models.length,
              itemBuilder: (context, index) {
                final isSelected = index == _selectedModelIndex;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedModelIndex = index;
                    });
                    _pageController.animateToPage(
                      index,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
                  child: Container(
                    margin: EdgeInsets.only(right: 2.w),
                    padding:
                        EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? theme.colorScheme.primary
                          : theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? theme.colorScheme.primary
                            : theme.colorScheme.outline.withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        widget.models[index]['name'] as String,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: isSelected
                              ? theme.colorScheme.onPrimary
                              : theme.colorScheme.onSurfaceVariant,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w400,
                          fontSize: 11.sp,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: 2.h),
          // Model details
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _selectedModelIndex = index;
                });
              },
              itemCount: widget.models.length,
              itemBuilder: (context, index) {
                return _buildModelDetails(context, widget.models[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModelDetails(BuildContext context, Map<String, dynamic> model) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Column(
        children: [
          // Performance metrics grid
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  context,
                  'Accuracy',
                  '${((model['accuracy'] as num) * 100).toStringAsFixed(1)}%',
                  Icons.help_outline,
                  _getStatusColor(context, model['accuracy'] as num, 0.95),
                ),
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: _buildMetricCard(
                  context,
                  'Latency',
                  '${(model['latency'] as num).toStringAsFixed(0)}ms',
                  Icons.speed,
                  _getStatusColor(
                      context, 1 - (model['latency'] as num) / 1000, 0.8),
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  context,
                  'Throughput',
                  '${(model['throughput'] as num).toStringAsFixed(0)}/s',
                  Icons.trending_up,
                  _getStatusColor(
                      context, (model['throughput'] as num) / 1000, 0.5),
                ),
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: _buildMetricCard(
                  context,
                  'False Positives',
                  '${((model['falsePositives'] as num) * 100).toStringAsFixed(1)}%',
                  Icons.error_outline,
                  _getStatusColor(
                      context, 1 - (model['falsePositives'] as num), 0.95),
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          // Model configuration
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: theme.colorScheme.outline.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Configuration',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 12.sp,
                  ),
                ),
                SizedBox(height: 1.h),
                _buildConfigRow(context, 'Version', model['version'] as String),
                _buildConfigRow(context, 'Type', model['type'] as String),
                _buildConfigRow(
                    context, 'Last Updated', model['lastUpdated'] as String),
                _buildConfigRow(
                    context, 'Training Data', model['trainingData'] as String),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color statusColor,
  ) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomIconWidget(
                iconName: _getIconName(icon),
                color: statusColor,
                size: 5.w,
              ),
              Container(
                width: 2.w,
                height: 2.w,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          SizedBox(height: 1.h),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w700,
              fontSize: 14.sp,
            ),
          ),
          Text(
            title,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 10.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfigRow(BuildContext context, String label, String value) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 0.5.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 10.sp,
            ),
          ),
          Flexible(
            child: Text(
              value,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w500,
                fontSize: 10.sp,
              ),
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(BuildContext context, num value, double threshold) {
    final theme = Theme.of(context);
    if (value >= threshold) {
      return AppTheme.lightTheme.colorScheme.tertiary;
    } else if (value >= threshold * 0.8) {
      return theme.colorScheme.primary;
    } else {
      return theme.colorScheme.error;
    }
  }

  String _getIconName(IconData icon) {
    if (icon == Icons.help_outline) return 'accuracy';
    if (icon == Icons.speed) return 'speed';
    if (icon == Icons.trending_up) return 'trending_up';
    if (icon == Icons.error_outline) return 'error_outline';
    return 'analytics';
  }
}
