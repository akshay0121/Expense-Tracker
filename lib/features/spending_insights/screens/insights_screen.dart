import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../controller/insights_controller.dart';
import '../../../data/repositories/insights_repository.dart';
import '../../expense_list/widgets/expense_tile.dart';
import '../../../shared/widgets/skeleton.dart';
import '../../../shared/widgets/rounded_donut_chart.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  int? _selectedSegmentIndex;

  @override
  Widget build(BuildContext context) {
    final insightsAsync = ref.watch(insightsControllerProvider);
    final currentFilter = ref.watch(insightsFilterProvider);

    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      appBar: AppBar(
        title: Text(
          'Insights',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              LucideIcons.sliders_horizontal,
              color: AppTheme.textPrimary,
            ),
            onPressed: () => _showFilterSheet(context, ref),
          ),
        ],
      ),
      body: insightsAsync.when(
        data: (insight) => _buildInsights(context, ref, insight, currentFilter),
        loading: () => SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 16.h),
              Skeleton(width: 120.w, height: 20.h),
              SizedBox(height: 8.h),
              Skeleton(width: 200.w, height: 50.h, borderRadius: 12),
              SizedBox(height: 24.h),
              Skeleton(
                width: double.infinity,
                height: 180.h,
                borderRadius: 24,
              ),
              SizedBox(height: 32.h),
              Skeleton(width: 180.w, height: 28.h),
              SizedBox(height: 16.h),
              Skeleton(
                width: double.infinity,
                height: 250.h,
                borderRadius: 24,
              ),
            ],
          ),
        ),
        error: (error, stack) => Center(
          child: Text(
            'Error: $error',
            style: TextStyle(color: Colors.red),
          ),
        ),
      ),
    );
  }

  void _showFilterSheet(BuildContext context, WidgetRef ref) {
    final currentFilter = ref.read(insightsFilterProvider);
    final filters = [
      'Today',
      'This Week',
      'This Month',
      'This Year',
      'All Time',
    ];

    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      backgroundColor: AppTheme.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 24.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Text(
                    'Time Period',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                ...filters.map((filter) {
                  final isSelected = filter == currentFilter;
                  return ListTile(
                    contentPadding: EdgeInsets.symmetric(horizontal: 24.w),
                    title: Text(
                      filter,
                      style: TextStyle(
                        color: isSelected
                            ? AppTheme.primaryNeon
                            : AppTheme.textPrimary,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                    trailing: isSelected
                        ? Icon(
                            LucideIcons.check,
                            color: AppTheme.primaryNeon,
                          )
                        : null,
                    onTap: () {
                      ref.read(insightsFilterProvider.notifier).state = filter;
                      Navigator.pop(context);
                    },
                  );
                }).toList(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInsights(
    BuildContext context,
    WidgetRef ref,
    SpendingInsight insight,
    String currentFilter,
  ) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.of(context).padding.bottom +
            120, // using 120 here because this screen has a custom bottom nav bar
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 16.h),

          // Animated AI Note Card
          AnimatedBorderCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      LucideIcons.sparkles,
                      color: AppTheme.primaryNeon,
                      size: 20.sp,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      'AI Trend Summary',
                      style: TextStyle(
                        color: AppTheme.primaryNeon,
                        fontWeight: FontWeight.bold,
                        fontSize: 14.sp,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                Text(
                  'Your food & dining expenses are up 12% this month. Consider cooking at home more often to stay on track.',
                  style: TextStyle(
                    color: Colors.white70,
                    height: 1.5.h,
                    fontSize: 14.sp,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 32.h),

          // Chart Section
          if (insight.categoryBreakdown.isNotEmpty)
            SizedBox(
              height: 380.h,
              width: double.infinity,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Modern Separated Donut Chart
                  Positioned.fill(
                    child: RoundedDonutChart(
                      segments: insight.categoryBreakdown.entries.map((e) {
                        return SegmentData(
                          value: e.value,
                          color: e.key.color,
                          icon: e
                              .key
                              .icon, // Assuming ExpenseCategory has an icon property
                        );
                      }).toList(),
                      strokeWidth: 45,
                      gap: 0.12,
                      // Let RoundedDonutChart auto-calculate its radius
                      onSegmentSelected: (index) {
                        setState(() {
                          _selectedSegmentIndex = index;
                        });
                      },
                    ),
                  ),
                  // Center Text
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          CurrencyFormatter.format(insight.totalSpending),
                          style: Theme.of(context).textTheme.displayLarge
                              ?.copyWith(
                                color: AppTheme.textPrimary,
                                fontSize: 32.sp,
                              ),
                        ),
                      ),
                      SizedBox(height: 8.h),
                      GestureDetector(
                        onTap: () => _showFilterSheet(context, ref),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              LucideIcons.chevron_left,
                              color: AppTheme.textSecondary,
                              size: 16.sp,
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              currentFilter,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: AppTheme.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            SizedBox(width: 8.w),
                            Icon(
                              LucideIcons.chevron_right,
                              color: AppTheme.textSecondary,
                              size: 16.sp,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          if (_selectedSegmentIndex != null) ...[
            SizedBox(height: 24.h),
            Builder(
              builder: (context) {
                final entry = insight.categoryBreakdown.entries.elementAt(
                  _selectedSegmentIndex!,
                );
                final percentage = insight.totalSpending > 0
                    ? (entry.value / insight.totalSpending) * 100
                    : 0.0;
                return Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: entry.key.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: entry.key.color.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: entry.key.color.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(entry.key.icon, color: entry.key.color),
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.key.label,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: AppTheme.textPrimary,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              '${percentage.toStringAsFixed(1)}% of total',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: AppTheme.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        CurrencyFormatter.format(entry.value),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: entry.key.color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],

          SizedBox(height: 40.h),

          // Recommendations
          if (insight.recommendations.isNotEmpty) ...[
            Text(
              'Recommendations',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16.h),
            ...insight.recommendations.map(
              (rec) => Container(
                margin: EdgeInsets.only(bottom: 12.h),
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: AppTheme.cardColor,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: const Color(0xFF2D3748)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      color: AppTheme.primaryNeon,
                      size: 20.sp,
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Text(
                        rec,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 24.h),
          ],

          // Largest Expenses
          if (insight.largestExpenses.isNotEmpty) ...[
            Text(
              'Largest Expenses',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16.h),
            ...insight.largestExpenses.map(
              (expense) => ExpenseTile(expense: expense),
            ),
          ],

          SizedBox(height: 100.h),
        ],
      ),
    );
  }
}

class AnimatedBorderCard extends StatefulWidget {
  final Widget child;
  const AnimatedBorderCard({super.key, required this.child});

  @override
  State<AnimatedBorderCard> createState() => _AnimatedBorderCardState();
}

class _AnimatedBorderCardState extends State<AnimatedBorderCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(2.w), // Border width
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(
              26,
            ), // slightly larger than inner card
            gradient: SweepGradient(
              colors: [
                AppTheme.primaryNeon.withValues(alpha: 0.0),
                AppTheme.primaryNeon.withValues(alpha: 0.8),
                AppTheme.primaryNeon.withValues(alpha: 0.0),
              ],
              stops: const [0.0, 0.5, 1.0],
              transform: GradientRotation(_controller.value * 2 * math.pi),
            ),
          ),
          child: Container(
            padding: EdgeInsets.all(24.w),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1E2328), Color(0xFF13171A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24.r),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryNeon.withValues(alpha: 0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: widget.child,
          ),
        );
      },
    );
  }
}

