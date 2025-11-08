import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/actions_tab.dart';
import './widgets/collaboration_bottom_sheet.dart';
import './widgets/evidence_tab.dart';
import './widgets/incident_summary_card.dart';
import './widgets/team_tab.dart';
import './widgets/timeline_tab.dart';

class IncidentResponse extends StatefulWidget {
  const IncidentResponse({super.key});

  @override
  State<IncidentResponse> createState() => _IncidentResponseState();
}

class _IncidentResponseState extends State<IncidentResponse>
    with TickerProviderStateMixin {
  late TabController _tabController;
  int _currentTabIndex = 0;

  // Mock incident data
  final Map<String, dynamic> _incidentData = {
    'id': 'INC-2025-001247',
    'title': 'Suspicious API Access Pattern Detected',
    'severity': 'high',
    'status': 'investigating',
    'priority': 'high',
    'createdAt': DateTime.now().subtract(const Duration(hours: 3)),
    'assignedAnalyst': 'Sarah Johnson',
    'affectedSystemsCount': 12,
    'description':
        'Multiple failed authentication attempts followed by successful login from unusual geographic location. Potential account compromise detected.',
  };

  // Mock timeline events
  final List<Map<String, dynamic>> _timelineEvents = [
    {
      'id': '1',
      'type': 'alert',
      'title': 'Initial Alert Triggered',
      'description':
          'Automated system detected suspicious login pattern from IP 192.168.1.100',
      'timestamp': DateTime.now().subtract(const Duration(hours: 3)),
      'author': 'Security System',
      'details':
          'Alert ID: ALT-2025-001247\nSource IP: 192.168.1.100\nUser Account: john.doe@company.com\nFailed Attempts: 15\nSuccess Rate: 6.7%',
    },
    {
      'id': '2',
      'type': 'action',
      'title': 'Incident Created',
      'description': 'Security analyst created incident for investigation',
      'timestamp':
          DateTime.now().subtract(const Duration(hours: 2, minutes: 45)),
      'author': 'Sarah Johnson',
    },
    {
      'id': '3',
      'type': 'note',
      'title': 'Initial Assessment',
      'description':
          'Reviewing authentication logs and user behavior patterns. IP address originates from Eastern Europe, which is unusual for this user.',
      'timestamp':
          DateTime.now().subtract(const Duration(hours: 2, minutes: 30)),
      'author': 'Sarah Johnson',
      'details':
          'Geographic Analysis:\n- User typically logs in from New York, USA\n- Current login from Bucharest, Romania\n- Time zone difference: 7 hours\n- No travel records found in HR system',
    },
    {
      'id': '4',
      'type': 'system',
      'title': 'Account Temporarily Locked',
      'description':
          'User account has been temporarily locked as a precautionary measure',
      'timestamp': DateTime.now().subtract(const Duration(hours: 2)),
      'author': 'Security System',
    },
    {
      'id': '5',
      'type': 'action',
      'title': 'Forensics Team Notified',
      'description':
          'Digital forensics team has been notified for deeper investigation',
      'timestamp':
          DateTime.now().subtract(const Duration(hours: 1, minutes: 30)),
      'author': 'Sarah Johnson',
    },
    {
      'id': '6',
      'type': 'note',
      'title': 'User Contact Attempt',
      'description':
          'Attempted to contact user via phone and email. No response yet. Checking with manager.',
      'timestamp': DateTime.now().subtract(const Duration(minutes: 45)),
      'author': 'Sarah Johnson',
    },
  ];

  // Mock evidence files
  final List<Map<String, dynamic>> _evidenceFiles = [
    {
      'id': '1',
      'name': 'authentication_logs_20250109.csv',
      'type': 'csv',
      'size': 2048576,
      'uploadedAt': DateTime.now().subtract(const Duration(hours: 2)),
      'uploadedBy': 'Sarah Johnson',
      'description':
          'Complete authentication logs for the affected user account',
    },
    {
      'id': '2',
      'name': 'network_traffic_analysis.pdf',
      'type': 'pdf',
      'size': 5242880,
      'uploadedAt':
          DateTime.now().subtract(const Duration(hours: 1, minutes: 30)),
      'uploadedBy': 'Mike Chen',
      'description':
          'Network traffic analysis report showing suspicious patterns',
    },
    {
      'id': '3',
      'name': 'geolocation_screenshot.png',
      'type': 'png',
      'size': 1048576,
      'uploadedAt': DateTime.now().subtract(const Duration(minutes: 45)),
      'uploadedBy': 'Sarah Johnson',
      'description': 'Screenshot of geolocation analysis showing login origin',
    },
  ];

  // Mock team members
  final List<Map<String, dynamic>> _teamMembers = [
    {
      'id': '1',
      'name': 'Sarah Johnson',
      'role': 'Senior Security Analyst',
      'status': 'online',
      'onCall': true,
      'avatar':
          'https://cdn.pixabay.com/photo/2015/03/04/22/35/avatar-659652_640.png',
      'phone': '+1-555-0123',
      'lastSeen': DateTime.now().subtract(const Duration(minutes: 5)),
      'expertise': [
        'Incident Response',
        'Threat Analysis',
        'Digital Forensics'
      ],
    },
    {
      'id': '2',
      'name': 'Mike Chen',
      'role': 'Lead Security Engineer',
      'status': 'online',
      'onCall': false,
      'avatar':
          'https://cdn.pixabay.com/photo/2015/03/04/22/35/avatar-659652_640.png',
      'phone': '+1-555-0124',
      'lastSeen': DateTime.now().subtract(const Duration(minutes: 2)),
      'expertise': [
        'Network Security',
        'Malware Analysis',
        'Penetration Testing'
      ],
    },
    {
      'id': '3',
      'name': 'Alex Rodriguez',
      'role': 'Threat Hunter',
      'status': 'away',
      'onCall': false,
      'avatar':
          'https://cdn.pixabay.com/photo/2015/03/04/22/35/avatar-659652_640.png',
      'phone': '+1-555-0125',
      'lastSeen': DateTime.now().subtract(const Duration(hours: 1)),
      'expertise': ['Threat Hunting', 'SIEM', 'IOC Analysis'],
    },
    {
      'id': '4',
      'name': 'Emma Wilson',
      'role': 'Digital Forensics Specialist',
      'status': 'offline',
      'onCall': false,
      'avatar':
          'https://cdn.pixabay.com/photo/2015/03/04/22/35/avatar-659652_640.png',
      'phone': '+1-555-0126',
      'lastSeen': DateTime.now().subtract(const Duration(hours: 4)),
      'expertise': ['Digital Forensics', 'Memory Analysis', 'Mobile Forensics'],
    },
    {
      'id': '5',
      'name': 'David Kim',
      'role': 'Security Manager',
      'status': 'online',
      'onCall': false,
      'avatar':
          'https://cdn.pixabay.com/photo/2015/03/04/22/35/avatar-659652_640.png',
      'phone': '+1-555-0127',
      'lastSeen': DateTime.now().subtract(const Duration(minutes: 10)),
      'expertise': ['Team Management', 'Risk Assessment', 'Compliance'],
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _currentTabIndex = _tabController.index;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Incident Response',
          style: theme.textTheme.titleLarge?.copyWith(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: theme.colorScheme.surface,
        elevation: 1,
        actions: [
          Container(
            margin: EdgeInsets.only(right: 2.w),
            padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
            decoration: BoxDecoration(
              color:
                  _getSeverityColor(_incidentData['severity'] as String, theme)
                      .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              (_incidentData['severity'] as String).toUpperCase(),
              style: theme.textTheme.labelSmall?.copyWith(
                color: _getSeverityColor(
                    _incidentData['severity'] as String, theme),
                fontWeight: FontWeight.w600,
                fontSize: 10.sp,
              ),
            ),
          ),
          PopupMenuButton<String>(
            icon: CustomIconWidget(
              iconName: 'more_vert',
              color: theme.colorScheme.onSurface,
              size: 24,
            ),
            onSelected: (value) => _handleMenuAction(value),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'refresh',
                child: Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'refresh',
                      color: theme.colorScheme.onSurface,
                      size: 16,
                    ),
                    SizedBox(width: 2.w),
                    Text('Refresh'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'export',
                child: Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'file_download',
                      color: theme.colorScheme.onSurface,
                      size: 16,
                    ),
                    SizedBox(width: 2.w),
                    Text('Export Report'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'settings',
                      color: theme.colorScheme.onSurface,
                      size: 16,
                    ),
                    SizedBox(width: 2.w),
                    Text('Settings'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Incident summary card
            IncidentSummaryCard(incident: _incidentData),

            // Tab bar
            Container(
              margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: theme.colorScheme.shadow.withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                indicator: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(8),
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
                indicatorPadding: EdgeInsets.all(1.w),
                tabs: [
                  Tab(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomIconWidget(
                          iconName: 'timeline',
                          color: _currentTabIndex == 0
                              ? theme.colorScheme.onPrimary
                              : theme.colorScheme.onSurfaceVariant,
                          size: 16,
                        ),
                        SizedBox(width: 1.w),
                        Text('Timeline'),
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomIconWidget(
                          iconName: 'folder',
                          color: _currentTabIndex == 1
                              ? theme.colorScheme.onPrimary
                              : theme.colorScheme.onSurfaceVariant,
                          size: 16,
                        ),
                        SizedBox(width: 1.w),
                        Text('Evidence'),
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomIconWidget(
                          iconName: 'group',
                          color: _currentTabIndex == 2
                              ? theme.colorScheme.onPrimary
                              : theme.colorScheme.onSurfaceVariant,
                          size: 16,
                        ),
                        SizedBox(width: 1.w),
                        Text('Team'),
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomIconWidget(
                          iconName: 'play_arrow',
                          color: _currentTabIndex == 3
                              ? theme.colorScheme.onPrimary
                              : theme.colorScheme.onSurfaceVariant,
                          size: 16,
                        ),
                        SizedBox(width: 1.w),
                        Text('Actions'),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Tab content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  TimelineTab(
                    timelineEvents: _timelineEvents,
                    onAddNote: _addTimelineNote,
                  ),
                  EvidenceTab(
                    evidenceFiles: _evidenceFiles,
                    onFileAdded: _addEvidenceFile,
                  ),
                  TeamTab(
                    teamMembers: _teamMembers,
                    onMessageMember: _messageMember,
                  ),
                  ActionsTab(
                    incident: _incidentData,
                    onActionTaken: _handleAction,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _currentTabIndex == 0
          ? FloatingActionButton(
              onPressed: _showQuickNoteDialog,
              backgroundColor: theme.colorScheme.primary,
              child: CustomIconWidget(
                iconName: 'add',
                color: theme.colorScheme.onPrimary,
                size: 24,
              ),
            )
          : null,
      bottomNavigationBar: Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          border: Border(
            top: BorderSide(
              color: theme.colorScheme.outline.withValues(alpha: 0.2),
            ),
          ),
        ),
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            height: 6.h,
            child: ElevatedButton.icon(
              onPressed: _showCollaborationSheet,
              icon: CustomIconWidget(
                iconName: 'groups',
                color: theme.colorScheme.onPrimary,
                size: 20,
              ),
              label: Text(
                'Collaborate',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.secondary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleMenuAction(String action) {
    HapticFeedback.lightImpact();

    switch (action) {
      case 'refresh':
        _refreshData();
        break;
      case 'export':
        _exportReport();
        break;
      case 'settings':
        Navigator.pushNamed(context, '/security-dashboard');
        break;
    }
  }

  void _refreshData() {
    HapticFeedback.lightImpact();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Refreshing incident data...'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _exportReport() {
    HapticFeedback.lightImpact();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Generating incident report...'),
        action: SnackBarAction(
          label: 'Download',
          onPressed: () {
            // Handle download
          },
        ),
      ),
    );
  }

  void _addTimelineNote(String note) {
    setState(() {
      _timelineEvents.insert(0, {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'type': 'note',
        'title': 'Quick Note',
        'description': note,
        'timestamp': DateTime.now(),
        'author': 'Current User',
      });
    });

    HapticFeedback.lightImpact();
  }

  void _addEvidenceFile(Map<String, dynamic> file) {
    setState(() {
      _evidenceFiles.insert(0, file);
    });

    HapticFeedback.lightImpact();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Evidence file uploaded successfully'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _messageMember(String memberId) {
    HapticFeedback.lightImpact();
    // Handle messaging functionality
  }

  void _handleAction(String action) {
    HapticFeedback.lightImpact();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Action "$action" completed successfully'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showQuickNoteDialog() {
    final TextEditingController noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Quick Note'),
        content: TextField(
          controller: noteController,
          decoration: InputDecoration(
            hintText: 'Enter your note...',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (noteController.text.trim().isNotEmpty) {
                _addTimelineNote(noteController.text.trim());
                Navigator.pop(context);
              }
            },
            child: Text('Add Note'),
          ),
        ],
      ),
    );
  }

  void _showCollaborationSheet() {
    HapticFeedback.lightImpact();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => CollaborationBottomSheet(
        onSendMessage: (type, message) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Message sent to team'),
              backgroundColor: Colors.green,
            ),
          );
        },
        onRequestAssistance: (type) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Assistance request sent'),
              backgroundColor: Colors.blue,
            ),
          );
        },
        onScheduleFollowup: (dateTime) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:
                  Text('Follow-up scheduled for ${_formatDateTime(dateTime)}'),
              backgroundColor: Colors.orange,
            ),
          );
        },
      ),
    );
  }

  Color _getSeverityColor(String severity, ThemeData theme) {
    switch (severity.toLowerCase()) {
      case 'critical':
        return theme.colorScheme.error;
      case 'high':
        return theme.colorScheme.tertiary;
      case 'medium':
        return theme.colorScheme.primary;
      case 'low':
        return Colors.green;
      default:
        return theme.colorScheme.onSurfaceVariant;
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.month}/${dateTime.day}/${dateTime.year} at ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
