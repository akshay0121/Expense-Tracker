import 'dart:math' as math;
import 'package:flutter/material.dart';

class SegmentData {
  final double value;
  final Color color;
  final IconData? icon;

  SegmentData({required this.value, required this.color, this.icon});
}

class RoundedDonutChart extends StatefulWidget {
  final List<SegmentData> segments;
  final double strokeWidth;
  final double gap;
  final double? centerRadius; // Nullable to allow auto-sizing
  final ValueChanged<int?>? onSegmentSelected; // Callback for selection

  const RoundedDonutChart({
    super.key,
    required this.segments,
    this.strokeWidth = 35.0,
    this.gap = 0.15, // Gap in radians
    this.centerRadius,
    this.onSegmentSelected,
  });

  @override
  State<RoundedDonutChart> createState() => _RoundedDonutChartState();
}

class _RoundedDonutChartState extends State<RoundedDonutChart>
    with SingleTickerProviderStateMixin {
  int? _touchedIndex;

  void _handleTapDown(TapDownDetails details, Size size, double actualRadius) {
    final center = Offset(size.width / 2, size.height / 2);
    final touchPosition = details.localPosition;

    // Distance from center
    final dx = touchPosition.dx - center.dx;
    final dy = touchPosition.dy - center.dy;
    final distance = math.sqrt(dx * dx + dy * dy);

    // Check if the touch is within the ring
    final outerRadius =
        actualRadius +
        widget.strokeWidth / 2 +
        10; // Add some padding for touch
    final innerRadius = actualRadius - widget.strokeWidth / 2 - 10;

    if (distance >= innerRadius && distance <= outerRadius) {
      // Calculate angle
      var touchAngle = math.atan2(dy, dx);
      if (touchAngle < 0) {
        touchAngle += 2 * math.pi;
      }

      // Shift touch angle by -90 degrees (start offset)
      var normalizedAngle = (touchAngle + math.pi / 2) % (2 * math.pi);
      if (normalizedAngle < 0) {
        normalizedAngle += 2 * math.pi;
      }

      final total = widget.segments.fold(0.0, (sum, seg) => sum + seg.value);
      if (total == 0) return;

      double currentAngle = 0;
      for (int i = 0; i < widget.segments.length; i++) {
        // Here we use the actual overlapping sweep logic if needed, but for touch detection
        // we can just use the proportional sweep.
        final sweepAngle = (widget.segments[i].value / total) * (2 * math.pi);

        if (normalizedAngle >= currentAngle &&
            normalizedAngle <= currentAngle + sweepAngle) {
          setState(() {
            _touchedIndex = _touchedIndex == i ? null : i;
          });
          if (widget.onSegmentSelected != null) {
            widget.onSegmentSelected!(_touchedIndex);
          }
          return;
        }
        currentAngle += sweepAngle;
      }
    } else {
      setState(() {
        _touchedIndex = null;
      });
      if (widget.onSegmentSelected != null) {
        widget.onSegmentSelected!(null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final minDimension = math.min(size.width, size.height);
        final actualRadius =
            widget.centerRadius ??
            ((minDimension / 2) - (widget.strokeWidth / 2) - 16);

        return GestureDetector(
          onTapDown: (details) => _handleTapDown(details, size, actualRadius),
          child: CustomPaint(
            size: size,
            painter: _RoundedDonutPainter(
              segments: widget.segments,
              strokeWidth: widget.strokeWidth,
              gap: widget.gap,
              centerRadius: actualRadius,
              touchedIndex: _touchedIndex,
            ),
          ),
        );
      },
    );
  }
}

class _RoundedDonutPainter extends CustomPainter {
  final List<SegmentData> segments;
  final double strokeWidth;
  final double gap;
  final double centerRadius;
  final int? touchedIndex;

  _RoundedDonutPainter({
    required this.segments,
    required this.strokeWidth,
    required this.gap,
    required this.centerRadius,
    this.touchedIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: center, radius: centerRadius);

    final total = segments.fold(0.0, (sum, seg) => sum + seg.value);
    if (total == 0) return;

    // Start at -90 degrees (top)
    double startAngle = -math.pi / 2;

    // For overlapping look, gap is negative.
    // However, if gap is negative, totalGap is negative, which means availableAngle is larger than 2*pi.
    // Instead of using gap in availableAngle calculation, we just allocate 2*pi proportional to value,
    // and just draw them with a slight overlap (or add a constant overlap to sweepAngle).

    // Sort segments so they draw in a specific order if needed, but we'll just draw them in order.
    // To make them overlap nicely, we just draw them.

    final overlapAngle = 0.2; // roughly 11 degrees of overlap

    for (int i = 0; i < segments.length; i++) {
      final isTouched = i == touchedIndex;
      // Actual sweep proportional to value
      final baseSweepAngle = (segments[i].value / total) * (2 * math.pi);

      // We add overlapAngle to the sweep so it covers the start of the next segment
      final drawSweepAngle = baseSweepAngle + overlapAngle;

      // Draw arc
      final paint = Paint()
        ..color = isTouched
            ? segments[i].color.withValues(alpha: 1.0)
            : segments[i].color.withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isTouched ? strokeWidth + 8 : strokeWidth
        ..strokeCap = StrokeCap.round; // This gives the curved ends

      canvas.drawArc(rect, startAngle, drawSweepAngle, false, paint);

      // Draw Icon inside the arc segment
      if (segments[i].icon != null) {
        // Place icon at the center of the base sweep (ignoring overlap)
        final middleAngle = startAngle + (baseSweepAngle / 2);
        // Calculate the center point of this arc segment
        final iconX = center.dx + centerRadius * math.cos(middleAngle);
        final iconY = center.dy + centerRadius * math.sin(middleAngle);

        final iconPainter = TextPainter(
          text: TextSpan(
            text: String.fromCharCode(segments[i].icon!.codePoint),
            style: TextStyle(
              fontSize: isTouched ? 22 : 18,
              fontFamily: segments[i].icon!.fontFamily,
              package: segments[i].icon!.fontPackage,
              color: isTouched
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.8),
            ),
          ),
          textDirection: TextDirection.ltr,
        );
        iconPainter.layout();
        iconPainter.paint(
          canvas,
          Offset(iconX - iconPainter.width / 2, iconY - iconPainter.height / 2),
        );
      }

      startAngle += baseSweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _RoundedDonutPainter oldDelegate) {
    return oldDelegate.touchedIndex != touchedIndex ||
        oldDelegate.segments != segments;
  }
}
