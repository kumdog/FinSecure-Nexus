
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class CollaborationBottomSheet extends StatefulWidget {
  final Function(String, String) onSendMessage;
  final Function(String) onRequestAssistance;
  final Function(DateTime) onScheduleFollowup;

  const CollaborationBottomSheet({
    super.key,
    required this.onSendMessage,
    required this.onRequestAssistance,
    required this.onScheduleFollowup,
  });

  @override
  State<CollaborationBottomSheet> createState() =>
      _CollaborationBottomSheetState();
}

class _CollaborationBottomSheetState extends State<CollaborationBottomSheet>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _messageController = TextEditingController();
  final TextEditingController _assistanceController = TextEditingController();

  bool _isRecording = false;
  bool _isProcessing = false;
  final AudioRecorder _audioRecorder = AudioRecorder();
  String? _recordingPath;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _messageController.dispose();
    _assistanceController.dispose();
    _audioRecorder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: 70.h,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            margin: EdgeInsets.only(top: 2.h),
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: EdgeInsets.all(4.w),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: 'groups',
                  color: theme.colorScheme.primary,
                  size: 24,
                ),
                SizedBox(width: 3.w),
                Text(
                  'Team Collaboration',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: CustomIconWidget(
                    iconName: 'close',
                    color: theme.colorScheme.onSurfaceVariant,
                    size: 24,
                  ),
                ),
              ],
            ),
          ),

          // Tab bar
          Container(
            margin: EdgeInsets.symmetric(horizontal: 4.w),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest
                  .withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              labelColor: theme.colorScheme.onPrimary,
              unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
              labelStyle: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w400,
              ),
              tabs: const [
                Tab(text: 'Broadcast'),
                Tab(text: 'Assistance'),
                Tab(text: 'Schedule'),
              ],
            ),
          ),

          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildBroadcastTab(context),
                _buildAssistanceTab(context),
                _buildScheduleTab(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBroadcastTab(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Send Update to Team',
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            'Broadcast important updates to all team members',
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 11.sp,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 3.h),

          // Quick templates
          Text(
            'Quick Templates',
            style: theme.textTheme.titleSmall?.copyWith(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 1.h),

          Wrap(
            spacing: 2.w,
            runSpacing: 1.h,
            children: [
              _buildTemplateChip(
                  context, 'Status Update', 'Investigation in progress...'),
              _buildTemplateChip(
                  context, 'Need Backup', 'Requesting additional support...'),
              _buildTemplateChip(
                  context, 'Critical Finding', 'Found critical evidence...'),
              _buildTemplateChip(
                  context, 'All Clear', 'Threat has been neutralized...'),
            ],
          ),

          SizedBox(height: 3.h),

          // Message input
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Type your message to the team...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: EdgeInsets.all(3.w),
                    ),
                    maxLines: null,
                    expands: true,
                    textAlignVertical: TextAlignVertical.top,
                  ),
                ),
                SizedBox(height: 2.h),

                // Voice recording section
                Container(
                  padding: EdgeInsets.all(3.w),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: _isRecording ? _stopRecording : _startRecording,
                        child: Container(
                          padding: EdgeInsets.all(3.w),
                          decoration: BoxDecoration(
                            color: _isRecording
                                ? theme.colorScheme.error
                                : theme.colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                          child: CustomIconWidget(
                            iconName: _isRecording ? 'stop' : 'mic',
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: Text(
                          _isRecording
                              ? 'Recording... Tap to stop'
                              : _recordingPath != null
                                  ? 'Voice message recorded'
                                  : 'Tap to record voice message',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 11.sp,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      if (_recordingPath != null)
                        GestureDetector(
                          onTap: () {
                            setState(() => _recordingPath = null);
                          },
                          child: CustomIconWidget(
                            iconName: 'delete',
                            color: theme.colorScheme.error,
                            size: 20,
                          ),
                        ),
                    ],
                  ),
                ),

                SizedBox(height: 2.h),

                // Send button
                SizedBox(
                  width: double.infinity,
                  height: 6.h,
                  child: ElevatedButton.icon(
                    onPressed: _isProcessing ? null : _sendBroadcast,
                    icon: _isProcessing
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                theme.colorScheme.onPrimary,
                              ),
                            ),
                          )
                        : CustomIconWidget(
                            iconName: 'send',
                            color: theme.colorScheme.onPrimary,
                            size: 18,
                          ),
                    label: Text(
                      _isProcessing ? 'Sending...' : 'Send to Team',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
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

  Widget _buildAssistanceTab(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Request Assistance',
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            'Get help from specialized team members',
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 11.sp,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 3.h),

          // Assistance types
          _buildAssistanceOption(
            context,
            'Forensics Expert',
            'Digital forensics and evidence analysis',
            'science',
            () => _requestSpecificAssistance('forensics'),
          ),

          _buildAssistanceOption(
            context,
            'Threat Hunter',
            'Advanced threat detection and hunting',
            'search',
            () => _requestSpecificAssistance('threat_hunter'),
          ),

          _buildAssistanceOption(
            context,
            'Malware Analyst',
            'Malware reverse engineering and analysis',
            'bug_report',
            () => _requestSpecificAssistance('malware'),
          ),

          _buildAssistanceOption(
            context,
            'Network Specialist',
            'Network security and traffic analysis',
            'network_check',
            () => _requestSpecificAssistance('network'),
          ),

          SizedBox(height: 3.h),

          // Custom assistance request
          Text(
            'Custom Request',
            style: theme.textTheme.titleSmall?.copyWith(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 1.h),

          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: TextField(
                    controller: _assistanceController,
                    decoration: InputDecoration(
                      hintText: 'Describe what kind of assistance you need...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: EdgeInsets.all(3.w),
                    ),
                    maxLines: null,
                    expands: true,
                    textAlignVertical: TextAlignVertical.top,
                  ),
                ),
                SizedBox(height: 2.h),
                SizedBox(
                  width: double.infinity,
                  height: 6.h,
                  child: ElevatedButton.icon(
                    onPressed: _isProcessing ? null : _sendAssistanceRequest,
                    icon: _isProcessing
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                theme.colorScheme.onPrimary,
                              ),
                            ),
                          )
                        : CustomIconWidget(
                            iconName: 'support_agent',
                            color: theme.colorScheme.onPrimary,
                            size: 18,
                          ),
                    label: Text(
                      _isProcessing ? 'Requesting...' : 'Request Assistance',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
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

  Widget _buildScheduleTab(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Schedule Follow-up',
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            'Set reminders and schedule team meetings',
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 11.sp,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 3.h),

          // Quick schedule options
          _buildScheduleOption(
            context,
            'In 30 minutes',
            'Quick check-in',
            () => _scheduleFollowup(
                DateTime.now().add(const Duration(minutes: 30))),
          ),

          _buildScheduleOption(
            context,
            'In 1 hour',
            'Status update meeting',
            () =>
                _scheduleFollowup(DateTime.now().add(const Duration(hours: 1))),
          ),

          _buildScheduleOption(
            context,
            'In 4 hours',
            'Progress review',
            () =>
                _scheduleFollowup(DateTime.now().add(const Duration(hours: 4))),
          ),

          _buildScheduleOption(
            context,
            'Tomorrow morning',
            'Daily briefing',
            () =>
                _scheduleFollowup(DateTime.now().add(const Duration(days: 1))),
          ),

          SizedBox(height: 3.h),

          // Custom time picker
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest
                  .withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Custom Time',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2.h),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _showCustomTimePicker,
                    icon: CustomIconWidget(
                      iconName: 'schedule',
                      color: theme.colorScheme.primary,
                      size: 18,
                    ),
                    label: Text(
                      'Pick Custom Date & Time',
                      style: TextStyle(fontSize: 12.sp),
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

  Widget _buildTemplateChip(
      BuildContext context, String label, String template) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () {
        _messageController.text = template;
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: theme.colorScheme.primary.withValues(alpha: 0.3),
          ),
        ),
        child: Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 10.sp,
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildAssistanceOption(
    BuildContext context,
    String title,
    String description,
    String iconName,
    VoidCallback onTap,
  ) {
    final theme = Theme.of(context);

    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      child: ListTile(
        contentPadding: EdgeInsets.all(3.w),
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
          style: theme.textTheme.titleSmall?.copyWith(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          description,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 10.sp,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: CustomIconWidget(
          iconName: 'chevron_right',
          color: theme.colorScheme.onSurfaceVariant,
          size: 20,
        ),
        onTap: onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        tileColor: theme.colorScheme.surface,
      ),
    );
  }

  Widget _buildScheduleOption(BuildContext context, String time,
      String description, VoidCallback onTap) {
    final theme = Theme.of(context);

    return Container(
      margin: EdgeInsets.only(bottom: 1.h),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
        leading: CustomIconWidget(
          iconName: 'schedule',
          color: theme.colorScheme.primary,
          size: 20,
        ),
        title: Text(
          time,
          style: theme.textTheme.titleSmall?.copyWith(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          description,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 10.sp,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        onTap: onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        tileColor: theme.colorScheme.surface,
      ),
    );
  }

  Future<void> _startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        setState(() => _isRecording = true);

        if (kIsWeb) {
          await _audioRecorder.start(
              const RecordConfig(encoder: AudioEncoder.wav),
              path: 'recording.wav');
        } else {
          final dir = await getTemporaryDirectory();
          String path =
              '${dir.path}/recording_${DateTime.now().millisecondsSinceEpoch}.m4a';
          await _audioRecorder.start(const RecordConfig(), path: path);
        }

        HapticFeedback.lightImpact();
      }
    } catch (e) {
      setState(() => _isRecording = false);
    }
  }

  Future<void> _stopRecording() async {
    try {
      final path = await _audioRecorder.stop();
      setState(() {
        _isRecording = false;
        _recordingPath = path;
      });
      HapticFeedback.lightImpact();
    } catch (e) {
      setState(() => _isRecording = false);
    }
  }

  void _sendBroadcast() {
    if (_messageController.text.trim().isNotEmpty || _recordingPath != null) {
      setState(() => _isProcessing = true);

      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          widget.onSendMessage('broadcast', _messageController.text.trim());
          Navigator.pop(context);
          HapticFeedback.lightImpact();
        }
      });
    }
  }

  void _requestSpecificAssistance(String type) {
    widget.onRequestAssistance(type);
    Navigator.pop(context);
    HapticFeedback.lightImpact();
  }

  void _sendAssistanceRequest() {
    if (_assistanceController.text.trim().isNotEmpty) {
      setState(() => _isProcessing = true);

      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          widget.onRequestAssistance(_assistanceController.text.trim());
          Navigator.pop(context);
          HapticFeedback.lightImpact();
        }
      });
    }
  }

  void _scheduleFollowup(DateTime dateTime) {
    widget.onScheduleFollowup(dateTime);
    Navigator.pop(context);
    HapticFeedback.lightImpact();
  }

  void _showCustomTimePicker() {
    showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    ).then((date) {
      if (date != null) {
        showTimePicker(
          context: context,
          initialTime: TimeOfDay.now(),
        ).then((time) {
          if (time != null) {
            final dateTime = DateTime(
              date.year,
              date.month,
              date.day,
              time.hour,
              time.minute,
            );
            _scheduleFollowup(dateTime);
          }
        });
      }
    });
  }
}