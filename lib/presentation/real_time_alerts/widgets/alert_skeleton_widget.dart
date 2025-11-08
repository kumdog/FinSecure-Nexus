import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

class AlertSkeletonWidget extends StatefulWidget {
  const AlertSkeletonWidget({super.key});

  @override
  State<AlertSkeletonWidget> createState() => _AlertSkeletonWidgetState();
}

class _AlertSkeletonWidgetState extends State<AlertSkeletonWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = Tween<double>(
      begin: 0.3,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _animationController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border(
              left: BorderSide(
                color: theme.colorScheme.outline
                    .withValues(alpha: _animation.value),
                width: 4,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: theme.colorScheme.shadow.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(4.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 10.w,
                      height: 10.w,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.outline
                            .withValues(alpha: _animation.value),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    SizedBox(width: 3.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 20.w,
                                height: 3.h,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.outline
                                      .withValues(alpha: _animation.value),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              SizedBox(width: 2.w),
                              Container(
                                width: 25.w,
                                height: 3.h,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.outline
                                      .withValues(alpha: _animation.value),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              Spacer(),
                              Container(
                                width: 15.w,
                                height: 2.h,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.outline
                                      .withValues(alpha: _animation.value),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 1.h),
                          Container(
                            width: 40.w,
                            height: 2.5.h,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.outline
                                  .withValues(alpha: _animation.value),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                Container(
                  width: double.infinity,
                  height: 2.h,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.outline
                        .withValues(alpha: _animation.value),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                SizedBox(height: 1.h),
                Container(
                  width: 70.w,
                  height: 2.h,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.outline
                        .withValues(alpha: _animation.value),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                SizedBox(height: 1.5.h),
                Row(
                  children: [
                    Container(
                      width: 4.w,
                      height: 4.w,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.outline
                            .withValues(alpha: _animation.value),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Container(
                      width: 25.w,
                      height: 2.h,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.outline
                            .withValues(alpha: _animation.value),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    Spacer(),
                    Container(
                      width: 4.w,
                      height: 4.w,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.outline
                            .withValues(alpha: _animation.value),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    SizedBox(width: 1.w),
                    Container(
                      width: 15.w,
                      height: 2.h,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.outline
                            .withValues(alpha: _animation.value),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
