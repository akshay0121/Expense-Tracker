import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../controller/expense_list_controller.dart';
import '../widgets/expense_tile.dart';
import '../../../shared/widgets/skeleton.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExpenseListScreen extends ConsumerStatefulWidget {
  const ExpenseListScreen({super.key});

  @override
  ConsumerState<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends ConsumerState<ExpenseListScreen> with SingleTickerProviderStateMixin {
  late AnimationController _bgController;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  @override
  void dispose() {
    _bgController.dispose();
    super.dispose();
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning,';
    } else if (hour < 17) {
      return 'Good Afternoon,';
    } else {
      return 'Good Evening,';
    }
  }

  void _showEditLimitDialog(BuildContext context, double currentLimit) {
    final controller = TextEditingController(text: currentLimit.toStringAsFixed(0));
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            padding: EdgeInsets.all(24.w),
            decoration: BoxDecoration(
              color: AppTheme.cardColor,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(32.r),
                topRight: Radius.circular(32.r),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40.w,
                    height: 4.h,
                    margin: EdgeInsets.only(bottom: 24.h),
                    decoration: BoxDecoration(
                      color: AppTheme.textSecondary.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                ),
                Text(
                  'Edit Monthly Limit',
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                SizedBox(height: 16.h),
                TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  style: TextStyle(color: AppTheme.textPrimary, fontSize: 18.sp),
                  decoration: InputDecoration(
                    prefixText: '₹ ',
                    prefixStyle: TextStyle(color: AppTheme.textPrimary, fontSize: 18.sp),
                    enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.primaryNeon)),
                    focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.primaryNeon)),
                  ),
                ),
                SizedBox(height: 24.h),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryNeon,
                      foregroundColor: AppTheme.darkBackground,
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                    ),
                    onPressed: () {
                      final newLimit = double.tryParse(controller.text);
                      if (newLimit != null && newLimit > 0) {
                        ref.read(monthlyLimitProvider.notifier).updateLimit(newLimit);
                      }
                      Navigator.pop(context);
                    },
                    child: Text(
                      'Save Limit',
                      style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(expenseListProvider);
    final monthlyLimit = ref.watch(monthlyLimitProvider);

    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      body: Stack(
        children: [
          // Animated blobs in the main screen background
          const Positioned.fill(
            child: AnimatedBlobBackground(),
          ),
          // Main content
          SafeArea(
            bottom: false,
            child: CustomScrollView(
              slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(left: 24.w, right: 24.w, top: 40.h, bottom: 24.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getGreeting(),
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          Text(
                            'Johnathan Doe',
                            style: TextStyle(
                              fontSize: 28.sp,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: Color(0xFF2D3748),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: Icon(LucideIcons.bell, color: AppTheme.textPrimary),
                          onPressed: () {},
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Neon Summary Card
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.0.w),
                  child: state.when(
                    data: (expenses) {
                      final total = expenses.fold(
                          0.0, (sum, item) => sum + item.amount);
                      return Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(32.r),
                          gradient: const RadialGradient(
                            center: Alignment(-0.8, -0.8),
                            radius: 1.5,
                            colors: [
                              Color(0xFFF0FF40), // Bright highlight
                              AppTheme.primaryNeon,
                              Color(0xFFAACC00), // Deeper green
                            ],
                            stops: [0.0, 0.5, 1.0],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primaryNeon.withValues(alpha: 0.3),
                              blurRadius: 40,
                              spreadRadius: 5,
                              offset: const Offset(0, 15),
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            // Vector background shapes
                            Positioned.fill(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(32.r),
                                child: CustomPaint(
                                  painter: VectorBackgroundPainter(),
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.all(24.w),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Total Spend This Month',
                                    style: TextStyle(
                                      color: Colors.black87,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 12.h),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Expanded(
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            CurrencyFormatter.format(total),
                                            style: TextStyle(
                                              fontSize: 48.sp,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.black,
                                              letterSpacing: -1,
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 16.w),
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(20.r),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(LucideIcons.arrow_down, size: 14.sp, color: Colors.black),
                                      SizedBox(width: 4.w),
                                      Text(
                                        '12%',
                                        style: TextStyle(
                                          color: Colors.black87,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 24.h),
                            Divider(color: Colors.black.withValues(alpha: 0.1)),
                            SizedBox(height: 16.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Daily Average',
                                      style: TextStyle(
                                        color: Colors.black54,
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(height: 4.h),
                                    Text(
                                      '₹415.30',
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16.sp,
                                      ),
                                    ),
                                  ],
                                ),
                                  GestureDetector(
                                    onTap: () {
                                      _showEditLimitDialog(context, monthlyLimit);
                                    },
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              'Monthly Limit',
                                              style: TextStyle(
                                                color: Colors.black54,
                                                fontSize: 12.sp,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            SizedBox(width: 4.w),
                                            Icon(LucideIcons.pencil, size: 10.sp, color: Colors.black54),
                                          ],
                                        ),
                                        SizedBox(height: 4.h),
                                        Text(
                                          CurrencyFormatter.format(monthlyLimit),
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16.sp,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
                    },
                    loading: () => const Center(
                      child: CircularProgressIndicator(color: AppTheme.primaryNeon),
                    ),
                    error: (err, stack) => Text('Error', style: TextStyle(color: Colors.white)),
                  ),
                ),
              ),

              SliverToBoxAdapter(child: SizedBox(height: 32.h)),

              // Categories Header (Dummy for now to match UI)
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.0.w, vertical: 8.h),
                  child: Text(
                    'Categories',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
              ),
              
              // Horizontal Categories List
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 140.h,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    children: [
                      _buildCategoryCard('Food', '₹450', LucideIcons.utensils),
                      _buildCategoryCard('Travel', '₹320', LucideIcons.plane),
                      _buildCategoryCard('Shopping', '₹890', LucideIcons.shopping_bag),
                      _buildCategoryCard('Utilities', '₹120', LucideIcons.zap),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(child: SizedBox(height: 24.h)),

              // Recent Transactions Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.0.w, vertical: 8.h),
                  child: Text(
                    'Recent Transactions',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
              ),

              // Transactions List
              state.when(
                data: (expenses) {
                  if (expenses.isEmpty) {
                    return SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(32.0.w),
                        child: Center(
                          child: Text(
                            'No expenses yet.',
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        ),
                      ),
                    );
                  }
                  
                  // Sort by date descending
                  final sortedExpenses = List.of(expenses)
                    ..sort((a, b) => b.date.compareTo(a.date));

                  return SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: 24.0.w),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          if (index == sortedExpenses.length) {
                             return SizedBox(height: 100.h); // Bottom padding for FAB
                          }
                          return ExpenseTile(expense: sortedExpenses[index]);
                        },
                        childCount: sortedExpenses.length + 1,
                      ),
                    ),
                  );
                },
                loading: () => SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: 24.0.w),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return Padding(
                          padding: EdgeInsets.only(bottom: 12.h),
                          child: Row(
                            children: [
                              Skeleton(width: 50.w, height: 50.h, borderRadius: 16),
                              SizedBox(width: 16.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Skeleton(width: 120.w, height: 16.h),
                                    SizedBox(height: 8.h),
                                    Skeleton(width: 80.w, height: 12.h),
                                  ],
                                ),
                              ),
                              Skeleton(width: 60.w, height: 20.h),
                            ],
                          ),
                        );
                      },
                      childCount: 5, // Show 5 skeleton items
                    ),
                  ),
                ),
                error: (err, stack) => SliverToBoxAdapter(
                  child: Center(child: Text('Error: $err', style: TextStyle(color: Colors.red))),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  12,
                  20,
                  MediaQuery.of(context).padding.bottom + 120,
                ),
              ),
            ],
          ),
        ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(String title, String amount, IconData icon) {
    return Container(
      width: 110.w,
      margin: EdgeInsets.symmetric(horizontal: 8.w),
      padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 16.w),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: AppTheme.darkBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppTheme.textSecondary, size: 24.sp),
          ),
          const Spacer(),
          Text(
            title,
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13.sp,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            amount,
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 16.sp,
            ),
          ),
        ],
      ),
    );
  }
}

