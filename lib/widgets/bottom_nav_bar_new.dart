import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Custom bottom navigation bar with centered FAB for the new UI redesign.
/// 
/// Features:
/// - Four navigation icons (Home, Calendar, Documents, Profile)
/// - Centered floating action button with orange color and shadow
/// - Active state highlighting for selected icon
/// - Press state feedback for FAB
class BottomNavBarNew extends StatefulWidget {
  /// Currently selected navigation index
  final int selectedIndex;
  
  /// Callback when a navigation item is tapped
  final ValueChanged<int> onItemTapped;
  
  /// Callback when the FAB is pressed
  final VoidCallback onFabPressed;
  
  /// Whether the FAB is in "open" state (rotated 45 degrees)
  final bool isFabOpen;

  const BottomNavBarNew({
    super.key,
    required this.selectedIndex,
    required this.onItemTapped,
    required this.onFabPressed,
    this.isFabOpen = false,
  });

  @override
  State<BottomNavBarNew> createState() => _BottomNavBarNewState();
}

class _BottomNavBarNewState extends State<BottomNavBarNew> 
    with SingleTickerProviderStateMixin {
  bool _isFabPressed = false;
  late AnimationController _rotationController;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      duration: AppTheme.animationDuration,
      vsync: this,
    );
    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 0.125, // 45 degrees = 0.125 turns
    ).animate(CurvedAnimation(
      parent: _rotationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void didUpdateWidget(BottomNavBarNew oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isFabOpen != oldWidget.isFabOpen) {
      if (widget.isFabOpen) {
        _rotationController.forward();
      } else {
        _rotationController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppTheme.bottomNavHeight + MediaQuery.of(context).padding.bottom,
      decoration: BoxDecoration(
        color: AppTheme.navBackground,
        border: Border(
          top: BorderSide(
            color: AppTheme.cardBorder.withValues(alpha: 0.6),
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Home
              _NavItem(
                icon: Icons.home_outlined,
                activeIcon: Icons.home,
                isSelected: widget.selectedIndex == 0,
                onTap: () => widget.onItemTapped(0),
              ),
              // Calendar
              _NavItem(
                icon: Icons.calendar_today_outlined,
                activeIcon: Icons.calendar_today,
                isSelected: widget.selectedIndex == 1,
                onTap: () => widget.onItemTapped(1),
              ),
              // FAB
              _buildFab(),
              // Documents
              _NavItem(
                icon: Icons.description_outlined,
                activeIcon: Icons.description,
                isSelected: widget.selectedIndex == 2,
                onTap: () => widget.onItemTapped(2),
              ),
              // Profile
              _NavItem(
                icon: Icons.person_outline,
                activeIcon: Icons.person,
                isSelected: widget.selectedIndex == 3,
                onTap: () => widget.onItemTapped(3),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFab() {
    return Transform.translate(
      offset: const Offset(0, -24), // Raise FAB above the nav bar
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isFabPressed = true),
        onTapUp: (_) {
          setState(() => _isFabPressed = false);
          widget.onFabPressed();
        },
        onTapCancel: () => setState(() => _isFabPressed = false),
        child: AnimatedScale(
          scale: _isFabPressed ? 0.92 : 1.0,
          duration: AppTheme.fastAnimationDuration,
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppTheme.accentColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.accentColor.withValues(alpha: 0.4),
                  blurRadius: 25,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Center(
              child: RotationTransition(
                turns: _rotationAnimation,
                child: const Icon(
                  Icons.add,
                  color: Colors.white,
                  size: 32,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Individual navigation item widget
class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: AnimatedSwitcher(
          duration: AppTheme.fastAnimationDuration,
          child: Icon(
            isSelected ? activeIcon : icon,
            key: ValueKey(isSelected),
            color: isSelected 
                ? AppTheme.accentColor 
                : AppTheme.textMuted.withValues(alpha: 0.5),
            size: 24,
          ),
        ),
      ),
    );
  }
}
