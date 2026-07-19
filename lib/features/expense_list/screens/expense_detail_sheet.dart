import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:expense_tracker/core/utils/build_context_extensions.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../domain/models/expense.dart';
import '../controller/expense_list_controller.dart';
import '../../spending_insights/controller/insights_controller.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExpenseDetailSheet extends ConsumerWidget {
  final Expense expense;

  const ExpenseDetailSheet({super.key, required this.expense});

  static void show(BuildContext context, Expense expense) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ExpenseDetailSheet(expense: expense),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, context.bottomNavPadding()),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(32.r),
          topRight: Radius.circular(32.r),
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w,
              height: 4.h,
              margin: EdgeInsets.only(bottom: 24.h),
              decoration: BoxDecoration(
                color: AppTheme.textSecondary.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),

            // Icon & Merchant
            Container(
              padding: EdgeInsets.all(20.w),
              decoration: BoxDecoration(
                color: expense.category.color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                expense.category.icon,
                color: expense.category.color,
                size: 40.sp,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              expense.merchantName,
              style: TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 4.h),
            Text(
              DateFormat('MMMM d, yyyy • h:mm a').format(expense.date),
              style: TextStyle(
                fontSize: 14.sp,
                color: AppTheme.textSecondary,
              ),
            ),
            SizedBox(height: 24.h),

            // Amount
            Text(
              CurrencyFormatter.format(expense.amount),
              style: TextStyle(
                fontSize: 40.sp,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryNeon,
              ),
            ),
            SizedBox(height: 32.h),

            // Note (if any)
            if (expense.note != null && expense.note!.isNotEmpty) ...[
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: AppTheme.darkBackground,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: const Color(0xFF2D3748)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Note',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      expense.note!,
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24.h),
            ],

            // Actions
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      context.push('/add?id=${expense.id}');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.darkBackground,
                      foregroundColor: AppTheme.textPrimary,
                      side: const BorderSide(color: Color(0xFF2D3748)),
                    ),
                    icon: Icon(LucideIcons.pen_line, size: 20.sp),
                    label: Text('Edit'),
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _deleteExpense(context, ref),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.withValues(alpha: 0.1),
                      foregroundColor: Colors.red,
                      side: BorderSide.none,
                    ),
                    icon: Icon(LucideIcons.trash_2, size: 20.sp),
                    label: Text('Delete'),
                  ),
                ),
              ],
            ),
            // SizedBox(height: 16.h),
          ],
        ),
      ),
    );
  }

  void _deleteExpense(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(expenseListControllerProvider.notifier);
    await controller.deleteExpense(expense.id);
    // Refresh insights
    ref.invalidate(insightsControllerProvider);
    if (context.mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Expense deleted')));
    }
  }
}
