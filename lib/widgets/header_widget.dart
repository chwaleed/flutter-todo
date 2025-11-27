import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Header widget displaying personalized greeting with avatar and menu button.
/// 
/// Implements Requirements 1.1, 1.2, 1.3, 1.4:
/// - Displays greeting based on time of day (Morning/Afternoon/Evening)
/// - Shows user avatar with online status indicator
/// - Displays motivational subtitle message
/// - Provides grid menu button for additional options
class HeaderWidget extends StatelessWidget {
  /// Optional user name to display in greeting
  final String userName;
  
  /// Optional callback when menu button is tapped
  final VoidCallback? onMenuTap;
  
  /// Optional custom avatar URL
  final String? avatarUrl;

  const HeaderWidget({
    super.key,
    this.userName = 'User',
    this.onMenuTap,
    this.avatarUrl,
  });

  /// Returns the appropriate greeting based on current hour.
  /// 
  /// - Hours 0-11: "Morning"
  /// - Hours 12-16: "Afternoon"  
  /// - Hours 17-23: "Evening"
  /// 
  /// This method is static and accepts a DateTime parameter for testability.
  static String getGreeting([DateTime? dateTime]) {
    final now = dateTime ?? DateTime.now();
    final hour = now.hour;
    
    if (hour >= 0 && hour < 12) {
      return 'Morning';
    } else if (hour >= 12 && hour < 17) {
      return 'Afternoon';
    } else {
      return 'Evening';
    }
  }

  @override
  Widget build(BuildContext context) {
    final greeting = getGreeting();
    
    return Container(
      padding: EdgeInsets.only(
        left: AppTheme.horizontalPadding,
        right: AppTheme.horizontalPadding,
        top: AppTheme.headerTopPadding,
        bottom: AppTheme.headerBottomPadding,
      ),
      color: AppTheme.backgroundColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left side: Avatar and greeting
          Expanded(
            child: Row(
              children: [
                // Avatar with online indicator
                _buildAvatar(),
                const SizedBox(width: 12),
                // Greeting text
                Expanded(
                  child: _buildGreetingText(greeting),
                ),
              ],
            ),
          ),
          // Right side: Menu button
          _buildMenuButton(),
        ],
      ),
    );
  }

  /// Builds the avatar with online status indicator
  Widget _buildAvatar() {
    return Stack(
      children: [
        // Avatar image
        Container(
          width: AppTheme.avatarSize,
          height: AppTheme.avatarSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipOval(
            child: avatarUrl != null
                ? Image.network(
                    avatarUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        _buildDefaultAvatar(),
                  )
                : _buildDefaultAvatar(),
          ),
        ),
        // Online status indicator
        Positioned(
          bottom: 0,
          right: 0,
          child: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: const Color(0xFF22C55E), // Green-500
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white,
                width: 2,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Builds the default avatar placeholder
  Widget _buildDefaultAvatar() {
    return Container(
      color: const Color(0xFFFFDFBF), // Light orange background
      child: Center(
        child: Text(
          userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
      ),
    );
  }

  /// Builds the greeting text section
  Widget _buildGreetingText(String greeting) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Main greeting with wave emoji
        Row(
          children: [
            Flexible(
              child: Text(
                'Hi, $userName',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                  letterSpacing: -0.3,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            const Text(
              '👋',
              style: TextStyle(fontSize: 20),
            ),
          ],
        ),
        const SizedBox(height: 2),
        // Subtitle message
        Text(
          'Good $greeting! Your daily adventure starts now',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppTheme.textMuted,
            letterSpacing: 0.2,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  /// Builds the grid menu button
  Widget _buildMenuButton() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onMenuTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppTheme.cardBorder,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: const Icon(
            Icons.grid_view_rounded,
            size: 20,
            color: AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }
}
