import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ModelActionsBottomSheet extends StatefulWidget {
  final String modelName;
  final VoidCallback? onRetrain;
  final VoidCallback? onExport;
  final VoidCallback? onScheduleMaintenance;

  const ModelActionsBottomSheet({
    super.key,
    required this.modelName,
    this.onRetrain,
    this.onExport,
    this.onScheduleMaintenance,
  });

  @override
  State<ModelActionsBottomSheet> createState() =>
      _ModelActionsBottomSheetState();
}

class _ModelActionsBottomSheetState extends State<ModelActionsBottomSheet> {
  bool _isProcessing = false;
  double _accuracyThreshold = 0.95;
  double _latencyThreshold = 100.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 12.w,
            height: 0.5.h,
            margin: EdgeInsets.symmetric(vertical: 2.h),
            decoration: BoxDecoration(
              color: theme.colorScheme.outline.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Header
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Model Actions',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 16.sp,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: CustomIconWidget(
                    iconName: 'close',
                    color: theme.colorScheme.onSurfaceVariant,
                    size: 6.w,
                  ),
                ),
              ],
            ),
          ),
          // Model name
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  CustomIconWidget(
                    iconName: 'model_training',
                    color: theme.colorScheme.primary,
                    size: 5.w,
                  ),
                  SizedBox(width: 3.w),
                  Text(
                    widget.modelName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14.sp,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 3.h),
          // Action buttons
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Column(
              children: [
                _buildActionButton(
                  context,
                  'Retrain Model',
                  'Update model with latest data',
                  Icons.refresh,
                  theme.colorScheme.primary,
                  () => _handleRetrain(context),
                ),
                SizedBox(height: 2.h),
                _buildActionButton(
                  context,
                  'Adjust Thresholds',
                  'Configure performance thresholds',
                  Icons.tune,
                  theme.colorScheme.secondary,
                  () => _showThresholdDialog(context),
                ),
                SizedBox(height: 2.h),
                _buildActionButton(
                  context,
                  'Export Report',
                  'Download performance analytics',
                  Icons.download,
                  AppTheme.lightTheme.colorScheme.tertiary,
                  () => _handleExport(context),
                ),
                SizedBox(height: 2.h),
                _buildActionButton(
                  context,
                  'Schedule Maintenance',
                  'Plan model maintenance window',
                  Icons.schedule,
                  theme.colorScheme.outline,
                  () => _handleScheduleMaintenance(context),
                ),
              ],
            ),
          ),
          SizedBox(height: 4.h),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: _isProcessing ? null : onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: theme.colorScheme.outline.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(2.w),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: CustomIconWidget(
                iconName: _getIconName(icon),
                color: color,
                size: 6.w,
              ),
            ),
            SizedBox(width: 4.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 13.sp,
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 11.sp,
                    ),
                  ),
                ],
              ),
            ),
            if (_isProcessing)
              SizedBox(
                width: 5.w,
                height: 5.w,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              )
            else
              CustomIconWidget(
                iconName: 'chevron_right',
                color: theme.colorScheme.onSurfaceVariant,
                size: 5.w,
              ),
          ],
        ),
      ),
    );
  }

  void _handleRetrain(BuildContext context) async {
    setState(() {
      _isProcessing = true;
    });

    // Simulate retraining process
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isProcessing = false;
    });

    widget.onRetrain?.call();

    Fluttertoast.showToast(
      msg: "Model retraining initiated successfully",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
    );

    Navigator.pop(context);
  }

  void _handleExport(BuildContext context) async {
    setState(() {
      _isProcessing = true;
    });

    // Simulate export process
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _isProcessing = false;
    });

    widget.onExport?.call();

    Fluttertoast.showToast(
      msg: "Performance report exported successfully",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
    );

    Navigator.pop(context);
  }

  void _handleScheduleMaintenance(BuildContext context) async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (selectedDate != null) {
      widget.onScheduleMaintenance?.call();

      Fluttertoast.showToast(
        msg:
            "Maintenance scheduled for ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );

      Navigator.pop(context);
    }
  }

  void _showThresholdDialog(BuildContext context) {
    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Adjust Thresholds',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        content: StatefulBuilder(
          builder: (context, setDialogState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Accuracy Threshold: ${(_accuracyThreshold * 100).toStringAsFixed(0)}%',
                style: theme.textTheme.bodyMedium,
              ),
              Slider(
                value: _accuracyThreshold,
                min: 0.8,
                max: 1.0,
                divisions: 20,
                onChanged: (value) {
                  setDialogState(() {
                    _accuracyThreshold = value;
                  });
                },
              ),
              SizedBox(height: 2.h),
              Text(
                'Latency Threshold: ${_latencyThreshold.toStringAsFixed(0)}ms',
                style: theme.textTheme.bodyMedium,
              ),
              Slider(
                value: _latencyThreshold,
                min: 50.0,
                max: 500.0,
                divisions: 45,
                onChanged: (value) {
                  setDialogState(() {
                    _latencyThreshold = value;
                  });
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Fluttertoast.showToast(
                msg: "Thresholds updated successfully",
                toastLength: Toast.LENGTH_SHORT,
                gravity: ToastGravity.BOTTOM,
              );
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text('Save'),
          ),
        ],
      ),
    );
  }

  String _getIconName(IconData icon) {
    if (icon == Icons.refresh) return 'refresh';
    if (icon == Icons.tune) return 'tune';
    if (icon == Icons.download) return 'download';
    if (icon == Icons.schedule) return 'schedule';
    if (icon == Icons.close) return 'close';
    if (icon == Icons.chevron_right) return 'chevron_right';
    return 'settings';
  }
}
