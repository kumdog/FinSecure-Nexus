import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:sizer/sizer.dart';

class AttackVectorChartWidget extends StatefulWidget {
  final VoidCallback? onSectionTap;

  const AttackVectorChartWidget({
    super.key,
    this.onSectionTap,
  });

  @override
  State<AttackVectorChartWidget> createState() =>
      _AttackVectorChartWidgetState();
}

class _AttackVectorChartWidgetState extends State<AttackVectorChartWidget> {
  int touchedIndex = -1;

  // Mock attack vector data
  final List<Map<String, dynamic>> attackVectorData = [
    {
      "type": "API Abuse",
      "count": 145,
      "percentage": 35.2,
      "color": Color(0xFFE63946),
    },
    {
      "type": "Fraud Detection",
      "count": 98,
      "percentage": 23.8,
      "color": Color(0xFFF77F00),
    },
    {
      "type": "Lateral Movement",
      "count": 87,
      "percentage": 21.1,
      "color": Color(0xFFFCAF3E),
    },
    {
      "type": "Impossible Travel",
      "count": 52,
      "percentage": 12.6,
      "color": Color(0xFF277DA1),
    },
    {
      "type": "Other",
      "count": 30,
      "percentage": 7.3,
      "color": Color(0xFF90A955),
    },
  ];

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
          Text(
            'Attack Vector Distribution',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 2.h),
          Expanded(
            child: Row(
              children: [
                // Pie Chart
                Expanded(
                  flex: 3,
                  child: PieChart(
                    PieChartData(
                      pieTouchData: PieTouchData(
                        touchCallback: (FlTouchEvent event, pieTouchResponse) {
                          setState(() {
                            if (!event.isInterestedForInteractions ||
                                pieTouchResponse == null ||
                                pieTouchResponse.touchedSection == null) {
                              touchedIndex = -1;
                              return;
                            }
                            touchedIndex = pieTouchResponse
                                .touchedSection!.touchedSectionIndex;
                          });

                          if (event is FlTapUpEvent) {
                            widget.onSectionTap?.call();
                          }
                        },
                      ),
                      borderData: FlBorderData(show: false),
                      sectionsSpace: 2,
                      centerSpaceRadius: 8.w,
                      sections: showingSections(),
                    ),
                  ),
                ),
                SizedBox(width: 4.w),
                // Legend
                Expanded(
                  flex: 2,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: attackVectorData.asMap().entries.map((entry) {
                      final index = entry.key;
                      final data = entry.value;
                      final isSelected = index == touchedIndex;

                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 0.5.h),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              touchedIndex = index;
                            });
                            widget.onSectionTap?.call();
                          },
                          child: Row(
                            children: [
                              Container(
                                width: 3.w,
                                height: 3.w,
                                decoration: BoxDecoration(
                                  color: data["color"] as Color,
                                  shape: BoxShape.circle,
                                  border: isSelected
                                      ? Border.all(
                                          color: theme.colorScheme.primary,
                                          width: 2,
                                        )
                                      : null,
                                ),
                              ),
                              SizedBox(width: 2.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      data["type"] as String,
                                      style:
                                          theme.textTheme.labelMedium?.copyWith(
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                        color: isSelected
                                            ? theme.colorScheme.primary
                                            : null,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      '${data["count"]} (${data["percentage"]}%)',
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<PieChartSectionData> showingSections() {
    return List.generate(attackVectorData.length, (i) {
      final isTouched = i == touchedIndex;
      final fontSize = isTouched ? 14.sp : 12.sp;
      final radius = isTouched ? 12.w : 10.w;
      final data = attackVectorData[i];

      return PieChartSectionData(
        color: data["color"] as Color,
        value: (data["percentage"] as double),
        title: isTouched ? '${data["percentage"]}%' : '',
        radius: radius,
        titleStyle: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        badgeWidget: isTouched
            ? Container(
                padding: EdgeInsets.all(1.w),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: [
                    BoxShadow(
                      color: Theme.of(context)
                          .colorScheme
                          .shadow
                          .withValues(alpha: 0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  '${data["count"]}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              )
            : null,
        badgePositionPercentageOffset: 1.3,
      );
    });
  }
}