class AnimatedBlobBackground extends StatefulWidget {
  const AnimatedBlobBackground({super.key});

  @override
  State<AnimatedBlobBackground> createState() => _AnimatedBlobBackgroundState();
}

class _AnimatedBlobBackgroundState extends State<AnimatedBlobBackground> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2), // Faster animation
      vsync: this,
    )..repeat(reverse: true);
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
        return Stack(
          children: [
            // Left large blob moving
            Positioned(
              left: -50 + (_controller.value * 60),
              bottom: -20 + (_controller.value * 40),
              child: Container(
                width: 200.w,
                height: 200.h,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.primaryNeon.withValues(alpha: 0.3), // Reduced glow
                ),
              ),
            ),
            // Right small blob moving
            Positioned(
              right: -30 - (_controller.value * 50),
              bottom: -10 - (_controller.value * 60),
              child: Container(
                width: 150.w,
                height: 150.h,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFF0FF40).withValues(alpha: 0.4), // Reduced glow
                ),
              ),
            ),
            // Center subtle blob moving up/down
            Positioned(
              left: 120.w + (_controller.value * 80),
              bottom: -30 + (_controller.value * 30),
              child: Container(
                width: 180.w,
                height: 180.h,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFAACC00).withValues(alpha: 0.25), // Reduced glow
                ),
              ),
            ),
            // Blur effect over the blobs
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 100, sigmaY: 100), // Increased blur for softer glow
                child: Container(color: Colors.transparent),
              ),
            ),
          ],
        );
      },
    );
  }
}

class VectorBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withValues(alpha: 0.04)
      ..style = PaintingStyle.fill;

    canvas.save();
    
    // Move origin to the right side of the card
    canvas.translate(size.width * 0.7, -size.height * 0.2);
    // Rotate by roughly 30 degrees (0.5 radians)
    canvas.rotate(0.5); 
    
    // Draw first thick band (at right)
    canvas.drawRect(Rect.fromLTWH(0, 0, 80, size.height * 3), paint);
    
    // Draw second thinner band further right
    canvas.translate(110, 0);
    canvas.drawRect(Rect.fromLTWH(0, -size.height, 40, size.height * 3), paint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
