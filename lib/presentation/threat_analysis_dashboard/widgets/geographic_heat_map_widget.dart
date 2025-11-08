import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class GeographicHeatMapWidget extends StatefulWidget {
  final VoidCallback? onMapTap;

  const GeographicHeatMapWidget({
    super.key,
    this.onMapTap,
  });

  @override
  State<GeographicHeatMapWidget> createState() =>
      _GeographicHeatMapWidgetState();
}

class _GeographicHeatMapWidgetState extends State<GeographicHeatMapWidget> {
  double _zoomLevel = 1.0;
  Offset _panOffset = Offset.zero;

  // Mock geographic threat data
  final List<Map<String, dynamic>> threatLocations = [
    {
      "country": "United States",
      "city": "New York",
      "threats": 145,
      "severity": "critical",
      "lat": 40.7128,
      "lng": -74.0060,
      "x": 0.25,
      "y": 0.3,
    },
    {
      "country": "United Kingdom",
      "city": "London",
      "threats": 89,
      "severity": "high",
      "lat": 51.5074,
      "lng": -0.1278,
      "x": 0.5,
      "y": 0.25,
    },
    {
      "country": "China",
      "city": "Shanghai",
      "threats": 203,
      "severity": "critical",
      "lat": 31.2304,
      "lng": 121.4737,
      "x": 0.8,
      "y": 0.4,
    },
    {
      "country": "Germany",
      "city": "Berlin",
      "threats": 67,
      "severity": "medium",
      "lat": 52.5200,
      "lng": 13.4050,
      "x": 0.52,
      "y": 0.22,
    },
    {
      "country": "Japan",
      "city": "Tokyo",
      "threats": 124,
      "severity": "high",
      "lat": 35.6762,
      "lng": 139.6503,
      "x": 0.85,
      "y": 0.45,
    },
    {
      "country": "Brazil",
      "city": "São Paulo",
      "threats": 78,
      "severity": "medium",
      "lat": -23.5505,
      "lng": -46.6333,
      "x": 0.3,
      "y": 0.7,
    },
  ];

  Color _getSeverityColor(String severity) {
    switch (severity) {
      case 'critical':
        return const Color(0xFFE63946);
      case 'high':
        return const Color(0xFFFF6B35);
      case 'medium':
        return const Color(0xFFF7931E);
      case 'low':
        return const Color(0xFF277DA1);
      default:
        return Colors.grey;
    }
  }

  double _getThreatSize(int threats) {
    if (threats > 150) return 6.w;
    if (threats > 100) return 5.w;
    if (threats > 50) return 4.w;
    return 3.w;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      height: 35.h,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Geographic Threat Distribution',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _zoomLevel = (_zoomLevel - 0.2).clamp(0.5, 3.0);
                      });
                    },
                    icon: CustomIconWidget(
                      iconName: 'zoom_out',
                      size: 5.w,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _zoomLevel = (_zoomLevel + 0.2).clamp(0.5, 3.0);
                      });
                    },
                    icon: CustomIconWidget(
                      iconName: 'zoom_in',
                      size: 5.w,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Expanded(
            child: GestureDetector(
              onTap: widget.onMapTap,
              onPanUpdate: (details) {
                setState(() {
                  _panOffset += details.delta;
                });
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF1A1F26)
                        : const Color(0xFFF5F7FA),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Transform.scale(
                    scale: _zoomLevel,
                    child: Transform.translate(
                      offset: _panOffset,
                      child: Stack(
                        children: [
                          // World map background (simplified representation)
                          Container(
                            width: double.infinity,
                            height: double.infinity,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  isDark
                                      ? const Color(0xFF2D3748)
                                      : const Color(0xFFE2E8F0),
                                  isDark
                                      ? const Color(0xFF1A202C)
                                      : const Color(0xFFCBD5E0),
                                ],
                              ),
                            ),
                            child: CustomPaint(
                              painter: WorldMapPainter(isDark: isDark),
                            ),
                          ),
                          // Threat location markers
                          ...threatLocations.map((location) {
                            return Positioned(
                              left: (location["x"] as double) * 100.w - 2.w,
                              top: (location["y"] as double) * 25.h - 2.w,
                              child: GestureDetector(
                                onTap: () {
                                  _showLocationDetails(context, location);
                                },
                                child: Container(
                                  width: _getThreatSize(
                                      location["threats"] as int),
                                  height: _getThreatSize(
                                      location["threats"] as int),
                                  decoration: BoxDecoration(
                                    color: _getSeverityColor(
                                        location["severity"] as String),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: theme.colorScheme.surface,
                                      width: 2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: _getSeverityColor(
                                                location["severity"] as String)
                                            .withValues(alpha: 0.3),
                                        blurRadius: 8,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${location["threats"]}',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 8.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 2.h),
          // Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildLegendItem('Critical', const Color(0xFFE63946), theme),
              _buildLegendItem('High', const Color(0xFFFF6B35), theme),
              _buildLegendItem('Medium', const Color(0xFFF7931E), theme),
              _buildLegendItem('Low', const Color(0xFF277DA1), theme),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color, ThemeData theme) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 2.w,
          height: 2.w,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: 1.w),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  void _showLocationDetails(
      BuildContext context, Map<String, dynamic> location) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(4.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${location["city"]}, ${location["country"]}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                    decoration: BoxDecoration(
                      color: _getSeverityColor(location["severity"] as String),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      location["severity"] as String,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 2.h),
              Text(
                'Threat Count: ${location["threats"]}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              Text(
                'Coordinates: ${location["lat"]}, ${location["lng"]}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              SizedBox(height: 2.h),
            ],
          ),
        );
      },
    );
  }
}

class WorldMapPainter extends CustomPainter {
  final bool isDark;

  WorldMapPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isDark ? const Color(0xFF4A5568) : const Color(0xFFA0AEC0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Simplified world map outline
    final path = Path();

    // North America
    path.moveTo(size.width * 0.1, size.height * 0.3);
    path.lineTo(size.width * 0.3, size.height * 0.2);
    path.lineTo(size.width * 0.35, size.height * 0.4);
    path.lineTo(size.width * 0.15, size.height * 0.5);
    path.close();

    // Europe
    path.moveTo(size.width * 0.45, size.height * 0.2);
    path.lineTo(size.width * 0.55, size.height * 0.15);
    path.lineTo(size.width * 0.6, size.height * 0.3);
    path.lineTo(size.width * 0.5, size.height * 0.35);
    path.close();

    // Asia
    path.moveTo(size.width * 0.6, size.height * 0.2);
    path.lineTo(size.width * 0.9, size.height * 0.15);
    path.lineTo(size.width * 0.95, size.height * 0.5);
    path.lineTo(size.width * 0.65, size.height * 0.45);
    path.close();

    // South America
    path.moveTo(size.width * 0.25, size.height * 0.5);
    path.lineTo(size.width * 0.35, size.height * 0.45);
    path.lineTo(size.width * 0.4, size.height * 0.8);
    path.lineTo(size.width * 0.3, size.height * 0.85);
    path.close();

    // Africa
    path.moveTo(size.width * 0.45, size.height * 0.4);
    path.lineTo(size.width * 0.6, size.height * 0.35);
    path.lineTo(size.width * 0.65, size.height * 0.8);
    path.lineTo(size.width * 0.5, size.height * 0.85);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
