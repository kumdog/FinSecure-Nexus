import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/advanced_filter_bottom_sheet_widget.dart';
import './widgets/alert_card_widget.dart';
import './widgets/alert_skeleton_widget.dart';
import './widgets/severity_filter_chips_widget.dart';

class RealTimeAlerts extends StatefulWidget {
  const RealTimeAlerts({super.key});

  @override
  State<RealTimeAlerts> createState() => _RealTimeAlertsState();
}

class _RealTimeAlertsState extends State<RealTimeAlerts>
    with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  List<String> _selectedSeverities = [];
  Map<String, dynamic> _advancedFilters = {};
  bool _isLoading = false;
  bool _isRefreshing = false;
  String _searchQuery = '';

  // Mock data for real-time alerts
  final List<Map<String, dynamic>> _allAlerts = [
    {
      "id": 1,
      "severity": "Critical",
      "threatType": "API Abuse",
      "description":
          "Unusual API request pattern detected from IP 192.168.1.100. Rate limit exceeded by 500% in the last 5 minutes.",
      "sourceSystem": "API Gateway",
      "timestamp": DateTime.now().subtract(Duration(minutes: 2)),
      "acknowledged": false,
      "mlConfidence": 0.95,
      "affectedAssets": ["Payment Gateway", "Customer Database"],
    },
    {
      "id": 2,
      "severity": "High",
      "threatType": "Fraud Detection",
      "description":
          "Suspicious transaction pattern identified. Multiple high-value transactions from new account within 1 hour.",
      "sourceSystem": "Transaction Monitor",
      "timestamp": DateTime.now().subtract(Duration(minutes: 8)),
      "acknowledged": true,
      "mlConfidence": 0.87,
      "affectedAssets": ["Payment Gateway"],
    },
    {
      "id": 3,
      "severity": "Critical",
      "threatType": "Lateral Movement",
      "description":
          "Unauthorized access attempt detected across multiple internal systems. Potential privilege escalation in progress.",
      "sourceSystem": "Network Scanner",
      "timestamp": DateTime.now().subtract(Duration(minutes: 15)),
      "acknowledged": false,
      "mlConfidence": 0.92,
      "affectedAssets": ["Internal Network", "Customer Database"],
    },
    {
      "id": 4,
      "severity": "High",
      "threatType": "Impossible Travel",
      "description":
          "User login detected from New York and London within 30 minutes. Geographically impossible travel pattern.",
      "sourceSystem": "Identity Manager",
      "timestamp": DateTime.now().subtract(Duration(minutes: 22)),
      "acknowledged": false,
      "mlConfidence": 0.89,
      "affectedAssets": ["Web Portal", "Mobile App"],
    },
    {
      "id": 5,
      "severity": "Medium",
      "threatType": "Malware",
      "description":
          "Suspicious file upload detected in customer portal. File signature matches known malware patterns.",
      "sourceSystem": "ML Engine",
      "timestamp": DateTime.now().subtract(Duration(minutes: 35)),
      "acknowledged": true,
      "mlConfidence": 0.76,
      "affectedAssets": ["Web Portal"],
    },
    {
      "id": 6,
      "severity": "Low",
      "threatType": "Phishing",
      "description":
          "Potential phishing attempt detected in customer communication. Suspicious link patterns identified.",
      "sourceSystem": "Fraud Detection",
      "timestamp": DateTime.now().subtract(Duration(hours: 1)),
      "acknowledged": false,
      "mlConfidence": 0.68,
      "affectedAssets": ["Customer Database"],
    },
    {
      "id": 7,
      "severity": "Medium",
      "threatType": "Data Breach",
      "description":
          "Unusual data access pattern detected. Large volume of customer records accessed outside normal hours.",
      "sourceSystem": "Network Scanner",
      "timestamp": DateTime.now().subtract(Duration(hours: 2)),
      "acknowledged": false,
      "mlConfidence": 0.81,
      "affectedAssets": ["Customer Database", "Internal Network"],
    },
    {
      "id": 8,
      "severity": "High",
      "threatType": "API Abuse",
      "description":
          "Automated bot activity detected on payment endpoints. Potential credential stuffing attack in progress.",
      "sourceSystem": "API Gateway",
      "timestamp": DateTime.now().subtract(Duration(hours: 3)),
      "acknowledged": true,
      "mlConfidence": 0.84,
      "affectedAssets": ["Payment Gateway", "Mobile App"],
    },
  ];

  List<Map<String, dynamic>> get _filteredAlerts {
    var filtered = _allAlerts.where((alert) {
      // Search filter
      if (_searchQuery.isNotEmpty) {
        final searchLower = _searchQuery.toLowerCase();
        final matchesSearch = (alert['threatType'] as String)
                .toLowerCase()
                .contains(searchLower) ||
            (alert['description'] as String)
                .toLowerCase()
                .contains(searchLower) ||
            (alert['sourceSystem'] as String)
                .toLowerCase()
                .contains(searchLower);
        if (!matchesSearch) return false;
      }

      // Severity filter
      if (_selectedSeverities.isNotEmpty) {
        final severity = (alert['severity'] as String).toLowerCase();
        if (!_selectedSeverities.contains(severity)) return false;
      }

      // Advanced filters
      if (_advancedFilters.isNotEmpty) {
        // Source systems filter
        final sourceSystems =
            _advancedFilters['sourceSystems'] as List<String>?;
        if (sourceSystems != null && sourceSystems.isNotEmpty) {
          if (!sourceSystems.contains(alert['sourceSystem'])) return false;
        }

        // Threat types filter
        final threatTypes = _advancedFilters['threatTypes'] as List<String>?;
        if (threatTypes != null && threatTypes.isNotEmpty) {
          if (!threatTypes.contains(alert['threatType'])) return false;
        }

        // ML confidence filter
        final confidenceMin = _advancedFilters['confidenceMin'] as double?;
        final confidenceMax = _advancedFilters['confidenceMax'] as double?;
        if (confidenceMin != null && confidenceMax != null) {
          final confidence = (alert['mlConfidence'] as double) * 100;
          if (confidence < confidenceMin || confidence > confidenceMax)
            return false;
        }

        // Affected assets filter
        final affectedAssets =
            _advancedFilters['affectedAssets'] as List<String>?;
        if (affectedAssets != null && affectedAssets.isNotEmpty) {
          final alertAssets = alert['affectedAssets'] as List<String>;
          if (!affectedAssets.any((asset) => alertAssets.contains(asset)))
            return false;
        }
      }

      return true;
    }).toList();

    // Sort by timestamp (newest first)
    filtered.sort((a, b) =>
        (b['timestamp'] as DateTime).compareTo(a['timestamp'] as DateTime));

    return filtered;
  }

  int get _unacknowledgedCount {
    return _allAlerts.where((alert) => !(alert['acknowledged'] as bool)).length;
  }

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate loading delay
    await Future.delayed(const Duration(milliseconds: 1500));

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _refreshAlerts() async {
    setState(() {
      _isRefreshing = true;
    });

    HapticFeedback.lightImpact();

    // Simulate refresh delay
    await Future.delayed(const Duration(milliseconds: 1000));

    setState(() {
      _isRefreshing = false;
    });
  }

  void _onSeverityFilterChanged(List<String> selectedSeverities) {
    setState(() {
      _selectedSeverities = selectedSeverities;
    });
  }

  void _onAdvancedFiltersChanged(Map<String, dynamic> filters) {
    setState(() {
      _advancedFilters = filters;
    });
  }

  void _showAdvancedFilters() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AdvancedFilterBottomSheetWidget(
        currentFilters: _advancedFilters,
        onFiltersChanged: _onAdvancedFiltersChanged,
      ),
    );
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
  }

  void _acknowledgeAlert(Map<String, dynamic> alert) {
    HapticFeedback.mediumImpact();
    setState(() {
      alert['acknowledged'] = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Alert acknowledged'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _escalateAlert(Map<String, dynamic> alert) {
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Alert escalated to security team'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _createIncident(Map<String, dynamic> alert) {
    HapticFeedback.mediumImpact();
    Navigator.pushNamed(context, '/incident-response');
  }

  void _assignTeamMember(Map<String, dynamic> alert) {
    HapticFeedback.lightImpact();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Assign Team Member'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: CircleAvatar(
                child: Text('JS'),
              ),
              title: Text('John Smith'),
              subtitle: Text('Senior Security Analyst'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Alert assigned to John Smith')),
                );
              },
            ),
            ListTile(
              leading: CircleAvatar(
                child: Text('MJ'),
              ),
              title: Text('Maria Johnson'),
              subtitle: Text('SOC Manager'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Alert assigned to Maria Johnson')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _dismissAlert(Map<String, dynamic> alert) {
    HapticFeedback.lightImpact();
    setState(() {
      _allAlerts.remove(alert);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Alert dismissed'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() {
              _allAlerts.add(alert);
            });
          },
        ),
      ),
    );
  }

  void _markFalsePositive(Map<String, dynamic> alert) {
    HapticFeedback.lightImpact();
    setState(() {
      alert['falsePositive'] = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Alert marked as false positive'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _viewAlertDetails(Map<String, dynamic> alert) {
    HapticFeedback.lightImpact();
    // Navigate to alert detail view
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(alert['threatType'] as String),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Severity: ${alert['severity']}',
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 1.h),
              Text(
                'Source: ${alert['sourceSystem']}',
                style: AppTheme.lightTheme.textTheme.bodyMedium,
              ),
              SizedBox(height: 1.h),
              Text(
                'ML Confidence: ${((alert['mlConfidence'] as double) * 100).toInt()}%',
                style: AppTheme.lightTheme.textTheme.bodyMedium,
              ),
              SizedBox(height: 2.h),
              Text(
                'Description:',
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 1.h),
              Text(
                alert['description'] as String,
                style: AppTheme.lightTheme.textTheme.bodyMedium,
              ),
              SizedBox(height: 2.h),
              Text(
                'Affected Assets:',
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 1.h),
              ...(alert['affectedAssets'] as List<String>).map(
                (asset) => Padding(
                  padding: EdgeInsets.only(bottom: 0.5.h),
                  child: Text('• $asset'),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _createIncident(alert);
            },
            child: Text('Create Incident'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filteredAlerts = _filteredAlerts;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Real-time Alerts'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        elevation: 2,
        actions: [
          Stack(
            children: [
              IconButton(
                icon: CustomIconWidget(
                  iconName: 'notifications',
                  color: theme.colorScheme.onPrimary,
                  size: 6.w,
                ),
                onPressed: () {
                  // Show notification settings
                },
              ),
              if (_unacknowledgedCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.error,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      _unacknowledgedCount > 99
                          ? '99+'
                          : _unacknowledgedCount.toString(),
                      style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onError,
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: CustomIconWidget(
              iconName: 'search',
              color: theme.colorScheme.onPrimary,
              size: 6.w,
            ),
            onPressed: () {
              showSearch(
                context: context,
                delegate: _AlertSearchDelegate(
                  alerts: _allAlerts,
                  onSearchChanged: _onSearchChanged,
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Severity filter chips
            Container(
              color: theme.colorScheme.surface,
              child: Column(
                children: [
                  SeverityFilterChipsWidget(
                    selectedSeverities: _selectedSeverities,
                    onSelectionChanged: _onSeverityFilterChanged,
                  ),
                  Container(
                    height: 1,
                    color: theme.colorScheme.outline.withValues(alpha: 0.2),
                  ),
                ],
              ),
            ),

            // Alerts list
            Expanded(
              child: _isLoading
                  ? ListView.builder(
                      itemCount: 5,
                      itemBuilder: (context, index) =>
                          const AlertSkeletonWidget(),
                    )
                  : RefreshIndicator(
                      onRefresh: _refreshAlerts,
                      child: filteredAlerts.isEmpty
                          ? _buildEmptyState()
                          : ListView.builder(
                              controller: _scrollController,
                              physics: const AlwaysScrollableScrollPhysics(),
                              itemCount: filteredAlerts.length,
                              itemBuilder: (context, index) {
                                final alert = filteredAlerts[index];
                                return AlertCardWidget(
                                  alert: alert,
                                  onTap: () => _viewAlertDetails(alert),
                                  onAcknowledge: () => _acknowledgeAlert(alert),
                                  onEscalate: () => _escalateAlert(alert),
                                  onCreateIncident: () =>
                                      _createIncident(alert),
                                  onAssign: () => _assignTeamMember(alert),
                                  onDismiss: () => _dismissAlert(alert),
                                  onMarkFalsePositive: () =>
                                      _markFalsePositive(alert),
                                );
                              },
                            ),
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAdvancedFilters,
        backgroundColor: theme.colorScheme.primary,
        child: CustomIconWidget(
          iconName: 'filter_list',
          color: theme.colorScheme.onPrimary,
          size: 6.w,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomIconWidget(
            iconName: 'security',
            color: theme.colorScheme.outline,
            size: 20.w,
          ),
          SizedBox(height: 3.h),
          Text(
            'No alerts found',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            'All systems are secure',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 3.h),
          ElevatedButton(
            onPressed: _refreshAlerts,
            child: Text('Refresh'),
          ),
        ],
      ),
    );
  }
}

class _AlertSearchDelegate extends SearchDelegate<String> {
  final List<Map<String, dynamic>> alerts;
  final ValueChanged<String> onSearchChanged;

  _AlertSearchDelegate({
    required this.alerts,
    required this.onSearchChanged,
  });

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
          onSearchChanged('');
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, '');
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    onSearchChanged(query);
    close(context, query);
    return Container();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final suggestions = alerts
        .where((alert) =>
            (alert['threatType'] as String)
                .toLowerCase()
                .contains(query.toLowerCase()) ||
            (alert['description'] as String)
                .toLowerCase()
                .contains(query.toLowerCase()) ||
            (alert['sourceSystem'] as String)
                .toLowerCase()
                .contains(query.toLowerCase()))
        .take(5)
        .toList();

    return ListView.builder(
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        final alert = suggestions[index];
        return ListTile(
          leading: CustomIconWidget(
            iconName: 'search',
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            size: 5.w,
          ),
          title: Text(alert['threatType'] as String),
          subtitle: Text(alert['sourceSystem'] as String),
          onTap: () {
            query = alert['threatType'] as String;
            showResults(context);
          },
        );
      },
    );
  }
}
