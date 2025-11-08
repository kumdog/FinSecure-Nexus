import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class AnalysisToolsBottomSheetWidget extends StatefulWidget {
  final VoidCallback? onCustomQuery;
  final VoidCallback? onDataExport;
  final VoidCallback? onModelComparison;

  const AnalysisToolsBottomSheetWidget({
    super.key,
    this.onCustomQuery,
    this.onDataExport,
    this.onModelComparison,
  });

  @override
  State<AnalysisToolsBottomSheetWidget> createState() =>
      _AnalysisToolsBottomSheetWidgetState();
}

class _AnalysisToolsBottomSheetWidgetState
    extends State<AnalysisToolsBottomSheetWidget> {
  String selectedExportFormat = 'CSV';
  String selectedTimeRange = '24h';
  bool includeMetadata = true;
  bool includeCharts = false;

  final List<String> exportFormats = ['CSV', 'JSON', 'PDF', 'Excel'];
  final List<String> timeRanges = ['1h', '6h', '24h', '7d', '30d'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.only(top: 2.h),
            width: 12.w,
            height: 0.5.h,
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(height: 2.h),
          // Header
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Analysis Tools',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: CustomIconWidget(
                    iconName: 'close',
                    size: 6.w,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 2.h),
          // Content
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Quick Actions
                  _buildSectionHeader('Quick Actions', theme),
                  SizedBox(height: 2.h),
                  Row(
                    children: [
                      Expanded(
                        child: _buildActionCard(
                          'Custom Query',
                          'Build advanced threat queries',
                          'search',
                          theme.colorScheme.primary,
                          () {
                            Navigator.pop(context);
                            widget.onCustomQuery?.call();
                          },
                          theme,
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: _buildActionCard(
                          'Model Comparison',
                          'Compare ML model performance',
                          'compare_arrows',
                          const Color(0xFF8B5CF6),
                          () {
                            Navigator.pop(context);
                            widget.onModelComparison?.call();
                          },
                          theme,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  // Data Export Section
                  _buildSectionHeader('Data Export', theme),
                  SizedBox(height: 2.h),
                  _buildExportOptions(theme),
                  SizedBox(height: 4.h),
                  // Export Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        widget.onDataExport?.call();
                        _showExportSuccess(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: theme.colorScheme.onPrimary,
                        padding: EdgeInsets.symmetric(vertical: 2.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomIconWidget(
                            iconName: 'download',
                            size: 5.w,
                            color: theme.colorScheme.onPrimary,
                          ),
                          SizedBox(width: 2.w),
                          Text(
                            'Export Data',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: theme.colorScheme.onPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 4.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, ThemeData theme) {
    return Text(
      title,
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: theme.colorScheme.onSurface,
      ),
    );
  }

  Widget _buildActionCard(
    String title,
    String description,
    String iconName,
    Color color,
    VoidCallback onTap,
    ThemeData theme,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(2.w),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
              ),
              child: CustomIconWidget(
                iconName: iconName,
                size: 5.w,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            SizedBox(height: 0.5.h),
            Text(
              description,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExportOptions(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Format Selection
        Text(
          'Export Format',
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 1.h),
        Wrap(
          spacing: 2.w,
          children: exportFormats.map((format) {
            final isSelected = selectedExportFormat == format;
            return GestureDetector(
              onTap: () {
                setState(() {
                  selectedExportFormat = format;
                });
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                decoration: BoxDecoration(
                  color: isSelected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outline.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Text(
                  format,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: isSelected
                        ? theme.colorScheme.onPrimary
                        : theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        SizedBox(height: 3.h),
        // Time Range Selection
        Text(
          'Time Range',
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 1.h),
        Wrap(
          spacing: 2.w,
          children: timeRanges.map((range) {
            final isSelected = selectedTimeRange == range;
            return GestureDetector(
              onTap: () {
                setState(() {
                  selectedTimeRange = range;
                });
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                decoration: BoxDecoration(
                  color: isSelected
                      ? theme.colorScheme.secondary
                      : theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? theme.colorScheme.secondary
                        : theme.colorScheme.outline.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Text(
                  range,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: isSelected
                        ? theme.colorScheme.onSecondary
                        : theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        SizedBox(height: 3.h),
        // Export Options
        Text(
          'Export Options',
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 1.h),
        CheckboxListTile(
          title: Text(
            'Include Metadata',
            style: theme.textTheme.bodyMedium,
          ),
          subtitle: Text(
            'Include timestamps, source info, and model versions',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          value: includeMetadata,
          onChanged: (value) {
            setState(() {
              includeMetadata = value ?? true;
            });
          },
          contentPadding: EdgeInsets.zero,
        ),
        CheckboxListTile(
          title: Text(
            'Include Charts',
            style: theme.textTheme.bodyMedium,
          ),
          subtitle: Text(
            'Export visualizations as images (PDF only)',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          value: includeCharts,
          onChanged: selectedExportFormat == 'PDF'
              ? (value) {
                  setState(() {
                    includeCharts = value ?? false;
                  });
                }
              : null,
          contentPadding: EdgeInsets.zero,
        ),
      ],
    );
  }

  void _showExportSuccess(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Export started! Data will be downloaded as $selectedExportFormat format.',
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        action: SnackBarAction(
          label: 'View',
          textColor: Colors.white,
          onPressed: () {
            // Handle view action
          },
        ),
      ),
    );
  }
}
