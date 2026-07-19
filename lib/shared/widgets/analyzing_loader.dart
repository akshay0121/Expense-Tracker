import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/theme/app_theme.dart';

class TrendingAnalyzingLoader extends StatefulWidget {
  const TrendingAnalyzingLoader({super.key});

  @override
  State<TrendingAnalyzingLoader> createState() => _TrendingAnalyzingLoaderState();
}

class _TrendingAnalyzingLoaderState extends State<TrendingAnalyzingLoader> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this, 
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: 80.h),
          SizedBox(
            width: 140.w,
            height: 180.h,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // The Document/Chart Background
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.cardColor,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: AppTheme.primaryNeon.withValues(alpha: 0.2)),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryNeon.withValues(alpha: 0.1),
                          blurRadius: 40,
                          spreadRadius: 10,
                        ),
                      ],
                    ),
                    padding: EdgeInsets.all(16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Store Logo / Header
                        Center(
                          child: Container(
                            width: 60.w,
                            height: 14.h,
                            decoration: BoxDecoration(
                              color: AppTheme.textSecondary.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                          ),
                        ),
                        SizedBox(height: 20.h),
                        // Line Items
                        _buildSkeletonLine(100.w),
                        SizedBox(height: 12.h),
                        _buildSkeletonLine(80.w),
                        SizedBox(height: 12.h),
                        _buildSkeletonLine(110.w),
                        const Spacer(),
                        // Divider
                        Container(
                          height: 1.5.h,
                          width: double.infinity,
                          color: AppTheme.textSecondary.withValues(alpha: 0.2),
                        ),
                        SizedBox(height: 12.h),
                        // Total Row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildSkeletonLine(40.w),
                            Container(
                              width: 50.w,
                              height: 16.h,
                              decoration: BoxDecoration(
                                color: AppTheme.primaryNeon.withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                // Scanning Line
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return Positioned(
                      top: (_controller.value * 160.h) - 10.h, 
                      left: -10.w,
                      right: -10.w,
                      child: Container(
                        height: 20.h,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              AppTheme.primaryNeon.withValues(alpha: 0.0),
                              AppTheme.primaryNeon.withValues(alpha: 0.8),
                              AppTheme.primaryNeon.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: 40.h),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Opacity(
                opacity: 0.4 + (_controller.value * 0.6),
                child: Text(
                  'Analyzing Receipt...',
                  style: TextStyle(
                    color: AppTheme.primaryNeon,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
              );
            }
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonLine(double width) {
    return Container(
      width: width,
      height: 10.h,
      decoration: BoxDecoration(
        color: AppTheme.textSecondary.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(4.r),
      ),
    );
  }
}
