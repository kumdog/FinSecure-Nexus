import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class ThreatTrendChartWidget extends StatefulWidget {
  final String timeRange;
  final VoidCallback? onDataPointTap;

  const ThreatTrendChartWidget({
    super.key,
    required this.timeRange,
    this.onDataPointTap,
  });

  @override
  State<ThreatTrendChartWidget> createState() => _ThreatTrendChartWidgetState();
}

class _ThreatTrendChartWidgetState extends State<ThreatTrendChartWidget> {
  int touchedIndex = -1;

  // Mock threat trend data based on time range
  List<Map<String, dynamic>> get threatTrendData {
    switch (widget.timeRange) {
      case '24h':
        return [
          {"time": "00:00", "threats": 12, "severity": "medium"},
          {"time": "04:00", "threats": 8, "severity": "low"},
          {"time": "08:00", "threats": 25, "severity": "high"},
          {"time": "12:00", "threats": 18, "severity": "medium"},
          {"time": "16:00", "threats": 32, "severity": "critical"},
          {"time": "20:00", "threats": 15, "severity": "medium"},
        ];
      case '7d':
        return [
          {"time": "Mon", "threats": 145, "severity": "medium"},
          {"time": "Tue", "threats": 89, "severity": "low"},
          {"time": "Wed", "threats": 203, "severity": "high"},
          {"time": "Thu", "threats": 167, "severity": "medium"},
          {"time": "Fri", "threats": 298, "severity": "critical"},
          {"time": "Sat", "threats": 124, "severity": "medium"},
          {"time": "Sun", "threats": 78, "severity": "low"},
        ];
      case '30d':
      default:
        return [
          {"time": "Week 1", "threats": 1245, "severity": "medium"},
          {"time": "Week 2", "threats": 892, "severity": "low"},
          {"time": "Week 3", "threats": 1567, "severity": "high"},
          {"time": "Week 4", "threats": 2034, "severity": "critical"},
        ];
    }
  }

  Color _getSeverityColor(String severity) {
    switch (severity) {
      case 'critical':
        return AppTheme.lightTheme.colorScheme.error;
      case 'high':
        return const Color(0xFFFF6B35);
      case 'medium':
        return const Color(0xFFF7931E);
      case 'low':
        return AppTheme.lightTheme.colorScheme.primary;
      default:
        return AppTheme.lightTheme.colorScheme.onSurfaceVariant;
    }
  }

  List<FlSpot> get chartSpots {
    return threatTrendData.asMap().entries.map((entry) {
      return FlSpot(
          entry.key.toDouble(), (entry.value["threats"] as int).toDouble());
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      height: 30.h,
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
                'Threat Trends',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  widget.timeRange,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 50,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: theme.colorScheme.outline.withValues(alpha: 0.1),
                      strokeWidth: 1,
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: 1,
                      getTitlesWidget: (double value, TitleMeta meta) {
                        final index = value.toInt();
                        if (index >= 0 && index < threatTrendData.length) {
                          return Padding(
                            padding: EdgeInsets.only(top: 1.h),
                            child: Text(
                              threatTrendData[index]["time"] as String,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 50,
                      reservedSize: 40,
                      getTitlesWidget: (double value, TitleMeta meta) {
                        return Text(
                          value.toInt().toString(),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border.all(
                    color: theme.colorScheme.outline.withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
                minX: 0,
                maxX: (threatTrendData.length - 1).toDouble(),
                minY: 0,
                maxY: threatTrendData
                        .map((e) => e["threats"] as int)
                        .reduce((a, b) => a > b ? a : b)
                        .toDouble() *
                    1.2,
                lineBarsData: [
                  LineChartBarData(
                    spots: chartSpots,
                    isCurved: true,
                    gradient: LinearGradient(
                      colors: [
                        theme.colorScheme.primary,
                        theme.colorScheme.primary.withValues(alpha: 0.3),
                      ],
                    ),
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        final severity =
                            threatTrendData[index]["severity"] as String;
                        return FlDotCirclePainter(
                          radius: 4,
                          color: _getSeverityColor(severity),
                          strokeWidth: 2,
                          strokeColor: theme.colorScheme.surface,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          theme.colorScheme.primary.withValues(alpha: 0.1),
                          theme.colorScheme.primary.withValues(alpha: 0.05),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
                lineTouchData: LineTouchData(
                  enabled: true,
                  touchCallback:
                      (FlTouchEvent event, LineTouchResponse? touchResponse) {
                    if (event is FlTapUpEvent &&
                        touchResponse?.lineBarSpots != null) {
                      widget.onDataPointTap?.call();
                    }
                  },
                  touchTooltipData: LineTouchTooltipData(
                    tooltipBgColor: theme.colorScheme.inverseSurface,
                    tooltipRoundedRadius: 8,
                    getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
                      return touchedBarSpots.map((barSpot) {
                        final index = barSpot.x.toInt();
                        final data = threatTrendData[index];
                        return LineTooltipItem(
                          '${data["threats"]} threats\n${data["severity"]} severity',
                          TextStyle(
                            color: theme.colorScheme.onInverseSurface,
                            fontWeight: FontWeight.w500,
                            fontSize: 12.sp,
                          ),
                        );
                      }).toList();
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}