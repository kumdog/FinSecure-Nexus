import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class ActionsTab extends StatefulWidget {
  final Map<String, dynamic> incident;
  final Function(String) onActionTaken;

  const ActionsTab({
    super.key,
    required this.incident,
    required this.onActionTaken,
  });

  @override
  State<ActionsTab> createState() => _ActionsTabState();
}

class _ActionsTabState extends State<ActionsTab> {
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Current status card
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color:
                    _getStatusColor(widget.incident['status'] as String, theme),
                width: 2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'info',
                      color: _getStatusColor(
                          widget.incident['status'] as String, theme),
                      size: 20,
                    ),
                    SizedBox(width: 2.w),
                    Text(
                      'Current Status',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 1.h),
                Text(
                  (widget.incident['status'] as String).toUpperCase(),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: _getStatusColor(
                        widget.incident['status'] as String, theme),
                  ),
                ),
                SizedBox(height: 1.h),
                Text(
                  _getStatusDescription(widget.incident['status'] as String),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 11.sp,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 3.h),

          // Primary actions
          Text(
            'Primary Actions',
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 2.h),

          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  context,
                  'Escalate',
                  'keyboard_arrow_up',
                  theme.colorScheme.error,
                  () => _showEscalateDialog(context),
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: _buildActionButton(
                  context,
                  'Resolve',
                  'check_circle',
                  Colors.green,
                  () => _showResolveDialog(context),
                ),
              ),
            ],
          ),

          SizedBox(height: 2.h),

          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  context,
                  'Request Support',
                  'support_agent',
                  theme.colorScheme.primary,
                  () => _showSupportDialog(context),
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: _buildActionButton(
                  context,
                  'Generate Report',
                  'description',
                  theme.colorScheme.secondary,
                  () => _generateReport(context),
                ),
              ),
            ],
          ),

          SizedBox(height: 4.h),

          // Secondary actions
          Text(
            'Additional Actions',
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 2.h),

          _buildSecondaryAction(
            context,
            'Assign to Different Analyst',
            'person_add',
            () => _showAssignDialog(context),
          ),

          _buildSecondaryAction(
            context,
            'Change Priority Level',
            'priority_high',
            () => _showPriorityDialog(context),
          ),

          _buildSecondaryAction(
            context,
            'Schedule Follow-up',
            'schedule',
            () => _showScheduleDialog(context),
          ),

          _buildSecondaryAction(
            context,
            'Add to Watchlist',
            'visibility',
            () => _addToWatchlist(context),
          ),

          _buildSecondaryAction(
            context,
            'Export Evidence',
            'file_download',
            () => _exportEvidence(context),
          ),

          SizedBox(height: 4.h),

          // Danger zone
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: theme.colorScheme.errorContainer.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: theme.colorScheme.error.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'warning',
                      color: theme.colorScheme.error,
                      size: 20,
                    ),
                    SizedBox(width: 2.w),
                    Text(
                      'Danger Zone',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _showCloseDialog(context),
                    icon: CustomIconWidget(
                      iconName: 'close',
                      color: theme.colorScheme.error,
                      size: 16,
                    ),
                    label: Text(
                      'Close Incident',
                      style: TextStyle(
                        color: theme.colorScheme.error,
                        fontSize: 12.sp,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: theme.colorScheme.error),
                      padding: EdgeInsets.symmetric(vertical: 1.5.h),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    String label,
    String iconName,
    Color color,
    VoidCallback onPressed,
  ) {
    return SizedBox(
      height: 6.h,
      child: ElevatedButton.icon(
        onPressed: _isProcessing ? null : onPressed,
        icon: _isProcessing
            ? SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              )
            : CustomIconWidget(
                iconName: iconName,
                color: Colors.white,
                size: 18,
              ),
        label: Text(
          label,
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _buildSecondaryAction(
    BuildContext context,
    String title,
    String iconName,
    VoidCallback onPressed,
  ) {
    final theme = Theme.of(context);

    return Container(
      margin: EdgeInsets.only(bottom: 1.h),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.5.h),
        leading: Container(
          padding: EdgeInsets.all(2.w),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(8),
          ),
          child: CustomIconWidget(
            iconName: iconName,
            color: theme.colorScheme.primary,
            size: 20,
          ),
        ),
        title: Text(
          title,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontSize: 12.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: CustomIconWidget(
          iconName: 'chevron_right',
          color: theme.colorScheme.onSurfaceVariant,
          size: 20,
        ),
        onTap: onPressed,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        tileColor: theme.colorScheme.surface,
      ),
    );
  }

  void _showEscalateDialog(BuildContext context) {
    HapticFeedback.mediumImpact();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Escalate Incident'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Select escalation level:'),
            SizedBox(height: 2.h),
            ListTile(
              title: Text('Level 2 - Senior Analyst'),
              leading: Radio<String>(
                value: 'level2',
                groupValue: 'level2',
                onChanged: (value) {},
              ),
            ),
            ListTile(
              title: Text('Level 3 - Security Manager'),
              leading: Radio<String>(
                value: 'level3',
                groupValue: 'level2',
                onChanged: (value) {},
              ),
            ),
            ListTile(
              title: Text('Emergency - CISO'),
              leading: Radio<String>(
                value: 'emergency',
                groupValue: 'level2',
                onChanged: (value) {},
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _processAction('escalate');
            },
            child: Text('Escalate'),
          ),
        ],
      ),
    );
  }

  void _showResolveDialog(BuildContext context) {
    final TextEditingController resolutionController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Resolve Incident'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Please provide resolution details:'),
            SizedBox(height: 2.h),
            TextField(
              controller: resolutionController,
              decoration: InputDecoration(
                hintText: 'Describe how the incident was resolved...',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _processAction('resolve');
            },
            child: Text('Resolve'),
          ),
        ],
      ),
    );
  }

  void _showSupportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Request Support'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('What type of support do you need?'),
            SizedBox(height: 2.h),
            ListTile(
              title: Text('Technical Expertise'),
              leading: CustomIconWidget(
                iconName: 'engineering',
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
              onTap: () {
                Navigator.pop(context);
                _processAction('support_technical');
              },
            ),
            ListTile(
              title: Text('Additional Resources'),
              leading: CustomIconWidget(
                iconName: 'group_add',
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
              onTap: () {
                Navigator.pop(context);
                _processAction('support_resources');
              },
            ),
            ListTile(
              title: Text('External Consultation'),
              leading: CustomIconWidget(
                iconName: 'contact_support',
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
              onTap: () {
                Navigator.pop(context);
                _processAction('support_external');
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _generateReport(BuildContext context) {
    HapticFeedback.lightImpact();
    _processAction('generate_report');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Incident report is being generated...'),
        action: SnackBarAction(
          label: 'View',
          onPressed: () {
            // Handle view report
          },
        ),
      ),
    );
  }

  void _showAssignDialog(BuildContext context) {
    final analysts = [
      'Sarah Johnson - Senior Analyst',
      'Mike Chen - Lead Investigator',
      'Alex Rodriguez - Threat Hunter',
      'Emma Wilson - Forensics Expert',
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Assign to Analyst'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: analysts
              .map((analyst) => ListTile(
                    title: Text(analyst),
                    leading: CustomIconWidget(
                      iconName: 'person',
                      color: Theme.of(context).colorScheme.primary,
                      size: 20,
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      _processAction('assign_$analyst');
                    },
                  ))
              .toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _showPriorityDialog(BuildContext context) {
    final priorities = ['Low', 'Medium', 'High', 'Critical'];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Change Priority'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: priorities
              .map((priority) => ListTile(
                    title: Text(priority),
                    leading: CustomIconWidget(
                      iconName: 'priority_high',
                      color: _getPriorityColor(priority),
                      size: 20,
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      _processAction('priority_$priority');
                    },
                  ))
              .toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _showScheduleDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Schedule Follow-up'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text('In 1 hour'),
              leading: CustomIconWidget(
                iconName: 'schedule',
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
              onTap: () {
                Navigator.pop(context);
                _processAction('schedule_1h');
              },
            ),
            ListTile(
              title: Text('In 4 hours'),
              leading: CustomIconWidget(
                iconName: 'schedule',
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
              onTap: () {
                Navigator.pop(context);
                _processAction('schedule_4h');
              },
            ),
            ListTile(
              title: Text('Tomorrow'),
              leading: CustomIconWidget(
                iconName: 'schedule',
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
              onTap: () {
                Navigator.pop(context);
                _processAction('schedule_24h');
              },
            ),
            ListTile(
              title: Text('Custom time'),
              leading: CustomIconWidget(
                iconName: 'edit_calendar',
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
              onTap: () {
                Navigator.pop(context);
                _processAction('schedule_custom');
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _addToWatchlist(BuildContext context) {
    HapticFeedback.lightImpact();
    _processAction('add_watchlist');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Incident added to watchlist'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _exportEvidence(BuildContext context) {
    HapticFeedback.lightImpact();
    _processAction('export_evidence');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Evidence export started...'),
        action: SnackBarAction(
          label: 'Download',
          onPressed: () {
            // Handle download
          },
        ),
      ),
    );
  }

  void _showCloseDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Close Incident'),
        content: Text(
            'Are you sure you want to close this incident? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _processAction('close');
            },
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text('Close Incident'),
          ),
        ],
      ),
    );
  }

  void _processAction(String action) {
    setState(() => _isProcessing = true);

    // Simulate processing
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _isProcessing = false);
        widget.onActionTaken(action);
        HapticFeedback.lightImpact();
      }
    });
  }

  Color _getStatusColor(String status, ThemeData theme) {
    switch (status.toLowerCase()) {
      case 'open':
        return theme.colorScheme.error;
      case 'investigating':
        return theme.colorScheme.tertiary;
      case 'resolved':
        return Colors.green;
      case 'closed':
        return theme.colorScheme.onSurfaceVariant;
      default:
        return theme.colorScheme.primary;
    }
  }

  String _getStatusDescription(String status) {
    switch (status.toLowerCase()) {
      case 'open':
        return 'Incident has been reported and is awaiting investigation';
      case 'investigating':
        return 'Security team is actively investigating this incident';
      case 'resolved':
        return 'Incident has been resolved and is pending closure';
      case 'closed':
        return 'Incident has been closed and archived';
      default:
        return 'Status information not available';
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'critical':
        return const Color(0xFFE53E3E);
      case 'high':
        return const Color(0xFFD69E2E);
      case 'medium':
        return const Color(0xFF3182CE);
      case 'low':
        return const Color(0xFF38A169);
      default:
        return const Color(0xFF718096);
    }
  }
}
