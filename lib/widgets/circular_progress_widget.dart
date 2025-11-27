import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/progress_calculator.dart';

/// A circular progress indicator widget that displays task completion percentage.
///
/// Features:
/// - Animated circular progress ring with color coding
/// - Percentage text displayed in the center
/// - Smooth animation for progress changes
/// - Color selection based on progress level:
///   - 0-50%: Yellow (#FDC453)
///   - 51-99%: Blue (#5E92F3)
///   - 100%: Teal (#4FD2C2)
class CircularProgressWidget extends StatefulWidget {
  /// The completion percentage (0-100)
  final double percentage;

  /// The size of the widget (width and height)
  final double size;

  /// The stroke width of the progress ring
  final double strokeWidth;

  /// Whether to show the percentage text in the center
  final bool showPercentageText;

  const CircularProgressWidget({
    super.key,
    required this.percentage,
    this.size = AppTheme.progressSize,
    this.strokeWidth = AppTheme.progressStrokeWidth,
    this.showPercentageText = true,
  });

  @override
  State<CircularProgressWidget> createState() => _CircularProgressWidgetState();
}

class _CircularProgressWidgetState extends State<CircularProgressWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _progressAnimation;
  late Animation<Color?> _colorAnimation;
  double _previousPercentage = 0.0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppTheme.progressAnimationDuration,
      vsync: this,
    );

    _setupAnimations(0.0, widget.percentage);
    _animationController.forward();
  }

  void _setupAnimations(double fromPercentage, double toPercentage) {
    _progressAnimation = Tween<double>(
      begin: fromPercentage,
      end: toPercentage,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    final fromColor = ProgressCalculator.getProgressColor(fromPercentage);
    final toColor = ProgressCalculator.getProgressColor(toPercentage);

    _colorAnimation = ColorTween(
      begin: fromColor,
      end: toColor,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void didUpdateWidget(CircularProgressWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.percentage != widget.percentage) {
      _previousPercentage = oldWidget.percentage;
      _setupAnimations(_previousPercentage, widget.percentage);
      _animationController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        final currentPercentage = _progressAnimation.value;
        final currentColor = _colorAnimation.value ?? 
            ProgressCalculator.getProgressColor(currentPercentage);

        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Custom painted circular progress
              CustomPaint(
                size: Size(widget.size, widget.size),
                painter: _CircularProgressPainter(
                  percentage: currentPercentage,
                  progressColor: currentColor,
                  trackColor: AppTheme.progressTrack,
                  strokeWidth: widget.strokeWidth,
                ),
              ),
              // Percentage text in center
              if (widget.showPercentageText)
                Text(
                  '${currentPercentage.round()}%',
                  style: TextStyle(
                    fontSize: widget.size * 0.22,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Custom painter for drawing the circular progress ring.
class _CircularProgressPainter extends CustomPainter {
  final double percentage;
  final Color progressColor;
  final Color trackColor;
  final double strokeWidth;

  _CircularProgressPainter({
    required this.percentage,
    required this.progressColor,
    required this.trackColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Draw track (background circle)
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    // Draw progress arc
    if (percentage > 0) {
      final progressPaint = Paint()
        ..color = progressColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      // Convert percentage to radians (full circle = 2π)
      // Start from top (-π/2) and sweep clockwise
      const startAngle = -3.14159265359 / 2; // -90 degrees (top)
      final sweepAngle = (percentage / 100) * 2 * 3.14159265359;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_CircularProgressPainter oldDelegate) {
    return oldDelegate.percentage != percentage ||
        oldDelegate.progressColor != progressColor ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
