import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class SeverityFilterChipsWidget extends StatelessWidget {
  final List<String> selectedSeverities;
  final ValueChanged<List<String>> onSelectionChanged;

  const SeverityFilterChipsWidget({
    super.key,
    required this.selectedSeverities,
    required this.onSelectionChanged,
  });

  final List<Map<String, dynamic>> _severityLevels = const [
    {
      'label': 'Critical',
      'value': 'critical',
      'color': Color(0xFFE63946),
      'count': 3,
    },
    {
      'label': 'High',
      'value': 'high',
      'color': Color(0xFFFF6B35),
      'count': 8,
    },
    {
      'label': 'Medium',
      'value': 'medium',
      'color': Color(0xFFB7410E),
      'count': 15,
    },
    {
      'label': 'Low',
      'value': 'low',
      'color': Color(0xFF4A90A4),
      'count': 24,
    },
  ];

  void _toggleSeverity(String severity) {
    HapticFeedback.selectionClick();
    final newSelection = List<String>.from(selectedSeverities);

    if (newSelection.contains(severity)) {
      newSelection.remove(severity);
    } else {
      newSelection.add(severity);
    }

    onSelectionChanged(newSelection);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: 6.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 4.w),
        itemCount: _severityLevels.length,
        separatorBuilder: (context, index) => SizedBox(width: 2.w),
        itemBuilder: (context, index) {
          final severity = _severityLevels[index];
          final isSelected = selectedSeverities.contains(severity['value']);
          final severityColor = severity['color'] as Color;

          return FilterChip(
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  severity['label'] as String,
                  style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                    color: isSelected ? Colors.white : severityColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(width: 1.w),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 1.5.w,
                    vertical: 0.2.h,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.white.withValues(alpha: 0.2)
                        : severityColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${severity['count']}',
                    style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                      color: isSelected ? Colors.white : severityColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 10.sp,
                    ),
                  ),
                ),
              ],
            ),
            selected: isSelected,
            onSelected: (_) => _toggleSeverity(severity['value'] as String),
            backgroundColor: theme.colorScheme.surface,
            selectedColor: severityColor,
            checkmarkColor: Colors.white,
            side: BorderSide(
              color: isSelected
                  ? severityColor
                  : severityColor.withValues(alpha: 0.3),
              width: 1.5,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.compact,
          );
        },
      ),
    );
  }
}
