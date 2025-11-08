import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class TimelineTab extends StatefulWidget {
  final List<Map<String, dynamic>> timelineEvents;
  final Function(String) onAddNote;

  const TimelineTab({
    super.key,
    required this.timelineEvents,
    required this.onAddNote,
  });

  @override
  State<TimelineTab> createState() => _TimelineTabState();
}

class _TimelineTabState extends State<TimelineTab> {
  final Set<int> _expandedEvents = {};
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        // Quick add note section
        Container(
          width: double.infinity,
          margin: EdgeInsets.all(4.w),
          padding: EdgeInsets.all(3.w),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _noteController,
                  decoration: InputDecoration(
                    hintText: 'Add a quick note...',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    hintStyle: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 12.sp,
                    ),
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 12.sp,
                  ),
                  maxLines: 1,
                ),
              ),
              SizedBox(width: 2.w),
              GestureDetector(
                onTap: _addNote,
                child: Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: CustomIconWidget(
                    iconName: 'send',
                    color: theme.colorScheme.onPrimary,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Timeline events
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            itemCount: widget.timelineEvents.length,
            itemBuilder: (context, index) {
              final event = widget.timelineEvents[index];
              final isExpanded = _expandedEvents.contains(index);

              return GestureDetector(
                onLongPress: () => _showEventContextMenu(context, event, index),
                child: Container(
                  margin: EdgeInsets.only(bottom: 2.h),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Timeline indicator
                      Column(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: _getEventTypeColor(
                                  event['type'] as String, theme),
                              shape: BoxShape.circle,
                            ),
                          ),
                          if (index < widget.timelineEvents.length - 1)
                            Container(
                              width: 2,
                              height: 6.h,
                              color: theme.colorScheme.outline
                                  .withValues(alpha: 0.3),
                            ),
                        ],
                      ),
                      SizedBox(width: 3.w),

                      // Event content
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _toggleExpansion(index),
                          child: Container(
                            padding: EdgeInsets.all(3.w),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: theme.colorScheme.outline
                                    .withValues(alpha: 0.2),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CustomIconWidget(
                                      iconName: _getEventIcon(
                                          event['type'] as String),
                                      color: _getEventTypeColor(
                                          event['type'] as String, theme),
                                      size: 16,
                                    ),
                                    SizedBox(width: 2.w),
                                    Expanded(
                                      child: Text(
                                        event['title'] as String,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      _formatEventTime(
                                          event['timestamp'] as DateTime),
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        fontSize: 10.sp,
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 1.h),
                                Text(
                                  event['description'] as String,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontSize: 11.sp,
                                  ),
                                  maxLines: isExpanded ? null : 2,
                                  overflow:
                                      isExpanded ? null : TextOverflow.ellipsis,
                                ),
                                if (event['author'] != null) ...[
                                  SizedBox(height: 1.h),
                                  Row(
                                    children: [
                                      CustomIconWidget(
                                        iconName: 'person',
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                        size: 14,
                                      ),
                                      SizedBox(width: 1.w),
                                      Text(
                                        event['author'] as String,
                                        style:
                                            theme.textTheme.bodySmall?.copyWith(
                                          fontSize: 10.sp,
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                if (isExpanded && event['details'] != null) ...[
                                  SizedBox(height: 1.h),
                                  Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.all(2.w),
                                    decoration: BoxDecoration(
                                      color: theme
                                          .colorScheme.surfaceContainerHighest
                                          .withValues(alpha: 0.5),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      event['details'] as String,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        fontSize: 10.sp,
                                        fontFamily: 'monospace',
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _toggleExpansion(int index) {
    setState(() {
      if (_expandedEvents.contains(index)) {
        _expandedEvents.remove(index);
      } else {
        _expandedEvents.add(index);
      }
    });
  }

  void _addNote() {
    if (_noteController.text.trim().isNotEmpty) {
      widget.onAddNote(_noteController.text.trim());
      _noteController.clear();
      HapticFeedback.lightImpact();
    }
  }

  void _showEventContextMenu(
      BuildContext context, Map<String, dynamic> event, int index) {
    HapticFeedback.mediumImpact();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: EdgeInsets.only(top: 2.h),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .onSurfaceVariant
                    .withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 2.h),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'edit',
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
              title: Text('Edit Event'),
              onTap: () {
                Navigator.pop(context);
                // Handle edit
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'flag',
                color: Theme.of(context).colorScheme.tertiary,
                size: 20,
              ),
              title: Text('Flag Important'),
              onTap: () {
                Navigator.pop(context);
                // Handle flag
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'delete',
                color: Theme.of(context).colorScheme.error,
                size: 20,
              ),
              title: Text('Delete Event'),
              onTap: () {
                Navigator.pop(context);
                // Handle delete
              },
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  Color _getEventTypeColor(String type, ThemeData theme) {
    switch (type.toLowerCase()) {
      case 'alert':
        return theme.colorScheme.error;
      case 'action':
        return theme.colorScheme.primary;
      case 'note':
        return theme.colorScheme.tertiary;
      case 'system':
        return theme.colorScheme.secondary;
      default:
        return theme.colorScheme.onSurfaceVariant;
    }
  }

  String _getEventIcon(String type) {
    switch (type.toLowerCase()) {
      case 'alert':
        return 'warning';
      case 'action':
        return 'play_arrow';
      case 'note':
        return 'note';
      case 'system':
        return 'computer';
      default:
        return 'info';
    }
  }

  String _formatEventTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h';
    } else {
      return '${timestamp.month}/${timestamp.day}';
    }
  }
}
