import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/stats_calculator.dart';

/// Individual stat card widget displaying a single statistic.
/// 
/// Shows an icon, title, count, and colored background with
/// hover/press animations for interactive feedback.
class StatsCard extends StatefulWidget {
  /// Title of the stat (e.g., "Ongoing", "Completed")
  final String title;
  
  /// Count value to display
  final int count;
  
  /// Background color for the card
  final Color color;
  
  /// Icon to display
  final IconData icon;
  
  /// Optional callback when card is tapped
  final VoidCallback? onTap;

  const StatsCard({
    super.key,
    required this.title,
    required this.count,
    required this.color,
    required this.icon,
    this.onTap,
  });

  @override
  State<StatsCard> createState() => _StatsCardState();
}

class _StatsCardState extends State<StatsCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: AppTheme.fastAnimationDuration,
        curve: Curves.easeOut,
        transform: Matrix4.identity()..setEntry(0, 0, _isPressed ? 0.95 : 1.0)..setEntry(1, 1, _isPressed ? 0.95 : 1.0)..setEntry(2, 2, _isPressed ? 0.95 : 1.0),
        transformAlignment: Alignment.center,
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: BorderRadius.circular(AppTheme.statsCardRadius),
          boxShadow: [AppTheme.statsCardShadow(widget.color)],
        ),
        padding: const EdgeInsets.all(AppTheme.statsCardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Icon container
            Container(
              width: AppTheme.statsIconSize,
              height: AppTheme.statsIconSize,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                widget.icon,
                color: Colors.white,
                size: 18,
              ),
            ),
            const Spacer(),
            // Count
            Text(
              widget.count.toString(),
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                height: 1,
              ),
            ),
            const SizedBox(height: 4),
            // Title
            Text(
              widget.title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Stats dashboard widget displaying a 2x2 grid of task statistics.
/// 
/// Shows four colored cards:
/// - Ongoing (blue): incomplete tasks not overdue
/// - In Process (yellow): tasks with partial subtask completion
/// - Completed (teal): completed tasks
/// - Canceled (red): overdue incomplete tasks
class StatsDashboard extends StatelessWidget {
  /// Task statistics to display
  final TaskStats stats;
  
  /// Optional callbacks for each card tap
  final VoidCallback? onOngoingTap;
  final VoidCallback? onInProcessTap;
  final VoidCallback? onCompletedTap;
  final VoidCallback? onCanceledTap;

  const StatsDashboard({
    super.key,
    required this.stats,
    this.onOngoingTap,
    this.onInProcessTap,
    this.onCompletedTap,
    this.onCanceledTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.horizontalPadding),
      child: Column(
        children: [
          // First row
          Row(
            children: [
              Expanded(
                child: AspectRatio(
                  aspectRatio: 1.3,
                  child: StatsCard(
                    title: 'Ongoing',
                    count: stats.ongoing,
                    color: AppTheme.ongoingBlue,
                    icon: Icons.play_circle_outline,
                    onTap: onOngoingTap,
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.statsCardGap),
              Expanded(
                child: AspectRatio(
                  aspectRatio: 1.3,
                  child: StatsCard(
                    title: 'In Process',
                    count: stats.inProcess,
                    color: AppTheme.inProcessYellow,
                    icon: Icons.pending_outlined,
                    onTap: onInProcessTap,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.statsCardGap),
          // Second row
          Row(
            children: [
              Expanded(
                child: AspectRatio(
                  aspectRatio: 1.3,
                  child: StatsCard(
                    title: 'Completed',
                    count: stats.completed,
                    color: AppTheme.completedTeal,
                    icon: Icons.check_circle_outline,
                    onTap: onCompletedTap,
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.statsCardGap),
              Expanded(
                child: AspectRatio(
                  aspectRatio: 1.3,
                  child: StatsCard(
                    title: 'Canceled',
                    count: stats.canceled,
                    color: AppTheme.canceledRed,
                    icon: Icons.cancel_outlined,
                    onTap: onCanceledTap,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
