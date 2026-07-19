import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/theme/app_theme.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _scanController;
  late Animation<double> _scanAnimation;

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _scanAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _scanController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _scanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: AppTheme.darkBackground,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(32.r),
          topRight: Radius.circular(32.r),
        ),
      ),
      child: Column(
        children: [
          SizedBox(height: 12.h),
          Container(
            width: 48.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: AppTheme.textSecondary.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(height: 24.h),
          Text(
            'Add Expense',
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          SizedBox(height: 32.h),

          // Animated Scanner Area
          Expanded(
            child: Center(
              child: GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  context.push('/add', extra: {'startScan': true, 'directToCamera': true});
                },
                child: Container(
                  width: 240.w,
                  height: 320.h,
                  decoration: BoxDecoration(
                    color: AppTheme.cardColor,
                    borderRadius: BorderRadius.circular(24.r),
                    border: Border.all(color: const Color(0xFF2D3748)),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryNeon.withValues(alpha: 0.05),
                        blurRadius: 40,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24.r),
                    child: Stack(
                      children: [
                        // Grid Pattern Background (simulates scanning surface)
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _GridPainter(),
                          ),
                        ),
                        // Sleek Vector Receipt Graphic
                        Center(
                          child: CustomPaint(
                            size: const Size(120, 160),
                            painter: _ReceiptPainter(),
                          ),
                        ),
                        // Realistic Scanner Laser Beam
                        AnimatedBuilder(
                          animation: _scanAnimation,
                          builder: (context, child) {
                            // The beam total height is 160
                            // Center of the beam moves from 0 to 320
                            return Positioned(
                              top: (_scanAnimation.value * 320) - 80,
                              left: 0.w,
                              right: 0.w,
                              child: Container(
                                height: 160.h,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      AppTheme.primaryNeon.withValues(alpha: 0.0),
                                      AppTheme.primaryNeon.withValues(alpha: 0.1),
                                      AppTheme.primaryNeon.withValues(alpha: 0.4),
                                      AppTheme.primaryNeon, // The actual laser line
                                      AppTheme.primaryNeon.withValues(alpha: 0.4),
                                      AppTheme.primaryNeon.withValues(alpha: 0.1),
                                      AppTheme.primaryNeon.withValues(alpha: 0.0),
                                    ],
                                    stops: const [0.0, 0.4, 0.49, 0.5, 0.51, 0.6, 1.0],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          SizedBox(height: 40.h),

          // Action Buttons
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              children: [
                _buildActionButton(
                  icon: LucideIcons.scan,
                  title: 'Start AI Scan',
                  subtitle: 'Auto-fill from camera or gallery',
                  color: Colors.black,
                  backgroundColor: AppTheme.primaryNeon,
                  onTap: () {
                    Navigator.pop(context);
                    context.push('/add', extra: {'startScan': true});
                  },
                ),
                SizedBox(height: 16.h),
                _buildActionButton(
                  icon: LucideIcons.pen_line,
                  title: 'Add Manually',
                  subtitle: 'Enter expense details yourself',
                  color: AppTheme.textPrimary,
                  backgroundColor: AppTheme.cardColor,
                  border: Border.all(color: const Color(0xFF2D3748)),
                  onTap: () {
                    Navigator.pop(context);
                    context.push('/add');
                  },
                ),
                SizedBox(height: 40.h),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required Color backgroundColor,
    BoxBorder? border,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(16.r),
          border: border,
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: color.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              LucideIcons.chevron_right,
              color: color.withValues(alpha: 0.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.primaryNeon.withValues(alpha: 0.05)
      ..strokeWidth = 1.0;

    final double step = 20.0;
    
    // Draw vertical lines
    for (double i = 0; i < size.width; i += step) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    
    // Draw horizontal lines
    for (double i = 0; i < size.height; i += step) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ReceiptPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.primaryNeon
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final glowPaint = Paint()
      ..color = AppTheme.primaryNeon.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8.0);

    final path = Path();
    
    // Top left
    path.moveTo(0, 10);
    // Top jagged edge
    for (double i = 0; i < size.width; i += 15) {
      path.lineTo(i + 7.5, 0);
      path.lineTo(i + 15, 10);
    }
    
    // Right edge
    path.lineTo(size.width, size.height - 10);
    
    // Bottom jagged edge
    for (double i = size.width; i > 0; i -= 15) {
      path.lineTo(i - 7.5, size.height);
      path.lineTo(i - 15, size.height - 10);
    }
    
    // Left edge
    path.lineTo(0, 10);
    path.close();

    // Draw glow and main outline
    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, paint);

    // Draw receipt lines
    final linePaint = Paint()
      ..color = AppTheme.primaryNeon.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Title line
    canvas.drawLine(
      Offset(size.width * 0.2, size.height * 0.2),
      Offset(size.width * 0.8, size.height * 0.2),
      linePaint,
    );

    // Body lines
    for (double y = 0.4; y <= 0.6; y += 0.1) {
      canvas.drawLine(
        Offset(size.width * 0.15, size.height * y),
        Offset(size.width * 0.5, size.height * y),
        linePaint,
      );
      canvas.drawLine(
        Offset(size.width * 0.7, size.height * y),
        Offset(size.width * 0.85, size.height * y),
        linePaint,
      );
    }
    
    // Total line
    linePaint.strokeWidth = 2.0;
    canvas.drawLine(
      Offset(size.width * 0.15, size.height * 0.8),
      Offset(size.width * 0.85, size.height * 0.8),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
