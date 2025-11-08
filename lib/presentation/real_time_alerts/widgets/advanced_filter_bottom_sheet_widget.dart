import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class AdvancedFilterBottomSheetWidget extends StatefulWidget {
  final Map<String, dynamic> currentFilters;
  final ValueChanged<Map<String, dynamic>> onFiltersChanged;

  const AdvancedFilterBottomSheetWidget({
    super.key,
    required this.currentFilters,
    required this.onFiltersChanged,
  });

  @override
  State<AdvancedFilterBottomSheetWidget> createState() =>
      _AdvancedFilterBottomSheetWidgetState();
}

class _AdvancedFilterBottomSheetWidgetState
    extends State<AdvancedFilterBottomSheetWidget> {
  late Map<String, dynamic> _filters;
  late RangeValues _timeRange;
  late RangeValues _confidenceRange;

  final List<String> _sourceSystems = [
    'API Gateway',
    'Transaction Monitor',
    'Network Scanner',
    'ML Engine',
    'Fraud Detection',
    'Identity Manager',
  ];

  final List<String> _threatTypes = [
    'API Abuse',
    'Fraud Detection',
    'Lateral Movement',
    'Impossible Travel',
    'Malware',
    'Phishing',
    'Data Breach',
  ];

  final List<String> _affectedAssets = [
    'Customer Database',
    'Payment Gateway',
    'Mobile App',
    'Web Portal',
    'Internal Network',
    'Cloud Infrastructure',
  ];

  @override
  void initState() {
    super.initState();
    _filters = Map<String, dynamic>.from(widget.currentFilters);
    _timeRange = RangeValues(
      (_filters['timeRangeStart'] as double?) ?? 0.0,
      (_filters['timeRangeEnd'] as double?) ?? 24.0,
    );
    _confidenceRange = RangeValues(
      (_filters['confidenceMin'] as double?) ?? 0.0,
      (_filters['confidenceMax'] as double?) ?? 100.0,
    );
  }

  void _applyFilters() {
    HapticFeedback.lightImpact();
    _filters['timeRangeStart'] = _timeRange.start;
    _filters['timeRangeEnd'] = _timeRange.end;
    _filters['confidenceMin'] = _confidenceRange.start;
    _filters['confidenceMax'] = _confidenceRange.end;

    widget.onFiltersChanged(_filters);
    Navigator.pop(context);
  }

  void _resetFilters() {
    HapticFeedback.lightImpact();
    setState(() {
      _filters.clear();
      _timeRange = const RangeValues(0.0, 24.0);
      _confidenceRange = const RangeValues(0.0, 100.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: 85.h,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.only(top: 2.h),
            width: 12.w,
            height: 0.5.h,
            decoration: BoxDecoration(
              color: theme.colorScheme.outline,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: EdgeInsets.all(4.w),
            child: Row(
              children: [
                Text(
                  'Advanced Filters',
                  style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Spacer(),
                TextButton(
                  onPressed: _resetFilters,
                  child: Text('Reset'),
                ),
              ],
            ),
          ),

          // Filter content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTimeRangeFilter(),
                  SizedBox(height: 3.h),
                  _buildSourceSystemsFilter(),
                  SizedBox(height: 3.h),
                  _buildThreatTypesFilter(),
                  SizedBox(height: 3.h),
                  _buildConfidenceScoreFilter(),
                  SizedBox(height: 3.h),
                  _buildAffectedAssetsFilter(),
                  SizedBox(height: 4.h),
                ],
              ),
            ),
          ),

          // Apply button
          Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: theme.colorScheme.outline.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _applyFilters,
                child: Text('Apply Filters'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeRangeFilter() {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Time Range (Last 24 hours)',
          style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 2.h),
        RangeSlider(
          values: _timeRange,
          min: 0.0,
          max: 24.0,
          divisions: 24,
          labels: RangeLabels(
            '${_timeRange.start.round()}h ago',
            '${_timeRange.end.round()}h ago',
          ),
          onChanged: (values) {
            setState(() {
              _timeRange = values;
            });
          },
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '24h ago',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              'Now',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSourceSystemsFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Source Systems',
          style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 2.h),
        Wrap(
          spacing: 2.w,
          runSpacing: 1.h,
          children: _sourceSystems.map((system) {
            final isSelected = (_filters['sourceSystems'] as List<String>?)
                    ?.contains(system) ??
                false;

            return FilterChip(
              label: Text(system),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  final systems =
                      (_filters['sourceSystems'] as List<String>?) ??
                          <String>[];
                  if (selected) {
                    systems.add(system);
                  } else {
                    systems.remove(system);
                  }
                  _filters['sourceSystems'] = systems;
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildThreatTypesFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Threat Types',
          style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 2.h),
        Wrap(
          spacing: 2.w,
          runSpacing: 1.h,
          children: _threatTypes.map((type) {
            final isSelected =
                (_filters['threatTypes'] as List<String>?)?.contains(type) ??
                    false;

            return FilterChip(
              label: Text(type),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  final types =
                      (_filters['threatTypes'] as List<String>?) ?? <String>[];
                  if (selected) {
                    types.add(type);
                  } else {
                    types.remove(type);
                  }
                  _filters['threatTypes'] = types;
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildConfidenceScoreFilter() {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ML Confidence Score',
          style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 2.h),
        RangeSlider(
          values: _confidenceRange,
          min: 0.0,
          max: 100.0,
          divisions: 20,
          labels: RangeLabels(
            '${_confidenceRange.start.round()}%',
            '${_confidenceRange.end.round()}%',
          ),
          onChanged: (values) {
            setState(() {
              _confidenceRange = values;
            });
          },
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '0%',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              '100%',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAffectedAssetsFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Affected Assets',
          style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 2.h),
        Wrap(
          spacing: 2.w,
          runSpacing: 1.h,
          children: _affectedAssets.map((asset) {
            final isSelected = (_filters['affectedAssets'] as List<String>?)
                    ?.contains(asset) ??
                false;

            return FilterChip(
              label: Text(asset),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  final assets =
                      (_filters['affectedAssets'] as List<String>?) ??
                          <String>[];
                  if (selected) {
                    assets.add(asset);
                  } else {
                    assets.remove(asset);
                  }
                  _filters['affectedAssets'] = assets;
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }
}
